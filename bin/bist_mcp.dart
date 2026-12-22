// BIST MCP bridge: the agent starts it as a stdio MCP server; it forwards every message to the MCP server inside the app
// (`Bist.serveMcp` / `--dart-define=BIST_MCP_PORT=7357`, see docs/references/mcp.md) and runs `adb forward` for Android itself.
//
//   claude mcp add bist -- dart run flutter_bist:bist_mcp            (in the app project, which depends on flutter_bist)
//   dart run flutter_bist:bist_mcp --device emulator-5554 --port 7357
//
// Only dart:io – no package needed. Logs go to stderr (stdout carries the MCP messages).
import 'dart:async';
import 'dart:convert';
import 'dart:io';

const _usage = '''
BIST MCP bridge – stdio MCP server that forwards to the MCP server inside the app.

Usage: dart run flutter_bist:bist_mcp [options]

  --port <n>       Port of the app's MCP server (default: \$BIST_MCP_PORT or 7357)
  --ws-port <n>    Listen for reverse WebSocket connections from a Flutter Web (or mobile) app
                   (default: \$BIST_MCP_WS_PORT; app connects with --dart-define=BIST_MCP_WS=ws://127.0.0.1:<n>/bist-ws)
  --host <h>       Host of the app (default: localhost; a device on Wi-Fi: its IP, then no adb forward)
  --token <t>      Token of the app's server (default: \$BIST_MCP_TOKEN)
  --device <id>    Android device for adb (default: \$ANDROID_SERIAL, or the only device connected)
  --no-adb         Do not run adb forward (iOS simulator, desktop app)
  --simulator <id> iOS simulator for the device_* tools (default: booted)
  --out <dir>      Folder for snapshot files (<dir>/snapshot/<platform>/<screen>.txt, one per screen, replaced),
                   relative screenshot `out` paths and, with --ws-port, the files of each run of the app
                   (<dir>/runs/web/<run>/: logs, screenshots, junit.xml) (default: \$BIST_OUT; none: nothing saved)
  -h, --help       This text

Claude Code:  claude mcp add bist -- dart run flutter_bist:bist_mcp
''';

late final Uri _url;
String? _token;
String? _device;
bool _adb = true;
String _simulator = 'booted';

/// Folder of the snapshot files and saved screenshots (`--out`); `null`: nothing saved
String? _out;

/// Protocol version agreed in `initialize` (sent as MCP-Protocol-Version)
String? _protocol;

/// The app answered at least once
bool _connected = false;

/// We answered `initialize` ourselves (app not reachable): tell the agent when the tools appear
bool _waitingForApp = false;

final _client = HttpClient()..connectionTimeout = const Duration(seconds: 3);

/// Reverse WebSocket server (when `--ws-port` / `$BIST_MCP_WS_PORT` is set)
HttpServer? _wsServer;
WebSocket? _wsClient;
final _wsPending = <String, Completer<Object?>>{};

Future<void> main(List<String> args) async {
  var port = int.tryParse(Platform.environment['BIST_MCP_PORT'] ?? '') ?? 7357;
  var wsPort = int.tryParse(Platform.environment['BIST_MCP_WS_PORT'] ?? '');
  var host = 'localhost';
  _token = Platform.environment['BIST_MCP_TOKEN'];
  _device = Platform.environment['ANDROID_SERIAL'];
  _out = Platform.environment['BIST_OUT'];
  for (var i = 0; i < args.length; i++) {
    String next() => i + 1 < args.length ? args[++i] : _fail('${args[i]} needs a value');
    switch (args[i]) {
      case '--port':
        port = int.tryParse(next()) ?? _fail('--port: a number');
      case '--ws-port':
        wsPort = int.tryParse(next()) ?? _fail('--ws-port: a number');
      case '--host':
        host = next();
      case '--token':
        _token = next();
      case '--device':
        _device = next();
      case '--no-adb':
        _adb = false;
      case '--simulator':
        _simulator = next();
      case '--out':
        _out = next();
      case '-h' || '--help':
        stdout.write(_usage);
        return;
      default:
        _fail('Unknown option ${args[i]}\n\n$_usage');
    }
  }
  if (wsPort != null && wsPort > 0) {
    _adb = false;
    _url = Uri(scheme: 'ws', host: '127.0.0.1', port: wsPort, path: '/bist-ws');
    await _startWsServer(wsPort);
    _log('listening for reverse WebSocket on $_url');
  } else {
    // adb forward only makes sense for an app on this machine's loopback
    if (host != 'localhost' && host != '127.0.0.1') _adb = false;
    _url = Uri(scheme: 'http', host: host, port: port, path: '/mcp');
    _log('forwarding to $_url${_adb ? ' (adb forward when an Android device is connected)' : ''}');
    await _forward();
  }

  // One JSON-RPC message per line; requests are handled at the same time (a long `run` must not block `results`)
  final pending = <Future<void>>{};
  await stdin.transform(utf8.decoder).transform(const LineSplitter()).where((l) => l.trim().isNotEmpty).forEach((line) {
    final f = _handle(line);
    pending.add(f);
    f.whenComplete(() => pending.remove(f)).ignore();
  });
  // stdin closed (the agent stopped): finish what is running, then quit (the poll timer must not keep us alive)
  await Future.wait(pending);
  await _wsClient?.close();
  await _wsServer?.close(force: true);
  _client.close(force: true);
  exit(0);
}

Never _fail(String message) {
  stderr.writeln(message);
  exit(64);
}

void _log(String s) => stderr.writeln('[bist_mcp] $s');

void _send(Object json) => stdout.writeln(jsonEncode(json));

Future<void> _handle(String line) async {
  Object? msg;
  try {
    msg = jsonDecode(line);
  } on FormatException {
    _send(_error(null, -32700, 'Parse error'));
    return;
  }
  final id = msg is Map ? msg['id'] : null;
  final method = msg is Map ? msg['method'] : null;
  final params = msg is Map && msg['params'] is Map ? msg['params'] as Map : const {};
  final tool = params['name'];
  if (method == 'tools/call' && tool is String && tool.startsWith('device_')) {
    // Outside the app: run here, on the computer
    final args = params['arguments'] is Map ? params['arguments'] as Map : const {};
    _send({'jsonrpc': '2.0', 'id': id, 'result': await _runDeviceTool(tool, args)});
    return;
  }
  final args = method == 'tools/call' && params['arguments'] is Map ? params['arguments'] as Map : const {};
  var forward = line;
  if (_out != null && (tool == 'snapshot' || tool == 'run_steps')) {
    // Ask the app for the file content too (it cannot write on this computer)
    forward = jsonEncode({
      ...msg! as Map,
      'params': {
        ...params,
        'arguments': {...args, '_save': true},
      },
    });
  }
  final (status, body) = await _post(forward, retry: true);
  if (status == null) {
    // App not reachable
    if (id == null) return; // a notification: nothing to answer
    switch (method) {
      case 'initialize':
        // Answer ourselves so the agent keeps the server; the tools appear when the app is up (list_changed)
        final asked = (msg as Map)['params'] is Map ? (msg['params'] as Map)['protocolVersion'] : null;
        _protocol = asked is String ? asked : '2025-06-18';
        _waitingForApp = true;
        _send({
          'jsonrpc': '2.0',
          'id': id,
          'result': {
            'protocolVersion': _protocol,
            'capabilities': {
              'tools': {'listChanged': true},
            },
            'serverInfo': {'name': 'flutter_bist', 'title': 'BIST (app not connected yet)', 'version': '0'},
            'instructions': _notConnected,
          },
        });
        _waitForApp();
      case 'tools/list':
        // Only the device tools: e.g. grant a permission before the app starts
        _send({
          'jsonrpc': '2.0',
          'id': id,
          'result': {'tools': _deviceTools},
        });
      case 'ping':
        _send({'jsonrpc': '2.0', 'id': id, 'result': <String, Object?>{}});
      default:
        _send(_error(id, -32000, _notConnected));
    }
    return;
  }
  if (method == 'initialize' && status == 200 && body is Map && body['result'] is Map) {
    final v = (body['result'] as Map)['protocolVersion'];
    if (v is String) _protocol = v;
    // The proxy speaks for the app, which may come and go: say tools can change
    final caps = (body['result'] as Map)['capabilities'];
    if (caps is Map && caps['tools'] is Map) (caps['tools'] as Map)['listChanged'] = true;
  }
  if (method == 'tools/list' && body is Map && body['result'] is Map && (body['result'] as Map)['tools'] is List) {
    ((body['result'] as Map)['tools'] as List).addAll(_deviceTools);
  }
  if (method == 'tools/call' && body is Map && body['result'] is Map) {
    final result = body['result'] as Map;
    if (result['bistSave'] is Map) _saveSnapshot(result, result.remove('bistSave') as Map, args);
    if (tool == 'screenshot' && args['out'] is String) _saveScreenshot(result, args['out'] as String);
    if (_wsServer != null && _out != null && (tool == 'run' || tool == 'run_steps')) await _saveRunFiles(result);
  }
  if (body != null) {
    _send(body);
  } else if (status >= 400 && id != null) {
    _send(_error(id, -32000, 'App MCP server: HTTP $status${status == 401 ? ' (wrong or missing --token)' : ''}'));
  }
}

// ==== Snapshot files, saved screenshots ====

/// Adds a text line to [result]'s first text content
void _note(Map result, String text) {
  final content = result['content'];
  final first = content is List ? content.whereType<Map>().where((c) => c['type'] == 'text').lastOrNull : null;
  if (first != null) {
    first['text'] = '${first['text']}\n$text';
  } else if (content is List) {
    content.add({'type': 'text', 'text': text});
  }
}

/// Writes the snapshot file the app sent (`bistSave`: platform, screen, text, skip) to
/// `<--out>/snapshot/<platform>/<screen>.txt`; with `diff` (true: the file it replaces; a path: that file) adds the lines
/// that changed (filtered by `find`)
void _saveSnapshot(Map result, Map save, Map args) {
  final text = save['text'];
  final screen = save['screen'];
  if (text is! String || screen is! String) return;
  final file = File('$_out/snapshot/${save['platform']}/$screen.txt');
  final diff = args['diff'];
  String? before;
  var since = '';
  if (diff == true || (diff is String && diff.isNotEmpty)) {
    final old = diff is String ? File(diff) : file;
    before = old.existsSync() ? old.readAsStringSync() : null;
    if (before == null) _note(result, 'diff: no earlier file ${old.path}');
    since = old.path;
  }
  if (save['skip'] != null) {
    _note(result, 'file not replaced (${save['skip']}): ${file.path}');
  } else {
    try {
      file.parent.createSync(recursive: true);
      final tmp = File('${file.path}.tmp')..writeAsStringSync(text);
      tmp.renameSync(file.path);
      _note(result, 'file: ${file.path}');
    } on FileSystemException catch (e) {
      _note(result, 'file not saved: ${e.message} (${file.path})');
    }
  }
  if (before != null) _note(result, _diff(before, text, since, args['find']));
}

/// Element lines removed (`-`) / added (`+`) from [before] to [after] (header lines `#` ignored), kept by [find]
String _diff(String before, String after, String since, Object? find) {
  List<String> lines(String s) => s.split('\n').where((l) => l.isNotEmpty && !l.startsWith('#')).toList();
  final a = lines(before), b = lines(after);
  final left = [...b];
  final removed = <String>[];
  for (final l in a) {
    if (!left.remove(l)) removed.add(l);
  }
  final right = [...a];
  final added = <String>[];
  for (final l in b) {
    if (!right.remove(l)) added.add(l);
  }
  final f = find is String && find.isNotEmpty ? find.toLowerCase() : null;
  final out = [for (final l in removed) '- $l', for (final l in added) '+ $l'].where((l) => f == null || l.toLowerCase().contains(f)).toList();
  final time = RegExp(r'^# route .* · (.+)$', multiLine: true).firstMatch(before)?.group(1);
  final head = 'diff since $since${time == null ? '' : ' ($time)'}';
  if (out.isEmpty) return '$head: no change${f == null ? '' : ' matching "$find"'}';
  return [head, ...out.take(80), if (out.length > 80) '… ${out.length - 80} more'].join('\n');
}

/// Writes the screenshot of [result] to [path] (relative: under `--out`, else the current folder) and replaces the
/// picture with its path, so it does not go into the agent's context
void _saveScreenshot(Map result, String path) {
  final content = result['content'];
  final image = content is List ? content.whereType<Map>().where((c) => c['type'] == 'image').firstOrNull : null;
  if (image == null || image['data'] is! String) return;
  final file = File(path.startsWith('/') || _out == null ? path : '$_out/$path');
  try {
    final bytes = base64Decode(image['data'] as String);
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(bytes);
    result['content'] = [
      {'type': 'text', 'text': 'saved ${file.path} (${(bytes.length / 1024).ceil()} KB)'},
    ];
  } on Object catch (e) {
    _note(result, 'not saved to ${file.path}: $e');
  }
}

// ==== Run files of a web app (it keeps them in memory) ====

var _saveId = 0;

/// Calls a tool of the app over the reverse WebSocket (for the bridge itself, not the agent)
Future<Map?> _callApp(String tool, Map<String, Object?> args) async {
  final (_, body) = await _sendViaWs(
    jsonEncode({
      'jsonrpc': '2.0',
      'id': 'bist-save-${++_saveId}',
      'method': 'tools/call',
      'params': {'name': tool, 'arguments': args},
    }),
  );
  return body is Map && body['result'] is Map && body['result']['isError'] != true ? body['result'] as Map : null;
}

/// Path of [dir] under the app's BIST folder (`2026-12-15 09-08-29/1.2`), `null` when it is not one
String? _runRel(String dir) {
  final i = dir.lastIndexOf('/bist/');
  if (i < 0) return null;
  final rel = dir.substring(i + 6);
  return rel.isEmpty || rel.split('/').contains('..') ? null : rel;
}

/// A web app cannot write on this computer: copies the files of the run in [result] (logs, screenshots, junit.xml)
/// to `<--out>/runs/web/<run folder>/`, and says where
Future<void> _saveRunFiles(Map result) async {
  final content = result['content'];
  Map? tree;
  for (final c in content is List ? content.whereType<Map>() : const <Map>[]) {
    if (c['type'] != 'text' || c['text'] is! String) continue;
    try {
      final j = jsonDecode(c['text'] as String);
      if (j is Map && j.containsKey('status')) {
        tree = j;
        break;
      }
    } on FormatException {
      continue;
    }
  }
  if (tree == null) return;
  final files = <String>{};
  String? runDir;
  void walk(Map n) {
    final dir = n['dir'];
    if (dir is String) {
      if (n['files'] is List) {
        for (final f in (n['files'] as List).whereType<String>()) {
          files.add('$dir/$f');
        }
      }
      // No folder on the root: the run folder is the one holding the cases
      if (runDir == null && n['files'] is List && dir.contains('/')) runDir = dir.substring(0, dir.lastIndexOf('/'));
    }
    for (final c in n['children'] is List ? (n['children'] as List).whereType<Map>() : const <Map>[]) {
      walk(c);
    }
  }

  if (tree['dir'] is String) runDir = tree['dir'] as String;
  walk(tree);
  if (runDir != null) files.add('$runDir/junit.xml');
  var saved = 0;
  String? folder;
  for (final path in files) {
    final rel = _runRel(path);
    if (rel == null) continue;
    final r = await _callApp('read_file', {'path': path});
    final c = r?['content'];
    // A screenshot comes as its path (text), then the image
    final items = c is List ? c.whereType<Map>().toList() : const <Map>[];
    final item = items.where((i) => i['type'] == 'image').firstOrNull ?? items.firstOrNull;
    if (item == null) continue;
    final file = File('$_out/runs/web/$rel');
    try {
      file.parent.createSync(recursive: true);
      if (item['type'] == 'image' && item['data'] is String) {
        file.writeAsBytesSync(base64Decode(item['data'] as String));
      } else if (item['text'] is String) {
        file.writeAsStringSync(item['text'] as String);
      } else {
        continue;
      }
      saved++;
      folder ??= '$_out/runs/web/${rel.split('/').first}';
    } on FileSystemException catch (e) {
      _note(result, 'run file not saved: ${e.message} (${file.path})');
    }
  }
  if (saved > 0) _note(result, 'run files: $saved saved to $folder');
}

String get _notConnected => _wsServer != null
    ? 'No app connected to $_url yet. Start the Flutter Web (or mobile) app with '
          '--dart-define=BIST_MCP_WS=$_url (or Bist.instance.connectMcp(Uri.parse(\'$_url\'))). '
          'The tools appear automatically once it connects.'
    : 'The app is not reachable at $_url. Start it with BIST\'s MCP server on '
          '(--dart-define=BIST_MCP_PORT=${_url.port}, or Bist.instance.serveMcp())'
          '${_adb ? '; Android: the device must show in `adb devices`' : ''}. The tools appear once it is up.';

Map<String, Object?> _error(Object? id, int code, String message) => {
  'jsonrpc': '2.0',
  'id': id,
  'error': {'code': code, 'message': message},
};

/// Starts the reverse WebSocket server so browser / Flutter Web apps can connect in.
Future<void> _startWsServer(int wsPort) async {
  final server = _wsServer = await HttpServer.bind(InternetAddress.loopbackIPv4, wsPort);
  server.listen((req) async {
    final res = req.response;
    if (req.uri.path != '/bist-ws' && req.uri.path != '/mcp') {
      res.statusCode = HttpStatus.notFound;
      await res.close();
      return;
    }
    final origin = req.headers.value('origin');
    if (origin != null && !const {'localhost', '127.0.0.1', '::1', '[::1]'}.contains(Uri.tryParse(origin)?.host)) {
      res.statusCode = HttpStatus.forbidden;
      await res.close();
      return;
    }
    if (_token != null && _token!.isNotEmpty) {
      final authOk = req.headers.value(HttpHeaders.authorizationHeader) == 'Bearer $_token';
      final queryOk = req.uri.queryParameters['token'] == _token;
      if (!authOk && !queryOk) {
        res.statusCode = HttpStatus.unauthorized;
        await res.close();
        return;
      }
    }
    if (!WebSocketTransformer.isUpgradeRequest(req)) {
      res.statusCode = HttpStatus.upgradeRequired;
      await res.close();
      return;
    }
    final ws = await WebSocketTransformer.upgrade(req);
    final old = _wsClient;
    _wsClient = ws;
    if (old != null && !identical(old, ws)) unawaited(old.close());
    _connected = true;
    _log('WebSocket app connected');
    if (_waitingForApp) {
      _waitingForApp = false;
      _polling = false;
      _send({'jsonrpc': '2.0', 'method': 'notifications/tools/list_changed'});
    }
    ws.listen(
      (data) {
        if (data is! String) return;
        Object? decoded;
        try {
          decoded = jsonDecode(data);
        } on FormatException {
          return;
        }
        if (decoded is Map && decoded['id'] != null) {
          final key = jsonEncode(decoded['id']);
          final c = _wsPending.remove(key);
          if (c != null && !c.isCompleted) c.complete(decoded);
        }
      },
      onError: (Object e) => _log('WebSocket error: $e'),
      onDone: () {
        if (identical(_wsClient, ws)) {
          _wsClient = null;
          _connected = false;
          _log('WebSocket app disconnected');
          for (final c in _wsPending.values) {
            if (!c.isCompleted) c.complete(null);
          }
          _wsPending.clear();
        }
      },
    );
  }, onError: (Object e) => _log('WebSocket server error: $e'));
}

Future<(int?, Object?)> _sendViaWs(String body) async {
  final ws = _wsClient;
  if (ws == null || ws.readyState != WebSocket.open) return (null, null);
  Object? decoded;
  try {
    decoded = jsonDecode(body);
  } on FormatException {
    return (400, null);
  }
  final id = decoded is Map ? decoded['id'] : null;
  if (id == null) {
    ws.add(body);
    return (202, null);
  }
  final key = jsonEncode(id);
  final c = Completer<Object?>();
  _wsPending[key] = c;
  try {
    ws.add(body);
    final answer = await c.future.timeout(const Duration(minutes: 5));
    if (answer == null) return (null, null);
    return (200, answer);
  } on TimeoutException {
    _wsPending.remove(key);
    return (504, null);
  } catch (_) {
    _wsPending.remove(key);
    return (null, null);
  }
}

/// POSTs [body] to the app (or forwards over reverse WebSocket when `--ws-port` is active). Returns (HTTP status, JSON
/// answer); status `null` = not reachable. With [retry], runs adb forward again and retries once (the emulator restarted,
/// the app was reinstalled…).
Future<(int?, Object?)> _post(String body, {bool retry = false}) async {
  if (_wsServer != null) return _sendViaWs(body);
  try {
    final req = await _client.postUrl(_url);
    req.headers
      ..contentType = ContentType.json
      ..set(HttpHeaders.acceptHeader, 'application/json, text/event-stream');
    if (_token != null && _token!.isNotEmpty) req.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_token');
    if (_protocol != null) req.headers.set('MCP-Protocol-Version', _protocol!);
    final bytes = utf8.encode(body);
    req.contentLength = bytes.length;
    req.add(bytes);
    final res = await req.close();
    final text = await utf8.decoder.bind(res).join();
    if (!_connected) {
      _connected = true;
      _log('connected to the app');
    }
    return (res.statusCode, text.trim().isEmpty ? null : jsonDecode(text));
  } on SocketException catch (e) {
    return _unreachable(body, retry, e);
  } on HttpException catch (e) {
    // adb forward with no app listening: the connection opens, then closes
    return _unreachable(body, retry, e);
  } on FormatException {
    return (502, null);
  }
}

Future<(int?, Object?)> _unreachable(String body, bool retry, Object e) async {
  if (_connected) {
    _connected = false;
    _log('lost the app: $e');
  }
  if (!retry) return (null, null);
  if (!await _forward()) return (null, null);
  return _post(body);
}

bool _polling = false;

/// Polls the app every 2 s until it answers, then tells the agent the tools changed
void _waitForApp() {
  if (_wsServer != null) return; // WebSocket notifies immediately on connect
  if (_polling) return;
  _polling = true;
  Timer.periodic(const Duration(seconds: 2), (t) async {
    if (!_waitingForApp) return t.cancel();
    await _forward(quiet: true);
    final (status, _) = await _post(jsonEncode({'jsonrpc': '2.0', 'id': 'bist_mcp-ping', 'method': 'ping'}));
    if (status == null) return;
    t.cancel();
    _polling = false;
    _waitingForApp = false;
    _send({'jsonrpc': '2.0', 'method': 'notifications/tools/list_changed'});
  });
}

String? _adbPath;
String? _lastForward;

/// `adb [-s device] forward tcp:<port> tcp:<port>`. Returns true when a forward was (re)made.
Future<bool> _forward({bool quiet = false}) async {
  if (!_adb) return false;
  final adb = _adbPath ??= _findAdb();
  if (adb == null) {
    if (!quiet) _log('adb not found (PATH, ANDROID_HOME) – no forward');
    _adb = false;
    return false;
  }
  var device = _device;
  if (device == null) {
    final list = await Process.run(adb, ['devices']);
    final ids = LineSplitter.split('${list.stdout}').map((l) => l.split('\t')).where((p) => p.length == 2 && p[1].trim() == 'device').map((p) => p[0]).toList();
    if (ids.isEmpty) {
      if (!quiet) _log('no Android device connected – no forward');
      return false;
    }
    if (ids.length > 1 && !quiet) _log('several devices (${ids.join(', ')}): using ${ids.first}; pick one with --device');
    device = ids.first;
  }
  final port = 'tcp:${_url.port}';
  final r = await Process.run(adb, ['-s', device, 'forward', port, port]);
  if (r.exitCode != 0) {
    if (!quiet) _log('adb forward failed on $device: ${'${r.stderr}'.trim()}');
    return false;
  }
  if (_lastForward != device) _log('adb forward $port → $device');
  _lastForward = device;
  return true;
}

String? _findAdb() {
  final exe = Platform.isWindows ? 'adb.exe' : 'adb';
  final env = Platform.environment;
  final dirs = [
    for (final k in ['ANDROID_HOME', 'ANDROID_SDK_ROOT'])
      if (env[k] != null) '${env[k]}${Platform.pathSeparator}platform-tools',
    ...?env['PATH']?.split(Platform.isWindows ? ';' : ':'),
  ];
  for (final d in dirs) {
    final f = File('$d${Platform.pathSeparator}$exe');
    if (f.existsSync()) return f.path;
  }
  return null;
}

// ==== Device tools: outside the app (system permissions, links, push, text in a screenshot) ====
// Run on this computer with `xcrun simctl` (iOS simulator) or `adb` (Android). BIST_MCP_DRY_RUN=1: give the command
// instead of running it (tests).

const _platformArg = {
  'type': 'string',
  'enum': ['ios', 'android'],
  'description': 'Default: android when an Android device is forwarded, else ios (simulator)',
};

final _deviceTools = <Map<String, Object?>>[
  _deviceTool(
    'device_permission',
    'Grants / revokes / resets a system permission of the app, so its dialog does not block a test. Do it before the app '
        'starts: on iOS the system may restart the app. iOS simulator has no camera / notifications permission here.',
    {
      'app': {'type': 'string', 'description': 'Bundle id (iOS) / package (Android)'},
      'permission': {
        'type': 'string',
        'enum': [..._iosPermissions.keys],
        'description': 'Permission',
      },
      'action': {
        'type': 'string',
        'enum': ['grant', 'revoke', 'reset'],
        'description': 'Default grant',
      },
      'platform': _platformArg,
    },
    ['app', 'permission'],
  ),
  _deviceTool(
    'device_open_url',
    'Opens a link (deep link, universal link, web page) on the device.',
    {
      'url': {'type': 'string'},
      'platform': _platformArg,
    },
    ['url'],
  ),
  _deviceTool(
    'device_push',
    'Sends a push notification to the app (iOS simulator only).',
    {
      'app': {'type': 'string', 'description': 'Bundle id'},
      'payload': {'type': 'object', 'description': 'APNs payload, e.g. {"aps":{"alert":{"title":"…","body":"…"}}}'},
    },
    ['app', 'payload'],
  ),
  _deviceTool(
    'device_ocr',
    'Text on the whole device screen read from a screenshot (macOS Vision, Vietnamese + English): one line per text with '
        'its centre in pixels. For what BIST cannot see: system dialogs, 3D scenes, video, maps. The first call can take a minute.',
    {
      'find': {'type': 'string', 'description': 'Only texts containing this (case-insensitive)'},
      'platform': _platformArg,
    },
    const [],
  ),
];

Map<String, Object?> _deviceTool(String name, String description, Map<String, Object?> props, List<String> required) => {
  'name': name,
  'description': description,
  'inputSchema': {'type': 'object', 'properties': props, 'required': required},
};

/// Name → simctl privacy service; the Android permission(s)
const _iosPermissions = {
  'photos': ['android.permission.READ_MEDIA_IMAGES', 'android.permission.READ_EXTERNAL_STORAGE'],
  'photos-add': ['android.permission.WRITE_EXTERNAL_STORAGE'],
  'camera': ['android.permission.CAMERA'],
  'microphone': ['android.permission.RECORD_AUDIO'],
  'location': ['android.permission.ACCESS_FINE_LOCATION', 'android.permission.ACCESS_COARSE_LOCATION'],
  'location-always': ['android.permission.ACCESS_BACKGROUND_LOCATION'],
  'contacts': ['android.permission.READ_CONTACTS'],
  'calendar': ['android.permission.READ_CALENDAR', 'android.permission.WRITE_CALENDAR'],
  'notifications': ['android.permission.POST_NOTIFICATIONS'],
  'motion': ['android.permission.ACTIVITY_RECOGNITION'],
  'media-library': ['android.permission.READ_MEDIA_AUDIO'],
};

/// Not in `simctl privacy`
const _iosMissing = {'camera', 'notifications'};

bool get _dryRun => Platform.environment['BIST_MCP_DRY_RUN'] == '1';

Map<String, Object?> _text(String s, {bool error = false}) => {
  'content': [
    {'type': 'text', 'text': s},
  ],
  if (error) 'isError': true,
};

Future<Map<String, Object?>> _runDeviceTool(String tool, Map args) async {
  final platform = args['platform'] ?? (_lastForward != null ? 'android' : 'ios');
  final android = platform == 'android';
  String? s(String k) => args[k] is String && (args[k] as String).isNotEmpty ? args[k] as String : null;
  try {
    switch (tool) {
      case 'device_permission':
        final app = s('app'), perm = s('permission'), action = s('action') ?? 'grant';
        if (app == null || perm == null || !_iosPermissions.containsKey(perm)) return _text('Needs app and a known permission', error: true);
        if (android) {
          if (action == 'reset') return _run(['adb', '-s', '$_lastForward', 'shell', 'pm', 'reset-permissions', app]);
          final out = StringBuffer();
          for (final p in _iosPermissions[perm]!) {
            final r = await _run(['adb', '-s', '$_lastForward', 'shell', 'pm', action, app, p]);
            out.writeln((r['content'] as List).first['text']);
          }
          return _text(out.toString().trim());
        }
        if (_iosMissing.contains(perm)) {
          return _text('The iOS simulator cannot set "$perm" from the command line: tap the dialog (BIST tap / device_ocr) or test by hand', error: true);
        }
        return _run(['xcrun', 'simctl', 'privacy', _simulator, action, perm, app]);
      case 'device_open_url':
        final url = s('url');
        if (url == null) return _text('Needs url', error: true);
        return android
            ? _run(['adb', '-s', '$_lastForward', 'shell', 'am', 'start', '-a', 'android.intent.action.VIEW', '-d', url])
            : _run(['xcrun', 'simctl', 'openurl', _simulator, url]);
      case 'device_push':
        final app = s('app');
        if (app == null || args['payload'] is! Map) return _text('Needs app and payload', error: true);
        if (android) return _text('Push on Android needs the app\'s FCM server: not supported here', error: true);
        final f = File('${Directory.systemTemp.createTempSync('bist_push').path}/push.json')..writeAsStringSync(jsonEncode(args['payload']));
        return _run(['xcrun', 'simctl', 'push', _simulator, app, f.path]);
      case 'device_ocr':
        return _ocr(android, s('find'));
    }
    return _text('Unknown tool $tool', error: true);
  } on Object catch (e) {
    return _text('$tool failed: $e', error: true);
  }
}

/// Runs [cmd] (`adb` resolved like for forwarding); the output as the tool result
Future<Map<String, Object?>> _run(List<String> cmd) async {
  if (_dryRun) return _text(cmd.join(' '));
  if (cmd.first == 'adb') {
    final adb = _adbPath ??= _findAdb();
    if (adb == null || _lastForward == null) return _text('No Android device (adb devices)', error: true);
    cmd = [adb, ...cmd.skip(1)];
  }
  final r = await Process.run(cmd.first, cmd.skip(1).toList()).timeout(const Duration(seconds: 60));
  final out = '${r.stdout}${r.stderr}'.trim();
  return _text(r.exitCode == 0 ? (out.isEmpty ? 'Done' : out) : 'Exit ${r.exitCode}: $out', error: r.exitCode != 0);
}

/// Swift source of the OCR helper (compiled once into the temp folder)
const _ocrSwift = r"""
import Vision; import AppKit
let a = CommandLine.arguments; let find = a.count > 2 ? a[2].lowercased() : nil
guard let img = NSImage(contentsOf: URL(fileURLWithPath: a[1])), let cg = img.cgImage(forProposedRect: nil, context: nil, hints: nil) else { print("Cannot open the image"); exit(1) }
let r = VNRecognizeTextRequest(); r.recognitionLevel = .accurate; r.recognitionLanguages = ["vi-VT", "en-US"]; r.usesLanguageCorrection = true
try VNImageRequestHandler(cgImage: cg).perform([r])
let W = Double(cg.width), H = Double(cg.height)
for o in r.results ?? [] { guard let t = o.topCandidates(1).first else { continue }
  if let f = find, !t.string.lowercased().contains(f) { continue }
  let b = o.boundingBox; print("\(t.string) @\(Int(b.midX * W)),\(Int((1 - b.midY) * H))") }
""";

Future<Map<String, Object?>> _ocr(bool android, String? find) async {
  if (!Platform.isMacOS) return _text('device_ocr needs macOS (Vision)', error: true);
  final dir = Directory('${Directory.systemTemp.path}/flutter_bist_ocr')..createSync(recursive: true);
  final png = '${dir.path}/screen.png';
  final shot = android
      ? ['sh', '-c', '"${_adbPath ??= _findAdb() ?? 'adb'}" -s $_lastForward exec-out screencap -p > "$png"']
      : ['xcrun', 'simctl', 'io', _simulator, 'screenshot', png];
  if (_dryRun) return _text(shot.join(' '));
  final r = await Process.run(shot.first, shot.skip(1).toList());
  if (r.exitCode != 0) return _text('Screenshot failed: ${r.stderr}', error: true);
  final bin = File('${dir.path}/ocr-${_ocrSwift.hashCode.toRadixString(16)}');
  if (!bin.existsSync()) {
    final src = File('${dir.path}/ocr.swift')..writeAsStringSync(_ocrSwift);
    final c = await Process.run('xcrun', ['swiftc', '-O', '-o', bin.path, src.path]);
    if (c.exitCode != 0) return _text('Could not build the OCR helper (Xcode command line tools): ${c.stderr}', error: true);
  }
  final o = await Process.run(bin.path, [png, ?find]).timeout(const Duration(minutes: 3));
  final text = '${o.stdout}'.trim();
  return _text(text.isEmpty ? (find == null ? 'No text found' : 'No text containing "$find"') : text, error: o.exitCode != 0);
}
