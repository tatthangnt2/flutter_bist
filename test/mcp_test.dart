import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bist/flutter_bist.dart' hide expect;
import 'package:flutter_bist/flutter_bist.dart' as b;
import 'package:flutter_test/flutter_test.dart';

class _Provider extends BistProvider {
  final tmp = Directory.systemTemp.createTempSync('bist_mcp_test');
  bool production = false;

  @override
  Future<Directory> tempDir() async => tmp;

  /// The app is not up yet: what it reads from its own state throws
  bool starting = false;

  @override
  bool get isReady => starting ? throw StateError('no session') : true;

  @override
  String? get appVersion => starting ? throw StateError('no package info') : '1.0.0';

  @override
  String? get appName => 'Demo';

  @override
  bool get isProduction => production;

  @override
  String? get serverName => production ? 'PROD' : 'DEV';

  String locale = 'en';

  @override
  String? get currentLocale => locale;

  @override
  Future<String?> switchLocale(String code) async => locale = code;

  bool newUi = false;
  bool withToggles = false;

  @override
  List<BistToggle> get toggles => withToggles ? [BistToggle('new-ui', 'New UI', read: () => newUi, write: (on) => newUi = on)] : const [];

  final listeners = <void Function(BistLog)>[];
  bool network = false;
  BistNetworkHook? hook;

  @override
  void attachNetwork(BistNetworkHook hook) => network ? this.hook = hook : super.attachNetwork(hook);

  @override
  void detachNetwork() => hook = null;

  @override
  void Function()? listenLogs(void Function(BistLog log) onLog) {
    listeners.add(onLog);
    return () => listeners.remove(onLog);
  }

  void log(String tag, {String level = 'info', Object? data}) {
    for (final l in List.of(listeners)) {
      l(BistLog(tag, level: level, time: DateTime.now(), data: data));
    }
  }
}

class _RealHttp extends HttpOverrides {}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(body: Text('Hồ sơ'));
}

/// Calls the provider's network hook like an HTTP client would
class _ApiCall extends StatefulWidget {
  const _ApiCall();

  @override
  State<_ApiCall> createState() => _ApiCallState();
}

class _ApiCallState extends State<_ApiCall> {
  String result = '';

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        ElevatedButton(
          onPressed: () async {
            final r = await _provider.hook?.call('GET', Uri.parse('https://example.test/api/orders?token=x'));
            setState(() => result = r is BistOffline ? 'offline' : 'real');
          },
          child: const Text('Load'),
        ),
        Text(result),
      ],
    ),
  );
}

final _provider = _Provider();
late BistMcpServer _mcp;
var _id = 0;

/// Calls [method] through the JSON-RPC handler
Future<Map<String, Object?>?> _rpc(String method, [Map<String, Object?>? params]) =>
    _mcp.handle({'jsonrpc': '2.0', 'id': ++_id, 'method': method, 'params': ?params});

/// Calls tool [name], pumping frames until it answers (a run needs frames)
Future<Map<String, Object?>> _call(WidgetTester tester, String name, [Map<String, Object?> args = const {}]) async {
  Map<String, Object?>? out;
  _rpc('tools/call', {'name': name, 'arguments': args}).then((r) => out = r).ignore();
  final until = DateTime.now().add(const Duration(seconds: 20));
  while (out == null && DateTime.now().isBefore(until)) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(out, isNotNull, reason: 'no answer');
  return out!['result']! as Map<String, Object?>;
}

String _textOf(Map<String, Object?> result) => ((result['content']! as List).first as Map)['text'] as String;

Map<String, Object?> _jsonOf(Map<String, Object?> result) => jsonDecode(_textOf(result)) as Map<String, Object?>;

void main() {
  setUpAll(() async {
    _mcp = await BistMcpServer.start(Bist.instance, port: 0);
  });

  tearDownAll(() => _mcp.close());

  setUp(() {
    Bist.init(provider: _provider);
    Bist.instance
      ..clear()
      ..clearResults()
      ..screenshots = false;
    _provider
      ..production = false
      ..locale = 'en';
    BistTouch.wait = (d) => Future<void>.delayed(d);
    Bist.instance.add(
      BistSuite(
        id: 'demo',
        name: 'Demo',
        units: [
          BistCase(
            id: 'hello',
            name: 'Hello shown',
            steps: [b.expect(b.BistFinder(label: 'Hello'), timeout: 500)],
          ),
          BistCase(
            id: 'missing',
            name: 'Missing text',
            steps: [b.expect(b.BistFinder(label: 'Nope'), timeout: 300)],
          ),
          BistCase(
            id: 'save',
            name: 'Saves',
            writes: true,
            steps: [tap(BistFinder(label: 'Hello'))],
          ),
        ],
      ),
    );
  });

  Future<void> screen(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      navigatorObservers: [Bist.navigatorObserver],
      home: const Scaffold(body: Center(child: Text('Hello'))),
    ),
  );

  group('Protocol', () {
    test('initialize: the client version when supported, else the newest', () async {
      final r = (await _rpc('initialize', {'protocolVersion': '2025-06-18'}))!['result']! as Map;
      expect(r['protocolVersion'], '2025-06-18');
      expect((r['serverInfo']! as Map)['version'], kBistVersion);
      expect((r['capabilities']! as Map).containsKey('tools'), isTrue);
      final old = (await _rpc('initialize', {'protocolVersion': '2024-11-05'}))!['result']! as Map;
      expect(old['protocolVersion'], BistMcpServer.protocolVersions.first);
    });

    test('tools/list, notifications, unknown method / tool', () async {
      final tools = ((await _rpc('tools/list'))!['result']! as Map)['tools']! as List;
      expect(tools.map((t) => (t as Map)['name']), containsAll(['app_info', 'list_scripts', 'run', 'run_steps', 'read_file', 'screenshot']));
      expect(await _mcp.handle({'jsonrpc': '2.0', 'method': 'notifications/initialized'}), isNull);
      expect(((await _rpc('nope'))!['error']! as Map)['code'], -32601);
      expect(((await _rpc('tools/call', {'name': 'nope'}))!['error']! as Map)['code'], -32602);
      expect(((await _mcp.handle('x'))!['error']! as Map)['code'], -32600);
    });
  });

  group('Tools', () {
    testWidgets('app_info, list_scripts, get_script', (tester) async {
      await screen(tester);
      final info = _jsonOf(await _call(tester, 'app_info'));
      expect(info['app'], 'Demo');
      expect(info['production'], isFalse);
      final outline = _textOf(await _call(tester, 'list_scripts'));
      expect(outline, contains('1 [script] Demo (id: demo)'));
      expect(outline, contains('  1.3 [case] Saves (id: save) {writes}'));
      final one = _textOf(await _call(tester, 'list_scripts', {'node': '1', 'depth': 0}));
      expect(one.split('\n'), hasLength(1));
      final json = _jsonOf(await _call(tester, 'get_script', {'node': 'hello'}));
      expect(json['steps'], isA<List<Object?>>());
      final bad = await _call(tester, 'get_script', {'node': '9.9'});
      expect(bad['isError'], isTrue);
    });

    testWidgets('run: passed / failed with the error and files; read_file', (tester) async {
      await screen(tester);
      final ok = _jsonOf(await _call(tester, 'run', {'node': '1.1'}));
      expect(ok['status'], 'passed');
      expect(ok['done'], isTrue);

      final failed = _jsonOf(await _call(tester, 'run', {'node': 'missing'}));
      expect(failed['status'], 'failed');
      final c = (failed['children']! as List).cast<Map<String, Object?>>().singleWhere((e) => e['number'] == '1.2');
      expect(c['error'], contains('Nope'));
      expect(c['files'], containsAll(['error.log', 'step.log']));
      // Tests outside the target are left out of the tree
      expect((failed['children']! as List).length, 1);

      final log = _textOf(await _call(tester, 'read_file', {'path': '${c['dir']}/error.log'}));
      expect(log, contains('Nope'));
      final outside = await _call(tester, 'read_file', {'path': '/etc/hosts'});
      expect(outside['isError'], isTrue);

      final runs = jsonDecode(_textOf(await _call(tester, 'results'))) as List;
      expect(runs, hasLength(2));
      expect((runs.first as Map)['status'], 'failed');
      expect(_jsonOf(await _call(tester, 'results', {'run': 1}))['status'], 'passed');
    });

    testWidgets('run: tags = only the tests with them and what they need, in one run', (tester) async {
      await screen(tester);
      BistCase log(String id, {List<String>? tags, List<String>? needs}) => BistCase(id: id, name: id, tags: tags, needs: needs, steps: [b.log(id)]);
      Bist.instance.add(
        BistScript(
          id: 'flow',
          name: 'Flow',
          units: [
            log('send'),
            log('other'),
            log('approve', tags: ['AP-0001'], needs: ['send']),
            log('reject', tags: ['AP-0002']),
          ],
        ),
      );
      expect(_textOf(await _call(tester, 'list_scripts', {'node': 'flow'})), contains('[case] approve (id: approve) {needs send}'));
      final rs = _jsonOf(
        await _call(tester, 'run', {
          'node': 'flow',
          'tags': ['AP-0001', 'AP-0002'],
        }),
      );
      expect((rs['children']! as List).map((e) => (e as Map)['id']), ['send', 'approve', 'reject']);
      expect(rs['status'], 'passed');
      final none = await _call(tester, 'run', {
        'node': 'flow',
        'tags': ['AP-9999'],
      });
      expect(none['isError'], isTrue);
      expect(_textOf(none), contains('AP-9999'));
    });

    testWidgets('run: mode quick = the main scenarios, flagged in list_scripts; an unknown mode is refused', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: Scaffold(body: Text('Home'))));
      Bist.instance
        ..clear()
        ..add(
          BistScript(
            id: 'modes',
            name: 'Modes',
            units: [
              for (final n in ['first', 'second'])
                BistCase(
                  id: n,
                  name: n,
                  steps: [b.expect(b.BistFinder(label: 'Home'), timeout: 300)],
                ),
            ],
          ),
        );
      final list = '${await _call(tester, 'list_scripts')}';
      expect(list, matches(RegExp(r'first \(id: first\)[^\n]*\{main\}')));
      expect(list, isNot(matches(RegExp(r'second \(id: second\)[^\n]*main'))));
      final quick = '${await _call(tester, 'run', {'node': 'modes', 'mode': 'quick'})}';
      expect(quick, allOf(contains('"mode": "quick"'), contains('first'), isNot(contains('second'))));
      expect('${await _call(tester, 'run', {'node': 'modes', 'mode': 'smoke'})}', contains('mode: quick, full, deep'));
    });

    testWidgets('run: settings of the script (others keep their default); unknown / wrong ones are refused', (tester) async {
      await screen(tester);
      Bist.instance.add(
        BistScript(
          id: 'set',
          name: 'With settings',
          appIds: {'ios:vn.demo': '1.0.0'},
          publish: 'An',
          publishDate: '2026-12-14',
          data: {'greeting': 'Hi'},
          settings: [
            BistSetting.choice('text', 'Text', ['Hello', 'Nope'], 'Nope'),
            BistSetting.toggle('slow', 'Slow', false),
          ],
          pre: [
            BistCase(name: 'Start', steps: [b.log('{{data.greeting}}')]),
          ],
          units: [
            BistCase(
              id: 'set.show',
              name: 'Shows',
              steps: [b.expect(b.BistFinder(label: '{{data.text}}'), timeout: 300)],
            ),
          ],
        ),
      );
      final outline = _textOf(await _call(tester, 'list_scripts', {'node': 'set'}));
      expect(
        outline,
        contains('2 [script] With settings (id: set) {data: greeting, apps: ios:vn.demo 1.0.0, published An 2026-12-14, settings: text=Nope, slow=false}'),
      );
      expect(outline, contains('2.pre1 [case] Start'));
      expect(_jsonOf(await _call(tester, 'run', {'node': 'set.show'}))['status'], 'failed', reason: 'default "Nope" is not on screen');
      final ok = _jsonOf(
        await _call(tester, 'run', {
          'node': 'set.show',
          'settings': {'text': 'Hello'},
        }),
      );
      expect(ok['status'], 'passed');
      final bad = await _call(tester, 'run', {
        'node': 'set',
        'settings': {'text': 'Other', 'speed': 1},
      });
      expect(bad['isError'], isTrue);
      expect(_textOf(bad), allOf(contains('must be one of Hello, Nope'), contains('no setting "speed" in set (text, slow)')));
    });

    testWidgets('run_steps: steps written by the agent; invalid steps', (tester) async {
      await screen(tester);
      final r = _jsonOf(
        await _call(tester, 'run_steps', {
          'steps': [
            {'cmd': 'expect', 'label': 'Hello', 'timeout': 500},
            {'cmd': 'tap', 'label': 'Hello'},
          ],
        }),
      );
      expect(r['status'], 'passed');
      final bad = await _call(tester, 'run_steps', {
        'steps': [
          {'cmd': 'fly'},
        ],
      });
      expect(bad['isError'], isTrue);
      expect(_textOf(bad), contains('Steps not run'));
      expect(_textOf(bad), contains('step 1 (fly): unknown command "fly"'));
    });

    testWidgets('run_steps (5, 11): names agents use are renamed; a wrong key names the step, the right key and the screen', (tester) async {
      await screen(tester);
      final ok = await _call(tester, 'run_steps', {
        'steps': [
          {'command': 'expect', 'text': 'Hello', 'timeout': 500},
          {'cmd': 'runTest', 'id': 'hello'},
        ],
      });
      expect(ok['isError'], isNot(true));
      expect(jsonDecode(_textOf(ok)), containsPair('status', 'passed'));
      final all = (ok['content']! as List).map((c) => (c as Map)['text']).join('\n');
      expect(all, contains('renamed: step 1 command → cmd, step 1 text → label, step 2 id → script'));
      // JSON text instead of a list, one step instead of a list
      expect(
        jsonDecode(_textOf(await _call(tester, 'run_steps', {'steps': '[{"cmd":"expect","label":"Hello","timeout":500}]'}))),
        containsPair('status', 'passed'),
      );
      expect(
        jsonDecode(
          _textOf(
            await _call(tester, 'run_steps', {
              'steps': {'cmd': 'expect', 'label': 'Hello', 'timeout': 500},
            }),
          ),
        ),
        containsPair('status', 'passed'),
      );
      final runs = Bist.instance.results.length;
      final bad = await _call(tester, 'run_steps', {
        'steps': [
          {'cmd': 'expect', 'label': 'Hello'},
          {'cmd': 'tap', 'labl': 'Hello'},
        ],
      });
      expect(bad['isError'], isTrue);
      final text = (bad['content']! as List).map((c) => (c as Map)['text']).join('\n');
      expect(text, contains('step 2 (tap): tap has no parameter "labl" – did you mean "label"?'));
      expect(text, contains('Screen now:\nscreen root'));
      expect(Bist.instance.results.length, runs, reason: 'nothing run');
      final none = await _call(tester, 'run_steps', {'cmd': 'tap'});
      expect(_textOf(none), contains('arguments given: cmd'));
    });

    testWidgets('snapshot labels (4, 8, 14): tooltip / Semantics of icon buttons, whole card text with initials last, menu items', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          navigatorObservers: [Bist.navigatorObserver],
          home: Scaffold(
            appBar: AppBar(
              actions: [
                IconButton(onPressed: () {}, tooltip: 'Tìm kiếm', icon: const Icon(Icons.search)),
                Tooltip(
                  message: 'Thêm',
                  child: InkWell(onTap: () {}, child: const Icon(Icons.add)),
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.share, semanticLabel: 'Chia sẻ'),
                ),
                PopupMenuButton<int>(
                  key: const ValueKey('menu'),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 1, child: Row(children: [Icon(Icons.delete), Text('Xoá bài')])),
                  ],
                ),
              ],
            ),
            body: Column(
              children: [
                InkWell(
                  onTap: () {},
                  child: SizedBox(
                    height: 120,
                    child: Row(
                      children: [
                        const CircleAvatar(child: Text('TB')),
                        const Column(children: [Text('Thích Bảo'), Text('@thichbao')]),
                        IconButton(onPressed: () {}, tooltip: 'Thích', icon: const Icon(Icons.favorite)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      final snap = _textOf(await _call(tester, 'snapshot'));
      expect(snap, contains('button "Tìm kiếm"'));
      expect(snap, contains('button "Thêm"'));
      expect(snap, contains('button "Chia sẻ"'));
      expect(snap, contains('button "Thích Bảo · @thichbao · TB"'));
      expect(snap, contains('button "Thích"'), reason: 'a smaller button inside a card has its own line');
      expect(snap, isNot(contains('icon:')));
      await tester.tap(find.byKey(const ValueKey('menu')));
      await tester.pumpAndSettle();
      expect(_textOf(await _call(tester, 'snapshot', {'find': 'xoa'})), contains('button "Xoá bài"'));
    });

    testWidgets('look: true adds colours, contrast, font and size to the lines', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            backgroundColor: Color(0xFFFFFBF5),
            body: Text(
              'Title',
              key: ValueKey('title'),
              style: TextStyle(color: Color(0xFF1D1D1F), fontFamily: 'BeVietnamPro_700', fontSize: 20),
            ),
          ),
        ),
      );
      final look = _textOf(await _call(tester, 'snapshot', {'find': 'title', 'look': true}));
      expect(look, allOf(contains('#1D1D1F'), contains('#FFFBF5'), contains('BeVietnamPro_700')));
      expect(_textOf(await _call(tester, 'snapshot', {'find': 'title'})), isNot(contains('#1D1D1F')));
    });

    testWidgets('a page pushed without a route name (9): snapshot names the page class, the screen file follows it', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          navigatorObservers: [Bist.navigatorObserver],
          initialRoute: '/explore',
          routes: {
            '/explore': (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ProfileScreen())),
                child: const Text('Mở hồ sơ'),
              ),
            ),
          },
        ),
      );
      expect(_textOf(await _call(tester, 'snapshot')), isNot(contains('page ')));
      await tester.tap(find.text('Mở hồ sơ'));
      await tester.pumpAndSettle();
      final snap = await _call(tester, 'snapshot', {'_save': true});
      expect(((snap['content']! as List).last as Map)['text'], contains('route /explore · page ProfileScreen'));
      expect((snap['bistSave']! as Map)['screen'], 'explore-page-profile-screen');
      expect(_jsonOf(await _call(tester, 'app_info')), containsPair('page', 'ProfileScreen'));
    });

    testWidgets('long card labels (13/12, 2): cut with "…", the #id stays – also a Key inside the card – with the state', (tester) async {
      const bio = 'Người dùng ở Huế, thích đọc sách, chạy bộ mỗi tuần, hay viết về cây và trà';
      await tester.pumpWidget(
        MaterialApp(
          navigatorObservers: [Bist.navigatorObserver],
          home: Scaffold(
            body: Column(
              children: [
                InkWell(
                  onTap: () {},
                  child: const Column(
                    children: [
                      KeyedSubtree(key: ValueKey('person-100000000000001'), child: Text('Test User')),
                      Text(bio),
                    ],
                  ),
                ),
                const InkWell(
                  key: ValueKey('long-off'),
                  child: Column(children: [Text('Nút tắt'), Text(bio)]),
                ),
                InkWell(
                  onTap: () {},
                  child: const Column(
                    children: [
                      Text('Đếm', key: ValueKey(3)),
                      Text('không có id'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      final snap = _textOf(await _call(tester, 'snapshot'));
      expect(snap, matches(RegExp(r'button "Test User · Người dùng[^"]*…" #person-100000000000001 @\d+,\d+')));
      expect(snap, matches(RegExp(r'button "Nút tắt · [^"]*…" #long-off disabled @\d+,\d+')));
      expect(snap, contains('button "Đếm · không có id" @'), reason: 'a number Key inside is no id');
      final file = ((await _call(tester, 'snapshot', {'_save': true}))['bistSave']! as Map)['text'] as String;
      expect(file, matches(RegExp(r'\nbutton "Test User[^"\n]*…" #person-100000000000001\n')));
      // the id shown finds the card, with a text of its label too
      final r = await _call(tester, 'run_steps', {
        'steps': [
          {'cmd': 'expect', 'id': 'person-100000000000001', 'label': 'Người dùng ở Huế', 'match': 'contains', 'timeout': 500},
          {'cmd': 'tap', 'id': 'person-100000000000001'},
        ],
      });
      expect(jsonDecode(_textOf(r)), containsPair('status', 'passed'));
    });

    testWidgets('find without a match (10): similar compares the Key and the text without spaces / dashes', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          navigatorObservers: [Bist.navigatorObserver],
          home: Scaffold(
            body: Column(
              children: [
                TextButton(onPressed: () {}, child: const Text('Log out')),
                TextButton(key: const ValueKey('settings-delete-account'), onPressed: () {}, child: const Text('Xoá')),
              ],
            ),
          ),
        ),
      );
      expect(_textOf(await _call(tester, 'snapshot', {'find': 'logout'})), contains('similar: e1 button "Log out"'));
      expect(_textOf(await _call(tester, 'snapshot', {'find': 'deleteaccount'})), contains('#settings-delete-account'));
    });

    testWidgets('logs (7) and app_info (6): requests blocked by a kept offline are logged; app_info lists what is kept', (tester) async {
      await tester.pumpWidget(MaterialApp(navigatorObservers: [Bist.navigatorObserver], home: const _ApiCall()));
      _provider.network = true;
      final r = await _call(tester, 'run_steps', {
        'steps': [
          {'cmd': 'offline', 'keep': true},
        ],
      });
      expect(jsonDecode(_textOf(r)), containsPair('status', 'passed'));
      expect(_jsonOf(await _call(tester, 'app_info')), containsPair('network', 'offline'));
      await tester.tap(find.text('Load'));
      await tester.pumpAndSettle();
      expect(find.text('offline'), findsOneWidget, reason: 'still offline in the next call');
      expect(_textOf(await _call(tester, 'logs')), contains('warn BIST offline GET /api/orders'));
      await _call(tester, 'run_steps', {
        'steps': [
          {'cmd': 'resetApi'},
        ],
      });
      expect(_jsonOf(await _call(tester, 'app_info')).containsKey('network'), isFalse);
      expect(_provider.hook, isNull);
      _provider.network = false;
    });

    testWidgets('writes are refused on production', (tester) async {
      await screen(tester);
      _provider.production = true;
      final r = _jsonOf(await _call(tester, 'run', {'node': 'save'}));
      expect(r['status'], isNot('passed'));
    });

    testWidgets('screen: texts on screen', (tester) async {
      await screen(tester);
      final s = _jsonOf(await _call(tester, 'screen'));
      expect(s['texts'], contains('Hello'));
    });

    testWidgets('logs: newest app logs, errors only, secret values hidden', (tester) async {
      await screen(tester);
      await _call(tester, 'app_info'); // listens to the current provider
      _provider.log('GET /api/orders', data: {'total': 2});
      _provider.log('POST /api/login', level: 'error', data: {'user': 'alice', 'password': 'Secret#123', 'token': 'abc'});
      final all = _textOf(await _call(tester, 'logs'));
      expect(all, contains('info GET /api/orders {"total":2}'));
      expect(all, contains('error POST /api/login'));
      expect(all, contains('"user":"alice"'));
      expect(all, isNot(contains('Secret#123')));
      expect(all, isNot(contains('abc')));
      final errors = _textOf(await _call(tester, 'logs', {'errors': true}));
      expect(errors, isNot(contains('/api/orders')));
      final last = _textOf(await _call(tester, 'logs', {'limit': 1}));
      expect(last, startsWith('… '));
    });

    testWidgets('logs: values JSON does not know are shown as text', (tester) async {
      await screen(tester);
      await _call(tester, 'app_info');
      _provider.log('GET /api/slow', data: {'took': const Duration(seconds: 2), 'status': 200});
      _provider.log('odd', data: {1: 'one'});
      final all = _textOf(await _call(tester, 'logs'));
      expect(all, contains('"took":"0:00:02.000000"'));
      expect(all, contains('"status":200'));
      expect(all, contains('odd "{1: one}"'));
    });

    testWidgets('app_info answers while the app is starting', (tester) async {
      await screen(tester);
      _provider.starting = true;
      addTearDown(() => _provider.starting = false);
      final info = _jsonOf(await _call(tester, 'app_info'));
      expect(info['ready'], false);
      expect(info['version'], isNull);
      expect(info['app'], 'Demo');
      expect(info['production'], false);
    });

    testWidgets('PR 10: logs find (accents, case ignored, tag or data); app_info toggles; run_steps toggle', (tester) async {
      await screen(tester);
      await _call(tester, 'app_info');
      _provider.log('GET /api/orders', data: {'note': 'Đơn hàng mới'});
      _provider.log('POST /api/login', level: 'error');
      final found = _textOf(await _call(tester, 'logs', {'find': 'DON HANG'}));
      expect(found, contains('/api/orders'));
      expect(found, isNot(contains('/api/login')));
      expect(_textOf(await _call(tester, 'logs', {'find': 'login'})), contains('POST /api/login'));

      _provider.withToggles = true;
      expect(_jsonOf(await _call(tester, 'app_info'))['toggles'], [
        {'id': 'new-ui', 'label': 'New UI', 'on': false},
      ]);
      final r = await _call(tester, 'run_steps', {
        'steps': [
          {'cmd': 'toggle', 'id': 'new-ui', 'on': true},
        ],
      });
      expect(_textOf(r), contains('"status": "passed"'));
      expect(_provider.newUi, isTrue);
      _provider
        ..withToggles = false
        ..newUi = false;
    });

    testWidgets('snapshot: one line per element with a ref; tap_ref taps it and returns a new snapshot', (tester) async {
      final phone = TextEditingController(text: '0900123456');
      final pass = TextEditingController(text: 'secret1');
      var count = 0;
      await tester.pumpWidget(
        MaterialApp(
          navigatorObservers: [Bist.navigatorObserver],
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => Column(
                children: [
                  Text('Count $count'),
                  TextField(
                    controller: phone,
                    decoration: const InputDecoration(labelText: 'Phone'),
                  ),
                  TextField(
                    controller: pass,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password'),
                  ),
                  ElevatedButton(onPressed: () => setState(() => count++), child: const Text('Add')),
                  const ElevatedButton(onPressed: null, child: Text('Send')),
                ],
              ),
            ),
          ),
        ),
      );
      final snap = _textOf(await _call(tester, 'snapshot', {'only': 'text,input,button'}));
      expect(snap, contains('text "Count 0"'));
      expect(snap, contains('input "Phone" value "0900123456"'));
      expect(snap, contains('input "Password" value "***"'));
      expect(snap, isNot(contains('secret1')));
      expect(snap, contains('button "Send" disabled'));
      final add = RegExp(r'(e\d+) button "Add"').firstMatch(snap)!.group(1)!;
      final after = _textOf(await _call(tester, 'tap_ref', {'ref': add}));
      expect(after, contains('text "Count 1"'));
      final bad = await _call(tester, 'tap_ref', {'ref': 'e999'});
      expect(bad['isError'], isTrue);
    });

    Future<void> form(WidgetTester tester, {bool loading = false}) => tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [Bist.navigatorObserver],
        home: Scaffold(
          body: Column(
            children: [
              const Text('Tài khoản'),
              const TextField(decoration: InputDecoration(labelText: 'Phone')),
              ElevatedButton(key: const ValueKey('save'), onPressed: () {}, child: const Text('Lưu thay đổi')),
              ElevatedButton(onPressed: () {}, child: const Text('Thiết lập')),
              if (loading) const CircularProgressIndicator(),
            ],
          ),
        ),
      ),
    );

    testWidgets('snapshot: buttons and inputs by default; find (accents ignored) / only; similar labels; Key', (tester) async {
      await form(tester);
      final all = _textOf(await _call(tester, 'snapshot'));
      expect(all, startsWith('screen root · route'));
      expect(all, contains('(1 texts not shown'));
      expect(all, contains('button "Lưu thay đổi" #save'));
      expect(all, contains('input "Phone"'));
      expect(all, isNot(contains('text "Tài khoản"')));
      final found = _textOf(await _call(tester, 'snapshot', {'find': 'luu'}));
      expect(found, contains('button "Lưu thay đổi"'));
      expect(found, isNot(contains('Thiết lập')));
      final texts = _textOf(await _call(tester, 'snapshot', {'only': 'text'}));
      expect(texts, contains('text "Tài khoản"'));
      expect(texts, isNot(contains('button')));
      final none = _textOf(await _call(tester, 'snapshot', {'find': 'Thiết lập tài khoản'}));
      expect(none, contains('0/4 match "Thiết lập tài khoản"'));
      expect(none, contains('similar: e'));
      expect(none, contains('"Thiết lập"'));
    });

    testWidgets('snapshot with _save (the bridge): file text without refs; not on production or while loading', (tester) async {
      await form(tester);
      final r = await _call(tester, 'snapshot', {'_save': true, 'find': 'Phone'});
      final save = r['bistSave']! as Map;
      expect(save['screen'], 'root');
      expect(save['skip'], isNull);
      final text = save['text']! as String;
      expect(text, startsWith('# flutter_bist snapshot 1 · root\n# app Demo'));
      expect(text, contains('\nbutton "Lưu thay đổi" #save\n'));
      expect(text, contains('\ntext "Tài khoản"'));
      expect(text, isNot(contains('@')));
      expect(_textOf(await _call(tester, 'snapshot')), isNot(contains('bistSave')));
      expect((await _call(tester, 'snapshot'))['bistSave'], isNull);
      _provider.production = true;
      expect(((await _call(tester, 'snapshot', {'_save': true}))['bistSave']! as Map)['skip'], 'production server');
      _provider.production = false;
      await form(tester, loading: true);
      expect(((await _call(tester, 'snapshot', {'_save': true}))['bistSave']! as Map)['skip'], 'still loading');
    });

    testWidgets('screen names: route without ids, open dialog, selected tab', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          navigatorObservers: [Bist.navigatorObserver],
          initialRoute: '/post/123',
          onGenerateRoute: (s) => MaterialPageRoute<void>(
            settings: s,
            builder: (context) => DefaultTabController(
              length: 2,
              initialIndex: 1,
              child: Scaffold(
                appBar: const TabBar(
                  tabs: [
                    Tab(text: 'Bài viết'),
                    Tab(text: 'Bình luận'),
                  ],
                ),
                body: Builder(
                  builder: (context) => TextButton(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => const AlertDialog(title: Text('Xoá bài "Chào"?')),
                    ),
                    child: const Text('Xoá'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final save = (await _call(tester, 'snapshot', {'_save': true}))['bistSave']! as Map;
      expect(save['screen'], 'post_id-tab-binh-luan');
      await tester.tap(find.text('Xoá'));
      await tester.pumpAndSettle();
      final dialog = (await _call(tester, 'snapshot', {'_save': true}))['bistSave']! as Map;
      expect(dialog['screen'], 'post_id-dialog-xoa-bai');
    });

    testWidgets('check_scripts: steps after a nav to this route whose element is not on screen; snapshot says so', (tester) async {
      await form(tester);
      Bist.instance.add(
        BistSuite(
          id: 'form',
          name: 'Form',
          units: [
            BistCase(
              id: 'edit',
              name: 'Edit',
              steps: [
                nav('/'),
                b.expect(b.BistFinder(label: 'Tài khoản')),
                tap(BistFinder(label: 'Cài đặt')),
                tap(BistFinder(label: 'Not checked: after a tap')),
              ],
            ),
            BistCase(
              id: 'other',
              name: 'Other',
              steps: [tap(BistFinder(label: 'Elsewhere', route: '/other'))],
            ),
          ],
        ),
      );
      final check = _textOf(await _call(tester, 'check_scripts'));
      expect(check, startsWith('screen root: 1 script steps not on screen\nform/edit step 3: tap "Cài đặt"\n'));
      // Text steps without a locale (the demo suite of setUp too): warnings after the missing steps
      expect(check, contains('\nlocale: 7 steps find by text in a suite / case without locale (app in "en")\n'));
      expect(check, contains('form: 1 "Edit" step 3: finds by text but no locale is set – add id or locale'));
      expect(_textOf(await _call(tester, 'snapshot')), contains('scripts: 1 steps not on this screen (check_scripts)'));
    });

    testWidgets('locale (PR 9): app_info shows it; run_steps with locale switches first and back; a failed text step names it', (tester) async {
      await screen(tester);
      expect(_jsonOf(await _call(tester, 'app_info'))['locale'], 'en');
      final r = await _call(tester, 'run_steps', {
        'locale': 'vi',
        'steps': [
          {'cmd': 'expect', 'label': 'Hello', 'timeout': 300},
        ],
      });
      expect(_jsonOf(r)['status'], 'passed');
      expect(_provider.locale, 'en', reason: 'switched back after the steps');
      final failed = await _call(tester, 'run_steps', {
        'steps': [
          {'cmd': 'expect', 'label': 'Xin chào', 'timeout': 300},
        ],
      });
      expect(
        (failed['content']! as List).map((c) => (c as Map)['text']).join('\n'),
        contains('the app is in locale "en": text steps depend on the language – find by id, or pass locale'),
      );
    });

    testWidgets('run_steps ends with the screen it ended on; find / only add its lines', (tester) async {
      await form(tester);
      final r = await _call(tester, 'run_steps', {
        'steps': [
          {'cmd': 'expect', 'label': 'Tài khoản'},
        ],
        'find': 'Lưu',
      });
      final content = r['content']! as List;
      expect(jsonDecode((content.first as Map)['text'] as String), containsPair('counts', {'passed': 1}));
      final end = (content.last as Map)['text'] as String;
      expect(end, startsWith('Ended on:\nscreen root'));
      expect(end, contains('button "Lưu thay đổi"'));
    });
  });

  group('HTTP', () {
    // The test binding replaces HttpClient (every request → 400): use a real one
    test('token, origin, methods, notifications', () async {
      await HttpOverrides.runWithHttpOverrides(() async {
        final server = await BistMcpServer.start(Bist.instance, port: 0, token: 'secret');
        final client = HttpClient();
        Future<(int, String)> post(Object body, {String? token, String? origin, String method = 'POST'}) async {
          final req = await client.openUrl(method, server.url);
          req.headers.contentType = ContentType.json;
          if (token != null) req.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
          if (origin != null) req.headers.set('origin', origin);
          if (method == 'POST') req.write(jsonEncode(body));
          final res = await req.close();
          return (res.statusCode, await utf8.decoder.bind(res).join());
        }

        final init = {'jsonrpc': '2.0', 'id': 1, 'method': 'initialize', 'params': <String, Object?>{}};
        try {
          expect((await post(init)).$1, HttpStatus.unauthorized);
          final (code, body) = await post(init, token: 'secret');
          expect(code, HttpStatus.ok);
          expect((jsonDecode(body) as Map)['result'], isNotNull);
          expect((await post(init, token: 'secret', origin: 'https://evil.example')).$1, HttpStatus.forbidden);
          expect((await post(init, token: 'secret', origin: 'http://localhost:3000')).$1, HttpStatus.ok);
          expect((await post(init, token: 'secret', method: 'GET')).$1, HttpStatus.methodNotAllowed);
          expect((await post({'jsonrpc': '2.0', 'method': 'notifications/initialized'}, token: 'secret')).$1, HttpStatus.accepted);
        } finally {
          client.close(force: true);
          await server.close();
        }
      }, _RealHttp());
    });

    test('shared without a token makes one', () async {
      final server = await BistMcpServer.start(Bist.instance, port: 0, shared: true);
      try {
        expect(server.token, hasLength(32));
      } finally {
        await server.close();
      }
    });
  });

  group('BIST panel (BistView.overlay)', () {
    String all(Map<String, Object?> r) => (r['content']! as List).map((c) => (c as Map)['text']).join('\n');

    Future<void> app(WidgetTester tester, ValueNotifier<int> count) => tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [Bist.navigatorObserver],
        builder: (c, child) => BistView.overlay(c, child, enabled: true),
        home: Scaffold(
          body: Center(
            child: ValueListenableBuilder(
              valueListenable: count,
              builder: (context, n, _) => ElevatedButton(key: const ValueKey('add'), onPressed: () => count.value++, child: Text('Add $n')),
            ),
          ),
        ),
      ),
    );

    Future<void> openPanel(WidgetTester tester) async {
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.textContaining('Test script ('), findsOneWidget);
    }

    testWidgets('open panel: run_steps closes it first (no "Covered"), snapshot leaves it out, tap_ref closes it', (tester) async {
      final count = ValueNotifier(0);
      await app(tester, count);
      await openPanel(tester);
      final r = await _call(tester, 'run_steps', {
        'steps': [
          {'cmd': 'tap', 'id': 'add', 'timeout': 500},
        ],
      });
      expect(all(r), isNot(contains('Covered')));
      expect(jsonDecode(_textOf(r)), containsPair('status', 'passed'));
      expect(count.value, 1);
      await tester.pumpAndSettle();
      expect(find.textContaining('Test script ('), findsNothing, reason: 'like a run started from the panel, it stays closed');

      await openPanel(tester);
      final snap = _textOf(await _call(tester, 'snapshot'));
      expect(snap, contains('BIST panel is open over the app'));
      expect(snap, contains('button "Add 1" #add'));
      expect(snap, isNot(contains('Test script (')));
      final add = RegExp(r'(e\d+) button "Add 1"').firstMatch(snap)!.group(1)!;
      final after = await _call(tester, 'tap_ref', {'ref': add});
      expect(after['isError'], isNot(true), reason: _textOf(after));
      expect(count.value, 2);
      await tester.pumpAndSettle();
      expect(find.textContaining('Test script ('), findsNothing);
    });

    testWidgets('a step aimed at the BIST button fails with a clear error, not "Covered", and opens nothing', (tester) async {
      await app(tester, ValueNotifier(0));
      final r = await _call(tester, 'run_steps', {
        'steps': [
          {'cmd': 'tap', 'label': 'BIST', 'timeout': 300},
        ],
      });
      expect(jsonDecode(_textOf(r)), containsPair('status', 'failed'));
      expect(all(r), isNot(contains('Covered')));
      expect(all(r), contains('cannot tap the BIST button'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Test script ('), findsNothing);
    });

    testWidgets('a covered button of the app is "Covered", not the BIST button (the overlay is there)', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          navigatorObservers: [Bist.navigatorObserver],
          builder: (c, child) => BistView.overlay(c, child, enabled: true),
          home: Scaffold(
            body: Stack(
              children: [
                Center(
                  child: ElevatedButton(key: const ValueKey('continue'), onPressed: () {}, child: const Text('Continue')),
                ),
                const Positioned.fill(child: ColoredBox(color: Colors.white)),
              ],
            ),
          ),
        ),
      );
      final r = await _call(tester, 'run_steps', {
        'steps': [
          {'cmd': 'tap', 'id': 'continue', 'timeout': 300},
        ],
      });
      expect(all(r), isNot(contains('BIST button')));
      expect(all(r), contains('Covered'));
    });
  });
  group('Snapshot as the agent reads it (trial on a web app, 15/12/2026)', () {
    testWidgets('a label copied from a snapshot line ("Me · AF") taps that button', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          navigatorObservers: [Bist.navigatorObserver],
          home: Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => taps++,
                child: const Row(mainAxisSize: MainAxisSize.min, children: [Text('Me'), SizedBox(width: 8), Text('AF')]),
              ),
            ),
          ),
        ),
      );
      final snap = _textOf(await _call(tester, 'snapshot', {'only': 'button'}));
      expect(snap, contains('button "Me · AF"'));
      final r = await _call(tester, 'run_steps', {
        'steps': [
          {'cmd': 'tap', 'label': 'Me · AF', 'timeout': 500},
        ],
      });
      expect(jsonDecode(_textOf(r)), containsPair('status', 'passed'), reason: _textOf(r));
      expect(taps, 1);
    });

    testWidgets('with a dialog open, what lies under it is left out (and counted), the page in a nested navigator too', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          navigatorObservers: [Bist.navigatorObserver],
          // The page sits in a nested navigator (a go_router shell), the dialog on the root one: the page stays the current
          // route of its own navigator
          home: Navigator(
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    key: const ValueKey('open'),
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Switch?'),
                        actions: [TextButton(key: const ValueKey('ok'), onPressed: () {}, child: const Text('OK'))],
                      ),
                    ),
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      expect(_textOf(await _call(tester, 'snapshot', {'only': 'button'})), contains('#open'));
      await tester.tap(find.byKey(const ValueKey('open')));
      await tester.pumpAndSettle();
      final snap = _textOf(await _call(tester, 'snapshot', {'only': 'button'}));
      expect(snap, contains('#ok'));
      expect(snap, isNot(contains('#open')));
      expect(snap, contains('under the dialog left out'));
    });
  });
}
