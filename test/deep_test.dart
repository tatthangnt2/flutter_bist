import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bist/flutter_bist.dart' hide expect;
import 'package:flutter_bist/flutter_bist.dart' as b;
import 'package:flutter_test/flutter_test.dart';

class _Provider extends BistProvider {
  final _tmp = Directory.systemTemp.createTempSync('bist_deep');
  bool production = false;
  @override
  Future<Directory> tempDir() async => _tmp;
  @override
  bool get isProduction => production;
}

/// A form with mistakes on purpose: a name of spaces is accepted, letters as the amount throw, a blank amount says nothing
class _Form extends StatefulWidget {
  const _Form();
  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final name = TextEditingController(), amount = TextEditingController(), note = TextEditingController();
  bool gift = false, urgent = false;
  String? error;

  void save() {
    if (name.text.isEmpty) return setState(() => error = 'Enter the name');
    if (amount.text.isEmpty) return;
    if (int.parse(amount.text) <= 0) return setState(() => error = 'Wrong amount');
    sent.add('${name.text}|${amount.text}|${note.text}|$gift|$urgent');
    Navigator.of(context).pushReplacementNamed('/done');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ListView(
      children: [
        TextField(
          controller: name,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        TextField(
          controller: amount,
          decoration: const InputDecoration(labelText: 'Amount'),
        ),
        TextField(
          controller: note,
          decoration: const InputDecoration(labelText: 'Note'),
        ),
        CheckboxListTile(value: gift, onChanged: (v) => setState(() => gift = v!), title: const Text('Gift')),
        CheckboxListTile(value: urgent, onChanged: (v) => setState(() => urgent = v!), title: const Text('Urgent')),
        if (error != null) Text(error!),
        FilledButton(onPressed: save, child: const Text('SAVE')),
      ],
    ),
  );
}

final sent = <String>[];

void main() {
  var gid = 0;
  late _Provider p;

  setUp(() {
    sent.clear();
    Bist.init(provider: p = _Provider());
    Bist.instance
      ..screenshots = false
      ..deepMax = 40;
    BistTouch.wait = (d) => Future<void>.delayed(d);
  });

  BistCase save(String id, {String name = 'An', String amount = '5', List<BistAction>? then}) => BistCase(
    id: id,
    name: id,
    pre: [b.nav('/form')],
    steps: [
      b.input(name, finder: b.BistFinder(label: 'Name')),
      b.input(amount, finder: b.BistFinder(label: 'Amount')),
      b.tap(b.BistFinder(label: 'SAVE')),
      ...then ?? [b.expect(b.BistFinder(label: 'Saved'))],
    ],
  );

  test('one input changed at a time, blank values already tried are left out, no form from a refusal', () {
    final main = save('main');
    final refused = save(
      'no-name',
      name: '',
      then: [b.expect(b.BistFinder(label: 'Enter the name'))],
    );
    final plan = BistDeepPlan.of([main, refused]);
    final names = [for (final c in plan.cases) c.name];
    expect(names.every((n) => n.startsWith('main – ')), isTrue);
    expect(names, isNot(contains('main – Name: left blank')));
    expect(names, containsAll(['main – Amount: left blank', 'main – Amount: letters instead of a number', 'main – SAVE: tapped twice']));
    expect(plan.dropped, 0);
    final few = BistDeepPlan.of([main], max: 3);
    expect(few.cases, hasLength(3));
    expect(few.dropped, greaterThan(0));
  });

  test('pairs: every pair of values of every two factors is there', () {
    for (final levels in [
      [2],
      [2, 2],
      [2, 3, 2, 2],
      [2, 2, 2, 2, 2, 2, 5],
    ]) {
      final rows = [List.filled(levels.length, 0), ...BistDeepPlan.pairs(levels)];
      for (var i = 0; i < levels.length; i++) {
        for (var j = i + 1; j < levels.length; j++) {
          expect({for (final r in rows) (r[i], r[j])}, hasLength(levels[i] * levels[j]), reason: '$levels: $i, $j');
        }
      }
    }
    expect(BistDeepPlan.pairs([2, 2, 2, 2, 2, 2]).length, lessThan(12), reason: 'far fewer than the 64 combinations');
  });

  /// Runs with the errors of the app kept away from flutter_test, which would fail the test for them
  Future<BistResult> run(WidgetTester tester, List<BistUnit> units, {BistRunMode mode = BistRunMode.deep, List<String>? only}) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [Bist.navigatorObserver],
        initialRoute: '/form',
        onGenerateInitialRoutes: (_) => [
          MaterialPageRoute<void>(
            settings: const RouteSettings(name: '/form'),
            builder: (_) => const _Form(),
          ),
        ],
        routes: {
          '/form': (_) => const _Form(),
          '/done': (_) => const Scaffold(body: Text('Saved')),
        },
      ),
    );
    final s = BistScript(id: 'deep', name: 'Deep ${gid++}', units: units);
    expect(BistScript.validate(s.toRootJson()), isEmpty);
    Bist.instance
      ..clear()
      ..add(s);
    final handler = FlutterError.onError;
    FlutterError.onError = (_) {};
    BistResult? rs;
    try {
      Bist.instance.run(s, mode: mode, only: only?.map((i) => s.findId(i)!)).then((r) => rs = r).ignore();
      final until = DateTime.now().add(const Duration(minutes: 4));
      while (rs == null && DateTime.now().isBefore(until)) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    } finally {
      FlutterError.onError = handler;
    }
    return rs!;
  }

  testWidgets('generated tests: passed when refused or handled, failed on an error of the app, review when a person must judge', (tester) async {
    final r = await run(tester, [save('main')]);
    final by = {for (final c in r.cases) c.unit.name: c};
    for (final c in r.cases) {
      printOnFailure('${c.number} ${c.unit.name}: ${c.status.name} ${c.error ?? ''}');
    }
    expect(by['main']!.status, BistStatus.passed);
    expect(by['main – Name: left blank']!.status, BistStatus.passed);
    expect(by['main – Amount: 0']!.status, BistStatus.passed);
    expect(by['main – Amount: left blank']!.status, BistStatus.review);
    expect(by['main – Amount: left blank']!.error, contains('Nothing happened'));
    expect(by['main – Name: only spaces']!.status, BistStatus.review);
    expect(by['main – Name: only spaces']!.error, contains('accepted'));
    expect(by['main – Amount: letters instead of a number']!.status, BistStatus.failed);
    expect(by['main – Amount: letters instead of a number']!.error, contains('FormatException'));
    expect(by['main – SAVE: tapped twice']!.status, BistStatus.passed);
    // Choices of the screen, each pair of them
    expect({for (final x in sent) x.split('|').skip(3).join('|')}, containsAll(['true|true', 'false|false']));
    expect(r.cases.where((c) => c.status == BistStatus.blocked), isEmpty);
    expect(r.status, BistStatus.failed);
    expect(by['main – Name: left blank']!.number, startsWith('${by['main']!.number}.g'));
    expect(r.toJUnit(), contains('<skipped message="Needs review: '));
  });

  testWidgets('full: no generated test; production: none either, with a warning', (tester) async {
    final full = await run(tester, [save('main')], mode: BistRunMode.full);
    expect(full.cases, hasLength(1));
    p.production = true;
    final r = await run(tester, [save('main')]);
    expect(r.cases, hasLength(1));
    expect(r.warnings.join(), contains('production'));
  });

  testWidgets('limit: says how many were left out; only: forms of these tests', (tester) async {
    Bist.instance.deepMax = 2;
    final r = await run(tester, [save('main'), save('other', name: 'Binh')], only: ['other']);
    final made = r.cases.where((c) => c.unit is BistGeneratedCase).toList();
    expect(made, hasLength(2));
    expect(made.every((c) => c.unit.name.startsWith('other')), isTrue);
    expect(r.warnings.join(), contains('left out'));
  });
}
