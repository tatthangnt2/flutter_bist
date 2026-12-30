import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bist/flutter_bist.dart' hide expect;
import 'package:flutter_bist/flutter_bist.dart' as b;
import 'package:flutter_test/flutter_test.dart';

/// Pausing a run ([Bist.pause], the BIST button while a script runs), going on with it, running from the start
class _Provider extends BistProvider {
  final storage = Directory.systemTemp.createTempSync('bist_pause');

  @override
  Future<Directory> tempDir() async => storage;

  @override
  bool get isReady => true;
}

void main() {
  final provider = _Provider();
  final bist = Bist.instance;
  final taps = <String>[];

  setUp(() async {
    await Bist.init(provider: provider, dartDefine: false);
    bist.clear();
    bist.clearResults();
    taps.clear();
    BistTouch.wait = Future<void>.delayed;
  });

  /// Pumps with real time until [done]
  Future<void> until(WidgetTester tester, bool Function() done, {int seconds = 15}) async {
    final end = DateTime.now().add(Duration(seconds: seconds));
    while (!done()) {
      if (DateTime.now().isAfter(end)) fail('Waited $seconds s');
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  Future<void> forAWhile(WidgetTester tester, int ms) async {
    final end = DateTime.now().add(Duration(milliseconds: ms));
    await until(tester, () => DateTime.now().isAfter(end));
  }

  final late_ = ValueNotifier(false);

  Future<void> show(WidgetTester tester) async {
    late_.value = false;
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [Bist.navigatorObserver],
        builder: (context, child) => BistView.overlay(context, child, enabled: true),
        home: Scaffold(
          body: Column(
            children: [
              const SizedBox(height: 80),
              for (final x in ['A', 'B']) TextButton(onPressed: () => taps.add(x), child: Text(x)),
              ValueListenableBuilder(valueListenable: late_, builder: (_, on, _) => Text(on ? 'Late' : '')),
            ],
          ),
        ),
      ),
    );
  }

  final button = find.byType(FloatingActionButton);
  bool on(String id) => bist.currentCase.value?.id == id;
  bool isOpen() => find.byType(BistView).evaluate().isNotEmpty;

  BistScript script(List<BistAction> second, {List<BistAction> after = const []}) => BistScript(
    id: 'p',
    name: 'Pause',
    units: [
      BistCase(
        id: 'p.1',
        name: 'One',
        steps: [b.tap(b.BistFinder(label: 'A'))],
      ),
      BistCase(
        id: 'p.2',
        name: 'Two',
        steps: [
          ...second,
          b.tap(b.BistFinder(label: 'B')),
        ],
        after: after,
      ),
    ],
  );

  test('nothing runs: pause, resume say false', () async {
    expect(await bist.pause(), isFalse);
    expect(bist.resume(), isFalse);
    expect(bist.isPaused, isFalse);
  });

  testWidgets('the BIST button pauses the run and opens the box; ▶ then Continue goes on from there', (tester) async {
    await show(tester);
    bist.add(script([b.wait(1500)]));
    List<BistResult>? rs;
    bist.runVariants(bist.scripts.single).then((r) => rs = r).ignore();
    await until(tester, () => on('p.2'));
    await tester.tap(button);
    await until(tester, isOpen);
    expect(bist.isPaused, isTrue);
    await forAWhile(tester, 2500);
    expect(taps, ['A'], reason: 'held for longer than the wait of the step');
    expect(rs, isNull);

    await tester.tap(find.byKey(const ValueKey('bist-run-1')));
    await forAWhile(tester, 300);
    expect(find.text('Paused: Pause (1/2)'), findsOneWidget);
    expect(find.byKey(const ValueKey('bist-run')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('bist-resume')));
    await until(tester, () => rs != null);
    expect(isOpen(), isFalse);
    expect(taps, ['A', 'B'], reason: 'test One is not run again');
    expect(rs!.single.status, BistStatus.passed);
    expect(rs!.single.cases.last.duration, lessThan(const Duration(milliseconds: 3300)), reason: 'the pause is not counted');
    expect(bist.isPaused, isFalse);
  });

  testWidgets('Run from the start: ends the paused run, its cleanup runs, then runs everything again', (tester) async {
    await show(tester);
    bist.add(script([b.wait(1500)], after: [b.log('cleaned')]));
    final first = <BistResult>[];
    bist.runVariants(bist.scripts.single).then(first.addAll).ignore();
    await until(tester, () => on('p.2'));
    await tester.tap(button);
    await until(tester, isOpen);
    await tester.tap(find.byKey(const ValueKey('bist-run-1')));
    await forAWhile(tester, 300);
    await tester.tap(find.byKey(const ValueKey('bist-restart')));
    await until(tester, () => bist.results.length == 2 && !bist.isRunning);
    expect(first.single.stopped, isTrue);
    expect([for (final c in first.single.cases) c.status], [BistStatus.passed, BistStatus.skipped]);
    expect(bist.results.first.status, BistStatus.passed);
    expect(taps, ['A', 'A', 'B']);
  });

  testWidgets('Cancel at the foot of the box: ends the paused run, its cleanup runs, nothing runs again', (tester) async {
    await show(tester);
    bist.add(script([b.wait(1500)], after: [b.tap(b.BistFinder(label: 'A'))]));
    List<BistResult>? rs;
    bist.runVariants(bist.scripts.single).then((r) => rs = r).ignore();
    await until(tester, () => on('p.2'));
    await tester.tap(button);
    await until(tester, isOpen);
    expect(find.descendant(of: find.byKey(const ValueKey('bist-paused-bar')), matching: find.text(' (1/2)')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('bist-paused-cancel')));
    await until(tester, () => rs != null && !bist.isRunning);
    expect(isOpen(), isFalse);
    expect(rs!.single.stopped, isTrue);
    expect([for (final c in rs!.single.cases) c.status], [BistStatus.passed, BistStatus.skipped]);
    await forAWhile(tester, 500);
    expect(bist.results, hasLength(1));
    expect(bist.isPaused, isFalse);
    expect(taps, ['A', 'A'], reason: 'the second one is the cleanup: the box was off the screen');
  });

  testWidgets('Continue at the foot of the box goes on; no bar while nothing is paused', (tester) async {
    await show(tester);
    bist.add(script([b.wait(800)]));
    await tester.tap(button);
    await until(tester, isOpen);
    expect(find.byKey(const ValueKey('bist-paused-bar')), findsNothing);
    List<BistResult>? rs;
    bist.runVariants(bist.scripts.single).then((r) => rs = r).ignore();
    await until(tester, () => on('p.2'));
    await tester.tap(button);
    await until(tester, isOpen);
    await tester.tap(find.byKey(const ValueKey('bist-paused-resume')));
    await until(tester, () => rs != null);
    expect(isOpen(), isFalse);
    expect(rs!.single.status, BistStatus.passed);
    expect(taps, ['A', 'B']);
  });

  testWidgets('pausedBar in a box of your own: a long name takes two lines at most, the count stays', (tester) async {
    await show(tester);
    bist.add(
      BistScript(
        id: 'long',
        name: 'A very long name ' * 12,
        units: [
          BistCase(name: 'One', steps: [b.wait(60000)]),
        ],
      ),
    );
    var done = false, closed = 0;
    bist.runVariants(bist.scripts.single).then((_) => done = true).ignore();
    await until(tester, () => bist.currentCase.value != null);
    bist.pause().ignore();
    await until(tester, () => bist.isPaused);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              const Spacer(),
              SizedBox(width: 320, child: BistView.pausedBar(onRun: () => closed++)),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text(' (0/1)'), findsOneWidget);
    expect(tester.getSize(find.textContaining('A very long')).height, lessThan(50));
    await tester.tap(find.byKey(const ValueKey('bist-paused-cancel')));
    await until(tester, () => done);
    expect(closed, 1);
    await forAWhile(tester, 200);
    expect(find.byKey(const ValueKey('bist-paused-bar')), findsNothing);
  });

  testWidgets('paused while a step looks for something: its time stands still, it finds it after Continue', (tester) async {
    await show(tester);
    bist.add(script([b.expect(b.BistFinder(label: 'Late'), timeout: 1500)]));
    List<BistResult>? rs;
    bist.runVariants(bist.scripts.single).then((r) => rs = r).ignore();
    await until(tester, () => on('p.2'));
    await forAWhile(tester, 300);
    bool? held;
    bist.pause().then((v) => held = v).ignore();
    await until(tester, () => held != null);
    expect(held, isTrue);
    await forAWhile(tester, 2500);
    expect(rs, isNull);
    expect(bist.resume(), isTrue);
    await forAWhile(tester, 200);
    late_.value = true;
    await until(tester, () => rs != null);
    expect(rs!.single.status, BistStatus.passed);
  });

  testWidgets('paused while a question waits for the tester: it stays open, its time stands still', (tester) async {
    await show(tester);
    bist.add(script([b.confirm('Do you see it?', timeout: 1500)]));
    List<BistResult>? rs;
    bist.runVariants(bist.scripts.single).then((r) => rs = r).ignore();
    await until(tester, () => find.text('Do you see it?').evaluate().isNotEmpty);
    await tester.tap(button);
    await until(tester, isOpen);
    await forAWhile(tester, 2500);
    expect(rs, isNull);
    expect(bist.resume(), isTrue);
    await until(tester, () => !isOpen());
    await forAWhile(tester, 300);
    await tester.tap(find.text('Yes'));
    await until(tester, () => rs != null);
    expect(rs!.single.status, BistStatus.passed);
    expect(taps, ['A', 'B']);
  });

  testWidgets('paused, then stopped: the run ends', (tester) async {
    await show(tester);
    bist.add(script([b.wait(60000)]));
    List<BistResult>? rs;
    bist.runVariants(bist.scripts.single).then((r) => rs = r).ignore();
    await until(tester, () => on('p.2'));
    bist.pause().ignore();
    await until(tester, () => bist.isPaused);
    await forAWhile(tester, 200);
    expect(bist.stop(), isTrue);
    expect(bist.isPaused, isFalse);
    await until(tester, () => rs != null);
    expect(rs!.single.stopped, isTrue);
  });

  testWidgets('a script taps what is under the BIST button; it does not pause', (tester) async {
    var under = 0;
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [Bist.navigatorObserver],
        builder: (context, child) => BistView.overlay(context, child, enabled: true),
        home: Scaffold(
          body: SizedBox.expand(
            child: TextButton(
              onPressed: () => under++,
              child: const Align(alignment: Alignment(.9, .05), child: Text('Under')),
            ),
          ),
        ),
      ),
    );
    final spot = tester.getCenter(button);
    expect(tester.getRect(find.byType(TextButton)).contains(spot), isTrue);
    bool? done;
    BistTouch.tap(tester.element(find.text('Under'))).then((e) => done = e == null).ignore();
    await until(tester, () => done != null);
    expect(done, isTrue);
    expect(under, 1);
    expect(isOpen(), isFalse);
  });
}
