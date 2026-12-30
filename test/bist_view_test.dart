import 'dart:async';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bist/flutter_bist.dart' hide expect;
import 'package:flutter_bist/flutter_bist.dart' as b;
import 'package:flutter_test/flutter_test.dart';

/// BistView: Test data, Test script (long-press → run dialog), Test result (result tree), ⚙ Settings, BistView.overlay
class _SettingsProvider extends BistProvider {
  final storage = Directory.systemTemp.createTempSync('bist_view_storage');
  bool newUi = false;

  @override
  Future<Directory> storageDir() async => storage;

  @override
  String? get serverName => 'DEV';

  @override
  List<BistToggle> get toggles => [BistToggle('new-ui', 'New UI', read: () => newUi, write: (on) => newUi = on)];
}

class _RowsProvider extends _SettingsProvider {
  int taps = 0;

  @override
  List<Widget> settingItems(BuildContext context) => [BistSettingItem('Server', onPressed: () => taps++)];
}

void main() {
  var gid = 0;

  setUp(() async {
    await Bist.init(dartDefine: false);
    Bist.instance.clear();
    Bist.instance.clearResults();
    Bist.instance.screenshots = false; // screenshots need real time – they hang in widget tests
    BistTouch.wait = (d) => Future<void>.delayed(d);
  });

  BistSuite script() => BistSuite(
    id: 'ui${gid++}',
    name: 'Login',
    units: [
      BistSuite(
        name: 'Account',
        units: [
          BistCase(name: 'Empty fields', steps: [b.wait(50)]),
          BistCase(
            name: 'Wrong password',
            steps: [b.expect(b.BistFinder(label: 'Not on screen'), timeout: 200)],
          ),
        ],
      ),
      BistCase(name: 'Fingerprint', manual: 'Face ID'),
    ],
  );

  Future<void> waitDone(WidgetTester tester) async {
    final until = DateTime.now().add(const Duration(seconds: 20));
    while (Bist.instance.results.isEmpty || !Bist.instance.results.first.done) {
      if (DateTime.now().isAfter(until)) fail('the run did not finish');
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();
  }

  testWidgets('long-press opens the run dialog; Run calls onRun and adds a run with its result tree', (tester) async {
    Bist.instance.add(script());
    var runs = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: BistView(onRun: () => runs++)),
      ),
    );
    expect(find.textContaining('Test script ('), findsOneWidget);

    await tester.longPress(find.text('1. Login'));
    await tester.pumpAndSettle();
    expect(find.text('Screenshot on failure'), findsOneWidget);
    expect(find.textContaining('3 tests'), findsOneWidget);

    await tester.tap(find.text('Run'));
    await waitDone(tester);
    expect(runs, 1);
    expect(Bist.instance.results, hasLength(1));

    final error = tester.widget<Text>(find.textContaining('Not found: label "Not on screen"'));
    expect(error.style?.color, Colors.red);
    expect(find.byIcon(Icons.check_circle), findsOneWidget); // 1.1.1 passed
    expect(find.text('Face ID'), findsOneWidget); // needs a tester
    expect(tester.widget<Text>(find.text('1. Login').last).style?.color, Colors.red); // result header
    expect(tester.widget<Text>(find.text('1.1. Account').last).style?.color, Colors.red); // group with a failed test
  });

  testWidgets('pre / after of the script: not in the list, in the result only when one fails', (tester) async {
    BistScript of(String name, {required bool ready}) => BistScript(
      id: 'ui${gid++}',
      name: name,
      pre: [
        BistCase(
          name: 'Start',
          steps: [ready ? b.wait(10) : b.expect(b.BistFinder(label: 'Nowhere'), timeout: 100)],
        ),
      ],
      after: [
        BistCase(name: 'Clean up', steps: [b.wait(10)]),
      ],
      units: [
        BistCase(name: 'One', steps: [b.wait(10)]),
      ],
    );
    final good = of('Good', ready: true), bad = of('Bad', ready: false);
    Bist.instance
      ..add(good)
      ..add(bad);
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: BistView())));
    await tester.tap(find.text('1. Good'));
    await tester.pumpAndSettle();
    expect(find.text('1.1. One'), findsOneWidget);
    expect(find.textContaining('Start'), findsNothing);
    expect(find.textContaining('Clean up'), findsNothing);

    unawaited(Bist.instance.run(good));
    await waitDone(tester);
    expect(Bist.instance.results.first.cases, hasLength(3), reason: 'they ran');
    expect(find.textContaining('Passed 1'), findsOneWidget);
    expect(find.textContaining('Start'), findsNothing);
    expect(find.textContaining('Clean up'), findsNothing);

    unawaited(Bist.instance.run(bad));
    await tester.pump();
    await waitDone(tester);
    expect(find.textContaining('2.pre1. Start'), findsOneWidget, reason: 'why the tests are blocked');
    expect(find.textContaining('Failed 1'), findsOneWidget);
    expect(find.textContaining('Clean up'), findsNothing);
  });

  testWidgets('groups of a project say how many they have; the line of the script has no version', (tester) async {
    BistCase one(String n) => BistCase(name: n, steps: [b.wait(10)]);
    Bist.instance.add(
      BistScript(
        id: 'p',
        name: 'Shop',
        appIds: const {'android:x': '1.2.3', 'ios:x': '1.2.3'},
        units: [
          BistSuite(
            id: 'p.screens',
            name: 'Screens',
            units: [
              BistSuite(name: 'Cart', units: [one('A'), one('B'), one('C')]),
              BistSuite(name: 'Login', units: [one('D')]),
            ],
          ),
          BistSuite(name: 'Other', units: [one('E')]),
        ],
      ),
    );
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: BistView())));
    expect(find.textContaining('1.2.3'), findsNothing);
    await tester.tap(find.textContaining('1. Shop'));
    await tester.pumpAndSettle();
    expect(find.text('1.1. Screens (2)'), findsOneWidget);
    expect(find.text('1.2. Other'), findsOneWidget);
  });

  testWidgets('run dialog: quick runs the main scenarios (★), choosing another one puts it on top; deep says what it adds', (tester) async {
    // Its own storage: the choice is saved, and must not reach the next run of these tests
    await tester.runAsync(() => Bist.init(dartDefine: false, provider: _SettingsProvider()));
    Bist.instance.clear();
    addTearDown(() => Bist.init(dartDefine: false, provider: BistProvider()));
    final s = BistScript(
      id: 'ui${gid++}',
      name: 'Orders',
      units: [
        BistCase(id: 'one', name: 'One', steps: [b.wait(10)]),
        BistCase(id: 'two', name: 'Two', steps: [b.wait(10)]),
        BistCase(id: 'three', name: 'Three', steps: [b.wait(10)]),
      ],
    );
    Bist.instance.add(s);
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: BistView())));
    expect(find.text('1. Orders'), findsOneWidget);
    expect(find.text('1.1. One'), findsNothing, reason: 'a script starts folded');
    await tester.tap(find.text('1. Orders'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    expect(find.byKey(const ValueKey('bist-main-1.1')), findsOneWidget);

    // Nothing marked: a quick test says it guessed
    await tester.tap(find.byKey(const ValueKey('bist-run-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quick test'));
    await tester.pumpAndSettle();
    expect(find.text('No main branch marked, the first one runs: Orders'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // One test: no quick; mark it as a main scenario
    await tester.tap(find.text('1.3. Three'));
    await tester.pumpAndSettle();
    expect(find.text('Quick test'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('bist-main')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(2), reason: 'the first one stays');
    expect(tester.getTopLeft(find.text('1.3. Three')).dy, lessThan(tester.getTopLeft(find.text('1.2. Two')).dy));

    await tester.tap(find.byKey(const ValueKey('bist-run-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('bist-main')), findsNothing, reason: 'a script has no group');
    expect(find.textContaining('3 tests'), findsOneWidget);
    await tester.tap(find.text('Deep test'));
    await tester.pumpAndSettle();
    expect(find.textContaining('tests BIST makes'), findsOneWidget);
    await tester.tap(find.text('Quick test'));
    await tester.pumpAndSettle();
    expect(find.text('Only the main scenarios: One, Three'), findsOneWidget);
    expect(find.textContaining('No main branch marked'), findsNothing);
    expect(find.textContaining('2 tests'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('bist-run')));
    await waitDone(tester);
    final r = Bist.instance.results.single;
    expect(r.mode, BistRunMode.quick);
    expect([for (final c in r.cases) c.unit.id], ['one', 'three']);
    expect(find.textContaining('Quick test · '), findsOneWidget);

    // The next dialog starts with the last choice
    await tester.tap(find.byKey(const ValueKey('bist-run-1')));
    await tester.pumpAndSettle();
    expect(tester.widget<ChoiceChip>(find.byKey(const ValueKey('bist-mode-quick'))).selected, isTrue);
    await tester.tap(find.text('Full test'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('bist-run')));
    await tester.pump();
    await waitDone(tester);
    expect(Bist.instance.results.first.cases, hasLength(3));
  });

  testWidgets('BistView.overlay: the BIST button opens BistView in a box, ‹ closes it', (tester) async {
    Bist.instance.add(script());
    await tester.pumpWidget(
      MaterialApp(
        builder: (c, child) => BistView.overlay(c, child, enabled: true),
        home: const Scaffold(body: Text('App')),
      ),
    );
    expect(find.textContaining('Test script ('), findsNothing);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.textContaining('Test script ('), findsOneWidget);
    expect(find.text('1. Login'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Test script ('), findsNothing);
    expect(find.text('App'), findsOneWidget);
  });

  testWidgets('Bist.showOverlay shows / hides the button while the app runs, the app under it keeps its state', (tester) async {
    addTearDown(() => Bist.instance.showOverlay = true);
    Bist.instance.showOverlay = false;
    await tester.pumpWidget(
      const MaterialApp(
        builder: BistView.overlay,
        home: Scaffold(body: TextField()),
      ),
    );
    await tester.enterText(find.byType(TextField), 'typed');
    expect(find.byType(FloatingActionButton), findsNothing);

    Bist.instance.showOverlay = true;
    await tester.pumpAndSettle();
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text('typed'), findsOneWidget);

    // hidden with the box open: the box goes too, and it is the button that comes back
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.byType(BistView), findsOneWidget);
    Bist.instance.showOverlay = false;
    await tester.pumpAndSettle();
    expect(find.byType(BistView), findsNothing);
    expect(find.byType(FloatingActionButton), findsNothing);
    Bist.instance.showOverlay = true;
    await tester.pumpAndSettle();
    expect(find.byType(BistView), findsNothing);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text('typed'), findsOneWidget);
  });

  testWidgets('enabled: given to BistView.overlay wins over Bist.showOverlay', (tester) async {
    await tester.pumpWidget(MaterialApp(builder: (c, child) => BistView.overlay(c, child, enabled: false), home: const Text('App')));
    expect(Bist.instance.showOverlay, isTrue);
    expect(find.byType(FloatingActionButton), findsNothing);
  });

  testWidgets('⚙ Settings shows the rows of BistProvider.settingItems above the toggles', (tester) async {
    final provider = _RowsProvider();
    await Bist.init(provider: provider, dartDefine: false);
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: BistView())));
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Server'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Server')).dy, lessThan(tester.getTopLeft(find.text('New UI')).dy));
    await tester.tap(find.text('Server'));
    expect(provider.taps, 1);
  });

  testWidgets('texts come from BistLocalizations', (tester) async {
    Bist.instance.add(script());
    const text = BistLocalizations(units: 'Kịch bản', results: 'Kết quả', run: 'Chạy');
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: BistView(localizations: text)),
      ),
    );
    expect(find.textContaining('Kịch bản ('), findsOneWidget);
    expect(find.textContaining('Kết quả ('), findsOneWidget);
    await tester.tap(find.byTooltip('Run all'));
    await tester.pumpAndSettle();
    expect(find.text('Chạy'), findsOneWidget);
  });

  testWidgets('sections in order Test data → Test script → Test result; Test data closed while empty; Vietnamese labels', (tester) async {
    Bist.instance.add(script());
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: BistView())));
    final data = tester.getTopLeft(find.textContaining('Test data (0)')).dy;
    final scripts = tester.getTopLeft(find.textContaining('Test script (1)')).dy;
    final results = tester.getTopLeft(find.textContaining('Test result (0)')).dy;
    expect(data, lessThan(scripts));
    expect(scripts, lessThan(results));
    expect(find.text('Data and files that come with the scripts – coming soon'), findsNothing); // closed
    expect(find.text('1. Login'), findsOneWidget); // Test script open
    await tester.tap(find.textContaining('Test data ('));
    await tester.pumpAndSettle();
    expect(find.text('Data and files that come with the scripts – coming soon'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: BistView(localizations: BistLocalizationVi())),
      ),
    );
    expect(find.textContaining('Dữ liệu thử (0)'), findsOneWidget);
    expect(find.textContaining('Kịch bản (1)'), findsOneWidget);
    expect(find.textContaining('Kết quả (0)'), findsOneWidget);
  });

  testWidgets('BistLocalizationsDelegate: texts by the app language, the fallback (English) for other languages', (tester) async {
    Bist.instance.add(script());
    // The test has no flutter_localizations, so the app stays in English: map 'en' to other texts to see the delegate work
    const custom = BistLocalizations(units: 'Kịch bản', results: 'Kết quả', title: 'KIỂM THỬ');
    Future<void> pump(Map<String, BistLocalizations> translations) => tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [BistLocalizationsDelegate(translations), DefaultMaterialLocalizations.delegate, DefaultWidgetsLocalizations.delegate],
        builder: (c, child) => BistView.overlay(c, child, enabled: true),
        home: const Scaffold(body: BistView()),
      ),
    );
    await pump({'en': custom});
    await tester.pumpAndSettle();
    expect(find.textContaining('Kịch bản ('), findsOneWidget);
    expect(find.byTooltip('KIỂM THỬ'), findsOneWidget); // floating button tooltip (the header shows the logo)

    await pump({'vi': custom}); // no English entry → fallback
    await tester.pumpAndSettle();
    expect(find.textContaining('Test script ('), findsOneWidget);
    expect(find.byTooltip('BIST'), findsOneWidget);
  });

  test('kBistVersion matches pubspec.yaml', () {
    final m = RegExp(r'^version:\s*(\S+)', multiLine: true).firstMatch(File('pubspec.yaml').readAsStringSync());
    expect(kBistVersion, m?.group(1));
  });

  testWidgets('floating button: "BIST" FloatingActionButton; a progress ring (share of tests run) around it while a script runs', (tester) async {
    Bist.instance.add(script());
    await tester.pumpWidget(
      MaterialApp(
        builder: (c, child) => BistView.overlay(c, child, enabled: true),
        home: const Scaffold(body: Text('App')),
      ),
    );
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    Bist.instance.run(Bist.instance.scripts.first.units.first).ignore(); // group "Account": 2 tests
    await tester.pump(const Duration(milliseconds: 20));
    double? ring() => tester.widget<CircularProgressIndicator>(find.byType(CircularProgressIndicator)).value;
    expect(ring(), 0, reason: 'nothing finished yet');
    final values = <double?>{};
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 30));
      if (find.byType(CircularProgressIndicator).evaluate().isNotEmpty) values.add(ring());
    }
    expect(values, contains(0.5), reason: 'one of two tests finished');
    final until = DateTime.now().add(const Duration(seconds: 20));
    while (Bist.instance.isRunning && DateTime.now().isBefore(until)) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('PR 10: title bar like TLT ("BIST v…", source · server); ⚙ opens Settings in the same box, ‹ goes back', (tester) async {
    final p = _SettingsProvider();
    await Bist.init(provider: p, dartDefine: false);
    Bist.instance.add(script());
    await tester.pumpWidget(
      MaterialApp(
        builder: (c, child) => BistView.overlay(c, child, enabled: true),
        home: const Scaffold(body: Text('App')),
      ),
    );
    expect(find.text('BIST'), findsOneWidget); // the floating button
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('BIST v$kBistVersion'), findsOneWidget);
    expect(find.text('in the app · 0 scripts · DEV'), findsOneWidget);
    expect(find.textContaining('Test script ('), findsOneWidget);
    expect(tester.widget<Icon>(find.byIcon(Icons.settings)).color, Colors.grey);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Test script ('), findsNothing);
    expect(tester.widget<Icon>(find.byIcon(Icons.settings)).color, Colors.blueAccent);
    // Settings rows like TLT: "BIST v…" with the source in use, one CupertinoSwitch row per toggle
    expect(find.descendant(of: find.byKey(const ValueKey('bist-setting-source')), matching: find.text('in the app · 0 scripts')), findsOneWidget);
    await tester.tap(find.descendant(of: find.byKey(const ValueKey('bist-toggle-new-ui')), matching: find.byType(CupertinoSwitch)));
    await tester.pumpAndSettle();
    expect(p.newUi, isTrue);

    // Source list: App (default), Add pinned at the end
    await tester.tap(find.byKey(const ValueKey('bist-setting-source')));
    await tester.pumpAndSettle();
    expect(find.text('In the app (default)'), findsOneWidget);
    expect(find.text('SET'), findsNothing, reason: 'the source in use has no SET');

    // Add: wrong JSON keeps the popup open with the error; a script is added and used
    await tester.tap(find.byKey(const ValueKey('bist-source-add')));
    await tester.pumpAndSettle();
    expect(find.text('Add a script source'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNothing, reason: 'one box for a URL or the JSON, no URL / Paste choice');
    expect(find.text('URL or script JSON'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('bist-add-name')), 'Mine');
    await tester.enterText(find.byKey(const ValueKey('bist-add-value')), '{oops');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Not JSON'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('bist-add-value')),
      '{"schema":4,"type":"suite","id":"pasted","name":"Pasted","units":[{"type":"case","name":"c","steps":[{"cmd":"wait","ms":1}]}]}',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Add a script source'), findsNothing);
    expect(find.text('Mine (Paste)'), findsOneWidget);
    expect(find.text('SET'), findsOneWidget, reason: 'App is not in use now');
    expect(find.textContaining(RegExp(r'^Mine · pasted \d\d:\d\d · 1 script · DEV$')), findsOneWidget); // title bar

    // SET App again, then delete Mine (long-press → Delete)
    await tester.tap(find.text('SET'));
    await tester.pumpAndSettle();
    expect(Bist.instance.source.kind, BistSourceKind.app);
    await tester.longPress(find.text('Mine (Paste)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Mine (Paste)'), findsNothing);

    // ‹ goes back one screen at a time: list → Settings → scripts
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('bist-setting-source')), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Test script ('), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('BIST v$kBistVersion'), findsNothing);
    await Bist.init(dartDefine: false);
  });

  testWidgets('PR 10: BIST keeps its own light theme (white, blueAccent) whatever the app theme is (dark, purple)', (tester) async {
    await Bist.init(provider: _SettingsProvider(), dartDefine: false);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.dark),
        ),
        builder: (c, child) => BistView.overlay(c, child, enabled: true),
        home: const Scaffold(body: Text('App')),
      ),
    );
    void isBist(Finder f) {
      final t = Theme.of(tester.element(f.first));
      expect(t.colorScheme.primary, Colors.blueAccent, reason: '$f');
      expect(t.brightness, Brightness.light, reason: '$f');
    }

    Color materialColor(Finder of) => tester.widget<Material>(find.descendant(of: of, matching: find.byType(Material)).first).color!;

    isBist(find.byType(FloatingActionButton));
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    isBist(find.text('BIST v$kBistVersion'));
    expect(materialColor(find.byType(BistView)), Colors.white);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('bist-setting-source')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('bist-source-add')));
    await tester.pumpAndSettle();
    isBist(find.text('Add a script source'));
    expect(materialColor(find.byType(AlertDialog)), Colors.white);
    expect(materialColor(find.widgetWithText(FilledButton, 'Save')), Colors.blueAccent);
    expect(
      tester.widget<Text>(find.text('Cancel')).style?.color ?? DefaultTextStyle.of(tester.element(find.text('Cancel'))).style.color,
      isNot(Colors.blueAccent),
    );
    final field = Theme.of(tester.element(find.byKey(const ValueKey('bist-add-value')))).inputDecorationTheme;
    expect((field.enabledBorder as OutlineInputBorder).borderSide.color, const Color(0xFFDDDDDD));
    expect((field.focusedBorder as OutlineInputBorder).borderSide.color, Colors.blueAccent);

    // A popup over the app's own Overlay (BistView inside an app screen) is in the BIST theme too
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    Bist.instance.add(script());
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.dark),
        ),
        home: const Scaffold(body: BistView()),
      ),
    );
    await tester.tap(find.byTooltip('Run all'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('bist-check')));
    await tester.pumpAndSettle();
    isBist(find.text('Close'));
  });

  testWidgets('PR 10: Check scripts (in the Run dialog) shows what MCP check_scripts reports for the screen now; closing it goes back to the dialog', (
    tester,
  ) async {
    Bist.instance.add(
      BistSuite(
        id: 'chk${gid++}',
        name: 'Check',
        units: [
          BistCase(
            name: 'Home',
            steps: [
              b.nav('/'),
              b.tap(b.BistFinder(id: 'missing-button')),
            ],
          ),
        ],
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [Bist.navigatorObserver],
        home: const Scaffold(body: BistView()),
      ),
    );
    await tester.tap(find.byTooltip('Run all'));
    await tester.pumpAndSettle();
    expect(tester.getCenter(find.text('Check scripts')).dy, tester.getCenter(find.text('Full test')).dy, reason: 'same row as the ways to run');
    await tester.tap(find.byKey(const ValueKey('bist-check')));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 script steps not on screen'), findsOneWidget);
    expect(find.textContaining('tap #missing-button'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.textContaining('tap #missing-button'), findsNothing);
    expect(find.byKey(const ValueKey('bist-run')), findsOneWidget);
  });

  testWidgets('sections: nothing under the title while empty; BistSectionStyle gives the title and the arrows of the app', (tester) async {
    const title = TextStyle(inherit: false, fontSize: 16, color: Color(0xFF123456));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BistView.results(
            style: const BistSectionStyle(title: title, openIcon: Text('open'), closedIcon: Text('closed'), minHeight: 48),
          ),
        ),
      ),
    );
    final row = find.textContaining('Test result (0)');
    expect(tester.renderObject<RenderParagraph>(row).text.style, title, reason: 'not the font of the theme');
    expect(find.byType(Text), findsNWidgets(2), reason: 'title and arrow only');
    expect(find.text('open'), findsOneWidget);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.text('closed'), findsOneWidget);
  });

  test('BistLocalizationVi: Vietnamese texts, English defaults for the rest', () {
    const vi = BistLocalizationVi();
    expect(vi.run, 'Chạy');
    expect(vi.tests(3), '3 bài');
    expect(vi.stats(5, 2), '5 bài · 2 bài cần kiểm thử viên');
    expect(
      vi.scriptInfo(
        BistScript(
          name: 's',
          appIds: {'ios:a.b': '1.2.0'},
          publish: 'An',
          publishDate: '2026-12-14',
          units: [
            BistCase(name: 'c', steps: [log('x')]),
          ],
        ),
      ),
      'cho bản 1.2.0 · xuất bản bởi An 2026-12-14',
    );
    expect([vi.data, vi.units, vi.results], ['Dữ liệu thử', 'Kịch bản', 'Kết quả']);
    expect(vi.title, const BistLocalizations().title);
    // The ways to run and the statuses are not left in English
    const en = BistLocalizations();
    for (final m in BistRunMode.values) {
      expect(vi.mode(m), isNot(en.mode(m)));
    }
    for (final s in BistStatus.values) {
      expect(vi.status(s), isNot(en.status(s)));
    }
    expect([vi.today, vi.set], ['Hôm nay', 'ĐẶT']);
    expect(const BistLocalizationsDelegate({'vi': BistLocalizationVi()}).translations['vi'], isA<BistLocalizationVi>());
  });
}
