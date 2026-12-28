import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart' show PointerScrollEvent;
import 'package:flutter/material.dart';
import 'package:flutter_bist/flutter_bist.dart' hide expect;
import 'package:flutter_bist/flutter_bist.dart' as b;
import 'package:flutter_test/flutter_test.dart';

/// Provider of the tests: fake HTTP client, logs, test data, servers, a custom widget
class _TestProvider extends BistProvider {
  bool production = false;
  final _tmp = Directory.systemTemp.createTempSync('bist_test');

  @override
  Future<Directory> tempDir() async => _tmp;
  BistNetworkHook? hook;
  final logs = <void Function(BistLog)>[];
  String? server = 'DEV';
  final localeNow = ValueNotifier('en');
  bool localeSupported = true;
  int localeSwitches = 0;

  @override
  String? get currentLocale => localeNow.value;

  @override
  Future<String?> switchLocale(String code) async {
    if (!localeSupported) throw BistUnsupportedError('locale');
    localeSwitches++;
    localeNow.value = code;
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return code;
  }

  @override
  bool get isProduction => production;

  /// Test toggles (`toggle` command)
  final newUi = ValueNotifier(false);
  bool withToggles = false;

  @override
  List<BistToggle> get toggles => withToggles ? [BistToggle('new-ui', 'New UI', read: () => newUi.value, write: (on) => newUi.value = on)] : const [];

  @override
  String? get serverName => server;

  @override
  Future<String?> switchServer(String name, Duration timeout) async {
    if (name != 'DEV' && name != 'PROD') return 'Unknown server: $name';
    server = name;
    production = name == 'PROD';
    return null;
  }

  @override
  String? env(String key) => key == 'user.name' ? 'Alice' : null;

  @override
  String? testData(String group, String field) => group == 'Admin' && field == 'userName' ? 'admin01' : null;

  @override
  void Function()? listenLogs(void Function(BistLog log) onLog) {
    logs.add(onLog);
    return () => logs.remove(onLog);
  }

  void log(String tag, {String level = 'info', Object? data}) {
    for (final l in List.of(logs)) {
      l(BistLog(tag, level: level, time: DateTime.now(), data: data));
    }
  }

  @override
  void attachNetwork(BistNetworkHook hook) => this.hook = hook;

  @override
  void detachNetwork() => hook = null;

  @override
  List<String?>? textsOf(Widget w) => w is _IconOnlyButton ? [w.label] : null;

  @override
  WidgetType? widgetOf(Widget w) => w is _IconOnlyButton ? WidgetType.button : super.widgetOf(w);

  @override
  String? iconOf(Widget w) => w is _SvgIcon ? BistProvider.iconName(w.assetName) : super.iconOf(w);
}

final _provider = _TestProvider();

void main() {
  var gid = 0;

  setUp(() {
    Bist.init(provider: _provider);
    _provider
      ..production = false
      ..localeSupported = true
      ..localeSwitches = 0
      ..localeNow.value = 'en';
    Bist.instance.screenshots = false;
    Bist.instance.skipTester = false;
    // The runner waits with plain timers; the pump loop in run() moves time forward (no nested tester.pump)
    BistTouch.wait = (d) => Future<void>.delayed(d);
  });

  Future<void> setUpScreen(WidgetTester tester, Widget body, {TransitionBuilder? builder, Map<String, WidgetBuilder>? routes}) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: builder,
        navigatorObservers: [Bist.navigatorObserver],
        routes: routes ?? const {},
        home: Scaffold(body: body),
      ),
    );
  }

  /// Runs [c] (inside a new root group), pumping frames until it ends
  Future<BistResult> run(WidgetTester tester, BistUnit c) async {
    Bist.instance.add(BistSuite(id: 'g${gid++}', name: 'Test group', units: [c]));
    BistResult? rs;
    Bist.instance.run(c).then((r) => rs = r).ignore();
    // Runner timeouts use real time: pump until done (at most 20 real seconds)
    final until = DateTime.now().add(const Duration(seconds: 20));
    while (rs == null && DateTime.now().isBefore(until)) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(rs, isNotNull, reason: 'the runner did not finish');
    return rs!;
  }

  /// Like [run], but the fake clock follows the real one (timers fire after as much real time as they ask): to measure
  /// how long a step really takes
  Future<BistResult> runReal(WidgetTester tester, BistUnit c) async {
    Bist.instance.add(BistSuite(id: 'g${gid++}', name: 'Test group', units: [c]));
    BistResult? rs;
    Bist.instance.run(c).then((r) => rs = r).ignore();
    final until = DateTime.now().add(const Duration(seconds: 40));
    while (rs == null && DateTime.now().isBefore(until)) {
      final t = DateTime.now();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(DateTime.now().difference(t));
    }
    expect(rs, isNotNull, reason: 'the runner did not finish');
    return rs!;
  }

  Future<BistResult> runSteps(WidgetTester tester, List<BistAction> steps, {bool writes = false}) =>
      run(tester, BistCase(name: 'Test', steps: steps, writes: writes));

  String? firstError(BistResult r) => r.cases.where((u) => u.status.isFailure).firstOrNull?.error;

  /// Content of `<phase>.log` in the folder of the only test of [r]
  String log(BistResult r, String phase) => File('${r.cases.single.dir}/$phase.log').readAsStringSync();

  group('JUnit', () {
    testWidgets('if, else, compare, loopWhile with a comparison', (tester) async {
      await setUpScreen(tester, const Center(child: Text('Home')));
      Bist.instance.values['role'] = () => 'admin';
      Bist.instance.values['isLogged'] = () => 'true';
      b.BistAction mark(String s) => b.log('mark $s');
      final r = await runSteps(tester, [
        b.ifThen(b.compare(b.env('role'), '==', 'admin'), [mark('A')], orElse: [mark('B')]),
        b.ifThen(b.compare(b.env('role'), '!=', 'admin'), [mark('C')], orElse: [mark('D')]),
        // The app has no such value: an empty text
        b.ifThen(b.compare(b.env('no.such.key'), '==', ''), [mark('E')]),
        b.ifThen(b.expect(b.BistFinder(label: 'Home'), timeout: 200), [mark('F')]),
        b.ifThen(b.expect(b.BistFinder(label: 'Nowhere'), timeout: 200), [mark('G')], orElse: [mark('H')]),
        b.ifThen(b.compare(1, '>', 2), [mark('I')]),
        b.ifThen(
          b.and([
            b.compare(b.env('role'), '!=', ''),
            b.or([b.compare(b.env('role'), '==', 'admin'), b.compare(b.env('role'), '==', 'member')]),
          ]),
          [mark('K')],
          orElse: [mark('L')],
        ),
        // Stops at the first that decides: the second would be an error
        b.ifThen(b.or([b.compare(1, '==', 1), b.compare('{{none}}', '==', 'x')]), [mark('M')]),
        b.ifThen(b.and([b.compare(1, '==', 2), b.compare('{{none}}', '==', 'x')]), [mark('N')], orElse: [mark('O')]),
        b.ifThen(b.not(b.compare(b.env('isLogged'), '==', true)), [mark('P')], orElse: [mark('Q')]),
        b.ifThen(b.not(b.compare(b.env('no.such.key'), '==', true)), [mark('R')]),
        b.ifThen(b.not(b.expect(b.BistFinder(label: 'Nowhere'), timeout: 200)), [mark('S')]),
        b.randInt('n', 5, 5),
        b.loopWhile(b.compare('{{n}}', '==', 5), [mark('J'), b.randInt('n', 6, 6)]),
        b.compare('{{n}}', '>=', 6),
      ]);
      expect(firstError(r), isNull);
      final marks = RegExp(r'mark ([A-Z])').allMatches(log(r, 'step')).map((m) => m[1]).toSet();
      expect(marks, {'A', 'D', 'E', 'F', 'H', 'J', 'K', 'M', 'O', 'Q', 'R', 'S'});
    });

    testWidgets('if: a variable without a value, a failing child, a comparison that is not true', (tester) async {
      await setUpScreen(tester, const Center(child: Text('Home')));
      var r = await runSteps(tester, [
        b.ifThen(b.compare('{{rol}}', '==', ''), [b.back()]),
      ]);
      expect(firstError(r), contains('{{rol}} has no value'));
      r = await runSteps(tester, [
        b.ifThen(b.compare(1, '==', 2), [b.back()], orElse: [b.expect(b.BistFinder(label: 'Nowhere'), timeout: 200)]),
      ]);
      expect(firstError(r), contains('Failed inside else'));
      Bist.instance.values['who'] = () => 'Alice';
      r = await runSteps(tester, [
        b.ifThen(b.not(b.compare(b.env('who'), '==', true)), [b.back()]),
      ]);
      expect(firstError(r), contains('"Alice" is not true or false'));
      r = await runSteps(tester, [b.compare('a', '==', 'b')]);
      expect(firstError(r), contains('Not true: "a" == "b"'));
    });

    testWidgets('one testcase per test: passed, failure with the error, skipped for a tester test', (tester) async {
      await setUpScreen(tester, const Center(child: Text('Home <1>')));
      Bist.instance.skipTester = true;
      final suite = BistSuite(
        id: 'ju${gid++}',
        name: 'Orders & co',
        units: [
          BistCase(
            id: 'ok',
            name: 'Shown',
            steps: [b.expect(b.BistFinder(label: 'Home <1>'), timeout: 500)],
          ),
          BistCase(
            id: 'bad',
            name: 'Missing',
            steps: [b.expect(b.BistFinder(label: 'Nope'), timeout: 300)],
          ),
          BistCase(id: 'man', name: 'Face ID', manual: 'Needs a face'),
        ],
      );
      Bist.instance.add(suite);
      BistResult? rs;
      Bist.instance.run(suite).then((r) => rs = r).ignore();
      final until = DateTime.now().add(const Duration(seconds: 20));
      while (rs == null && DateTime.now().isBefore(until)) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      final xml = rs!.toJUnit();
      expect(xml, contains('tests="3" failures="1" skipped="1"'));
      expect(xml, contains('name="Orders &amp; co"'));
      expect(RegExp('<testcase ').allMatches(xml).length, 3);
      expect(xml, contains('<failure message="Not found'));
      expect(xml, contains('<skipped message="Needs a tester"/>'));
      expect(xml, contains('<property name="id" value="ok"/>'));
      expect(File('${rs!.dir}/junit.xml').readAsStringSync(), xml);
    });
  });

  group('stop', () {
    /// Runs [c], calls [Bist.stop] once [when] is true
    Future<List<BistResult>> stopped(WidgetTester tester, BistUnit c, bool Function() when, {bool variants = false}) async {
      final bist = Bist.instance;
      List<BistResult>? rs;
      if (variants) {
        bist.runVariants(c).then((r) => rs = r).ignore();
      } else {
        bist.run(c).then((r) => rs = [r]).ignore();
      }
      var asked = false;
      final until = DateTime.now().add(const Duration(seconds: 20));
      while (rs == null && DateTime.now().isBefore(until)) {
        await tester.pump(const Duration(milliseconds: 50));
        if (!asked && when()) asked = bist.stop();
      }
      expect(asked, isTrue);
      return rs!;
    }

    bool running(String id) => Bist.instance.currentCase.value?.id == id;

    testWidgets('nothing runs: false', (tester) async => expect(Bist.instance.stop(), isFalse));

    testWidgets('a long wait is cut, cleanup runs, the tests that ended keep their result, the others are not run', (tester) async {
      await setUpScreen(tester, const Center(child: Text('Home')));
      final marks = <String>[];
      _provider.logs.clear();
      final suite = BistSuite(
        id: 'st${gid++}',
        name: 'Stop',
        after: [b.log('after group')],
        units: [
          BistCase(
            id: 'one',
            name: 'One',
            steps: [b.expect(b.BistFinder(label: 'Home'))],
          ),
          BistCase(id: 'two', name: 'Two', steps: [b.wait(600000), b.log('never')], after: [b.wait(200), b.log('after two')]),
          BistCase(id: 'three', name: 'Three', steps: [b.log('never')]),
        ],
      );
      Bist.instance.add(suite);
      final r = (await stopped(tester, suite, () => running('two'))).single;
      expect([for (final c in r.cases) c.status], [BistStatus.passed, BistStatus.skipped, BistStatus.none]);
      expect(r.cases.elementAt(1).error, contains('Stopped'));
      expect(r.stopped, isTrue);
      expect(r.done, isTrue);
      expect(Bist.instance.isRunning, isFalse);
      final dir = Directory(r.dir!);
      for (final f in dir.listSync(recursive: true).whereType<File>()) {
        marks.add(f.readAsStringSync());
      }
      expect(marks.join(), allOf(contains('after two'), contains('after group'), isNot(contains('never'))));
    });

    testWidgets('looking for something that is not there: stops looking, does not run onError', (tester) async {
      await setUpScreen(tester, const Center(child: Text('Home')));
      final suite = BistSequence(
        id: 'st${gid++}',
        name: 'Stop',
        units: [
          BistCase(
            id: 'look',
            name: 'Look',
            steps: [
              b.runTest('st.shared', onError: [b.wait(600000)]),
            ],
          ),
          BistCase(id: 'next', name: 'Next', steps: [b.wait(600000)]),
          BistCase(
            id: 'st.shared',
            name: 'Shared',
            steps: [b.expect(b.BistFinder(label: 'Nope'), timeout: 600000)],
          ),
        ],
      );
      Bist.instance.add(suite);
      final r = (await stopped(tester, suite, () => running('look'))).single;
      expect([for (final c in r.cases) c.status], [BistStatus.skipped, BistStatus.none, BistStatus.none]);
    });

    testWidgets('a question for the tester is closed', (tester) async {
      await setUpScreen(tester, const Center(child: Text('Home')));
      final suite = BistSuite(
        id: 'st${gid++}',
        name: 'Stop',
        units: [
          BistCase(id: 'q', name: 'Question', steps: [b.confirm('Do you see it?', timeout: 600000)]),
        ],
      );
      Bist.instance.add(suite);
      final r = (await stopped(tester, suite, () => find.text('Do you see it?').evaluate().isNotEmpty)).single;
      await tester.pumpAndSettle();
      expect(r.cases.single.status, BistStatus.skipped);
      expect(find.text('Do you see it?'), findsNothing);
    });

    testWidgets('the other languages are not run, and the next run is not stopped', (tester) async {
      await setUpScreen(tester, const Center(child: Text('Home')));
      final id = 'st${gid++}';
      final script = BistScript(
        id: id,
        name: 'Stop',
        locale: 'en',
        locales: const ['en', 'vi'],
        units: [
          BistCase(id: '$id.w', name: 'Wait', steps: [b.wait(600)]),
        ],
      );
      Bist.instance.add(script);
      expect(await stopped(tester, script, () => running('$id.w'), variants: true), hasLength(1));
      final again = await run(
        tester,
        BistCase(
          name: 'Again',
          steps: [b.expect(b.BistFinder(label: 'Home'))],
        ),
      );
      expect(again.stopped, isFalse);
      expect(again.cases.single.status, BistStatus.passed);
    });
  });

  group('interrupted runs', () {
    testWidgets('a finished run leaves no marker', (tester) async {
      await setUpScreen(tester, const Center(child: Text('Home')));
      final r = await runSteps(tester, [b.expect(b.BistFinder(label: 'Home'), timeout: 500)]);
      expect(File('${r.dir}/$kBistRunningMarker').existsSync(), isFalse);
    });

    test('a run whose app stopped is reported once, with its last step', () async {
      final dir = Directory('${_provider._tmp.path}/bist/2026-12-11 01-00-00')..createSync(recursive: true);
      File('${dir.path}/$kBistRunningMarker').writeAsStringSync('{"run":"2.1","name":"Checkout"}');
      Directory('${dir.path}/2.1').createSync();
      File('${dir.path}/2.1/step.log').writeAsStringSync('1 ✓ tap "Pay"\n2 ✓ expect "Done"\n   note: x\n');
      final rs = await Bist.instance.reportInterrupted();
      expect(rs.single['run'], '2.1');
      expect(rs.single['status'], 'interrupted');
      expect(rs.single['lastStep'], '2 ✓ expect "Done"');
      expect(await Bist.instance.reportInterrupted(), isEmpty, reason: 'reported once');
    });
  });

  group('secrets', () {
    testWidgets('a password typed in an obscured input never shows in logs, BIST lines or errors', (tester) async {
      final lines = <String>[];
      await setUpScreen(
        tester,
        const Column(
          children: [TextField(obscureText: true, decoration: InputDecoration(labelText: 'Password'))],
        ),
      );
      final r = await runZoned(
        () => runSteps(tester, [
          b.input('Secret#123', finder: b.BistFinder(label: 'Password')),
          b.expect(b.BistFinder(label: 'Password'), value: 'wrong', timeout: 300),
        ]),
        zoneSpecification: ZoneSpecification(print: (self, parent, zone, line) => lines.add(line)),
      );
      expect(r.status, BistStatus.failed);
      expect(lines.where((l) => l.startsWith('BIST|')), isNotEmpty, reason: 'BIST lines are checked too');
      final all = [log(r, 'step'), firstError(r) ?? '', ...lines].join('\n');
      expect(all, isNot(contains('Secret#123')));
      expect(firstError(r), contains('***'));
    });
  });

  group('perf', () {
    ui.FrameTiming frame(int buildMs, int rasterMs) {
      // Timestamps in microseconds: vsync, build start / end, raster start / end, raster end wall time, …
      final b = buildMs * 1000, r = rasterMs * 1000;
      return ui.FrameTiming(vsyncStart: 0, buildStart: 0, buildFinish: b, rasterStart: b, rasterFinish: b + r, rasterFinishWallTime: b + r);
    }

    test('stats: percentiles, slow frames, worst', () {
      final s = BistFrameStats.of([for (var i = 1; i <= 10; i++) frame(i, 2), frame(30, 5)]);
      expect(s.count, 11);
      expect(s.slow, 1);
      expect(s.buildP50, 6);
      expect(s.buildP90, 10);
      expect(s.worst, 30);
      expect(s.describe(), contains('11 frames, slow 1 (9.1%)'));
    });

    testWidgets('start / stop: frames reported in between, summary in {{perf}}, limits fail the step', (tester) async {
      await setUpScreen(tester, const Center(child: Text('List')));
      Future<void> report() async {
        // The engine reports timings in batches through the platform dispatcher: send the same batch every 20 ms for a while
        for (var i = 0; i < 15; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          tester.binding.platformDispatcher.onReportTimings?.call([frame(4, 3), frame(5, 3), frame(40, 6)]);
        }
      }

      report().ignore();
      var r = await runSteps(tester, [b.perf('start'), b.wait(150), b.perf('stop'), b.log('{{perf}}')]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
      expect(log(r, 'step'), contains('slow ')); // whole batches of 3 frames, 1 of them slow
      expect(log(r, 'step'), contains('(33.3%)'));
      expect(log(r, 'step'), isNot(contains('"frames":0')));

      report().ignore();
      r = await runSteps(tester, [b.perf('start'), b.wait(150), b.perf('stop', maxSlowPercent: 10)]);
      expect(r.status, BistStatus.failed);
      expect(firstError(r), contains('slow frames 33.3% > 10%'));
    });

    testWidgets('stop without start fails', (tester) async {
      await setUpScreen(tester, const Center(child: Text('List')));
      final r = await runSteps(tester, [b.perf('stop')]);
      expect(firstError(r), contains('perf stop without perf start'));
    });
  });

  group('Mouse (web, desktop)', () {
    testWidgets('hover: the mouse enters the widget (MouseRegion onEnter), a hover without a target is refused', (tester) async {
      var entered = false;
      await setUpScreen(
        tester,
        StatefulBuilder(
          builder: (context, setState) => Center(
            child: MouseRegion(
              onEnter: (_) => setState(() => entered = true),
              child: Text(entered ? 'Hovered' : 'Zone', key: const ValueKey('zone')),
            ),
          ),
        ),
      );
      final r = await runSteps(tester, [b.hover(b.BistFinder(id: 'zone')), b.expect(b.BistFinder(label: 'Hovered'), timeout: 500)]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
      expect(
        () => Bist.parseScripts(
          jsonEncode({
            'bist': kBistFormat,
            'type': 'script',
            'id': 'h',
            'name': 'H',
            'units': [
              {
                'type': 'case',
                'name': 'C',
                'steps': [
                  {'cmd': 'hover'},
                ],
              },
            ],
          }),
        ),
        throwsA(isA<FormatException>().having((e) => e.message, 'message', contains('hover needs at least one of'))),
      );
    });

    testWidgets('wheel: a mouse scroll event over the widget', (tester) async {
      final deltas = <Offset>[];
      await setUpScreen(
        tester,
        Center(
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerSignal: (e) {
              if (e is PointerScrollEvent) deltas.add(e.scrollDelta);
            },
            child: const SizedBox(key: ValueKey('list'), width: 200, height: 200),
          ),
        ),
      );
      String? err = 'not done';
      BistTouch.wheel(find.byKey(const ValueKey('list')).evaluate().single, const Offset(0, 120)).then((e) => err = e).ignore();
      for (var i = 0; i < 40 && err == 'not done'; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(err, isNull);
      expect(deltas, [const Offset(0, 120)]);
    });
  });

  group('Text match', () {
    testWidgets('contains: part of the text', (tester) async {
      await setUpScreen(tester, const Center(child: Text('Saved 3 items')));
      final r = await runSteps(tester, [b.expect(b.BistFinder(label: 'Saved', match: TextMatch.contains), timeout: 500)]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
    });

    testWidgets('exact (default): part of the text does not match', (tester) async {
      await setUpScreen(tester, const Center(child: Text('Saved 3 items')));
      final r = await runSteps(tester, [b.expect(b.BistFinder(label: 'Saved'), timeout: 300)]);
      expect(r.status, BistStatus.failed);
      expect(firstError(r), contains('Not found'));
    });

    testWidgets('regex', (tester) async {
      await setUpScreen(tester, const Center(child: Text('Total: 1,250.00 USD')));
      final r = await runSteps(tester, [b.expect(b.BistFinder(label: r'^Total: [\d,.]+ USD$', match: TextMatch.regex), timeout: 500)]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
    });

    testWidgets('input value with match contains', (tester) async {
      final c = TextEditingController(text: 'alice@example.com');
      await setUpScreen(
        tester,
        Center(
          child: TextField(
            controller: c,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
        ),
      );
      final r = await runSteps(tester, [
        b.expect(
          b.BistFinder(label: 'Email', match: TextMatch.contains),
          value: '@example.com',
          timeout: 500,
        ),
      ]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
    });
  });

  group('Count', () {
    Widget list(int n) => ListView(children: [for (var i = 0; i < n; i++) ListTile(title: Text('Order $i'))]);

    testWidgets('number of rows on screen', (tester) async {
      await setUpScreen(tester, list(3));
      final r = await runSteps(tester, [b.expect(b.BistFinder(label: 'Order', match: TextMatch.contains), count: 3, timeout: 500)]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
    });

    testWidgets('wrong count: reports the actual count', (tester) async {
      await setUpScreen(tester, list(3));
      final r = await runSteps(tester, [b.expect(b.BistFinder(label: 'Order', match: TextMatch.contains), count: 5, timeout: 300)]);
      expect(r.status, BistStatus.failed);
      expect(firstError(r), contains('Count is 3, expected 5'));
    });

    testWidgets('notExpect count', (tester) async {
      await setUpScreen(tester, list(2));
      final r = await runSteps(tester, [b.notExpect(b.BistFinder(label: 'Order', match: TextMatch.contains), count: 3, timeout: 300)]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
    });
  });

  group('Checked / selected', () {
    testWidgets('checked: switch in a settings row, tap turns it on', (tester) async {
      await setUpScreen(tester, const _SwitchRow());
      final r = await runSteps(tester, [
        b.expect(b.BistFinder(label: 'Notifications'), checked: false, timeout: 500),
        b.tap(b.BistFinder(label: 'Notifications')),
        b.expect(b.BistFinder(label: 'Notifications'), checked: true, timeout: 1000),
      ]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
    });

    testWidgets('wrong checked: reports the current state', (tester) async {
      await setUpScreen(tester, const _SwitchRow());
      final r = await runSteps(tester, [b.expect(b.BistFinder(label: 'Notifications'), checked: true, timeout: 300)]);
      expect(r.status, BistStatus.failed);
      expect(firstError(r), contains('checked false'));
    });

    testWidgets('type: checkbox / radio / dropdown', (tester) async {
      await setUpScreen(
        tester,
        Column(
          children: [
            CheckboxListTile(title: const Text('Remember me'), value: true, onChanged: (_) {}),
            // ignore: deprecated_member_use
            RadioListTile<int>(title: const Text('Option B'), value: 2, groupValue: 2, onChanged: (_) {}),
            DropdownButton<String>(
              value: 'Leave',
              items: const [DropdownMenuItem(value: 'Leave', child: Text('Leave'))],
              onChanged: (_) {},
            ),
            const Text('Plain'),
          ],
        ),
      );
      final r = await runSteps(tester, [
        b.expect(b.BistFinder(label: 'Remember me', type: WidgetType.checkbox), checked: true, timeout: 500),
        b.expect(b.BistFinder(label: 'Option B', type: WidgetType.radio), checked: true, timeout: 500),
        b.expect(b.BistFinder(label: 'Leave', type: WidgetType.dropdown), timeout: 500),
        b.notExpect(b.BistFinder(label: 'Plain', type: WidgetType.checkbox), timeout: 300),
        b.notExpect(b.BistFinder(label: 'Remember me', type: WidgetType.radio), timeout: 300),
      ]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
    });

    testWidgets('selected chip', (tester) async {
      await setUpScreen(
        tester,
        const Row(
          children: [
            ChoiceChip(label: Text('All'), selected: true),
            ChoiceChip(label: Text('Sent'), selected: false),
          ],
        ),
      );
      final r = await runSteps(tester, [
        b.expect(b.BistFinder(label: 'All'), selected: true, timeout: 500),
        b.expect(b.BistFinder(label: 'Sent'), selected: false, timeout: 500),
      ]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
    });

    testWidgets('a tab off screen in a scrolling TabBar: scrolled into view, then tapped', (tester) async {
      final names = [for (var i = 1; i <= 12; i++) 'Department number $i'];
      await setUpScreen(
        tester,
        DefaultTabController(
          length: names.length,
          child: TabBar(isScrollable: true, tabs: [for (final n in names) Tab(text: n)]),
        ),
      );
      final r = await runSteps(tester, [
        b.tap(b.BistFinder(label: 'Department number 12'), timeout: 2000),
        b.expect(b.BistFinder(label: 'Department number 12'), selected: true, timeout: 1000),
      ]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
    });

    testWidgets('text of a widget extending RichText (an app\'s Rich); a plain Text is found once', (tester) async {
      await setUpScreen(tester, Column(children: [_Rich('Pending (3)'), const Text('Pending')]));
      final r = await runSteps(tester, [
        b.expect(b.BistFinder(label: 'Pending (', match: TextMatch.contains), timeout: 500),
        b.expect(b.BistFinder(label: 'Pending'), count: 1, timeout: 500),
      ]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
    });

    testWidgets('an error the app throws is kept with its test, which still passes; the handlers are put back', (tester) async {
      final old = FlutterError.onError;
      final seen = <String>[];
      void own(FlutterErrorDetails d) => seen.add(d.exceptionAsString());
      FlutterError.onError = own;
      await setUpScreen(
        tester,
        Column(
          children: [
            TextButton(onPressed: () => throw StateError('no such order'), child: const Text('Break')),
            const Text('Home'),
          ],
        ),
      );
      final r = await run(
        tester,
        BistSuite(
          name: 'Orders',
          units: [
            BistCase(
              name: 'Breaks',
              steps: [
                b.tap(b.BistFinder(label: 'Break')),
                b.tap(b.BistFinder(label: 'Break')),
              ],
            ),
            BistCase(
              name: 'After it',
              steps: [b.expect(b.BistFinder(label: 'Home'), timeout: 500)],
            ),
          ],
        ),
      );
      final after = FlutterError.onError;
      FlutterError.onError = old;
      expect(identical(after, own), isTrue);
      expect(seen, hasLength(2), reason: "the app's own handler still gets them");
      final [first, second] = r.cases.toList();
      expect(first.status, BistStatus.passed, reason: first.error);
      expect(first.appErrors, [contains('no such order')]);
      expect(second.appErrors, isEmpty);
      expect(r.toJUnit(), allOf(contains('failures="0"'), contains('<system-err>App errors:'), contains('no such order')));
      expect(File('${first.dir}/app_errors.log').readAsStringSync(), contains('no such order'));
    });

    testWidgets('text of a plain RichText is read once; what a Text or an Icon draws is not counted again', (tester) async {
      var taps = 0;
      await setUpScreen(
        tester,
        SelectionArea(
          child: Column(
            children: [
              GestureDetector(
                onTap: () => taps++,
                child: RichText(
                  text: const TextSpan(
                    text: 'Please ',
                    children: [TextSpan(text: 'sign in')],
                  ),
                ),
              ),
              const Text('Home'),
              const Icon(Icons.home),
              const Text.rich(
                TextSpan(
                  text: 'Outer ',
                  children: [WidgetSpan(child: Text('Inner'))],
                ),
              ),
            ],
          ),
        ),
      );
      final r = await runSteps(tester, [
        b.expect(b.BistFinder(label: 'Please sign in'), count: 1, timeout: 500),
        b.tap(b.BistFinder(label: 'Please sign in'), timeout: 1000),
        b.expect(b.BistFinder(label: 'Home'), count: 1, timeout: 500),
        b.expect(b.BistFinder(label: 'Inner'), count: 1, timeout: 500),
        b.expect(b.BistFinder(label: 'Outer', match: TextMatch.contains), count: 1, timeout: 500),
        b.notExpect(b.BistFinder(label: 'Nothing here'), timeout: 200),
      ]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
      expect(taps, 1);
    });

    testWidgets('type button: the button, not the same text in a heading inside a page-wide tap area', (tester) async {
      var taps = 0;
      await setUpScreen(
        tester,
        GestureDetector(
          onTap: () {}, // closes the keyboard, like many login pages
          child: Column(
            children: [
              const Text('SIGN IN', style: TextStyle(fontSize: 32)),
              const TextField(),
              ElevatedButton(onPressed: () => taps++, child: const Text('SIGN IN')),
            ],
          ),
        ),
      );
      final r = await runSteps(tester, [b.tap(b.BistFinder(label: 'SIGN IN', type: WidgetType.button), timeout: 1000)]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
      expect(taps, 1);
    });

    testWidgets('type button: the text of a CupertinoButton (bottom sheet "Done")', (tester) async {
      var taps = 0;
      await setUpScreen(
        tester,
        Center(
          child: CupertinoButton(onPressed: () => taps++, child: const Text('Done')),
        ),
      );
      final r = await runSteps(tester, [b.tap(b.BistFinder(label: 'Done', type: WidgetType.button), timeout: 1000)]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
      expect(taps, 1);
    });

    testWidgets('selected tab (TabBar)', (tester) async {
      await setUpScreen(
        tester,
        const DefaultTabController(
          length: 2,
          child: TabBar(
            tabs: [
              Tab(text: 'Drafts'),
              Tab(text: 'Sent'),
            ],
          ),
        ),
      );
      final r = await runSteps(tester, [
        b.expect(b.BistFinder(label: 'Drafts'), selected: true, timeout: 500),
        b.tap(b.BistFinder(label: 'Sent')),
        b.expect(b.BistFinder(label: 'Sent'), selected: true, timeout: 1000),
      ]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
    });
  });

  group('Running the tree', () {
    testWidgets('scripts that write data do not run on production', (tester) async {
      _provider.production = true;
      var taps = 0;
      await setUpScreen(
        tester,
        Center(
          child: ElevatedButton(onPressed: () => taps++, child: const Text('Send')),
        ),
      );
      final r = await runSteps(tester, [b.tap(b.BistFinder(label: 'Send'))], writes: true);
      expect(r.status.isFailure, isTrue);
      expect(firstError(r), contains('Production'));
      expect(taps, 0);
    });

    testWidgets('sequence: after a failure the rest is skipped', (tester) async {
      await setUpScreen(tester, const Center(child: Text('Home')));
      final r = await run(
        tester,
        BistSequence(
          name: 'Sequence',
          units: [
            BistCase(
              name: 'Fails',
              steps: [b.expect(b.BistFinder(label: 'Missing'), timeout: 200)],
            ),
            BistCase(
              name: 'After',
              steps: [b.expect(b.BistFinder(label: 'Home'), timeout: 200)],
            ),
          ],
        ),
      );
      expect(r.cases.map((u) => u.status).toList(), [BistStatus.failed, BistStatus.skipped]);
    });

    testWidgets('a text that takes no touches (IgnorePointer) on screen is visible', (tester) async {
      await setUpScreen(tester, const Center(child: IgnorePointer(child: Text('Personal'))));
      final r = await runSteps(tester, [b.expect(b.BistFinder(label: 'Personal'), timeout: 500)]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
    });

    testWidgets('a button pushed off screen by the keyboard: the keyboard closes, then the tap goes through', (tester) async {
      var taps = 0;
      final field = FocusNode();
      await setUpScreen(
        tester,
        // The body shrinks above the keyboard; the button below its bottom is clipped (cannot be tapped)
        SizedBox.expand(
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              TextField(focusNode: field, autofocus: true),
              Positioned(
                top: 450,
                child: ElevatedButton(onPressed: () => taps++, child: const Text('Login')),
              ),
            ],
          ),
        ),
      );
      // The keyboard (600 px of the 600 dp screen at ratio 3) is open while the field has focus
      void keyboard() => field.hasFocus ? tester.view.viewInsets = const FakeViewPadding(bottom: 1200) : tester.view.resetViewInsets();
      field.addListener(keyboard);
      addTearDown(() {
        field.dispose();
        tester.view.resetViewInsets();
      });
      keyboard();
      await tester.pump();
      final r = await runSteps(tester, [b.tap(b.BistFinder(label: 'Login'), timeout: 2000)]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
      expect(taps, 1);
    });

    testWidgets('input in a field under the keyboard: the keyboard closes, then the text goes in', (tester) async {
      final first = FocusNode();
      final second = TextEditingController();
      await setUpScreen(
        tester,
        SizedBox.expand(
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              TextField(focusNode: first, autofocus: true),
              Positioned(
                top: 450,
                left: 0,
                width: 300,
                child: TextField(
                  controller: second,
                  decoration: const InputDecoration(labelText: 'Repeat'),
                ),
              ),
            ],
          ),
        ),
      );
      void keyboard() => first.hasFocus ? tester.view.viewInsets = const FakeViewPadding(bottom: 1200) : tester.view.resetViewInsets();
      first.addListener(keyboard);
      addTearDown(() {
        first.dispose();
        second.dispose();
        tester.view.resetViewInsets();
      });
      keyboard();
      await tester.pump();
      final r = await runSteps(tester, [b.input('abc', finder: b.BistFinder(label: 'Repeat'), timeout: 2000)]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
      expect(second.text, 'abc');
    });

    testWidgets('input in a field under a bottom button bar: scrolled to the middle, then the text goes in', (tester) async {
      final c = TextEditingController();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                ListView(
                  children: [
                    const SizedBox(height: 520),
                    TextField(
                      controller: c,
                      decoration: const InputDecoration(labelText: 'Details'),
                    ),
                    const SizedBox(height: 600),
                  ],
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 90,
                  child: ColoredBox(
                    color: Colors.white,
                    child: Center(
                      child: ElevatedButton(onPressed: () {}, child: const Text('Next')),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      final r = await runSteps(tester, [b.input('abc', finder: b.BistFinder(label: 'Details'), timeout: 2000)]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
      expect(c.text, 'abc');
    });

    testWidgets('input right after nav, the page still slides in: waits for the page, then the text goes in', (tester) async {
      final c = TextEditingController();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        MaterialApp(
          navigatorObservers: [Bist.navigatorObserver],
          home: const Scaffold(body: Text('Home')),
          // Slow, like a browser that draws few frames for a page it hides
          onGenerateRoute: (settings) => PageRouteBuilder<void>(
            settings: settings,
            transitionDuration: const Duration(seconds: 4),
            transitionsBuilder: (_, a, _, child) => SlideTransition(
              position: Tween(begin: const Offset(.9, 0), end: Offset.zero).animate(a),
              child: child,
            ),
            pageBuilder: (_, _, _) => Scaffold(
              body: TextField(
                controller: c,
                decoration: const InputDecoration(labelText: 'Username'),
              ),
            ),
          ),
        ),
      );
      // Real time: between steps the runner waits for a still screen, but 2 seconds at most
      final steps = [b.nav('/user'), b.input('An', finder: b.BistFinder(label: 'Username'))];
      final r = await runReal(tester, BistCase(name: 'Test', steps: steps));
      expect(r.status, BistStatus.passed, reason: firstError(r));
      expect(c.text, 'An');
    });

    testWidgets('input under a keyboard that closes slowly (animation): waits until it is gone, then types', (tester) async {
      final first = FocusNode();
      final second = TextEditingController();
      await setUpScreen(
        tester,
        SizedBox.expand(
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              TextField(focusNode: first, autofocus: true),
              Positioned(
                top: 450,
                left: 0,
                width: 300,
                child: TextField(
                  controller: second,
                  decoration: const InputDecoration(labelText: 'Repeat'),
                ),
              ),
            ],
          ),
        ),
      );
      // The keyboard goes away 800 ms after the field loses focus (longer than one settle)
      void keyboard() => first.hasFocus
          ? tester.view.viewInsets = const FakeViewPadding(bottom: 1200)
          : Future<void>.delayed(const Duration(milliseconds: 800), tester.view.resetViewInsets);
      first.addListener(keyboard);
      addTearDown(() {
        first.dispose();
        second.dispose();
        tester.view.resetViewInsets();
      });
      keyboard();
      await tester.pump();
      final r = await runSteps(tester, [b.input('abc', finder: b.BistFinder(label: 'Repeat'), timeout: 3000)]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
      expect(second.text, 'abc');
    });

    testWidgets('finds text above the Navigator (app notification layer)', (tester) async {
      await setUpScreen(
        tester,
        const Center(child: Text('Home')),
        builder: (c, child) => Stack(
          children: [
            child!,
            const Positioned(top: 40, left: 0, right: 0, child: Material(child: Text('Please enter the username'))),
          ],
        ),
      );
      final r = await runSteps(tester, [b.expect(b.BistFinder(label: 'Please enter the username'), timeout: 500)]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
    });

    testWidgets('input, then read it back with getText', (tester) async {
      await setUpScreen(
        tester,
        const Center(
          child: TextField(decoration: InputDecoration(labelText: 'Name')),
        ),
      );
      final r = await runSteps(tester, [
        b.input('Bob', finder: b.BistFinder(label: 'Name')),
        b.getText('n', b.BistFinder(label: 'Name', type: WidgetType.input)),
        b.expect(b.BistFinder(label: 'Name'), value: '{{n}}', timeout: 500),
      ]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
    });

    testWidgets('dropdown: input picks the item', (tester) async {
      await setUpScreen(tester, const _Dropdown());
      final r = await runSteps(tester, [b.input('Blue', finder: b.BistFinder(id: 'color')), b.expect(b.BistFinder(label: 'Picked Blue'), timeout: 1000)]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
    });
  });

  group('BistProvider', () {
    testWidgets('default navigation: nav / back / route with Bist.navigatorObserver', (tester) async {
      await setUpScreen(
        tester,
        const Center(child: Text('Home')),
        routes: {'/orders': (_) => const Scaffold(body: Center(child: Text('Orders')))},
      );
      final r = await runSteps(tester, [
        b.nav('/orders'),
        b.expect(b.BistFinder(label: 'Orders', route: '/orders'), timeout: 1000),
        b.back(),
        b.expect(b.BistFinder(label: 'Home'), timeout: 1000),
      ]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
    });

    testWidgets('env, test data and app values in placeholders', (tester) async {
      Bist.instance.values['company'] = () => 'ACME';
      await setUpScreen(tester, const Center(child: Text('Alice · admin01 · ACME')));
      final r = await runSteps(tester, [b.expect(b.BistFinder(label: '{{env:user.name}} · {{tc:Admin.userName}} · {{env:company}}'), timeout: 500)]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
    });

    testWidgets('date placeholder with a format', (tester) async {
      final d = DateTime.now().add(const Duration(days: 1));
      String two(int n) => n.toString().padLeft(2, '0');
      await setUpScreen(tester, Center(child: Text('${d.day} · ${two(d.day)}-${two(d.month)}-${d.year}')));
      final r = await runSteps(tester, [b.expect(b.BistFinder(label: '{{date:+1|d}} · {{date:+1|dd-MM-yyyy}}'), timeout: 500)]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
    });

    testWidgets('date placeholder: offset from a variable (randInt)', (tester) async {
      final d = DateTime.now().add(const Duration(days: 7));
      await setUpScreen(tester, Center(child: Text('${d.day}')));
      final r = await runSteps(tester, [b.randInt('days', 7, 7), b.expect(b.BistFinder(label: '{{date:+days|d}}'), timeout: 500)]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
    });

    testWidgets('getEnv with value: same (any case) passes; different fails and runs onError (log in only when needed)', (tester) async {
      await setUpScreen(tester, const Center(child: Text('Home')));
      final same = await runSteps(tester, [b.getEnv('u', 'user.name', value: 'alice')]);
      expect(same.status, BistStatus.passed, reason: firstError(same));
      final other = await runSteps(tester, [b.getEnv('u', 'user.name', value: 'Bob')]);
      expect(firstError(other), contains('user.name = "Alice" ≠ "Bob"'));
      final relogin = await runSteps(tester, [
        b.getEnv('u', 'user.name', value: 'Bob', onError: [b.log('log out, log in as Bob')]),
      ]);
      expect(relogin.status, BistStatus.passed, reason: firstError(relogin));
    });

    testWidgets('runTest nests 4 levels (test → open profile → login → logout)', (tester) async {
      await setUpScreen(tester, const Center(child: Text('Home')));
      final root = BistSuite(
        id: 'g${gid++}',
        name: 'Nested',
        units: [
          BistCase(
            id: 'n.logout',
            name: 'Logout',
            steps: [b.expect(b.BistFinder(label: 'Home'), timeout: 500)],
          ),
          BistCase(id: 'n.login', name: 'Login', steps: [b.runTest('n.logout')]),
          BistCase(id: 'n.profile', name: 'Profile', steps: [b.runTest('n.login')]),
          BistCase(id: 'n.test', name: 'Test', steps: [b.runTest('n.profile')]),
        ],
      );
      Bist.instance.add(root);
      BistResult? rs;
      Bist.instance.run(root.units.last).then((r) => rs = r).ignore();
      final until = DateTime.now().add(const Duration(seconds: 20));
      while (rs == null && DateTime.now().isBefore(until)) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(rs?.status, BistStatus.passed, reason: rs == null ? 'did not finish' : firstError(rs!));
    });

    testWidgets('logs: expectLog and getLog with a path', (tester) async {
      await setUpScreen(tester, Center(child: _LogButton(_provider)));
      final r = await runSteps(tester, [
        b.tap(b.BistFinder(label: 'Login')),
        b.expectLog('POST /api/login', level: LogLevel.success, timeout: 1000),
        b.getLog('uid', '/api/login', path: 'responseBody.data.userId', timeout: 1000),
        b.log('uid = {{uid}}'),
      ]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
      expect(log(r, 'step').trim().split('\n').last, contains('uid = 42'));
    });

    testWidgets('server switch through the provider', (tester) async {
      await setUpScreen(tester, const Center(child: Text('Home')));
      final r = await runSteps(tester, [b.server('DEV'), b.getEnv('s', 'server.name'), b.log('{{s}}')]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
      expect(log(r, 'step').trim().split('\n').last, contains('DEV'));
    });

    testWidgets('result tree: the root is the top suite, with tests run before the target and the target\'s nodes', (tester) async {
      await setUpScreen(tester, const Center(child: Text('Home')));
      final target = BistSequence(
        name: 'Inner',
        units: [
          BistCase(name: 'B', steps: [b.wait(10)]),
          BistCase(
            name: 'C',
            steps: [b.expect(b.BistFinder(label: 'Missing'), timeout: 200)],
          ),
          BistCase(name: 'D', steps: [b.wait(10)]),
        ],
      );
      final top = BistSequence(
        id: 'g${gid++}',
        name: 'Tree',
        units: [
          BistCase(name: 'A', steps: [b.wait(10)]),
          target,
        ],
      );
      Bist.instance.add(top);
      BistResult? rs;
      Bist.instance.run(target).then((x) => rs = x).ignore();
      final until = DateTime.now().add(const Duration(seconds: 20));
      while (rs == null && DateTime.now().isBefore(until)) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      final r = rs!;
      // A root sequence (old format) is the one unit of its script
      expect((r.unit as BistScript).wrapped, same(top));
      expect(r.target, same(target));
      expect(r.find(top)!.children.map((c) => c.unit.name), ['A', 'Inner']);
      expect(r.cases.map((c) => c.status), [BistStatus.passed, BistStatus.passed, BistStatus.failed, BistStatus.skipped]);
      expect(r.find(target)!.status, BistStatus.failed);
      expect(r.status, BistStatus.failed);
      expect(r.progress, 1);
      expect(r.find(target)!.children.map((c) => c.number), [
        for (final n in [1, 2, 3]) '${Bist.instance.numberOf(target)}.$n',
      ]);
    });

    testWidgets('result folder: <run>/<number>/ with pre / step / after.log and error.log; a suite pre goes to the next test', (tester) async {
      await setUpScreen(tester, const Center(child: Text('Home')));
      final c = BistCase(
        name: 'Fails',
        pre: [b.log('case pre')],
        steps: [
          b.log('one'),
          b.expect(b.BistFinder(label: 'Missing'), timeout: 200),
        ],
        after: [b.log('clean up')],
      );
      Bist.instance.add(BistSuite(id: 'g${gid++}', name: 'Folder', pre: [b.log('suite pre')], units: [c]));
      BistResult? rs;
      Bist.instance.run(c).then((x) => rs = x).ignore();
      final until = DateTime.now().add(const Duration(seconds: 20));
      while (rs == null && DateTime.now().isBefore(until)) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      final r = rs!;
      expect(r.status, BistStatus.failed);
      final number = r.cases.single.number;
      expect(r.cases.single.dir, '${r.dir}/$number');
      expect(RegExp(r'/bist/\d{4}-\d\d-\d\d \d\d-\d\d-\d\d( \(\d+\))?$').hasMatch(r.dir!), isTrue, reason: r.dir);
      final pre = log(r, 'pre');
      expect(pre, contains('suite pre'));
      expect(pre, contains('_1 ✓ log')); // the suite's action: <suite number>_1
      expect(pre, contains('1 ✓ log "case pre"'));
      final step = log(r, 'step');
      expect(step, contains('1 ✓ log "one"'));
      expect(step, contains('2 ✗ expect'));
      expect(step, contains('→ Not found'));
      expect(log(r, 'after'), contains('clean up'));
      final error = File('${r.cases.single.dir}/error.log').readAsStringSync().trim();
      expect(error, r.cases.single.error);
      expect(error, startsWith('Not found'));
    });

    testWidgets('custom widget: textsOf / widgetOf from the provider', (tester) async {
      var taps = 0;
      await setUpScreen(
        tester,
        Center(
          child: _IconOnlyButton(label: 'Add order', onTap: () => taps++),
        ),
      );
      final r = await runSteps(tester, [b.tap(b.BistFinder(label: 'Add order', type: WidgetType.button))]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
      expect(taps, 1);
    });

    testWidgets('icon: an SVG icon named by the provider (iconOf), by file name', (tester) async {
      var taps = 0;
      await setUpScreen(
        tester,
        Center(
          child: IconButton(onPressed: () => taps++, icon: const _SvgIcon('assets/icons/ic_save.svg')),
        ),
      );
      final r = await runSteps(tester, [b.tap(b.BistFinder(icon: 'save', type: WidgetType.button))]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
      expect(taps, 1);
    });

    test('icon names of asset files; asset Images built in', () {
      expect(BistProvider.iconName('packages/app/assets/icons/ic_save.svg'), 'save');
      expect(BistProvider.iconName('icon_add_date.png'), 'add_date');
      expect(BistProvider.iconName('logo'), 'logo');
      expect(BistProvider().iconOf(Image.asset('assets/icons/ic_close.png')), 'close');
      expect(BistProvider().iconOf(const Text('x')), isNull);
    });

    testWidgets('a feature the app does not support fails with a clear message', (tester) async {
      await Bist.init(); // plain provider: no pickFile
      await setUpScreen(tester, const Center(child: Text('Home')));
      final r = await runSteps(tester, [b.pickFile('https://example.com/a.pdf')]);
      expect(r.status, BistStatus.failed);
      expect(firstError(r), contains('pickFile is not supported'));
    });
  });

  group('Fake server', () {
    testWidgets('mockApi returns 500 with the server message; removed when the run ends', (tester) async {
      await setUpScreen(tester, const _ApiButton());
      final r = await runSteps(tester, [
        b.mockApi('api/orders', status: 500, body: '{"message":"Server busy"}'),
        b.tap(b.BistFinder(label: 'Load')),
        b.expect(b.BistFinder(label: 'E500: Server busy'), timeout: 1000),
      ]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
      expect(_provider.hook, isNull, reason: 'the mock must be removed after the run');
    });

    testWidgets('mockApi success body; times: 1 then real again', (tester) async {
      await setUpScreen(tester, const _ApiButton());
      final r = await runSteps(tester, [
        b.mockApi('api/orders', body: '{"total":2}', times: 1, method: 'GET'),
        b.tap(b.BistFinder(label: 'Load')),
        b.expect(b.BistFinder(label: '200 {"total":2}'), timeout: 1000),
        b.tap(b.BistFinder(label: 'Load')),
        b.expect(b.BistFinder(label: 'real'), timeout: 1000),
      ]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
    });

    testWidgets('mockApi enable: false goes to the real API, and to an earlier mock', (tester) async {
      await setUpScreen(tester, const _ApiButton());
      final off = b.mockApi('api/orders', status: 500, enable: false);
      final r = await runSteps(tester, [
        off,
        b.tap(b.BistFinder(label: 'Load')),
        b.expect(b.BistFinder(label: 'real'), timeout: 1000),
        b.mockApi('api/', body: '{"total":2}'),
        off,
        b.tap(b.BistFinder(label: 'Load')),
        b.expect(b.BistFinder(label: '200 {"total":2}'), timeout: 1000),
      ]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
      expect(off.toJson()['enable'], isFalse);
      expect(b.mockApi('api/orders', enable: true).toJson(), isNot(contains('enable')));
      expect(() => BistAction.fromJson({'cmd': 'mockApi', 'api': 'x', 'enable': 'no'}), throwsFormatException);
    });

    testWidgets('offline: requests fail like no network', (tester) async {
      await setUpScreen(tester, const _ApiButton());
      final r = await runSteps(tester, [b.offline(), b.tap(b.BistFinder(label: 'Load')), b.expect(b.BistFinder(label: 'No network'), timeout: 1000)]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
    });
  });

  group('Script check', () {
    test('new commands: JSON round trip', () {
      final g = BistSuite(
        id: 'v',
        name: 'v',
        units: [
          BistCase(
            name: 'u',
            steps: [
              b.expect(b.BistFinder(label: 'Order', match: TextMatch.contains), count: 2, checked: true, selected: false),
              b.mockApi('api/x', status: 404, delay: 100, times: 2, method: 'GET'),
              b.offline(on: false),
              b.resetApi(),
            ],
          ),
        ],
      );
      final back = BistSuite.decode(g.encode());
      expect(back.encode(), g.encode());
    });

    test('JSON made by bist.ts (the editor): the Dart model reads it and writes it back the same', () {
      // fixtures/bist_parity.json is generated from tools/editor/bist.ts – keeps the TS and Dart checks in sync
      final text = File('test/fixtures/bist_parity.json').readAsStringSync();
      final g = BistSuite.decode(text);
      expect(jsonDecode(g.encode()), jsonDecode(text));
    });

    test('tags: JSON round trip, inherited from the parents, checked', () {
      final g = BistSuite(
        id: 't',
        name: 't',
        tags: ['smoke'],
        units: [
          BistCase(name: 'a', tags: ['DN-001', 'DN-002'], steps: [b.log('a')]),
          BistCase(name: 'b', steps: [b.log('b')]),
        ],
      );
      final back = BistSuite.decode(g.encode());
      expect(back.encode(), g.encode());
      expect(back.cases.first.allTags, {'smoke', 'DN-001', 'DN-002'});
      expect(back.cases.last.allTags, {'smoke'});
      final bad = BistSuite.validate(jsonDecode('{"type":"case","id":"x","name":"x","tags":["a b"],"steps":[{"cmd":"log","message":"m"}]}'));
      expect(bad.join(), contains('tags must be'));
    });

    test('invalid values are refused', () {
      expect(() => b.mockApi('api/x', status: 700), throwsArgumentError);
      expect(() => b.mockApi('api/x', method: 'FETCH'), throwsArgumentError);
      expect(() => b.expect(b.BistFinder(label: '([', match: TextMatch.regex)), throwsArgumentError);
      expect(() => b.expect(b.BistFinder(label: 'a'), count: -1), throwsArgumentError);
      expect(() => b.expect(b.BistFinder(route: '/x'), checked: true), throwsArgumentError);
    });
  });

  group('Trial use 11–12/12/2026', () {
    testWidgets('1: expect a disabled button (InkWell without onTap) with type button; enabled: false / true', (tester) async {
      await setUpScreen(
        tester,
        Column(
          children: [
            InkWell(onTap: null, child: const Text('Gửi')),
            const ElevatedButton(onPressed: null, child: Text('Lưu')),
            ElevatedButton(onPressed: () {}, child: const Text('Mở')),
          ],
        ),
      );
      final ok = await runSteps(tester, [
        b.expect(b.BistFinder(label: 'Gửi', type: WidgetType.button), enabled: false, timeout: 500),
        b.expect(b.BistFinder(label: 'Lưu', type: WidgetType.button), enabled: false, timeout: 500),
        b.expect(b.BistFinder(label: 'Mở', type: WidgetType.button), enabled: true, timeout: 500),
      ]);
      expect(ok.status, BistStatus.passed, reason: firstError(ok));
      final bad = await runSteps(tester, [b.expect(b.BistFinder(label: 'Mở', type: WidgetType.button), enabled: false, timeout: 300)]);
      expect(firstError(bad), contains('enabled true'));
      expect(BistAction.fromJson({'cmd': 'expect', 'label': 'x', 'enabled': false}).enabledState, isFalse);
    });

    testWidgets('2: expectLog since "case" / a step number finds a log from before the previous step', (tester) async {
      await setUpScreen(tester, ElevatedButton(onPressed: () => _provider.log('POST /saved'), child: const Text('Save')));
      // the log comes with step 1; step 3 checks it after an optional step 2
      final r = await runSteps(tester, [
        b.tap(b.BistFinder(label: 'Save')),
        b.wait(20),
        b.expectLog('saved', since: 1, timeout: 500),
        b.expectLog('saved', since: 'case', timeout: 500),
        b.expectLog('saved', since: 'run', timeout: 500),
      ]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
      final old = await runSteps(tester, [b.tap(b.BistFinder(label: 'Save')), b.wait(20), b.expectLog('saved', timeout: 300)]);
      expect(old.status, BistStatus.failed, reason: 'without since only logs since the previous step count');
      final early = await runSteps(tester, [b.expectLog('saved', since: 3, timeout: 300)]);
      expect(firstError(early), contains('step 3 has not run'));
      expect(() => b.expectLog('x', since: 0), throwsArgumentError);
      expect(() => b.expectLog('x', since: 'test'), throwsArgumentError);
    });

    testWidgets('3: expect route with match contains / regex', (tester) async {
      await setUpScreen(
        tester,
        const Center(child: Text('Home')),
        routes: {'/sounds/12': (_) => const Scaffold(body: Text('Sound'))},
      );
      final r = await runSteps(tester, [
        b.nav('/sounds/12'),
        b.expect(b.BistFinder(route: '/sounds/', match: TextMatch.contains), timeout: 1000),
        b.expect(b.BistFinder(route: r'^/sounds/\d+$', match: TextMatch.regex), timeout: 1000),
        b.notExpect(b.BistFinder(route: '/orders', match: TextMatch.contains), timeout: 300),
      ]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
      expect(BistAction.fromJson({'cmd': 'expect', 'route': '/a', 'match': 'contains'}).match, TextMatch.contains);
    });

    testWidgets('6, 7: offline / mockApi with keep stay for the next runs until resetApi; each answered request is logged', (tester) async {
      await setUpScreen(tester, const _ApiButton());
      final first = await runSteps(tester, [b.offline(keep: true), b.mockApi('api/other', status: 404, keep: true)]);
      expect(first.status, BistStatus.passed, reason: firstError(first));
      expect(_provider.hook, isNotNull, reason: 'kept after the run');
      final second = await runSteps(tester, [
        b.tap(b.BistFinder(label: 'Load')),
        b.expect(b.BistFinder(label: 'No network'), timeout: 1000),
        b.expectLog('BIST offline GET /api/orders', level: LogLevel.warn, since: 'case', timeout: 500),
      ]);
      expect(second.status, BistStatus.passed, reason: firstError(second));
      final third = await runSteps(tester, [b.resetApi()]);
      expect(third.status, BistStatus.passed);
      expect(_provider.hook, isNull, reason: 'resetApi removes the kept ones');
      // without keep: gone after the run (as before)
      await runSteps(tester, [b.offline()]);
      expect(_provider.hook, isNull);
    });

    testWidgets('12: nav to a route that redirects passes, the final route in the log', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          navigatorObservers: [Bist.navigatorObserver],
          home: const Scaffold(body: Text('Home')),
          onGenerateRoute: (s) => s.name!.startsWith('/m/')
              ? MaterialPageRoute<void>(
                  settings: RouteSettings(name: '/sounds/${s.name!.substring(3)}'),
                  builder: (_) => const Scaffold(body: Text('Sound')),
                )
              : null,
        ),
      );
      final r = await runSteps(tester, [b.nav('/m/7', timeout: 2000), b.expect(b.BistFinder(label: 'Sound'), timeout: 500)]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
      expect(log(r, 'step'), contains('redirected to /sounds/7'));
    });

    testWidgets('13: a Key at the end of a long list (not built yet) is scrolled to within the timeout', (tester) async {
      await setUpScreen(
        tester,
        ListView.builder(
          itemCount: 120,
          itemBuilder: (_, i) => i == 119
              ? TextButton(key: const ValueKey('settings-sign-out'), onPressed: () {}, child: const Text('Sign out'))
              : SizedBox(height: 60, child: Text('Row $i')),
        ),
      );
      final r = await runSteps(tester, [b.tap(b.BistFinder(id: 'settings-sign-out'), timeout: 8000)]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
    });

    testWidgets('15: mockApi body as an object is sent as JSON; a wrong type is refused clearly', (tester) async {
      await setUpScreen(tester, const _ApiButton());
      final r = await runSteps(tester, [
        b.mockApi('api/orders', body: {'total': 2}),
        b.tap(b.BistFinder(label: 'Load')),
        b.expect(b.BistFinder(label: '200 {"total":2}'), timeout: 1000),
      ]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
      final step = BistAction.fromJson({
        'cmd': 'mockApi',
        'api': 'x',
        'body': {
          'items': [1],
        },
      });
      expect(step.body, '{"items":[1]}');
      expect(
        () => BistAction.fromJson({'cmd': 'mockApi', 'api': 'x', 'body': 5}),
        throwsA(isA<FormatException>().having((e) => e.message, 'message', contains('JSON text, a JSON object'))),
      );
    });

    test('5, 11: errors name the wrong key and the right one', () {
      String err(Map<String, Object?> j) {
        try {
          BistAction.fromJson(j);
          return '';
        } on FormatException catch (e) {
          return e.message;
        }
      }

      expect(err({'cmd': 'tap', 'key': 'save'}), contains('tap has no parameter "key" – did you mean "id"?'));
      expect(err({'cmd': 'runTest', 'id': 'login'}), contains('did you mean "script"?'));
      expect(err({'cmd': 'tap', 'labl': 'Save'}), contains('did you mean "label"?'));
      expect(err({'cmd': 'click', 'label': 'Save'}), contains('unknown command "click" – did you mean "tap"?'));
      expect(err({'cmd': 'expct', 'label': 'Save'}), contains('did you mean "expect"?'));
      expect(err({'action': 'tap', 'label': 'Save'}), contains('no "cmd"'));
      expect(err({'cmd': 'input', 'label': 'Phone'}), contains('value = text to type'));
    });
  });

  group('Trial use 13/12/2026', () {
    Widget card() => InkWell(
      key: const ValueKey('me-card'),
      onTap: () {},
      child: const Padding(
        padding: EdgeInsets.all(8),
        child: Row(
          children: [
            CircleAvatar(child: Text('DR')),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(padding: EdgeInsets.only(bottom: 2), child: Text('Demo Review')),
                  Text('Admin'),
                  Text('View profile'),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    testWidgets('1: id + text finds a text deep inside the keyed card, or its joined label; inside a Key = its subtree', (tester) async {
      await setUpScreen(tester, Column(children: [card(), const Text('Demo Review · elsewhere')]));
      final r = await runSteps(tester, [
        b.expect(b.BistFinder(id: 'me-card', label: 'Demo Review', match: TextMatch.contains), timeout: 500),
        b.expect(b.BistFinder(id: 'me-card', label: 'Demo Review'), timeout: 500),
        b.expect(b.BistFinder(id: 'me-card', label: 'Demo Review · Admin', match: TextMatch.contains), timeout: 500),
        b.expect(b.BistFinder(label: 'Demo Review', inside: 'me-card'), timeout: 500),
        b.tap(b.BistFinder(id: 'me-card', label: 'Admin')),
      ]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
      final bad = await runSteps(tester, [b.expect(b.BistFinder(id: 'me-card', label: 'elsewhere', match: TextMatch.contains), timeout: 300)]);
      expect(firstError(bad), contains('Not found'), reason: 'a text outside the keyed card does not count');
      final outside = await runSteps(tester, [b.expect(b.BistFinder(label: 'Demo Review · elsewhere', inside: 'me-card'), timeout: 300)]);
      expect(outside.status, BistStatus.failed);
    });

    testWidgets('3: a failed search puts the list back where it was; contains does not scroll, an exact text does', (tester) async {
      final c = ScrollController();
      await setUpScreen(
        tester,
        ListView.builder(
          controller: c,
          itemCount: 80,
          itemBuilder: (_, i) => SizedBox(height: 60, child: Text('Row $i')),
        ),
      );
      c.jumpTo(300);
      await tester.pump();
      final miss = await runSteps(tester, [b.expect(b.BistFinder(label: 'Nope'), timeout: 1000)]);
      expect(miss.status, BistStatus.failed);
      expect(c.offset, 300, reason: 'scrolled while searching, back after the failure');
      final missId = await runSteps(tester, [b.tap(b.BistFinder(id: 'nope'), timeout: 1000)]);
      expect(missId.status, BistStatus.failed);
      expect(c.offset, 300);
      final contains = await runSteps(tester, [b.expect(b.BistFinder(label: 'Row 79', match: TextMatch.contains), timeout: 1000)]);
      expect(contains.status, BistStatus.failed, reason: 'contains does not scroll');
      expect(c.offset, 300);
      final exact = await runSteps(tester, [b.expect(b.BistFinder(label: 'Row 79'), timeout: 8000)]);
      expect(exact.status, BistStatus.passed, reason: firstError(exact));
      expect(c.offset, greaterThan(300), reason: 'found: the list stays there for the next step');
    });

    testWidgets('the page closes during a search: the step fails, no error of a closed list', (tester) async {
      final c = ScrollController();
      final open = ValueNotifier(true);
      await setUpScreen(
        tester,
        ValueListenableBuilder(
          valueListenable: open,
          builder: (_, on, _) => on
              ? ListView.builder(
                  controller: c,
                  itemCount: 80,
                  itemBuilder: (_, i) => SizedBox(height: 60, child: Text('Row $i')),
                )
              : const Text('Closed'),
        ),
      );
      c.jumpTo(300);
      await tester.pump();
      void close() {
        if (c.hasClients && c.offset != 300) open.value = false; // The search moved the list
      }

      c.addListener(close);
      final miss = await runSteps(tester, [b.expect(b.BistFinder(label: 'Nope'), timeout: 3000)]);
      expect(open.value, false, reason: 'closed while searching');
      expect(miss.status, BistStatus.failed);
      expect(firstError(miss), contains('Not found'));
    });
  });

  group('Trial use 13/12/2026 (PR 9)', () {
    Widget rows(ScrollController c, {int count = 80, String? keyAt}) => ListView.builder(
      controller: c,
      itemCount: count,
      itemBuilder: (_, i) => SizedBox(height: 60, child: Text('Row $i', key: keyAt == 'row-$i' ? ValueKey(keyAt) : null)),
    );

    testWidgets('1: a failed find ends within its timeout (+0.5 s), scrolls and the way back included', (tester) async {
      final c = ScrollController();
      await setUpScreen(tester, rows(c));
      c.jumpTo(300);
      await tester.pump();
      for (final step in [b.expect(b.BistFinder(label: 'Nope'), timeout: 2000), b.tap(b.BistFinder(id: 'nope'), timeout: 2000)]) {
        final watch = Stopwatch()..start();
        final r = await runReal(tester, BistCase(name: 'Miss', steps: [step]));
        watch.stop();
        expect(r.status, BistStatus.failed);
        expect(firstError(r), startsWith('Not found'));
        expect(watch.elapsedMilliseconds, lessThan(2500), reason: '${step.describe()} took ${watch.elapsedMilliseconds} ms');
        expect(c.offset, 300, reason: 'the list is back where it was');
      }
    });

    testWidgets('1: scrolling uses the time left: a Key a few screens down is still found', (tester) async {
      final c = ScrollController();
      await setUpScreen(tester, rows(c, keyAt: 'row-25'));
      final r = await runReal(
        tester,
        BistCase(
          name: 'Find',
          steps: [b.expect(b.BistFinder(id: 'row-25'), timeout: 5000)],
        ),
      );
      expect(r.status, BistStatus.passed, reason: firstError(r));
    });

    test('2: onError: [] is no onError (JSON, builder, script check)', () {
      expect(BistAction.fromJson({'cmd': 'tap', 'label': 'Save', 'onError': <Object?>[]}).onError, isEmpty);
      expect(tap(BistFinder(label: 'Save'), onError: []).toJson().containsKey('onError'), isFalse);
      final json = {
        'schema': kOldScriptSchema,
        'type': 'suite',
        'id': 's',
        'name': 'S',
        'units': [
          {
            'type': 'case',
            'name': 'C',
            'steps': [
              {'cmd': 'tap', 'label': 'Save', 'onError': <Object?>[]},
            ],
          },
        ],
      };
      expect(BistSuite.validate(json), isEmpty);
      expect(() => BistAction.fromJson({'cmd': 'tap', 'label': 'Save', 'onError': 'x'}), throwsFormatException);
    });

    testWidgets('2: a failing step with onError: [] fails like one without', (tester) async {
      await setUpScreen(tester, const Text('Home'));
      final r = await runSteps(tester, [
        BistAction.fromJson({'cmd': 'tap', 'label': 'Nope', 'timeout': 300, 'onError': <Object?>[]}),
      ]);
      expect(r.status, BistStatus.failed);
      expect(firstError(r), contains('Not found'));
    });

    Widget saveButton() => ValueListenableBuilder(
      valueListenable: _provider.localeNow,
      builder: (_, l, _) => TextButton(onPressed: () {}, child: Text(l.startsWith('vi') ? 'Lưu' : 'Save')),
    );

    testWidgets('3: a case written for vi switches the app first, and back after', (tester) async {
      await setUpScreen(tester, saveButton());
      final ok = await run(
        tester,
        BistCase(
          name: 'Lưu',
          locale: 'vi',
          steps: [tap(BistFinder(label: 'Lưu'), timeout: 500)],
        ),
      );
      expect(ok.status, BistStatus.passed, reason: firstError(ok));
      expect(_provider.localeNow.value, 'en');
      expect(_provider.localeSwitches, 2);
    });

    testWidgets('3: a suite locale covers its pre and children; a child already in it does not switch again', (tester) async {
      await setUpScreen(tester, saveButton());
      final suite = BistSuite(
        id: 'vi${gid++}',
        name: 'Vietnamese',
        locale: 'vi-VN',
        pre: [b.expect(b.BistFinder(label: 'Lưu'), timeout: 500)],
        units: [
          BistCase(
            name: 'A',
            steps: [tap(BistFinder(label: 'Lưu'), timeout: 500)],
          ),
          BistCase(
            name: 'B',
            locale: 'vi',
            steps: [b.expect(b.BistFinder(label: 'Lưu'), timeout: 500)],
          ),
        ],
      );
      Bist.instance.add(suite);
      BistResult? rs;
      Bist.instance.run(suite).then((r) => rs = r).ignore();
      while (rs == null) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(rs!.status, BistStatus.passed, reason: rs!.cases.map((c) => c.error).join());
      expect(_provider.localeSwitches, 2, reason: 'to vi-VN once, back to en once');
      expect(_provider.localeNow.value, 'en');
    });

    testWidgets('3: an app without switchLocale: runs when already in the language, else stops before the first step', (tester) async {
      await setUpScreen(tester, saveButton());
      _provider
        ..localeSupported = false
        ..localeNow.value = 'vi';
      final same = await run(
        tester,
        BistCase(
          name: 'Same',
          locale: 'vi',
          steps: [tap(BistFinder(label: 'Lưu'), timeout: 500)],
        ),
      );
      expect(same.status, BistStatus.passed, reason: firstError(same));
      _provider.localeNow.value = 'en';
      await tester.pump();
      final other = await run(tester, BistCase(name: 'Other', locale: 'vi', pre: [b.log('pre ran')], steps: [b.log('step ran')], after: [b.log('after ran')]));
      expect(other.cases.single.status, BistStatus.preFailed);
      expect(firstError(other), contains('written for locale "vi" but the app is in "en" and cannot switch'));
      final dir = other.cases.single.dir;
      for (final f in ['pre', 'step', 'after']) {
        expect(dir != null && File('$dir/$f.log').existsSync(), isFalse, reason: 'no $f action run');
      }
    });

    testWidgets('3: locale command; a text step failing in another language says why', (tester) async {
      await setUpScreen(tester, saveButton());
      final r = await run(
        tester,
        BistCase(
          name: 'Switch',
          locale: 'vi',
          steps: [
            locale('en'),
            b.expect(b.BistFinder(label: 'Lưu'), timeout: 300),
          ],
        ),
      );
      expect(r.status, BistStatus.failed);
      expect(firstError(r), contains('the app is in locale "en", the script is written for "vi"'));
      expect(log(r, 'step'), contains('locale en'));
      final cmd = await runSteps(tester, [locale('vi'), b.expect(b.BistFinder(label: 'Lưu'), timeout: 300)]);
      expect(cmd.status, BistStatus.passed, reason: firstError(cmd));
    });

    testWidgets('3: default currentLocale reads the app Localizations', (tester) async {
      await tester.pumpWidget(
        Localizations(locale: const Locale('vi', 'VN'), delegates: const [DefaultWidgetsLocalizations.delegate], child: const SizedBox()),
      );
      expect(BistProvider().currentLocale, 'vi-VN');
      expect(() => BistProvider().switchLocale('vi'), throwsA(isA<BistUnsupportedError>()));
    });

    test('3: locale field / command: JSON round trip, checked; sameLocale', () {
      final g = BistSuite(
        id: 'loc',
        name: 'Loc',
        locale: 'vi',
        units: [
          BistCase(name: 'C', locale: 'en-US', steps: [locale('vi')]),
        ],
      );
      final back = BistSuite.decode(g.encode());
      expect(back.encode(), g.encode());
      expect(back.locale, 'vi');
      expect(back.units.single.effectiveLocale, 'en-US');
      Map<String, Object?> root(Object? loc, [String value = 'vi']) => {
        'schema': kOldScriptSchema,
        'type': 'suite',
        'id': 'r',
        'name': 'R',
        'locale': loc,
        'units': [
          {
            'type': 'case',
            'name': 'C',
            'steps': [
              {'cmd': 'locale', 'value': value},
            ],
          },
        ],
      };
      expect(BistSuite.validate(root('vi')), isEmpty);
      expect(BistSuite.validate(root('Vietnamese')).single, contains('locale must be a language code'));
      expect(BistSuite.validate(root(1)).single, contains('locale must be a language code'));
      expect(BistSuite.validate(root('vi', 'v')).single, contains('locale value must be a language code'));
      expect(sameLocale('vi', 'vi-VN'), isTrue);
      expect(sameLocale('en_US', 'en-us'), isTrue);
      expect(sameLocale('en-US', 'en-GB'), isFalse);
      expect(sameLocale('en', 'vi'), isFalse);
    });

    test('3: warnings for steps that find by text only without a locale (not errors)', () {
      final g = BistSuite(
        id: 'w',
        name: 'W',
        pre: [tap(BistFinder(label: 'Đóng'))],
        units: [
          BistCase(
            name: 'Text',
            steps: [
              tap(BistFinder(label: 'Lưu')),
              tap(BistFinder(id: 'save', label: 'Lưu')),
              tap(BistFinder(icon: 'add')),
              b.expect(b.BistFinder(label: '{{orderNo}}')),
              b.expect(b.BistFinder(label: '120')),
              getEnv('u', 'user.name', onError: [tap(BistFinder(label: 'Đăng nhập'))]),
            ],
          ),
          BistCase(
            name: 'Vi',
            locale: 'vi',
            steps: [tap(BistFinder(label: 'Lưu'))],
          ),
          BistSuite(
            name: 'Vi suite',
            locale: 'vi',
            units: [
              BistCase(
                name: 'Inner',
                steps: [tap(BistFinder(label: 'Lưu'))],
              ),
            ],
          ),
        ],
      );
      // A root suite with pre actions (old format) becomes the one unit of its script: its tests are numbered 1.x
      final w = localeWarnings(g.toRootJson());
      expect(w, [
        '1 "W" step pre1: finds by text but no locale is set – add id or locale',
        '1.1 "Text" step 1: finds by text but no locale is set – add id or locale',
        '1.1 "Text" step 6.e1: finds by text but no locale is set – add id or locale',
      ]);
      expect(BistSuite.validate(g.toRootJson()), isEmpty, reason: 'warnings only');
    });
  });

  group('PR 10 (13/12/2026)', () {
    testWidgets('inside a text: only the closest card / row around it, not a button outside it (a list header)', (tester) async {
      final taps = <String>[];
      await setUpScreen(
        tester,
        Column(
          children: [
            // header above the cards: a smaller "Play" than the one in the card
            GestureDetector(onTap: () => taps.add('header'), child: const Text('Play')),
            Card(
              child: Column(
                children: [
                  const Text('Song A'),
                  SizedBox(
                    width: 300,
                    child: ElevatedButton(onPressed: () => taps.add('A'), child: const Text('Play')),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 200,
              child: ListView(
                children: [
                  for (final n in ['B', 'C'])
                    Row(
                      children: [
                        Text('Song $n'),
                        TextButton(onPressed: () => taps.add(n), child: const Text('Play')),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      );
      final r = await runSteps(tester, [
        b.tap(b.BistFinder(label: 'Play', inside: 'Song A')),
        b.tap(b.BistFinder(label: 'Play', inside: 'Song C')),
        b.expect(b.BistFinder(label: 'Play', inside: 'Song B'), count: 1),
      ]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
      expect(taps, ['A', 'C']);
    });

    testWidgets('id with match contains / regex: Keys that carry a data id (lab-job-<id>)', (tester) async {
      final taps = <String>[];
      await setUpScreen(
        tester,
        Column(
          children: [
            for (final id in [17, 42]) TextButton(key: ValueKey('lab-job-$id'), onPressed: () => taps.add('$id'), child: Text('Job $id')),
            const Text('other', key: ValueKey('calendar-event-9')),
          ],
        ),
      );
      final r = await runSteps(tester, [
        b.tap(b.BistFinder(id: 'lab-job-', match: TextMatch.contains)),
        b.expect(b.BistFinder(id: r'^lab-job-\d+$', match: TextMatch.regex), count: 2),
        b.expect(b.BistFinder(id: 'event-', match: TextMatch.contains), count: 1),
        b.notExpect(b.BistFinder(id: 'lab-job-'), timeout: 300), // exact: no Key is just "lab-job-"
      ]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
      expect(taps, ['17']);
      final miss = await runSteps(tester, [b.tap(b.BistFinder(id: 'lab-task-', match: TextMatch.contains), timeout: 300)]);
      expect(firstError(miss), contains('id contains "lab-task-"'));
      expect(
        BistSuite.validate(
          jsonDecode('{"schema":4,"type":"suite","id":"x","name":"x","units":[{"type":"case","name":"c","steps":[{"cmd":"tap","id":"(","match":"regex"}]}]}'),
        ).join(),
        contains('id is not a valid regex'),
      );
    });

    testWidgets('toggle: turns a test toggle of the provider; unknown id lists the toggles', (tester) async {
      _provider
        ..withToggles = true
        ..newUi.value = false;
      addTearDown(() => _provider.withToggles = false);
      await setUpScreen(tester, ValueListenableBuilder(valueListenable: _provider.newUi, builder: (_, on, _) => Text(on ? 'New UI' : 'Old UI')));
      final r = await runSteps(tester, [
        b.toggle('new-ui', true),
        b.expect(b.BistFinder(label: 'New UI')),
        b.toggle('new-ui', false),
        b.expect(b.BistFinder(label: 'Old UI')),
      ]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
      expect(log(r, 'step'), contains('toggle new-ui on'));
      final bad = await runSteps(tester, [b.toggle('nope', true)]);
      expect(firstError(bad), 'No toggle "nope" (toggles: new-ui)');
      expect(b.toggle('x', false).toJson(), {'cmd': 'toggle', 'id': 'x', 'on': false});
    });

    testWidgets('snapshot: saves the elements on screen next to the screenshots, password values hidden', (tester) async {
      final pass = TextEditingController(text: 'Secret#123');
      await setUpScreen(
        tester,
        Column(
          children: [
            TextField(
              controller: pass,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
            ElevatedButton(key: const ValueKey('sign-in'), onPressed: () {}, child: const Text('SIGN IN')),
            const Text('Welcome'),
          ],
        ),
      );
      final r = await runSteps(tester, [b.snapshot()]);
      expect(r.status, BistStatus.passed, reason: firstError(r));
      final file = File('${r.cases.single.dir}/snapshot_step_1.txt');
      expect(file.existsSync(), isTrue);
      final text = file.readAsStringSync();
      expect(text, startsWith('# flutter_bist snapshot'));
      expect(text, contains('button "SIGN IN" #sign-in'));
      expect(text, contains('text "Welcome"'));
      expect(text, isNot(contains('Secret#123')));
      expect(log(r, 'step'), contains('snapshot: snapshot_step_1.txt'));
    });
  });

  group('Tests that need a tester', () {
    test('needsTester: manual, confirm / ask in steps, loops or the pre / after of a group', () {
      final manual = BistCase(name: 'm', manual: 'Face ID');
      final confirm = BistCase(name: 'c', steps: [b.confirm('Did it ring?')]);
      final inLoop = BistCase(
        name: 'l',
        steps: [
          b.loop(1, 2, [b.ask('code', 'OTP?')]),
        ],
      );
      final plain = BistCase(name: 'p', steps: [b.wait(1)]);
      final underPre = BistCase(name: 'u', steps: [b.wait(1)]);
      BistSuite(name: 'g', pre: [b.confirm('Ready?')], units: [underPre]);
      BistSuite(name: 'root', units: [manual, confirm, inLoop, plain]);
      expect([manual, confirm, inLoop, plain, underPre].map((u) => u.needsTester), [true, true, true, false, true]);
    });

    testWidgets('skipTester: tests with confirm / ask are skipped, the others run', (tester) async {
      await setUpScreen(tester, const Center(child: Text('Home')));
      Bist.instance.skipTester = true;
      final r = await run(
        tester,
        BistSuite(
          name: 'Mixed',
          units: [
            BistCase(name: 'Asks', steps: [b.confirm('Did it ring?')]),
            BistCase(
              name: 'Plain',
              steps: [b.expect(b.BistFinder(label: 'Home'), timeout: 500)],
            ),
          ],
        ),
      );
      expect(r.cases.map((u) => u.status), [BistStatus.skipped, BistStatus.passed]);
      expect(r.cases.first.error, contains('needs a tester'));
    });

    testWidgets('skipTester: an ask in a test called with runTest counts; the rest of the sequence is skipped too', (tester) async {
      await setUpScreen(tester, const Center(child: Text('Home')));
      Bist.instance.skipTester = true;
      final home = [b.expect(b.BistFinder(label: 'Home'), timeout: 500)];
      final r = await run(
        tester,
        BistSuite(
          name: 'Mixed',
          units: [
            BistCase(id: 'code', name: 'Code', steps: [b.confirm('Typed the code?')]),
            BistSequence(
              name: 'Flow',
              units: [
                BistCase(name: 'Opens', steps: home),
                BistCase(name: 'Logs in', pre: [b.runTest('code')], steps: home),
                BistCase(name: 'After it', steps: home),
              ],
            ),
            BistCase(name: 'Plain', steps: home),
          ],
        ),
      );
      expect(r.cases.map((u) => u.status), [BistStatus.skipped, BistStatus.passed, BistStatus.skipped, BistStatus.skipped, BistStatus.passed]);
      expect(r.cases.elementAt(3).error, contains('"Logs in" before it'));
    });
  });
}

class _SwitchRow extends StatefulWidget {
  const _SwitchRow();

  @override
  State<_SwitchRow> createState() => _SwitchRowState();
}

class _SwitchRowState extends State<_SwitchRow> {
  bool on = false;

  @override
  Widget build(BuildContext context) => ListView(
    children: [SwitchListTile(title: const Text('Notifications'), value: on, onChanged: (v) => setState(() => on = v))],
  );
}

class _Dropdown extends StatefulWidget {
  const _Dropdown();

  @override
  State<_Dropdown> createState() => _DropdownState();
}

class _DropdownState extends State<_Dropdown> {
  String? value;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      DropdownButton<String>(
        key: const ValueKey('color'),
        value: value,
        hint: const Text('Color'),
        items: const [
          DropdownMenuItem(value: 'Red', child: Text('Red')),
          DropdownMenuItem(value: 'Blue', child: Text('Blue')),
        ],
        onChanged: (v) => setState(() => value = v),
      ),
      if (value != null) Text('Picked $value'),
    ],
  );
}

/// Custom button that draws no text – the provider gives its label
/// Like tlt's `Rich`: a RichText subclass
class _Rich extends RichText {
  _Rich(String text)
    : super(
        text: TextSpan(
          text: text,
          style: const TextStyle(color: Colors.black),
        ),
      );
}

/// Stands for an `SvgPicture.asset` (no flutter_svg in the tests)
class _SvgIcon extends StatelessWidget {
  final String assetName;

  const _SvgIcon(this.assetName);

  @override
  Widget build(BuildContext context) => const SizedBox.square(dimension: 24);
}

class _IconOnlyButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _IconOnlyButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(onTap: onTap, child: const Icon(Icons.add, size: 48));
}

class _LogButton extends StatelessWidget {
  final _TestProvider provider;

  const _LogButton(this.provider);

  @override
  Widget build(BuildContext context) => ElevatedButton(
    onPressed: () => provider.log(
      'POST /api/login',
      level: 'success',
      data: {
        'responseBody': jsonEncode({
          'data': {'userId': 42},
        }),
      },
    ),
    child: const Text('Login'),
  );
}

/// Button calling a fake HTTP client that asks the provider's hook, then shows "status body" or the error
class _ApiButton extends StatefulWidget {
  const _ApiButton();

  @override
  State<_ApiButton> createState() => _ApiButtonState();
}

class _ApiButtonState extends State<_ApiButton> {
  String result = '';

  Future<void> load() async {
    final mock = await _provider.hook?.call('GET', Uri.parse('https://example.test/api/orders'));
    setState(
      () => result = switch (mock) {
        BistOffline() => 'No network',
        BistMockResponse(isError: true) => 'E${mock.status}: ${mock.message}',
        BistMockResponse() => '${mock.status} ${mock.body}',
        null => 'real',
      },
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ElevatedButton(onPressed: load, child: const Text('Load')),
      Text(result),
    ],
  );
}
