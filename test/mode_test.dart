import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bist/flutter_bist.dart' hide expect;
import 'package:flutter_bist/flutter_bist.dart' as b;
import 'package:flutter_test/flutter_test.dart';

class _Provider extends BistProvider {
  final _tmp = Directory.systemTemp.createTempSync('bist_mode');
  @override
  Future<Directory> tempDir() async => _tmp;
}

/// Main scenarios (the branch marked at each point, else the first one) and the quick / full runs
void main() {
  var gid = 0;
  final taps = <String>[];

  setUp(() {
    taps.clear();
    Bist.init(provider: _Provider());
    Bist.instance
      ..screenshots = false
      ..skipTester = false;
    BistTouch.wait = (d) => Future<void>.delayed(d);
  });

  BistCase ok(String id, {List<String>? tags, List<String>? needs, String? manual}) => BistCase(
    id: id,
    name: id,
    tags: tags,
    needs: needs,
    manual: manual,
    steps: [b.tap(b.BistFinder(label: id))],
  );

  BistScript load(List<BistUnit> units) {
    final s = BistScript(id: 'mode', name: 'Mode ${gid++}', units: units);
    expect(BistScript.validate(s.toRootJson()), isEmpty);
    Bist.instance
      ..clear()
      ..add(s);
    return s;
  }

  List<String> mains(BistUnit u) => [for (final m in Bist.instance.mainOf(u)) m.id!];

  Future<BistResult> run(WidgetTester tester, BistUnit u, BistRunMode mode, {List<BistUnit>? only}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Wrap(
            children: [
              for (final t in ['a', 'b', 'c', 'd', 'e', 'f']) TextButton(onPressed: () => taps.add(t), child: Text(t)),
            ],
          ),
        ),
      ),
    );
    BistResult? rs;
    Bist.instance.run(u, mode: mode, only: only).then((r) => rs = r).ignore();
    final until = DateTime.now().add(const Duration(seconds: 30));
    while (rs == null && DateTime.now().isBefore(until)) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    return rs!;
  }

  List<String> unmarked(BistUnit u) => [for (final g in Bist.instance.unmarkedOf(u)) g.id!];

  test('nothing marked: the first branch only, and where it was guessed', () {
    final s = load([
      ok('a'),
      ok('b'),
      BistSuite(id: 's', name: 's', units: [ok('c'), ok('d')]),
      BistSequence(id: 'q', name: 'q', units: [ok('e'), ok('f')]),
    ]);
    expect(mains(s), ['a']);
    expect(unmarked(s), ['mode']);
    expect(mains(s.findId('s')!), ['c'], reason: 'a group run on its own has its own main branch');
    expect(unmarked(s.findId('b')!), isEmpty);
    expect(mains(s.findId('b')!), ['b'], reason: 'one test: itself');
  });

  group('a project: api and components are only there to be called', () {
    BistScript project({List<String>? mark, List<BistUnit>? more}) => load([
      BistSuite(id: 'mode.api', name: 'API', units: [ok('a')]),
      BistSuite(
        id: 'mode.components',
        name: 'Components',
        units: [
          BistSuite(
            id: 'acc',
            name: 'Account',
            units: [ok('b', tags: mark)],
          ),
        ],
      ),
      ...?more,
    ]);
    List<BistUnit> rest() => [
      BistSuite(
        id: 'mode.screens',
        name: 'Screens',
        units: [
          BistCase(
            id: 's1',
            name: 's1',
            steps: [
              b.runTest('acc'),
              b.tap(b.BistFinder(label: 'c')),
            ],
          ),
          ok('d'),
        ],
      ),
      BistSuite(id: 'mode.workflows', name: 'Workflows', units: [ok('e')]),
    ];

    testWidgets('a run of the project covers screens and workflows, runTest still reaches a component', (tester) async {
      final s = project(more: rest());
      final r = await run(tester, s, BistRunMode.full);
      expect(taps, ['b', 'c', 'd', 'e']);
      expect(r.error, isNull);
      expect(r.find(s.findId('a')!), isNull);
      expect(r.status, BistStatus.passed);
    });

    testWidgets('one of them, or its group, runs when it is asked for', (tester) async {
      final s = project(more: rest());
      await run(tester, s.findId('mode.components')!, BistRunMode.full);
      await run(tester, s.findId('a')!, BistRunMode.full);
      expect(taps, ['b', 'a']);
    });

    testWidgets('quick: never one of them, marked or first', (tester) async {
      final s = project(mark: ['main'], more: rest());
      expect(mains(s), ['s1']);
      expect(unmarked(s), ['mode', 'mode.screens']);
      expect(s.findId('b')!.isReused, isTrue);
      expect(s.findId('d')!.isReused, isFalse);
    });

    testWidgets('nothing else in the project: nothing runs, and it says so', (tester) async {
      final r = await run(tester, project(), BistRunMode.full);
      expect(taps, isEmpty);
      expect(r.error, contains('nothing run'));
    });

    testWidgets('BIST box: no ▶ and no long-press for the groups in them, a test keeps it; the dialog counts the others', (tester) async {
      project(more: rest());
      await tester.pumpWidget(const MaterialApp(home: Scaffold(body: BistView())));
      Finder play(String n) => find.byKey(ValueKey('bist-run-$n'));
      await tester.tap(find.byIcon(Icons.chevron_right).first);
      await tester.pumpAndSettle();
      expect(
        [
          for (final n in ['1', '1.1', '1.2', '1.3', '1.4']) play(n).evaluate().length,
        ],
        [1, 0, 0, 1, 1],
      );
      await tester.longPress(find.text('1.2. Components (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Cancel'), findsNothing, reason: 'it only folds open');
      await tester.tap(find.text('1.2.1. Account'));
      await tester.pumpAndSettle();
      expect(play('1.2.1'), findsNothing);
      expect(play('1.2.1.1'), findsOneWidget);
      await tester.tap(play('1'));
      await tester.pumpAndSettle();
      expect(find.textContaining('3 test'), findsOneWidget);
    });
  });

  test('nothing marked: the first branch is a group, its first branch counts', () {
    final s = load([
      BistSuite(
        id: 's',
        name: 's',
        units: [
          BistSuite(id: 't', name: 't', units: [ok('a'), ok('b')]),
          ok('c'),
        ],
      ),
    ]);
    expect(mains(s), ['a']);
    expect(unmarked(s), ['s', 't'], reason: 'the script has one branch: nothing to choose');
  });

  test('a test for a tester is passed over, and so is a group with nothing else', () {
    final one = load([ok('a', manual: 'camera'), ok('b')]);
    expect(mains(one), ['b']);
    expect(unmarked(one), isEmpty);
    expect(
      mains(
        load([
          BistSuite(
            id: 's',
            name: 's',
            units: [ok('a', manual: 'camera')],
          ),
          ok('b'),
        ]),
      ),
      ['b'],
    );
  });

  test('a marked branch leaves out the others, whatever is marked inside them', () {
    final s = load([
      BistSuite(
        id: 's',
        name: 's',
        units: [
          ok('a'),
          ok('b', tags: ['main']),
        ],
      ),
      BistSequence(id: 'q', name: 'q', tags: ['main'], units: [ok('c'), ok('d')]),
    ]);
    expect(mains(s), ['q']);
    expect(unmarked(s), isEmpty);
    expect(mains(s.findId('s')!), ['b']);
    final bist = Bist.instance;
    expect(
      [
        for (final id in ['a', 'b', 'q', 'c']) bist.isMain(s.findId(id)!),
      ],
      [false, false, true, true],
    );
    expect(
      [
        for (final id in ['a', 'b', 'q', 'c']) bist.isMainOfScript(s.findId(id)!),
      ],
      [false, false, true, false],
    );
    expect(bist.isMainOfGroup(s.findId('b')!), isTrue);
  });

  test('no branch marked: the ones with a mark inside', () {
    final s = load([
      ok('a'),
      BistSuite(
        id: 's',
        name: 's',
        units: [
          ok('b'),
          ok('c', tags: ['main']),
        ],
      ),
      BistSuite(
        id: 't',
        name: 't',
        units: [
          ok('d', tags: ['main']),
        ],
      ),
    ]);
    expect(mains(s), ['c', 'd']);
    expect(unmarked(s), isEmpty);
  });

  test('marked by tags: all of them, and nothing else; a marked sequence counts as a whole', () {
    final s = load([
      ok('a'),
      ok('b', tags: ['main']),
      ok('c', tags: ['chinh']),
      BistSequence(id: 'q', name: 'q', tags: ['main'], units: [ok('d'), ok('e')]),
      BistSuite(id: 's', name: 's', units: [ok('f')]),
    ]);
    expect(mains(s), ['b', 'c', 'q']);
    expect(Bist.instance.isMain(s.findId('e')!), isTrue);
    expect(Bist.instance.isMain(s.findId('a')!), isFalse);
  });

  test('chosen by the tester: keeps the first one, listed first, forgotten with null', () async {
    final s = load([ok('a'), ok('b'), ok('c')]);
    await Bist.instance.setMain(s.findId('c')!, true);
    expect(mains(s), ['a', 'c']);
    expect([for (final u in Bist.instance.orderOf(s)) u.id], ['a', 'c', 'b']);
    await Bist.instance.setMain(s.findId('a')!, false);
    expect(mains(s), ['c']);
    await Bist.instance.setMain(s.findId('a')!, null);
    await Bist.instance.setMain(s.findId('c')!, null);
    expect(mains(s), ['a']);
  });

  test('order: marked first, except one that needs another; a sequence keeps its order', () {
    final s = load([
      ok('a'),
      ok('b', tags: ['main'], needs: ['a']),
      ok('c', tags: ['main']),
      BistSequence(
        id: 'q',
        name: 'q',
        units: [
          ok('d'),
          ok('e', tags: ['main']),
        ],
      ),
    ]);
    expect([for (final u in Bist.instance.orderOf(s)) u.id], ['c', 'a', 'b', 'q']);
    expect([for (final u in Bist.instance.orderOf(s.findId('q')! as BistSuite)) u.id], ['d', 'e']);
  });

  testWidgets('quick: the main scenarios and what they need; full: everything, main scenarios first', (tester) async {
    final s = load([
      ok('a'),
      ok('b'),
      ok('c', tags: ['main'], needs: ['b']),
      ok('d', tags: ['main']),
      BistSequence(id: 'q', name: 'q', units: [ok('e'), ok('f')]),
    ]);
    final quick = await run(tester, s, BistRunMode.quick);
    expect(quick.status, BistStatus.passed);
    expect(taps, ['d', 'b', 'c']);
    expect(quick.warnings, isEmpty);
    taps.clear();
    final full = await run(tester, s, BistRunMode.full);
    expect(taps, ['d', 'a', 'b', 'c', 'e', 'f']);
    expect(full.toJUnit(), contains('<property name="mode" value="full"/>'));
    taps.clear();
    final asked = await run(tester, s, BistRunMode.quick, only: [s.findId('q')!]);
    expect(taps, ['e'], reason: 'asked for by itself');
    expect(asked.warnings.single, contains('No main branch marked in "q"'));
    taps.clear();
    final none = await run(tester, s, BistRunMode.quick, only: [s.findId('a')!]);
    expect(none.error, contains('No main scenario'));
    expect(taps, isEmpty);
  });

  testWidgets('quick without a main scenario: nothing runs, the error says so', (tester) async {
    final r = await run(tester, load([ok('a', manual: 'camera')]), BistRunMode.quick);
    expect(r.error, contains('No main scenario'));
    expect(taps, isEmpty);
  });

  test('mode by name', () {
    expect(BistRunMode.of(' Quick '), BistRunMode.quick);
    expect(BistRunMode.of('all'), isNull);
    expect(BistRunMode.of(null), isNull);
  });
}
