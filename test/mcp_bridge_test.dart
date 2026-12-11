// bin/bist_mcp.dart (stdio ↔ the app's MCP server), run as a real process
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_bist/flutter_bist.dart' hide expect;
import 'package:flutter_test/flutter_test.dart';

/// The bridge process: send lines, wait for answers by id / method
class _Bridge {
  final Process process;
  final _lines = <Map<String, Object?>>[];
  final _changed = StreamController<void>.broadcast();
  final stderrText = StringBuffer();

  _Bridge(this.process) {
    process.stdout.transform(utf8.decoder).transform(const LineSplitter()).listen((l) {
      _lines.add(jsonDecode(l) as Map<String, Object?>);
      _changed.add(null);
    });
    process.stderr.transform(utf8.decoder).listen(stderrText.write);
  }

  static Future<_Bridge> start(int port, {String? token, Map<String, String>? env}) async => _Bridge(
    await Process.start('dart', [
      'run',
      'bin/bist_mcp.dart',
      '--no-adb',
      '--port',
      '$port',
      if (token != null) ...['--token', token],
    ], environment: env),
  );

  void send(Map<String, Object?> m) => process.stdin.writeln(jsonEncode({'jsonrpc': '2.0', ...m}));

  Future<Map<String, Object?>> waitFor(bool Function(Map<String, Object?>) test, {Duration timeout = const Duration(seconds: 60)}) async {
    final end = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(end)) {
      final hit = _lines.where(test).firstOrNull;
      if (hit != null) return hit;
      await _changed.stream.first.timeout(end.difference(DateTime.now()), onTimeout: () {});
    }
    throw TimeoutException('no answer; stderr: $stderrText');
  }

  Future<Map<String, Object?>> call(int id, String method, [Map<String, Object?>? params]) {
    send({'id': id, 'method': method, 'params': ?params});
    return waitFor((m) => m['id'] == id);
  }

  Future<int> stop() async {
    await process.stdin.close();
    return process.exitCode.timeout(const Duration(seconds: 10));
  }
}

Future<int> _freePort() async {
  final s = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  final p = s.port;
  await s.close();
  return p;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('forwards initialize / tools to the app (with the token)', () async {
    final server = await BistMcpServer.start(Bist.instance, port: 0, token: 't0ken');
    final bridge = await _Bridge.start(server.port, token: 't0ken');
    try {
      final init = (await bridge.call(1, 'initialize', {'protocolVersion': '2025-06-18'}))['result']! as Map;
      expect((init['serverInfo']! as Map)['name'], 'flutter_bist');
      expect((init['serverInfo']! as Map)['version'], kBistVersion);
      expect(((init['capabilities']! as Map)['tools']! as Map)['listChanged'], isTrue);
      bridge.send({'method': 'notifications/initialized'});
      final tools = ((await bridge.call(2, 'tools/list'))['result']! as Map)['tools']! as List;
      expect(tools.map((t) => (t as Map)['name']), containsAll(['run_steps', 'device_permission', 'device_ocr']));
      final r = (await bridge.call(3, 'tools/call', {'name': 'results', 'arguments': <String, Object?>{}}))['result']! as Map;
      expect(r['isError'], isNull);
      expect(await bridge.stop(), 0);
    } finally {
      bridge.process.kill();
      await server.close();
    }
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('wrong token: a JSON-RPC error that says so', () async {
    final server = await BistMcpServer.start(Bist.instance, port: 0, token: 'right');
    final bridge = await _Bridge.start(server.port, token: 'wrong');
    try {
      final r = await bridge.call(1, 'tools/list');
      expect(((r['error']! as Map)['message']! as String), contains('token'));
    } finally {
      bridge.process.kill();
      await server.close();
    }
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('app not up yet: answers initialize itself, then tools/list_changed once the app is up', () async {
    final port = await _freePort();
    final bridge = await _Bridge.start(port);
    BistMcpServer? server;
    try {
      final init = (await bridge.call(1, 'initialize', {'protocolVersion': '2025-06-18'}))['result']! as Map;
      expect(init['instructions'], contains('not reachable'));
      final only = ((await bridge.call(2, 'tools/list'))['result']! as Map)['tools']! as List;
      expect(only.map((t) => (t as Map)['name']), everyElement(startsWith('device_')));
      final call = await bridge.call(3, 'tools/call', {'name': 'app_info'});
      expect(call['error'], isNotNull);

      server = await BistMcpServer.start(Bist.instance, port: port);
      await bridge.waitFor((m) => m['method'] == 'notifications/tools/list_changed', timeout: const Duration(seconds: 15));
      final tools = ((await bridge.call(4, 'tools/list'))['result']! as Map)['tools']! as List;
      expect(tools, isNotEmpty);
    } finally {
      bridge.process.kill();
      await server?.close();
    }
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('device tools run on the computer, also without the app (simctl / adb commands)', () async {
    final bridge = await _Bridge.start(await _freePort(), env: {'BIST_MCP_DRY_RUN': '1'});
    String text(Map<String, Object?> r) => (((r['result']! as Map)['content']! as List).first as Map)['text']! as String;
    Future<Map<String, Object?>> call(int id, String name, Map<String, Object?> args) => bridge.call(id, 'tools/call', {'name': name, 'arguments': args});
    try {
      expect(text(await call(1, 'device_permission', {'app': 'vn.a', 'permission': 'photos'})), 'xcrun simctl privacy booted grant photos vn.a');
      final cam = await call(2, 'device_permission', {'app': 'vn.a', 'permission': 'camera'});
      expect((cam['result']! as Map)['isError'], isTrue);
      expect(text(await call(3, 'device_open_url', {'url': 'butta://post/1'})), 'xcrun simctl openurl booted butta://post/1');
      expect(
        text(await call(4, 'device_open_url', {'url': 'https://x.vn', 'platform': 'android'})),
        contains('am start -a android.intent.action.VIEW -d https://x.vn'),
      );
      expect(
        text(
          await call(5, 'device_push', {
            'app': 'vn.a',
            'payload': {'aps': <String, Object?>{}},
          }),
        ),
        startsWith('xcrun simctl push booted vn.a '),
      );
      // OCR uses macOS Vision: elsewhere (CI on Linux) the tool says so
      expect(text(await call(6, 'device_ocr', {})), Platform.isMacOS ? startsWith('xcrun simctl io booted screenshot ') : contains('needs macOS'));
    } finally {
      bridge.process.kill();
    }
  }, timeout: const Timeout(Duration(minutes: 2)));
}
