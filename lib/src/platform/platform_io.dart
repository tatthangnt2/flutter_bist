import 'dart:async';
import 'dart:convert';
import 'dart:io' as io;

export 'dart:io' show Directory;

String get platformOs => io.Platform.operatingSystem;

io.Directory defaultTempDir() => io.Directory.systemTemp;

Future<io.Directory> defaultStorageDir(Future<io.Directory> Function() tempDir) async {
  // systemTemp is `<app>/tmp` on iOS, `<app data>/cache` (or code_cache) on Android
  final home = io.Directory.systemTemp.parent.path;
  if (io.Platform.isIOS) return io.Directory('$home/Library/Application Support/flutter_bist');
  if (io.Platform.isAndroid) return io.Directory('$home/files/flutter_bist');
  return io.Directory('${(await tempDir()).path}/flutter_bist');
}

Future<String> platformHttpGet(Uri url) async {
  final client = io.HttpClient()..connectionTimeout = const Duration(seconds: 10);
  try {
    final req = await client.getUrl(url).timeout(const Duration(seconds: 20));
    final res = await req.close().timeout(const Duration(seconds: 20));
    final body = await utf8.decoder.bind(res).join().timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) throw io.HttpException('HTTP ${res.statusCode}', uri: url);
    return body;
  } finally {
    client.close(force: true);
  }
}

Future<io.File> _sourceFile(Future<io.Directory> Function() storageDir, String name) async {
  final dir = await storageDir();
  if (!dir.existsSync()) dir.createSync(recursive: true);
  return io.File('${dir.path}/$name');
}

Future<String?> storageReadSource(Future<io.Directory> Function() storageDir, String name) async {
  final f = await _sourceFile(storageDir, name);
  if (!f.existsSync()) return null;
  return f.readAsStringSync();
}

Future<void> storageWriteSource(Future<io.Directory> Function() storageDir, String name, String text) async {
  (await _sourceFile(storageDir, name)).writeAsStringSync(text, flush: true);
}

Future<void> storageDeleteSource(Future<io.Directory> Function() storageDir, String name) async {
  final f = await _sourceFile(storageDir, name);
  if (f.existsSync()) f.deleteSync();
}

String _two(int n) => n.toString().padLeft(2, '0');

Future<String?> runOpenDir(Future<io.Directory> Function() tempDir, DateTime time, String runningMarkerName, String runningInfoJson) async {
  final base =
      '${(await tempDir()).path}/bist/${time.year}-${_two(time.month)}-${_two(time.day)} '
      '${_two(time.hour)}-${_two(time.minute)}-${_two(time.second)}';
  var dir = io.Directory(base);
  for (var i = 2; dir.existsSync(); i++) {
    dir = io.Directory('$base ($i)');
  }
  dir.createSync(recursive: true);
  io.File('${dir.path}/$runningMarkerName').writeAsStringSync(runningInfoJson, flush: true);
  return dir.path;
}

String? runEnsureCaseDir(String runDir, String number) {
  final dir = io.Directory('$runDir/$number');
  if (!dir.existsSync()) {
    try {
      dir.createSync(recursive: true);
    } catch (_) {
      return null;
    }
  }
  return dir.path;
}

void runAppendLog(String caseDir, String phase, String line) {
  io.File('$caseDir/$phase.log').writeAsStringSync('$line\n', mode: io.FileMode.append, flush: true);
}

void runWriteText(String dir, String name, String text) {
  io.File('$dir/$name').writeAsStringSync(text, flush: true);
}

void runWriteBytes(String dir, String name, List<int> bytes) {
  io.File('$dir/$name').writeAsBytesSync(bytes, flush: true);
}

void runMoveFile(String fromPath, String toPath) {
  io.File(fromPath).renameSync(toPath);
}

void runRemoveMarker(String runDir, String runningMarkerName) {
  final marker = io.File('$runDir/$runningMarkerName');
  if (marker.existsSync()) marker.deleteSync();
}

List<String>? runListFiles(String dir) {
  return io.Directory(dir).listSync().whereType<io.File>().map((f) => f.uri.pathSegments.last).toList()..sort();
}

Future<String> runReadCaseLogs(String dir) async {
  final parts = <String>[];
  for (final phase in const ['pre', 'step', 'after']) {
    final f = io.File('$dir/$phase.log');
    if (await f.exists()) parts.add('[$phase]\n${(await f.readAsString()).trimRight()}');
  }
  return parts.join('\n');
}

Future<List<Map<String, Object?>>> runReadInterrupted(Future<io.Directory> Function() tempDir, String runningMarkerName) async {
  final rs = <Map<String, Object?>>[];
  final root = io.Directory('${(await tempDir()).path}/bist');
  if (!root.existsSync()) return rs;
  for (final dir in root.listSync().whereType<io.Directory>()) {
    final marker = io.File('${dir.path}/$runningMarkerName');
    if (!marker.existsSync()) continue;
    final info = jsonDecode(marker.readAsStringSync()) as Map<String, Object?>;
    final logs = dir.listSync(recursive: true).whereType<io.File>().where((f) => f.path.endsWith('.log')).toList()
      ..sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
    final last = logs.isEmpty ? null : logs.first.readAsLinesSync().lastWhere((l) => l.trim().isNotEmpty && !l.startsWith(' '), orElse: () => '');
    rs.add({...info, 'status': 'interrupted', 'lastStep': ?last, 'dir': dir.path});
    marker.renameSync('${dir.path}/interrupted');
  }
  return rs;
}

class PlatformReadFileResult {
  final bool isImage;
  final String? text;
  final List<int>? bytes;
  final String realPath;

  const PlatformReadFileResult({required this.isImage, this.text, this.bytes, required this.realPath});
}

Future<PlatformReadFileResult> runReadBistFile(Future<io.Directory> Function() tempDir, String path) async {
  final base = io.Directory('${(await tempDir()).path}/bist');
  final file = io.File(path.startsWith('/') ? path : '${base.path}/$path');
  final String real, root;
  try {
    real = file.resolveSymbolicLinksSync();
    root = base.resolveSymbolicLinksSync();
  } on io.FileSystemException {
    throw ArgumentError('No such file: $path');
  }
  if (!real.startsWith('$root/')) throw ArgumentError('Not a BIST file: $path');
  final lower = real.toLowerCase();
  if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) {
    return PlatformReadFileResult(isImage: true, bytes: io.File(real).readAsBytesSync(), realPath: real);
  }
  return PlatformReadFileResult(isImage: false, text: io.File(real).readAsStringSync(), realPath: real);
}

/// Saves the files of a run as one HTML file in the browser's downloads: web only (here the files are on disk already)
bool runDownload(String runDir) => false;

// ==== MCP HTTP Server (IO) ====

abstract class PlatformMcpHttpHandle {
  int get port;
  Uri get url;
  Future<void> close();
}

class _IoMcpHttpHandle implements PlatformMcpHttpHandle {
  final io.HttpServer _server;

  _IoMcpHttpHandle(this._server);

  @override
  int get port => _server.port;

  @override
  Uri get url => Uri(scheme: 'http', host: _server.address.isLoopback ? 'localhost' : _server.address.address, port: port, path: '/mcp');

  @override
  Future<void> close() => _server.close(force: true);
}

Future<PlatformMcpHttpHandle> platformStartMcpHttp({
  required int port,
  required bool shared,
  required String? token,
  required Future<Object?> Function(Object? body) onJsonRpc,
  required void Function(Object error) onError,
}) async {
  final server = await io.HttpServer.bind(shared ? io.InternetAddress.anyIPv4 : io.InternetAddress.loopbackIPv4, port);
  server.listen((req) async {
    final res = req.response;
    Future<void> reply(int status, [Object? json]) async {
      res.statusCode = status;
      if (json != null) {
        res.headers.contentType = io.ContentType.json;
        res.write(jsonEncode(json));
      }
      await res.close();
    }

    try {
      if (req.uri.path != '/mcp') return await reply(io.HttpStatus.notFound);
      final origin = req.headers.value('origin');
      if (origin != null && !const {'localhost', '127.0.0.1', '::1', '[::1]'}.contains(Uri.tryParse(origin)?.host)) {
        return await reply(io.HttpStatus.forbidden);
      }
      if (token != null && req.headers.value(io.HttpHeaders.authorizationHeader) != 'Bearer $token') {
        return await reply(io.HttpStatus.unauthorized);
      }
      if (req.method != 'POST') {
        res.headers.set(io.HttpHeaders.allowHeader, 'POST');
        return await reply(io.HttpStatus.methodNotAllowed);
      }
      Object? body;
      try {
        body = jsonDecode(await utf8.decoder.bind(req).join());
      } on FormatException {
        return await reply(io.HttpStatus.badRequest, {
          'jsonrpc': '2.0',
          'id': null,
          'error': {'code': -32700, 'message': 'Parse error'},
        });
      }
      final out = await onJsonRpc(body);
      return await reply(out == null ? io.HttpStatus.accepted : io.HttpStatus.ok, out);
    } catch (e) {
      onError(e);
      try {
        await reply(io.HttpStatus.internalServerError);
      } catch (_) {}
    }
  }, onError: onError);
  return _IoMcpHttpHandle(server);
}

// ==== MCP WebSocket Client (IO) ====

abstract class PlatformMcpWsHandle {
  Uri get url;
  bool get connected;
  Future<void> close();
}

class _IoMcpWsHandle implements PlatformMcpWsHandle {
  @override
  final Uri url;
  final String? _token;
  final Future<Object?> Function(Object? body) _onJsonRpc;
  final void Function(String message) _onLog;

  io.WebSocket? _ws;
  bool _closed = false;
  Timer? _retry;

  _IoMcpWsHandle(this.url, this._token, this._onJsonRpc, this._onLog);

  @override
  bool get connected => _ws != null && _ws!.readyState == io.WebSocket.open;

  Future<void> start() async {
    await _connectOnce();
  }

  Future<void> _connectOnce() async {
    if (_closed) return;
    try {
      final connectUrl = _withToken(url, _token);
      final headers = _token != null && _token.isNotEmpty ? {'Authorization': 'Bearer $_token'} : null;
      final ws = await io.WebSocket.connect(connectUrl.toString(), headers: headers);
      if (_closed) {
        await ws.close();
        return;
      }
      _ws = ws;
      _onLog('MCP WebSocket connected to $url');
      ws.listen(
        (data) async {
          if (data is! String) return;
          Object? body;
          try {
            body = jsonDecode(data);
          } on FormatException {
            _send({
              'jsonrpc': '2.0',
              'id': null,
              'error': {'code': -32700, 'message': 'Parse error'},
            });
            return;
          }
          try {
            final out = await _onJsonRpc(body);
            if (out != null) _send(out);
          } catch (e) {
            _onLog('MCP WebSocket handler error: $e');
          }
        },
        onError: (Object e) => _onLog('MCP WebSocket error: $e'),
        onDone: () {
          if (identical(_ws, ws)) _ws = null;
          if (!_closed) _scheduleReconnect();
        },
      );
    } catch (e) {
      _onLog('MCP WebSocket connect failed ($url): $e');
      if (!_closed) _scheduleReconnect();
    }
  }

  void _send(Object json) {
    final ws = _ws;
    if (ws == null || ws.readyState != io.WebSocket.open) return;
    ws.add(jsonEncode(json));
  }

  void _scheduleReconnect() {
    _retry?.cancel();
    _retry = Timer(const Duration(seconds: 2), () {
      if (!_closed) unawaited(_connectOnce());
    });
  }

  @override
  Future<void> close() async {
    _closed = true;
    _retry?.cancel();
    final ws = _ws;
    _ws = null;
    if (ws != null) await ws.close();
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
  final handle = _IoMcpWsHandle(url, token, onJsonRpc, onLog);
  await handle.start();
  return handle;
}
