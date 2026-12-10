// BIST MCP bridge: the agent starts it as a stdio MCP server; it forwards every message to the MCP server inside the app
// (`Bist.serveMcp` / `--dart-define=BIST_MCP_PORT=7357`, see docs/mcp.md) and runs `adb forward` for Android itself.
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
  --host <h>       Host of the app (default: localhost; a device on Wi-Fi: its IP, then no adb forward)
  --token <t>      Token of the app's server (default: \$BIST_MCP_TOKEN)
  --device <id>    Android device for adb (default: \$ANDROID_SERIAL, or the only device connected)
  --no-adb         Do not run adb forward (iOS simulator, desktop app)
  -h, --help       This text

Claude Code:  claude mcp add bist -- dart run flutter_bist:bist_mcp
''';

late final Uri _url;
String? _token;
String? _device;
bool _adb = true;

/// Protocol version agreed in `initialize` (sent as MCP-Protocol-Version)
String? _protocol;

/// The app answered at least once
bool _connected = false;

/// We answered `initialize` ourselves (app not reachable): tell the agent when the tools appear
bool _waitingForApp = false;

final _client = HttpClient()..connectionTimeout = const Duration(seconds: 3);

Future<void> main(List<String> args) async {
  var port = int.tryParse(Platform.environment['BIST_MCP_PORT'] ?? '') ?? 7357;
  var host = 'localhost';
  _token = Platform.environment['BIST_MCP_TOKEN'];
  _device = Platform.environment['ANDROID_SERIAL'];
  for (var i = 0; i < args.length; i++) {
    String next() => i + 1 < args.length ? args[++i] : _fail('${args[i]} needs a value');
    switch (args[i]) {
      case '--port':
        port = int.tryParse(next()) ?? _fail('--port: a number');
      case '--host':
        host = next();
      case '--token':
        _token = next();
      case '--device':
        _device = next();
      case '--no-adb':
        _adb = false;
      case '-h' || '--help':
        stdout.write(_usage);
        return;
      default:
        _fail('Unknown option ${args[i]}\n\n$_usage');
    }
  }
  // adb forward only makes sense for an app on this machine's loopback
  if (host != 'localhost' && host != '127.0.0.1') _adb = false;
  _url = Uri(scheme: 'http', host: host, port: port, path: '/mcp');
  _log('forwarding to $_url${_adb ? ' (adb forward when an Android device is connected)' : ''}');
  await _forward();

  // One JSON-RPC message per line; requests are handled at the same time (a long `run` must not block `results`)
  final pending = <Future<void>>{};
  await stdin.transform(utf8.decoder).transform(const LineSplitter()).where((l) => l.trim().isNotEmpty).forEach((line) {
    final f = _handle(line);
    pending.add(f);
    f.whenComplete(() => pending.remove(f)).ignore();
  });
  // stdin closed (the agent stopped): finish what is running, then quit (the poll timer must not keep us alive)
  await Future.wait(pending);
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
  final (status, body) = await _post(line, retry: true);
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
        _send({
          'jsonrpc': '2.0',
          'id': id,
          'result': {'tools': <Object>[]},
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
  if (body != null) {
    _send(body);
  } else if (status >= 400 && id != null) {
    _send(_error(id, -32000, 'App MCP server: HTTP $status${status == 401 ? ' (wrong or missing --token)' : ''}'));
  }
}

String get _notConnected =>
    'The app is not reachable at $_url. Start it with BIST\'s MCP server on '
    '(--dart-define=BIST_MCP_PORT=${_url.port}, or Bist.instance.serveMcp())'
    '${_adb ? '; Android: the device must show in `adb devices`' : ''}. The tools appear once it is up.';

Map<String, Object?> _error(Object? id, int code, String message) => {
  'jsonrpc': '2.0',
  'id': id,
  'error': {'code': code, 'message': message},
};

/// POSTs [body] to the app. Returns (HTTP status, JSON answer); status `null` = not reachable. With [retry], runs adb
/// forward again and retries once (the emulator restarted, the app was reinstalled…).
Future<(int?, Object?)> _post(String body, {bool retry = false}) async {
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
