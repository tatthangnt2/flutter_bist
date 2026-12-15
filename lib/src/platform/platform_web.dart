import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Lightweight stand-in for `dart:io`'s `Directory` on the web so `BistProvider.tempDir` / `storageDir` signatures stay
/// identical across all platforms without importing `dart:io`.
class Directory {
  final String path;

  const Directory(this.path);

  bool existsSync() => true;

  void createSync({bool recursive = false}) {}
}

String get platformOs => 'web';

/// In-memory folders (no file system in a browser): relative names, so `dir` reads like a path on the other platforms
Directory defaultTempDir() => const Directory('memory/tmp');

Future<Directory> defaultStorageDir(Future<Directory> Function() tempDir) async => const Directory('memory/storage');

Future<String> platformHttpGet(Uri url) async {
  final web.Response res;
  try {
    res = await web.window.fetch(url.toString().toJS).toDart.timeout(const Duration(seconds: 20));
  } on TimeoutException {
    rethrow;
  } catch (_) {
    // The browser hides why: almost always CORS (the server does not allow this page's origin) or no network
    throw Exception('Cannot fetch $url: no network, or the server does not allow this page (CORS: Access-Control-Allow-Origin)');
  }
  if (res.status != 200) throw Exception('HTTP ${res.status} ($url)');
  return (await res.text().toDart.timeout(const Duration(seconds: 20))).toDart;
}

// ==== Source persistence (localStorage with in-memory fallback) ====

const _storagePrefix = 'flutter_bist:';
final _memSources = <String, String>{};

Future<String?> storageReadSource(Future<Directory> Function() storageDir, String name) async {
  try {
    final v = web.window.localStorage.getItem('$_storagePrefix$name');
    if (v != null) return v;
  } catch (_) {}
  return _memSources[name];
}

Future<void> storageWriteSource(Future<Directory> Function() storageDir, String name, String text) async {
  _memSources[name] = text;
  try {
    web.window.localStorage.setItem('$_storagePrefix$name', text);
  } catch (_) {}
}

Future<void> storageDeleteSource(Future<Directory> Function() storageDir, String name) async {
  _memSources.remove(name);
  try {
    web.window.localStorage.removeItem('$_storagePrefix$name');
  } catch (_) {}
}

// ==== In-memory run artifact store (logs, screenshots, snapshots, junit.xml) ====

class _MemEntry {
  String? text;
  List<int>? bytes;

  _MemEntry.text(this.text);
  _MemEntry.bytes(this.bytes);
}

const _maxRunsInMemory = 20;
final _runOrder = <String>[];
final _memFiles = <String, _MemEntry>{};

String _two(int n) => n.toString().padLeft(2, '0');

String _norm(String p) => p.replaceAll(RegExp(r'/+'), '/').replaceAll(RegExp(r'/$'), '');

void _evictOldRuns() {
  while (_runOrder.length > _maxRunsInMemory) {
    final oldest = _runOrder.removeAt(0);
    final prefix = '$oldest/';
    _memFiles.removeWhere((k, _) => k.startsWith(prefix));
  }
}

Future<String?> runOpenDir(Future<Directory> Function() tempDir, DateTime time, String runningMarkerName, String runningInfoJson) async {
  final root = _norm('${(await tempDir()).path}/bist');
  final base =
      '$root/${time.year}-${_two(time.month)}-${_two(time.day)} '
      '${_two(time.hour)}-${_two(time.minute)}-${_two(time.second)}';
  var runDir = base;
  for (var i = 2; _runOrder.contains(runDir); i++) {
    runDir = '$base ($i)';
  }
  _runOrder.add(runDir);
  _evictOldRuns();
  _memFiles['$runDir/$runningMarkerName'] = _MemEntry.text(runningInfoJson);
  return runDir;
}

String? runEnsureCaseDir(String runDir, String number) => '${_norm(runDir)}/$number';

void runAppendLog(String caseDir, String phase, String line) {
  final key = '${_norm(caseDir)}/$phase.log';
  final cur = _memFiles[key]?.text ?? '';
  _memFiles[key] = _MemEntry.text('$cur$line\n');
}

void runWriteText(String dir, String name, String text) {
  _memFiles['${_norm(dir)}/$name'] = _MemEntry.text(text);
}

void runWriteBytes(String dir, String name, List<int> bytes) {
  _memFiles['${_norm(dir)}/$name'] = _MemEntry.bytes(bytes);
}

void runMoveFile(String fromPath, String toPath) {
  final entry = _memFiles.remove(_norm(fromPath));
  if (entry != null) _memFiles[_norm(toPath)] = entry;
}

void runRemoveMarker(String runDir, String runningMarkerName) {
  _memFiles.remove('${_norm(runDir)}/$runningMarkerName');
}

List<String>? runListFiles(String dir) {
  final prefix = '${_norm(dir)}/';
  final out = <String>[];
  for (final k in _memFiles.keys) {
    if (!k.startsWith(prefix)) continue;
    final rest = k.substring(prefix.length);
    if (!rest.contains('/')) out.add(rest);
  }
  out.sort();
  return out;
}

Future<String> runReadCaseLogs(String dir) async {
  final base = _norm(dir);
  final parts = <String>[];
  for (final phase in const ['pre', 'step', 'after']) {
    final text = _memFiles['$base/$phase.log']?.text;
    if (text != null) parts.add('[$phase]\n${text.trimRight()}');
  }
  return parts.join('\n');
}

Future<List<Map<String, Object?>>> runReadInterrupted(Future<Directory> Function() tempDir, String runningMarkerName) async => const [];

class PlatformReadFileResult {
  final bool isImage;
  final String? text;
  final List<int>? bytes;
  final String realPath;

  const PlatformReadFileResult({required this.isImage, this.text, this.bytes, required this.realPath});
}

Future<PlatformReadFileResult> runReadBistFile(Future<Directory> Function() tempDir, String path) async {
  final root = _norm('${(await tempDir()).path}/bist');
  final key = _norm(path.startsWith('$root/') ? path : '$root/$path');
  if (!key.startsWith('$root/')) throw ArgumentError('Not a BIST file: $path');
  final entry = _memFiles[key];
  if (entry == null) throw ArgumentError('No such file: $path');
  final lower = key.toLowerCase();
  if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) {
    return PlatformReadFileResult(isImage: true, bytes: entry.bytes ?? const [], realPath: key);
  }
  return PlatformReadFileResult(isImage: false, text: entry.text ?? '', realPath: key);
}

String _escape(String s) => s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');

/// Saves the files of the run in [runDir] (logs, screenshots, junit.xml…) as one HTML file in the browser's downloads,
/// through a Blob URL. `false`: nothing kept for this run (pushed out after the last 20 runs)
bool runDownload(String runDir) {
  final root = _norm(runDir);
  final keys = _memFiles.keys.where((k) => k.startsWith('$root/')).toList()..sort();
  if (keys.isEmpty) return false;
  final name = root.split('/').last;
  final html = StringBuffer(
    '<!DOCTYPE html><html><head><meta charset="utf-8"><title>BIST ${_escape(name)}</title>'
    '<style>body{font:14px sans-serif;margin:16px}pre{background:#f5f5f5;padding:8px;white-space:pre-wrap}'
    'img{max-width:360px;border:1px solid #ccc}</style></head><body><h1>BIST ${_escape(name)}</h1>',
  );
  for (final k in keys) {
    final entry = _memFiles[k]!;
    html.write('<h3>${_escape(k.substring(root.length + 1))}</h3>');
    final bytes = entry.bytes;
    if (bytes != null) {
      html.write('<img src="data:image/jpeg;base64,${base64Encode(bytes)}">');
    } else {
      html.write('<pre>${_escape(entry.text ?? '')}</pre>');
    }
  }
  html.write('</body></html>');
  final blob = web.Blob([html.toString().toJS].toJS, web.BlobPropertyBag(type: 'text/html'));
  final url = web.URL.createObjectURL(blob);
  (web.document.createElement('a') as web.HTMLAnchorElement)
    ..href = url
    ..download = 'bist $name.html'
    ..click();
  Timer(const Duration(seconds: 30), () => web.URL.revokeObjectURL(url));
  return true;
}

// ==== MCP HTTP Server (not supported in browsers) ====

abstract class PlatformMcpHttpHandle {
  int get port;
  Uri get url;
  Future<void> close();
}

Future<PlatformMcpHttpHandle> platformStartMcpHttp({
  required int port,
  required bool shared,
  required String? token,
  required Future<Object?> Function(Object? body) onJsonRpc,
  required void Function(Object error) onError,
}) async {
  throw UnsupportedError('The BIST MCP HTTP server does not run on the web; use BIST_MCP_WS / connectMcp instead');
}

// ==== MCP WebSocket Client (Browser) ====

abstract class PlatformMcpWsHandle {
  Uri get url;
  bool get connected;
  Future<void> close();
}

class _WebMcpWsHandle implements PlatformMcpWsHandle {
  @override
  final Uri url;
  final String? _token;
  final Future<Object?> Function(Object? body) _onJsonRpc;
  final void Function(String message) _onLog;

  web.WebSocket? _ws;
  bool _closed = false;
  Timer? _retry;

  _WebMcpWsHandle(this.url, this._token, this._onJsonRpc, this._onLog);

  @override
  bool get connected => _ws != null && _ws!.readyState == web.WebSocket.OPEN;

  void start() {
    _connectOnce();
  }

  void _connectOnce() {
    if (_closed) return;
    try {
      final connectUrl = _withToken(url, _token);
      final ws = web.WebSocket(connectUrl.toString());
      _ws = ws;

      ws.onopen = ((web.Event _) {
        if (_closed) {
          ws.close();
          return;
        }
        _onLog('MCP WebSocket connected to $url');
      }).toJS;

      ws.onmessage = ((web.MessageEvent event) {
        final raw = event.data;
        if (!raw.isA<JSString>()) return;
        final text = (raw as JSString).toDart;
        unawaited(_handleMessage(ws, text));
      }).toJS;

      ws.onerror = ((web.Event _) {
        _onLog('MCP WebSocket error ($url)');
      }).toJS;

      ws.onclose = ((web.CloseEvent _) {
        if (identical(_ws, ws)) _ws = null;
        if (!_closed) _scheduleReconnect();
      }).toJS;
    } catch (e) {
      _onLog('MCP WebSocket connect failed ($url): $e');
      if (!_closed) _scheduleReconnect();
    }
  }

  Future<void> _handleMessage(web.WebSocket ws, String text) async {
    Object? body;
    try {
      body = jsonDecode(text);
    } on FormatException {
      _send(ws, {
        'jsonrpc': '2.0',
        'id': null,
        'error': {'code': -32700, 'message': 'Parse error'},
      });
      return;
    }
    try {
      final out = await _onJsonRpc(body);
      if (out != null) _send(ws, out);
    } catch (e) {
      _onLog('MCP WebSocket handler error: $e');
    }
  }

  void _send(web.WebSocket ws, Object json) {
    if (ws.readyState != web.WebSocket.OPEN) return;
    ws.send(jsonEncode(json).toJS);
  }

  void _scheduleReconnect() {
    _retry?.cancel();
    _retry = Timer(const Duration(seconds: 2), () {
      if (!_closed) _connectOnce();
    });
  }

  @override
  Future<void> close() async {
    _closed = true;
    _retry?.cancel();
    final ws = _ws;
    _ws = null;
    ws?.close();
  }
}

Uri _withToken(Uri url, String? token) {
  if (token == null || token.isEmpty || url.queryParameters.containsKey('token')) return url;
  return url.replace(queryParameters: {...url.queryParameters, 'token': token});
}

Future<PlatformMcpWsHandle> platformConnectMcpWs({
  required Uri url,
  required String? token,
  required Future<Object?> Function(Object? body) onJsonRpc,
  required void Function(String message) onLog,
}) async {
  final handle = _WebMcpWsHandle(url, token, onJsonRpc, onLog)..start();
  return handle;
}
