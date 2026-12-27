import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bist/flutter_bist.dart' hide expect;
import 'package:flutter_bist/flutter_bist.dart' as b;
import 'package:flutter_test/flutter_test.dart';

import '../bin/migrate.dart' show migrateFile;

/// BistScript (schema 5): data merged script → suite → case, run settings, pre / after units, appIds, the old format
class _Provider extends BistProvider {
  final _tmp = Directory.systemTemp.createTempSync('bist_script');
  String? package = 'vn.demo.app';
  String? version = '1.2.0+15';

  @override
  Future<Directory> tempDir() async => _tmp;

  @override
  Future<Directory> storageDir() async => Directory('${_tmp.path}/storage');

  @override
  String? get appPackage => package;

  @override
  String? get appVersion => version;

  @override
  String get platform => 'android';

  @override
  String? testData(String group, String field) => group == 'Admin' && field == 'password' ? 'Secret#123' : null;
}

final _provider = _Provider();

void main() {
  var gid = 0;

  setUp(() async {
    await Bist.init(provider: _provider, dartDefine: false);
    _provider
      ..package = 'vn.demo.app'
      ..version = '1.2.0+15';
    Bist.instance
      ..clear()
      ..clearResults()
      ..lastSettings.clear()
      ..screenshots = false;
    BistTouch.wait = (d) => Future<void>.delayed(d);
  });

  Future<void> screen(WidgetTester tester, [Widget? body]) => tester.pumpWidget(
    MaterialApp(
      navigatorObservers: [Bist.navigatorObserver],
      home: Scaffold(body: body ?? const Center(child: Text('Home'))),
    ),
  );

  Future<BistResult> run(WidgetTester tester, BistUnit c, {Map<String, Object?>? settings}) async {
    BistResult? rs;
    Bist.instance.run(c, settings: settings).then((r) => rs = r).ignore();
    final until = DateTime.now().add(const Duration(seconds: 20));
    while (rs == null && DateTime.now().isBefore(until)) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(rs, isNotNull, reason: 'the runner did not finish');
    return rs!;
  }

  /// Lines of `step.log` of the test [number] in [r]
  String stepLog(BistResult r, String number) => File('${r.cases.firstWhere((c) => c.number.endsWith(number)).dir}/step.log').readAsStringSync();

  group('data', () {
    testWidgets('merged script → suite → case, the nearest wins; settings win over all; {{data.a.b}} reads inside', (tester) async {
      await screen(tester);
      final c = BistCase(
        name: 'Case',
        data: {'who': 'case'},
        steps: [
          b.log('{{data.who}}|{{data.city}}|{{data.account}}|{{data.user.name}}|{{data.list.1}}'),
          b.expect(b.BistFinder(label: 'Home')),
        ],
      );
      final s = BistScript(
        id: 's${gid++}',
        name: 'Data',
        data: {
          'who': 'script',
          'city': 'Hue',
          'user': {'name': 'An'},
          'list': [1, 2],
        },
        settings: [
          BistSetting.choice('account', 'Account', ['test', 'review'], 'test'),
        ],
        units: [
          BistSuite(name: 'Suite', data: {'who': 'suite', 'city': 'Hanoi'}, units: [c]),
        ],
      );
      Bist.instance.add(s);
      expect(c.effectiveData, {
        'who': 'case',
        'city': 'Hanoi',
        'user': {'name': 'An'},
        'list': [1, 2],
      });
      final r = await run(tester, c, settings: {'account': 'review'});
      expect(r.status, BistStatus.passed, reason: r.cases.map((x) => x.error).join());
      expect(stepLog(r, '1.1'), contains('→ case|Hanoi|review|An|2'));
    });

    testWidgets('the same id in two scripts: runTest takes the one of its own script, else the first that has it', (tester) async {
      await screen(tester);
      BistScript script(String name, {bool login = true}) => BistScript(
        id: 's${gid++}',
        name: name,
        units: [
          if (login) BistCase(id: 'same.login', name: 'Login', steps: [b.log('login of $name')]),
          BistCase(name: 'Main', steps: [b.runTest('same.login')]),
        ],
      );
      final scripts = [script('first'), script('second'), script('third', login: false)];
      scripts.forEach(Bist.instance.add);
      for (final (i, from) in const [(0, 'first'), (1, 'second'), (2, 'first')]) {
        final r = await run(tester, scripts[i].units.last);
        expect(r.status, BistStatus.passed, reason: r.cases.map((x) => x.error).join());
        expect(stepLog(r, i == 2 ? '1' : '2'), contains('login of $from'));
      }
    });

    testWidgets('PR 14: runTest picks the case by a run setting (login.{{data.account}}); no case → the id after replacing', (tester) async {
      await screen(tester);
      final main = BistCase(
        id: 'main',
        name: 'Main',
        steps: [
          b.runTest('login.{{data.account}}'),
          b.expect(b.BistFinder(label: 'Home')),
        ],
      );
      final missing = BistCase(id: 'missing', name: 'Missing', data: {'who': 'nobody'}, steps: [b.runTest('login.{{data.who}}')]);
      final s = BistScript(
        id: 's${gid++}',
        name: 'Accounts',
        settings: [
          BistSetting.choice('account', 'Account', ['test', 'review'], 'test'),
        ],
        units: [
          BistSuite(
            name: 'Login',
            units: [
              BistCase(id: 'login.test', name: 'As test', steps: [b.log('logged in as test')]),
              BistCase(id: 'login.review', name: 'As review', steps: [b.log('logged in as review')]),
            ],
          ),
          main,
          missing,
        ],
      );
      Bist.instance.add(s);
      var r = await run(tester, main, settings: {'account': 'review'});
      expect(r.status, BistStatus.passed, reason: r.cases.map((x) => x.error).join());
      var log = stepLog(r, '2');
      expect(log, contains('runTest login.review'));
      expect(log, contains('logged in as review'));
      expect(log, isNot(contains('{{data.account}}')));

      r = await run(tester, main); // default: test
      expect(stepLog(r, '2'), contains('logged in as test'));

      r = await run(tester, missing);
      expect(r.cases.single.error, contains('No test: "login.nobody" (from "login.{{data.who}}")'));
    });

    testWidgets('PR 14: logs show steps with their values ({{data.…}} replaced), tc() values hidden as ••••', (tester) async {
      String? typed;
      await screen(
        tester,
        Column(
          children: [
            TextButton(key: const ValueKey('text-size-xlarge'), onPressed: () {}, child: const Text('XL')),
            TextField(key: const ValueKey('pw'), onChanged: (v) => typed = v),
          ],
        ),
      );
      final c = BistCase(
        name: 'Values',
        data: {'coChu': 'xlarge'},
        steps: [
          b.tap(b.BistFinder(id: 'text-size-{{data.coChu}}'), note: 'size {{data.coChu}}'),
          b.input(tc('Admin', 'password'), finder: b.BistFinder(id: 'pw')),
          b.expect(b.BistFinder(label: 'Secret#123 is not here'), timeout: 300),
        ],
      );
      Bist.instance.add(BistScript(id: 's${gid++}', name: 'Log', units: [c]));
      final r = await run(tester, c);
      expect(typed, 'Secret#123', reason: 'the app gets the real value');
      final log = stepLog(r, '1');
      expect(log, contains('tap id "text-size-xlarge"'));
      expect(log, contains('note: size xlarge'));
      expect(log, contains('input = "••••" id "pw"'));
      expect(log, isNot(contains('{{data.coChu}}')));
      expect(log, isNot(contains('Secret#123')));
      expect(r.cases.single.error, isNot(contains('Secret#123')));
      expect(r.cases.single.error, contains('••••'));
    });

    test('dataValue(), validation of keys, secret-looking keys warn', () {
      expect(dataValue('customer'), '{{data.customer}}');
      expect(kTestValuePattern.hasMatch('{{data.user.name}}'), true);
      final bad = BistScript.validate({
        'bist': kBistFormat,
        'type': 'script',
        'id': 'x',
        'name': 'x',
        'data': {'a b': 1},
        'units': [
          {
            'type': 'case',
            'name': 'c',
            'data': 3,
            'steps': [
              {'cmd': 'log', 'message': 'm'},
            ],
          },
        ],
      });
      expect(bad.join('\n'), allOf(contains('data key "a b"'), contains('data must be an object')));
      expect(
        formatWarnings({
          'type': 'script',
          'name': 'x',
          'data': {'password': 'x'},
          'units': [],
        }).single,
        contains('looks secret'),
      );
    });
  });

  group('settings', () {
    BistScript script() => BistScript(
      id: 's${gid++}',
      name: 'Settings',
      data: {'account': 'from data'},
      settings: [
        BistSetting.choice('account', 'Account', ['test', 'review'], 'test'),
        BistSetting.toggle('slow', 'Slow', false),
        BistSetting.text('customer', 'Customer', 'BIST shop'),
      ],
      units: [
        BistCase(name: 'Shows', steps: [b.log('{{data.account}}/{{data.slow}}/{{data.customer}}')]),
      ],
    );

    testWidgets('defaults without values, the values given (MCP, the popup) over them; wrong ones stop the run', (tester) async {
      await screen(tester);
      final s = script();
      Bist.instance.add(s);
      expect(Bist.instance.settingsFor(s).$1, {'account': 'test', 'slow': false, 'customer': 'BIST shop'});
      var r = await run(tester, s);
      expect(stepLog(r, '1'), contains('→ test/false/BIST shop'), reason: 'settings win over data with the same key');
      r = await run(tester, s, settings: {'account': 'review', 'slow': 'true'});
      expect(stepLog(r, '1'), contains('→ review/true/BIST shop'));
      r = await run(tester, s, settings: {'account': 'prod', 'nope': 1});
      expect(r.cases.every((c) => c.status == BistStatus.none), true, reason: 'nothing run');
      expect(r.error, allOf(contains('must be one of test, review'), contains('no setting "nope"')));
    });

    test('JSON round trip and checks', () {
      final s = script();
      final back = BistScript.decode(s.encode());
      expect(back.toRootJson(), s.toRootJson());
      expect(back.settings[1].type, BistSettingType.boolean);
      final json = s.toRootJson();
      (json['settings']! as List).add({
        'id': 'account',
        'label': '',
        'type': 'choice',
        'options': ['a'],
        'default': 'b',
      });
      final e = BistScript.validate(json).join('\n');
      expect(e, allOf(contains('"account" is duplicated'), contains('label is required'), contains('default must be one of the options')));
    });

    testWidgets('popup: long-press opens the run dialog with the settings; the values chosen are used and remembered', (tester) async {
      final s = script();
      Bist.instance.add(s);
      await tester.pumpWidget(
        MaterialApp(
          navigatorObservers: [Bist.navigatorObserver],
          home: const Scaffold(body: BistView()),
        ),
      );
      await tester.longPress(find.textContaining('1. Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Run settings'), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, 'test'), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, 'review'));
      await tester.tap(find.text('Slow'));
      await tester.enterText(find.byKey(const ValueKey('bist-setting-customer')), 'Shop 2');
      await tester.pump();
      await tester.tap(find.text('Run'));
      final until = DateTime.now().add(const Duration(seconds: 20));
      while ((Bist.instance.results.isEmpty || !Bist.instance.results.first.done) && DateTime.now().isBefore(until)) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(stepLog(Bist.instance.results.first, '1'), contains('→ review/true/Shop 2'));
      expect(Bist.instance.lastSettings[s.id], {'account': 'review', 'slow': true, 'customer': 'Shop 2'});
    });

    Future<void> waitDone(WidgetTester tester, int runs) async {
      final until = DateTime.now().add(const Duration(seconds: 20));
      while ((Bist.instance.results.length < runs || Bist.instance.results.any((r) => !r.done)) && DateTime.now().isBefore(until)) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    testWidgets('popup first: ▶ Run all, ▶ of a row and a tap on a test open it; Cancel runs nothing, Run runs', (tester) async {
      final s = script();
      final plain = BistScript(
        id: 's${gid++}',
        name: 'Plain',
        units: [
          BistCase(name: 'Only', steps: [b.log('plain')]),
        ],
      );
      Bist.instance
        ..add(s)
        ..add(plain);
      await tester.pumpWidget(
        MaterialApp(
          navigatorObservers: [Bist.navigatorObserver],
          home: const Scaffold(body: BistView()),
        ),
      );

      // ▶ in the Scripts title: every script, the settings of the one that has them
      await tester.tap(find.byTooltip('Run all'));
      await tester.pumpAndSettle();
      expect(find.text('Run all'), findsWidgets);
      expect(find.text('2 scripts'), findsOneWidget);
      expect(find.text('Run settings – Settings'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(Bist.instance.results, isEmpty, reason: 'Cancel runs nothing');

      // ▶ of a script without settings: only its info and Run
      await tester.tap(find.byKey(const ValueKey('bist-run-2')));
      await tester.pumpAndSettle();
      expect(find.text('2. Plain'), findsWidgets);
      expect(find.textContaining('Run settings'), findsNothing);
      expect(Bist.instance.results, isEmpty, reason: 'the popup only');
      await tester.tap(find.byKey(const ValueKey('bist-run')));
      await waitDone(tester, 1);
      expect(Bist.instance.results.single.cases.single.status, BistStatus.passed);

      // a tap on a test opens its popup, with the settings of its script
      await tester.tap(find.byIcon(Icons.chevron_right).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('1.1. Shows'));
      await tester.pumpAndSettle();
      expect(find.text('Run settings'), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, 'review'));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('bist-run')));
      await waitDone(tester, 2);
      expect(stepLog(Bist.instance.results.first, '1.1'), contains('→ review/false/BIST shop'));

      // Run all now runs both, each with the settings chosen last
      await tester.tap(find.byTooltip('Run all'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(ChoiceChip, 'review'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('bist-run')));
      await waitDone(tester, 4);
      expect(Bist.instance.results.length, 4);
    });

    testWidgets('chips use the BIST theme (light blue), also in a dark purple app', (tester) async {
      Bist.instance.add(script());
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(colorSchemeSeed: Colors.deepPurple, brightness: Brightness.dark),
          navigatorObservers: [Bist.navigatorObserver],
          home: const Scaffold(body: BistView()),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('bist-run-1')));
      await tester.pumpAndSettle();
      final t = Theme.of(tester.element(find.widgetWithText(ChoiceChip, 'test')));
      expect(t.chipTheme.selectedColor, const Color(0xFFE3EDFF));
      expect(t.colorScheme.secondaryContainer, const Color(0xFFE3EDFF));
      expect(t.colorScheme.primary, Colors.blueAccent);
      expect(t.brightness, Brightness.light);
    });
  });

  group('pre / after units', () {
    testWidgets('pre once before the units, after once after them; running one test runs them too', (tester) async {
      await screen(tester);
      final s = BistScript(
        id: 's${gid++}',
        name: 'Setup',
        pre: [
          BistCase(id: 'login.main', name: 'Log in', steps: [b.log('login')]),
        ],
        after: [
          BistCase(name: 'Log out', steps: [b.log('logout')]),
        ],
        units: [
          BistCase(
            name: 'A',
            steps: [b.expect(b.BistFinder(label: 'Home'))],
          ),
          BistCase(name: 'B', steps: [b.runTest('login.main')]),
        ],
      );
      Bist.instance.add(s);
      expect(s.preUnits.single.number, 'pre1');
      expect(Bist.instance.numberOf(s.afterUnits.single), '1.after1');
      expect(Bist.instance.find('1.pre1'), same(s.preUnits.single));
      expect(Bist.instance.find('login.main'), same(s.preUnits.single), reason: 'runTest finds a pre unit by id');
      expect(s.cases.map((c) => c.name), ['A', 'B'], reason: 'cases: the tests, not the setup units');
      var r = await run(tester, s);
      expect(r.status, BistStatus.passed);
      expect(r.cases.map((c) => '${c.number} ${c.status.name}'), ['1.pre1 passed', '1.1 passed', '1.2 passed', '1.after1 passed']);
      r = await run(tester, s.units[1]);
      expect(r.cases.where((c) => c.status != BistStatus.none).map((c) => c.number), ['1.pre1', '1.2', '1.after1']);
      // A setup unit alone: only it
      r = await run(tester, s.afterUnits.single);
      expect(r.cases.where((c) => c.status != BistStatus.none).map((c) => c.number), ['1.after1']);
    });

    testWidgets('a failing pre unit: the units are Blocked (not failures), after still runs', (tester) async {
      await screen(tester);
      final s = BistScript(
        id: 's${gid++}',
        name: 'Blocked',
        pre: [
          BistCase(
            name: 'Log in',
            steps: [b.expect(b.BistFinder(label: 'Login screen'), timeout: 200)],
          ),
        ],
        after: [
          BistCase(name: 'Clean up', steps: [b.log('clean')]),
        ],
        units: [
          BistCase(
            name: 'A',
            steps: [b.expect(b.BistFinder(label: 'Home'))],
          ),
          BistSuite(
            name: 'S',
            units: [
              BistCase(
                name: 'B',
                steps: [b.expect(b.BistFinder(label: 'Home'))],
              ),
            ],
          ),
        ],
      );
      Bist.instance.add(s);
      final r = await run(tester, s);
      expect(r.cases.map((c) => '${c.number} ${c.status.name}'), ['1.pre1 failed', '1.1 blocked', '1.2.1 blocked', '1.after1 passed']);
      expect(r.cases.firstWhere((c) => c.number == '1.1').error, contains('Blocked: pre "Log in" failed'));
      expect(BistStatus.blocked.isFailure, false);
      expect(r.find(s.units[1])!.status, BistStatus.blocked);
      expect(r.status, BistStatus.failed, reason: 'the pre unit failed');
      expect(r.toJUnit(), contains('<skipped message="Blocked"/>'));
    });

    test('the pre / after of a script are units, not actions', () {
      final e = BistScript.validate({
        'bist': kBistFormat,
        'type': 'script',
        'id': 'x',
        'name': 'x',
        'pre': [
          {'cmd': 'nav', 'path': '/'},
        ],
        'units': [
          {
            'type': 'case',
            'name': 'c',
            'minVersion': '1.0.0',
            'steps': [
              {'cmd': 'log', 'message': 'm'},
            ],
          },
        ],
      }).join('\n');
      expect(e, allOf(contains('pre[1] is an action'), contains('minVersion was removed')));
    });
  });

  group('appIds', () {
    BistScript forApp(String key, [String version = '1.2.0']) => BistScript(
      id: 's${gid++}',
      name: 'App',
      appIds: {key: version},
      units: [
        BistCase(
          name: 'A',
          steps: [b.expect(b.BistFinder(label: 'Home'))],
        ),
      ],
    );

    testWidgets('another app: the whole script is Not applicable; another version: a warning only', (tester) async {
      await screen(tester);
      expect(Bist.instance.appId, 'android:vn.demo.app');
      final other = forApp('ios:vn.demo.app');
      Bist.instance.add(other);
      var r = await run(tester, other);
      expect(r.cases.single.status, BistStatus.notApplicable);
      expect(r.cases.single.error, contains('Not for this app (android:vn.demo.app)'));
      final old = forApp('android:vn.demo.app', '1.1.0');
      Bist.instance.add(old);
      r = await run(tester, old);
      expect(r.cases.single.status, BistStatus.passed);
      expect(r.warnings.single, 'written for version 1.1.0, the app is 1.2.0+15');
      expect(Bist.instance.checkScripts().join('\n'), allOf(contains('Not for this app'), contains('written for version 1.1.0')));
      // The app does not tell its package: every script runs
      _provider.package = null;
      expect(Bist.instance.notForApp(other), isNull);
    });

    test('a URL / pasted script for another app is refused with the reason', () async {
      final json = forApp('ios:vn.other').encode();
      final err = await Bist.instance.addSource(name: 'Other', json: json);
      expect(err, contains('Not for this app (android:vn.demo.app): the scripts are for ios:vn.other'));
      expect(await Bist.instance.addSource(name: 'Mine', json: forApp('android:vn.demo.app').encode()), isNull);
    });

    test('appIds keys are <platform>:<package>, dates are dates', () {
      final e = BistScript.validate({
        'bist': kBistFormat,
        'type': 'script',
        'id': 'x',
        'name': 'x',
        'appIds': {'vn.demo.app': '1.0.0', 'android:a': 1},
        'publishDate': 'yesterday',
        'units': [
          {
            'type': 'case',
            'name': 'c',
            'steps': [
              {'cmd': 'log', 'message': 'm'},
            ],
          },
        ],
      }).join('\n');
      expect(
        e,
        allOf(contains('"vn.demo.app" must be <platform>:<package>'), contains('"android:a" must be the version name'), contains('publishDate must be a date')),
      );
    });
  });

  group('old format (schema 4, root BistSuite)', () {
    Map<String, Object?> oldJson({bool withPre = false}) => {
      'schema': 4,
      'type': 'suite',
      'id': 'old',
      'name': 'Old',
      'locale': 'en',
      'minVersion': '1.0.0',
      if (withPre)
        'pre': [
          {'cmd': 'log', 'message': 'each'},
        ],
      'units': [
        {
          'type': 'case',
          'id': 'old.a',
          'name': 'A',
          'maxVersion': '9.0.0',
          'steps': [
            {'cmd': 'expect', 'label': 'Home'},
          ],
        },
      ],
    };

    testWidgets('still read: a script with the same tree, minVersion / maxVersion ignored with warnings', (tester) async {
      await screen(tester);
      final s = BistScript.fromJson(oldJson());
      expect(s.oldFormat, true);
      expect(s.locale, 'en');
      expect(s.units.single.number, '1');
      expect(s.warnings, [contains('old format (root BistSuite, schema 4)'), contains('minVersion ignored'), contains('maxVersion ignored')]);
      expect(s.toRootJson()['type'], 'script');
      expect(s.toRootJson().toString(), isNot(contains('Version')));
      Bist.instance.add(s);
      final r = await run(tester, s);
      expect(r.status, BistStatus.passed);
      expect(r.warnings, contains(contains('old format')));
      expect(Bist.instance.checkScripts().join('\n'), contains('old: old format'));
      // Through the same loader as URL / pasted sources
      expect(Bist.parseScripts(jsonEncode([oldJson(), s.toRootJson()])).map((x) => x.oldFormat), [true, false]);
    });

    testWidgets('a root with pre / after actions becomes the one unit of the script (they still run around each child)', (tester) async {
      await screen(tester);
      final s = BistScript.fromJson(oldJson(withPre: true));
      final inner = s.units.single as BistSuite;
      expect(inner.id, isNull, reason: 'the id moves to the script');
      expect(inner.pre.single.cmd, 'log');
      expect(Bist.instance.find('old.a'), isNull);
      Bist.instance.add(s);
      expect(Bist.instance.numberOf(Bist.instance.find('old.a')!), '1.1.1');
      final r = await run(tester, Bist.instance.find('old')!);
      expect(r.status, BistStatus.passed);
      expect(migrateScriptJson(oldJson(withPre: true))['units'], [isA<Map>().having((m) => m['pre'], 'pre', isNotEmpty)]);
    });

    test('BistSuite API kept: BistSuite.fromJson / decode / validate, toRootJson of a plain suite is the new format', () {
      final s = BistSuite.fromJson(oldJson());
      expect(s, isA<BistScript>());
      expect(BistSuite.validate(oldJson()), isEmpty);
      final plain = BistSuite(
        id: 'p',
        name: 'P',
        units: [
          BistCase(name: 'c', steps: [b.log('x')]),
        ],
      );
      expect(plain.toRootJson(), {
        'bist': '1.0',
        'type': 'script',
        'id': 'p',
        'name': 'P',
        'units': [
          {
            'type': 'case',
            'name': 'c',
            'steps': [
              {'cmd': 'log', 'message': 'x'},
            ],
          },
        ],
      });
      expect(plain.id, 'p', reason: 'toRootJson does not change the suite');
      expect(BistSuite.decode(plain.encode()).encode(), plain.encode());
    });

    test('flutter_bist:migrate converts a file in place (pretty stays pretty), leaves new files alone', () {
      final dir = Directory.systemTemp.createTempSync('bist_migrate');
      final f = File('${dir.path}/old.json')..writeAsStringSync(const JsonEncoder.withIndent('  ').convert(oldJson(withPre: true)));
      final (line, ok, changed) = migrateFile(f);
      expect((ok, changed), (true, true));
      expect(line, allOf(contains('converted'), contains('tests numbered 1.x'), contains('minVersion ignored')));
      final s = BistScript.decode(f.readAsStringSync());
      expect(s.oldFormat, false);
      expect(f.readAsStringSync(), startsWith('{\n  "bist": "1.0",'));
      expect(migrateFile(f).$1, contains('already the new format'));
      // Schema 5: only the version changes
      f.writeAsStringSync('{"schema":5,"type":"script","id":"old","name":"Old","units":[{"type":"case","name":"c","steps":[{"cmd":"back"}]}]}');
      expect(migrateFile(f), ('${f.path}: converted', true, true));
      expect(f.readAsStringSync(), '{"bist":"1.0","type":"script","id":"old","name":"Old","units":[{"type":"case","name":"c","steps":[{"cmd":"back"}]}]}');
    });
  });

  group('format version ("bist": "1.0")', () {
    Map<String, Object?> json(Map<String, Object?> version) => {
      ...version,
      'type': 'script',
      'id': 's',
      'name': 'S',
      'units': [
        {
          'type': 'case',
          'name': 'c',
          'steps': [
            {'cmd': 'log', 'message': 'x'},
          ],
        },
      ],
    };

    test('read: 1.0 and schema 5 without a warning, a newer 1.x with one; written as 1.0', () {
      for (final v in [
        {'bist': '1.0'},
        {'schema': 5},
      ]) {
        final s = BistScript.fromJson(json(v));
        expect(s.oldFormat, false, reason: '$v');
        expect(s.warnings, isEmpty, reason: '$v');
        expect(s.toRootJson(), json({'bist': '1.0'}));
        expect(migrateScriptJson(json(v)), json({'bist': '1.0'}));
      }
      final s = BistScript.fromJson(json({'bist': '1.7'}));
      expect(s.warnings, [contains('BIST format 1.7 is newer than $kBistFormat')]);
      // What a newer 1.x added is not skipped silently
      expect(
        () => BistScript.fromJson({
          ...json({'bist': '1.7'}),
          'extra': 1,
        }),
        throwsA(isA<FormatException>().having((e) => e.message, 'message', contains('unknown field "extra"'))),
      );
    });

    test('another major or a newer schema needs a newer flutter_bist, also from a pasted source', () {
      for (final (v, name) in [
        ({'bist': '2.0'}, 'format 2.0'),
        ({'schema': 6}, 'schema 6'),
      ]) {
        expect(
          () => BistScript.fromJson(json(v)),
          throwsA(isA<UnsupportedError>().having((e) => e.message, 'message', 's: needs a newer flutter_bist: BIST $name, this one reads 1.x')),
        );
        expect(
          () => Bist.parseScripts(jsonEncode(json(v))),
          throwsA(isA<FormatException>().having((e) => e.message, 'message', contains('needs a newer flutter_bist'))),
        );
        expect(migrateScriptJson(json(v)), json(v), reason: 'not passed off as 1.0');
      }
    });

    test('a missing or wrong version is an error', () {
      expect(BistScript.validate(json({})), [contains('is missing')]);
      expect(BistScript.validate(json({'schema': 3})), [contains('is missing')]);
      for (final v in <Object>[1, 1.0, '1', '1.0.0', 'x', '0.9']) {
        expect(BistScript.validate(json({'bist': v})), ['"bist" must be the format version, e.g. "1.0"'], reason: '$v');
      }
    });
  });
}
