import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bist/flutter_bist.dart' hide expect;
import 'package:flutter_test/flutter_test.dart';

class _TestProvider extends BistProvider {
  final Directory tmp;
  _TestProvider(this.tmp);

  @override
  String get appName => 'WebDemo';

  @override
  Future<Directory> tempDir() async => tmp;
}

Future<int> _freePort() async {
  final s = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  final port = s.port;
  await s.close();
  return port;
}

void main() {
  testWidgets('Reverse WebSocket MCP: bist_mcp --ws-port drives app over WebSocket', (tester) async {
    final prevOverrides = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = prevOverrides);
    await tester.runAsync(() async {
      final tmp = Directory.systemTemp.createTempSync('bist_mcp_ws_');
      final out = Directory.systemTemp.createTempSync('bist_mcp_ws_out_');
      final port = await _freePort();
      const token = 'ws-secret-123';

      // Start the real MCP bridge in reverse WebSocket mode
      final bridge = await Process.start('dart', ['run', 'bin/bist_mcp.dart', '--ws-port', '$port', '--token', token, '--out', out.path]);

      final stderrLines = <String>[];
      final ready = Completer<void>();
      final connected = Completer<void>();
      bridge.stderr.transform(utf8.decoder).transform(const LineSplitter()).listen((line) {
        stderrLines.add(line);
        if (line.contains('listening for reverse WebSocket') && !ready.isCompleted) ready.complete();
        if (line.contains('WebSocket app connected') && !connected.isCompleted) connected.complete();
      });

      final responses = <Map<String, Object?>>[];
      final respWaiters = <int, Completer<Map<String, Object?>>>{};
      bridge.stdout.transform(utf8.decoder).transform(const LineSplitter()).listen((line) {
        if (line.trim().isEmpty) return;
        final j = Map<String, Object?>.from(jsonDecode(line) as Map);
        responses.add(j);
        final id = j['id'];
        if (id is int && respWaiters.containsKey(id)) {
          respWaiters.remove(id)!.complete(j);
        }
      });

      Future<Map<String, Object?>> rpc(int id, String method, [Map<String, Object?>? params]) {
        final c = Completer<Map<String, Object?>>();
        respWaiters[id] = c;
        bridge.stdin.writeln(jsonEncode({'jsonrpc': '2.0', 'id': id, 'method': method, 'params': ?params}));
        return c.future.timeout(const Duration(seconds: 15));
      }

      try {
        await ready.future.timeout(const Duration(seconds: 15));

        // 1. Security checks: wrong token → 401, external Origin → 403
        final http = HttpClient();
        try {
          final req401 = await http.getUrl(Uri.parse('http://127.0.0.1:$port/bist-ws?token=wrong'));
          final res401 = await req401.close();
          expect(res401.statusCode, HttpStatus.unauthorized);
          await res401.drain<void>();

          final req403 = await http.getUrl(Uri.parse('http://127.0.0.1:$port/bist-ws?token=$token'));
          req403.headers.set('Origin', 'https://evil.example.com');
          final res403 = await req403.close();
          expect(res403.statusCode, HttpStatus.forbidden);
          await res403.drain<void>();
        } finally {
          http.close(force: true);
        }

        // 2. Pump a small Flutter app and connect reverse WebSocket MCP
        var clicks = 0;
        await tester.pumpWidget(
          MaterialApp(
            navigatorObservers: [Bist.navigatorObserver],
            home: StatefulBuilder(
              builder: (context, setState) => Scaffold(
                body: Column(
                  children: [
                    Text('Count: $clicks'),
                    ElevatedButton(key: const ValueKey('btn-inc'), onPressed: () => setState(() => clicks++), child: const Text('Increment')),
                  ],
                ),
              ),
            ),
          ),
        );

        await Bist.init(provider: _TestProvider(tmp), dartDefine: false);
        await Bist.instance.connectMcp(Uri.parse('ws://127.0.0.1:$port/bist-ws'), token: token);
        await connected.future.timeout(const Duration(seconds: 10));

        // 3. Call initialize, tools/list, app_info, snapshot over stdio → bridge → WebSocket → app
        final initResp = await rpc(1, 'initialize', {'protocolVersion': '2025-11-25'});
        final initResult = initResp['result'] as Map<String, Object?>;
        expect((initResult['serverInfo'] as Map)['title'], 'BIST – WebDemo');

        final toolsResp = await rpc(2, 'tools/list');
        final tools = (toolsResp['result'] as Map)['tools'] as List;
        expect(tools.any((t) => (t as Map)['name'] == 'snapshot'), isTrue);
        expect(tools.any((t) => (t as Map)['name'] == 'run_steps'), isTrue);

        final infoResp = await rpc(3, 'tools/call', {'name': 'app_info', 'arguments': <String, Object?>{}});
        final infoText = (((infoResp['result'] as Map)['content'] as List).first as Map)['text'] as String;
        expect(infoText, contains('WebDemo'));

        final snapResp = await rpc(4, 'tools/call', {'name': 'snapshot', 'arguments': <String, Object?>{}});
        final snapText = (((snapResp['result'] as Map)['content'] as List).first as Map)['text'] as String;
        expect(snapText, contains('#btn-inc'));

        // 4. With --out the bridge copies the files of a run (the web app keeps them in memory) to <out>/runs/web/
        final runResp = await rpc(5, 'tools/call', {
          'name': 'run_steps',
          'arguments': {
            'steps': [
              {'cmd': 'tap', 'id': 'btn-inc'},
            ],
          },
        });
        final runTexts = [
          for (final c in ((runResp['result'] as Map)['content'] as List).cast<Map>())
            if (c['text'] is String) c['text'] as String,
        ].join('\n');
        expect(runTexts, contains('run files:'));
        final saved = Directory('${out.path}/runs/web').listSync(recursive: true).whereType<File>().map((f) => f.path).toList();
        expect(saved.any((p) => p.endsWith('/step.log')), isTrue, reason: '$saved');
        expect(saved.any((p) => p.endsWith('/junit.xml')), isTrue, reason: '$saved');
      } finally {
        await Bist.instance.stopMcp();
        await bridge.stdin.close();
        bridge.kill();
        if (tmp.existsSync()) tmp.deleteSync(recursive: true);
        if (out.existsSync()) out.deleteSync(recursive: true);
      }
    });
  });
}
