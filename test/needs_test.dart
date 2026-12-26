import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bist/flutter_bist.dart' hide expect;
import 'package:flutter_bist/flutter_bist.dart' as b;
import 'package:flutter_test/flutter_test.dart';

class _Provider extends BistProvider {
  final _tmp = Directory.systemTemp.createTempSync('bist_needs');
  @override
  Future<Directory> tempDir() async => _tmp;
}

/// `needs`: a unit that relies on an earlier one ("approve" needs "send")
void main() {
  var gid = 0;
  final p = _Provider();
  final taps = <String>[];

  setUp(() {
    taps.clear();
    Bist.init(provider: p);
    Bist.instance
      ..screenshots = false
      ..skipTester = false;
    BistTouch.wait = (d) => Future<void>.delayed(d);
  });

  BistCase ok(String id, {List<String>? needs, List<BistAction>? pre}) => BistCase(
    id: id,
    name: id,
    needs: needs,
    pre: pre,
    steps: [b.tap(b.BistFinder(label: id))],
  );
  BistCase bad(String id, {List<String>? needs}) => BistCase(
    id: id,
    name: id,
    needs: needs,
    steps: [b.expect(b.BistFinder(label: 'nowhere'), timeout: 100)],
  );

  /// Runs [only] (default: everything) on a screen with a button per letter
  Future<BistResult> run(WidgetTester tester, List<BistUnit> units, {String? only, List<String>? ids}) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [Bist.navigatorObserver],
        home: Scaffold(
          body: Wrap(
            children: [
              for (final t in ['a', 'b', 'c', 'd', 'e', 'x', 'pre', 'after']) TextButton(onPressed: () => taps.add(t), child: Text(t)),
            ],
          ),
        ),
      ),
    );
    final s = BistScript(id: 'needs', name: 'Needs ${gid++}', units: units);
    expect(BistScript.validate(s.toRootJson()), isEmpty);
    Bist.instance
      ..clear()
      ..add(s);
    BistResult? rs;
    Bist.instance.run(only == null ? s : s.findId(only)!, only: ids?.map((i) => s.findId(i)!)).then((r) => rs = r).ignore();
    final until = DateTime.now().add(const Duration(seconds: 30));
    while (rs == null && DateTime.now().isBefore(until)) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    return rs!;
  }

  Map<String, BistStatus> statuses(BistResult r) => {
    for (final c in r.cases)
      if (c.status != BistStatus.none) c.unit.id!: c.status,
  };

  testWidgets('what it needs failed: Blocked, not one more failure; the others still run', (tester) async {
    final r = await run(tester, [
      bad('a'),
      ok('b', needs: ['a']),
      ok('c', needs: ['b']),
      ok('d'),
    ]);
    expect(statuses(r), {'a': BistStatus.failed, 'b': BistStatus.blocked, 'c': BistStatus.blocked, 'd': BistStatus.passed});
    expect(r.cases.firstWhere((c) => c.unit.id == 'b').error, 'Blocked: needs "a", which did not pass');
    expect(r.status, BistStatus.failed);
    expect(taps, ['d']);
  });

  testWidgets('what it needs was left to a tester or skipped: Blocked', (tester) async {
    Bist.instance.skipTester = true;
    final r = await run(tester, [
      BistCase(id: 'a', name: 'a', manual: 'a code on paper'),
      BistCase(id: 'b', name: 'b', steps: [b.confirm('Is it right?')]),
      ok('c', needs: ['a']),
      ok('d', needs: ['b']),
      ok('e'),
    ]);
    expect(statuses(r), {'a': BistStatus.manual, 'b': BistStatus.skipped, 'c': BistStatus.blocked, 'd': BistStatus.blocked, 'e': BistStatus.passed});
  });

  testWidgets('a needed group: every test in it must pass', (tester) async {
    final r = await run(tester, [
      BistSuite(id: 'g', name: 'g', units: [ok('a'), bad('b')]),
      BistSuite(id: 'h', name: 'h', needs: ['g'], units: [ok('c'), ok('d')]),
      ok('e', needs: ['a']),
    ]);
    expect(statuses(r), {'a': BistStatus.passed, 'b': BistStatus.failed, 'c': BistStatus.blocked, 'd': BistStatus.blocked, 'e': BistStatus.passed});
  });

  testWidgets('a blocked test does not run the pre / after of its group', (tester) async {
    await run(tester, [
      bad('a'),
      BistSuite(
        name: 'g',
        pre: [b.tap(b.BistFinder(label: 'pre'))],
        after: [b.tap(b.BistFinder(label: 'after'))],
        units: [
          ok('b', needs: ['a']),
          ok('c'),
        ],
      ),
    ]);
    expect(taps, ['pre', 'c', 'after']);
  });

  testWidgets('run alone: what it needs first, in order, once, nothing else', (tester) async {
    final r = await run(tester, [
      ok('a'),
      ok('x'),
      ok('b', needs: ['a']),
      ok('c', needs: ['a']),
      BistSuite(
        name: 'g',
        units: [
          ok('e'),
          ok('d', needs: ['c', 'b']),
        ],
      ),
    ], only: 'd');
    expect(taps, ['a', 'b', 'c', 'd']);
    expect(statuses(r).values.toSet(), {BistStatus.passed});
    expect(r.status, BistStatus.passed);
  });

  testWidgets('run alone in a sequence: the items before it and what they need; pre / after once', (tester) async {
    await run(tester, [
      ok('a'),
      BistSequence(
        name: 's',
        pre: [b.tap(b.BistFinder(label: 'pre'))],
        after: [b.tap(b.BistFinder(label: 'after'))],
        units: [
          ok('b', needs: ['a']),
          ok('c'),
          ok('d', needs: ['b']),
          ok('e'),
        ],
      ),
    ], only: 'd');
    expect(taps, ['a', 'pre', 'b', 'c', 'd', 'after']);
  });

  testWidgets('several tests in one run: what they need runs once', (tester) async {
    final r = await run(
      tester,
      [
        ok('a'),
        ok('b', needs: ['a']),
        ok('x'),
        BistSequence(
          name: 's',
          units: [
            ok('c', needs: ['a']),
            ok('d'),
            ok('e'),
          ],
        ),
      ],
      ids: ['d', 'b'],
    );
    expect(taps, ['a', 'b', 'c', 'd']);
    expect(statuses(r).keys, ['a', 'b', 'c', 'd']);
    expect(r.progress, 1);
  });

  testWidgets('run a group alone: what the group and the tests in it need', (tester) async {
    await run(tester, [
      ok('a'),
      ok('b'),
      ok('x'),
      BistSuite(
        id: 'g',
        name: 'g',
        needs: ['a'],
        units: [
          ok('c'),
          ok('d', needs: ['b']),
        ],
      ),
    ], only: 'g');
    expect(taps, ['a', 'b', 'c', 'd']);
  });

  testWidgets('run alone, what it needs fails: Blocked', (tester) async {
    final r = await run(tester, [
      bad('a'),
      ok('b', needs: ['a']),
    ], only: 'b');
    expect(statuses(r), {'a': BistStatus.failed, 'b': BistStatus.blocked});
  });

  testWidgets('runTest of a test whose need has not passed: a clear error', (tester) async {
    final r = await run(tester, [
      ok('a'),
      ok('b', needs: ['a']),
      BistCase(id: 'c', name: 'c', steps: [b.runTest('b')]),
    ], only: 'c');
    expect(r.cases.firstWhere((c) => c.unit.id == 'c').error, contains('"b" needs "a", which has not passed in this run'));
    expect(taps, isEmpty);
  });

  group('format', () {
    Map<String, Object?> c(String id, [Object? needs]) => {
      'type': 'case',
      'id': id,
      'name': id,
      'needs': ?needs,
      'steps': [
        {'cmd': 'back'},
      ],
    };
    Map<String, Object?> script(List<Object?> units, {List<Object?>? after}) => {
      'bist': '1.1',
      'type': 'script',
      'id': 's',
      'name': 'S',
      'units': units,
      'after': ?after,
    };

    test('read and written back; 1.1 only when used', () {
      final json = script([
        c('a'),
        c('b', ['a']),
      ]);
      final s = BistScript.fromJson(json);
      expect(s.warnings, isEmpty);
      expect(s.findId('b')!.needs, ['a']);
      expect(s.toRootJson(), json);
      expect(BistScript.fromJson(script([c('a')])).toRootJson()['bist'], '1.0');
      expect(migrateScriptJson({...json, 'bist': '1.0'})['bist'], '1.1');
    });

    test('an id that is missing, later, the unit itself or its group is an error', () {
      String error(List<Object?> units) => BistScript.validate(script(units)).single;
      expect(
        error([
          c('a', ['z']),
        ]),
        '1 "a": needs "z": no unit with this id in the script',
      );
      expect(
        error([
          c('a', ['b']),
          c('b'),
        ]),
        '1 "a": needs "b": must be a unit placed before this one in units',
      );
      expect(
        error([
          c('a', ['a']),
        ]),
        '1 "a": needs "a": a unit can not need itself',
      );
      expect(
        error([
          {
            'type': 'suite',
            'id': 'g',
            'name': 'g',
            'units': [
              c('a', ['g']),
            ],
          },
        ]),
        '1.1 "a": needs "g": the group it is in',
      );
      expect(error([c('a', 'b')]), contains('needs must be a list of ids'));
      expect(
        BistScript.validate(
          script(
            [c('a')],
            after: [
              c('z', ['a']),
            ],
          ),
        ).single,
        'after1 "z": needs only works in units, not in the pre / after of the script',
      );
    });
  });
}
