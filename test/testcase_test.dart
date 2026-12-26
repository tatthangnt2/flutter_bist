import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bist/flutter_bist.dart' as b;
import 'package:flutter_bist/flutter_bist.dart' show Bist, BistCase, BistProvider, BistResult, BistScript, BistSuite, BistTouch, BistUnit;
import 'package:flutter_test/flutter_test.dart';

class _Provider extends BistProvider {
  final _tmp = Directory.systemTemp.createTempSync('bist_testcase');

  @override
  Future<Directory> tempDir() async => _tmp;
}

void main() {
  var gid = 0;

  setUp(() {
    Bist.init(provider: _Provider());
    Bist.instance.screenshots = false;
    BistTouch.wait = (d) => Future<void>.delayed(d);
  });

  Future<BistResult> run(WidgetTester tester, BistUnit unit, {bool real = false}) async {
    Bist.instance.add(BistSuite(id: 'tc${gid++}', name: 'Test group', units: [unit]));
    BistResult? rs;
    Bist.instance.run(unit).then((r) => rs = r).ignore();
    final until = DateTime.now().add(const Duration(seconds: 60));
    while (rs == null && DateTime.now().isBefore(until)) {
      // [real]: the clock of the app follows the real one, for what the app does in a given time
      if (real) await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(rs, isNotNull, reason: 'the runner did not finish');
    return rs!;
  }

  Future<void> show(WidgetTester tester, Widget body) => tester.pumpWidget(
    MaterialApp(
      navigatorObservers: [Bist.navigatorObserver],
      home: Scaffold(body: body),
    ),
  );

  /// `code: error` of the tests that did not pass
  Map<String, String?> failures(BistResult r) => {
    for (final c in r.cases)
      if (c.status != b.BistStatus.passed) c.unit.name.split(' ').first: '${c.status.name} ${c.error}',
  };

  Widget opener(void Function(BuildContext) open, {Widget Function(BuildContext, VoidCallback)? button}) => Center(
    child: Builder(
      builder: (context) => button != null
          ? button(context, () => open(context))
          : ElevatedButton(key: const ValueKey('go'), onPressed: () => open(context), child: const Text('Go')),
    ),
  );

  void openPage(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => const Scaffold(body: Text('Page', key: ValueKey('page'))),
    ),
  );

  final page = b.expect(b.BistFinder(id: 'page'));

  group('touchDown, touchMove, touchUp', () {
    testWidgets('the callbacks of a real press: down then up = tap, slid off = cancel', (tester) async {
      final events = <String>[];
      await show(
        tester,
        Center(
          child: GestureDetector(
            onTapDown: (_) => events.add('down'),
            onTapUp: (_) => events.add('up'),
            onTapCancel: () => events.add('cancel'),
            child: const SizedBox(
              key: ValueKey('go'),
              width: 100,
              height: 60,
              child: ColoredBox(color: Colors.blue),
            ),
          ),
        ),
      );
      var r = await run(
        tester,
        BistCase(
          name: 'Tap',
          steps: [
            b.touchDown(b.BistFinder(id: 'go')),
            b.touchUp(),
          ],
        ),
      );
      expect(failures(r), isEmpty);
      expect(events, ['down', 'up']);
      events.clear();
      r = await run(
        tester,
        BistCase(
          name: 'Off',
          steps: [
            b.touchDown(b.BistFinder(id: 'go')),
            b.touchMove(finder: b.BistFinder(id: 'go')),
            b.touchUp(),
          ],
        ),
      );
      expect(failures(r), isEmpty);
      expect(events, isNot(contains('up')));
    });

    testWidgets('dx / dy scroll the list under the finger', (tester) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await show(
        tester,
        ListView(
          controller: scroll,
          children: [for (var i = 0; i < 40; i++) SizedBox(height: 60, child: Text('Row $i'))],
        ),
      );
      final r = await run(
        tester,
        BistCase(
          name: 'Scroll',
          steps: [
            b.touchDown(b.BistFinder(label: 'Row 5')),
            b.touchMove(dy: -120),
            b.touchUp(),
          ],
        ),
      );
      expect(failures(r), isEmpty);
      expect(scroll.offset, greaterThan(60));
    });

    testWidgets('a finger left down is taken away at the end of the test; move / up without one fail', (tester) async {
      var taps = 0;
      await show(
        tester,
        Center(
          child: ElevatedButton(key: const ValueKey('go'), onPressed: () => taps++, child: const Text('Go')),
        ),
      );
      expect(
        failures(
          await run(
            tester,
            BistCase(
              name: 'Left',
              steps: [b.touchDown(b.BistFinder(id: 'go'))],
            ),
          ),
        ),
        isEmpty,
      );
      expect(BistTouch.isDown, isFalse);
      expect(taps, 0);
      for (final s in [b.touchUp(), b.touchMove(dx: 5), b.touchMove(finder: b.BistFinder(id: 'go'))]) {
        expect(failures(await run(tester, BistCase(name: 'None', steps: [s]))).values.single, contains('touchDown first'));
      }
    });

    test('format 1.1, checked parameters', () {
      final json = BistScript(
        id: 's',
        name: 'S',
        units: [
          BistCase(
            name: 'C',
            steps: [
              b.touchDown(b.BistFinder(id: 'x')),
              b.touchUp(),
            ],
          ),
        ],
      ).toRootJson();
      expect(json['bist'], '1.1');
      expect(BistScript.validate(json), isEmpty);
      expect(b.touchMove(dy: -20).toJson(), {'cmd': 'touchMove', 'dy': -20});
      expect(() => b.touchMove(), throwsArgumentError);
      expect(() => b.touchMove(finder: b.BistFinder(id: 'x'), dx: 1), throwsArgumentError);
      expect(() => b.touchDown(const b.BistFinder()), throwsArgumentError);
    });
  });

  group('Bist.components.button', () {
    testWidgets('a good button passes every case', (tester) async {
      await show(tester, opener(openPage));
      final r = await run(tester, Bist.components.button(id: 'go', shows: page, scrolls: true));
      expect(failures(r), isEmpty);
      expect(r.cases.length, 7);
    });

    testWidgets('runs on touch down: ITA-0301 and ITA-0302 fail, the next tests still start on the page', (tester) async {
      await show(
        tester,
        opener(
          openPage,
          button: (_, open) => Listener(
            onPointerDown: (_) => open(),
            child: const SizedBox(key: ValueKey('go'), width: 100, height: 60, child: Text('Go')),
          ),
        ),
      );
      final r = await run(tester, Bist.components.button(id: 'go', shows: page, skip: {'IDB-0301': 'one bug at a time'}));
      expect(failures(r).keys, unorderedEquals(['ITA-0301', 'ITA-0302']));
    });

    testWidgets('a double tap that acts twice fails IDB-0301', (tester) async {
      await show(
        tester,
        opener(
          openPage,
          button: (context, open) => Listener(
            // Not blocked by the page opened by the first tap
            onPointerDown: (_) => Timer(const Duration(milliseconds: 200), open),
            child: const SizedBox(key: ValueKey('go'), width: 100, height: 60, child: Text('Go')),
          ),
        ),
      );
      final r = await run(
        tester,
        BistCase(
          name: 'IDB-0301',
          steps: Bist.testcase.IDB_0301(id: 'go', shows: page),
        ),
      );
      expect(failures(r).keys, ['IDB-0301']);
    });

    testWidgets('disabled: only the cases of a disabled button', (tester) async {
      await show(
        tester,
        const Center(
          child: ElevatedButton(key: ValueKey('go'), onPressed: null, child: Text('Go')),
        ),
      );
      final suite = Bist.components.button(id: 'go', shows: page, disabled: true, minSize: 24);
      expect(suite.cases.map((c) => c.tags.single), ['ITA-0501', 'ITA-0201', 'UTX-0203']);
      expect(failures(await run(tester, suite)), isEmpty);
    });
  });

  testWidgets('Bist.components.text: passes, and finds a wrong text, a technical text, a weak colour', (tester) async {
    await show(
      tester,
      const Column(
        children: [
          Text(
            'Hello',
            key: ValueKey('good'),
            style: TextStyle(color: Color(0xFF1D1D1F), fontSize: 16),
          ),
          Text(
            'Name: null',
            key: ValueKey('bad'),
            style: TextStyle(color: Color(0xFFDDDDDD), fontSize: 16),
          ),
        ],
      ),
    );
    var r = await run(tester, Bist.components.text(id: 'good', label: 'Hello', color: '#1D1D1F', fontSize: 16));
    expect(failures(r), isEmpty);
    expect(r.cases.length, 6);
    r = await run(tester, Bist.components.text(id: 'bad', label: 'Name: Ann'));
    expect(failures(r).keys, ['UTX-0101', 'UTX-0105', 'UAC-0401']);
  });

  testWidgets('Bist.components.input: focus, text, limit, placeholder, clear, required, wrong form', (tester) async {
    final c = TextEditingController();
    addTearDown(c.dispose);
    String? error;
    String? check() => c.text.trim().isEmpty || !c.text.contains('@') ? 'Wrong email' : null;
    await show(
      tester,
      StatefulBuilder(
        builder: (context, setState) => Column(
          children: [
            TextField(
              key: const ValueKey('email'),
              controller: c,
              maxLength: 10,
              onChanged: (_) => setState(() => error = error == null ? null : check()),
              decoration: InputDecoration(
                hintText: 'Your email',
                errorText: error,
                suffixIcon: IconButton(key: const ValueKey('clear'), icon: const Icon(Icons.clear), onPressed: () => setState(c.clear)),
              ),
            ),
            ElevatedButton(key: const ValueKey('send'), onPressed: () => setState(() => error = check()), child: const Text('Send')),
          ],
        ),
      ),
    );
    final r = await run(
      tester,
      Bist.components.input(
        id: 'email',
        value: 'a@b.vn',
        maxLength: 10,
        placeholder: 'Your email',
        clear: b.tap(b.BistFinder(id: 'clear')),
        required: true,
        invalid: 'abc',
        submit: b.tap(b.BistFinder(id: 'send')),
        error: b.expect(b.BistFinder(label: 'Wrong email')),
      ),
    );
    expect(failures(r), isEmpty);
    expect(r.cases.length, 10);
    expect(() => Bist.components.input(id: 'email', required: true), throwsArgumentError);
  });

  testWidgets('Bist.components.input disabled', (tester) async {
    await show(tester, const TextField(key: ValueKey('off'), enabled: false));
    expect(failures(await run(tester, Bist.components.input(id: 'off', disabled: true))), isEmpty);
  });

  testWidgets('checkbox, radio, select', (tester) async {
    var on = false, city = 'Hue', pick = 0;
    await show(
      tester,
      StatefulBuilder(
        builder: (context, setState) => ListView(
          children: [
            Switch(key: const ValueKey('sw'), value: on, onChanged: (v) => setState(() => on = v)),
            const Checkbox(key: ValueKey('off'), value: true, onChanged: null),
            RadioGroup<int>(
              groupValue: pick,
              onChanged: (v) => setState(() => pick = v!),
              child: const Column(
                children: [
                  Radio(key: ValueKey('r1'), value: 1),
                  Radio(key: ValueKey('r2'), value: 2),
                ],
              ),
            ),
            DropdownButton<String>(
              key: const ValueKey('city'),
              value: city,
              items: [
                for (final c in ['Hue', 'Hanoi']) DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: (v) => setState(() => city = v!),
            ),
            const SizedBox(height: 2000),
          ],
        ),
      ),
    );
    expect(failures(await run(tester, Bist.components.checkbox(id: 'sw', checked: false, scrolls: true))), isEmpty);
    expect(failures(await run(tester, Bist.components.checkbox(id: 'off', checked: true, disabled: true))), isEmpty);
    expect(
      failures(
        await run(
          tester,
          Bist.components.radio(
            id: 'r1',
            other: b.expect(b.BistFinder(id: 'r2')),
          ),
        ),
      ),
      isEmpty,
    );
    expect(failures(await run(tester, Bist.components.select(id: 'city', value: 'Hanoi'))), isEmpty);
    expect(city, 'Hanoi');
  });

  testWidgets('icon, dialog, progress', (tester) async {
    var loading = false;
    await show(
      tester,
      StatefulBuilder(
        builder: (context, setState) => Column(
          children: [
            const Icon(Icons.star, key: ValueKey('star'), size: 32, color: Color(0xFF1D1D1F)),
            ElevatedButton(
              key: const ValueKey('ask'),
              onPressed: () => showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  key: const ValueKey('dialog'),
                  content: const Text('Sure?'),
                  actions: [TextButton(key: const ValueKey('no'), onPressed: () => Navigator.pop(context), child: const Text('No'))],
                ),
              ),
              child: const Text('Ask'),
            ),
            ElevatedButton(
              key: const ValueKey('load'),
              onPressed: () {
                setState(() => loading = true);
                Timer(const Duration(seconds: 2), () => setState(() => loading = false));
              },
              child: const Text('Load'),
            ),
            if (loading) const CircularProgressIndicator(key: ValueKey('busy')),
          ],
        ),
      ),
    );
    expect(failures(await run(tester, Bist.components.icon(id: 'star', size: 32, color: '#1D1D1F'))), isEmpty);
    expect(
      failures(
        await run(
          tester,
          Bist.components.dialog(
            id: 'dialog',
            open: [b.tap(b.BistFinder(id: 'ask'))],
            close: b.tap(b.BistFinder(id: 'no')),
          ),
        ),
      ),
      isEmpty,
    );
    expect(
      failures(
        await run(
          tester,
          Bist.components.progress(
            id: 'busy',
            start: [b.tap(b.BistFinder(id: 'load'))],
          ),
          real: true,
        ),
      ),
      isEmpty,
    );
  });

  test('how the widget is found; what shows, error and other may be', () {
    // Without id the text finds the widget, with id it is what the widget must say
    expect(Bist.testcase.UTX_0101(label: 'Hello').single.toJson(), {'cmd': 'expect', 'label': 'Hello'});
    expect(Bist.testcase.UTX_0101(label: 'Hello', id: 'title').single.toJson(), {'cmd': 'expect', 'label': 'Hello', 'id': 'title'});
    expect(Bist.components.text(label: 'Hello').cases.map((c) => c.tags.single), isNot(contains('UTX-0105')));
    expect(Bist.components.text(id: 'title', label: 'Hello').cases.map((c) => c.tags.single), contains('UTX-0105'));
    final steps = Bist.testcase.ITA_0101(
      id: 'go',
      shows: b.expect(b.BistFinder(id: 'page'), timeout: 9000),
    );
    expect(steps.map((s) => s.toJson()..remove('note')), [
      {'cmd': 'tap', 'id': 'go'},
      {'cmd': 'expect', 'id': 'page', 'timeout': 9000},
      {'cmd': 'back'},
    ]);
    expect(
      () => Bist.testcase.ITA_0101(
        id: 'go',
        shows: b.tap(b.BistFinder(id: 'page')),
      ),
      throwsArgumentError,
    );
    expect(
      () => Bist.testcase.ITA_0101(
        id: 'go',
        shows: b.expect(b.BistFinder(id: 'page'), enabled: true),
      ),
      throwsArgumentError,
    );
    expect(() => Bist.testcase.ITA_0101(), throwsArgumentError);
  });

  test('one test for each code, tagged with it; skip needs a reason; the suite writes to JSON', () {
    final suite = Bist.components.button(id: 'go', shows: page, name: 'Go', writes: true, skip: {'ITA-0201': 'an icon in a dense bar'});
    expect(suite.writes, isTrue);
    expect(suite.cases.first.name, 'ITA-0101 · Go');
    expect(suite.cases.map((c) => c.tags.single), isNot(contains('ITA-0201')));
    expect(() => Bist.components.button(id: 'go', shows: page, skip: {'ITA-0201': ''}), throwsArgumentError);
    expect(BistScript.validate(BistScript(id: 's', name: 'S', units: [suite]).toRootJson()), isEmpty);
  });

  testWidgets('toggle, slider: a good one passes; a slider that stops short fails IIP-0605', (tester) async {
    var on = true, v = 50.0;
    for (final max in [100.0, 90.0]) {
      await show(
        tester,
        StatefulBuilder(
          builder: (context, setState) => Column(
            children: [
              Switch(key: const ValueKey('sw'), value: on, onChanged: (x) => setState(() => on = x)),
              Slider(key: const ValueKey('sl'), value: v, max: 100, onChanged: (x) => setState(() => v = x > max ? max : x)),
              Text('${v.round()} %'),
            ],
          ),
        ),
      );
      expect(failures(await run(tester, Bist.components.toggle(id: 'sw', checked: true))), isEmpty);
      final slider = Bist.components.slider(
        id: 'sl',
        atMin: b.expect(b.BistFinder(label: '0 %')),
        atMax: b.expect(b.BistFinder(label: '100 %'), timeout: 500),
      );
      expect(failures(await run(tester, slider)).keys, max == 100 ? isEmpty : ['IIP-0605']);
    }
  });

  testWidgets('image: the fallback of a broken one; no case to run is an error', (tester) async {
    await show(tester, const Icon(Icons.broken_image, key: ValueKey('fallback')));
    final suite = Bist.components.image(
      id: 'photo',
      broken: [b.wait(10)],
      fallback: b.expect(b.BistFinder(id: 'fallback')),
    );
    expect(failures(await run(tester, suite)), isEmpty);
    expect(() => Bist.components.image(id: 'photo'), throwsArgumentError);
    expect(() => Bist.components.image(id: 'photo', broken: [b.wait(10)]), throwsArgumentError);
  });

  testWidgets('list: opening, position, refreshing; a refresh that repeats an item fails DDU-0202', (tester) async {
    for (final repeats in [false, true]) {
      final rows = [for (var i = 0; i < 40; i++) 'Row $i'];
      var loads = 0, busy = false;
      await show(
        tester,
        StatefulBuilder(
          key: ValueKey(repeats),
          builder: (context, setState) => RefreshIndicator(
            onRefresh: () async {
              setState(() => busy = true);
              await Future<void>.delayed(const Duration(seconds: 3));
              setState(() {
                loads++;
                busy = false;
                if (repeats) rows.insert(0, 'Row 1');
              });
            },
            child: ListView(
              children: [
                if (busy) const Text('Refreshing', key: ValueKey('spin')),
                Text('Loads: ${loads > 0 ? 'again' : 'first'}'),
                for (final r in rows) ListTile(title: Text(r), onTap: () => openPage(context)),
              ],
            ),
          ),
        ),
      );
      final suite = Bist.components.list(
        label: 'Row 1',
        shows: page,
        refreshing: b.expect(b.BistFinder(id: 'spin')),
        refreshed: b.expect(b.BistFinder(label: 'Loads: again')),
      );
      expect(suite.cases.map((c) => c.tags.single), ['ITA-0101', 'ITA-0303', 'ISC-0401', 'ISC-0501', 'DDU-0202']);
      expect(failures(await run(tester, suite, real: true)).keys, repeats ? contains('DDU-0202') : isEmpty);
    }
  });

  testWidgets('scrollView: a short page stays; a long one keeps its position', (tester) async {
    await show(tester, ListView(children: const [Text('Only one')]));
    expect(failures(await run(tester, Bist.components.scrollView(label: 'Only one', short: true))), isEmpty);
    await show(
      tester,
      Builder(
        builder: (context) => ListView(
          children: [for (var i = 0; i < 40; i++) ListTile(title: Text('Row $i'), onTap: () => openPage(context))],
        ),
      ),
    );
    expect(failures(await run(tester, Bist.components.scrollView(label: 'Row 30', shows: page))), isEmpty);
  });

  testWidgets('keyboard: opens on the first tap; an input it covers fails IKB-0401', (tester) async {
    addTearDown(tester.view.reset);
    for (final covered in [false, true]) {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      focus.addListener(() => tester.view.viewInsets = focus.hasFocus ? const FakeViewPadding(bottom: 900) : FakeViewPadding.zero);
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(covered),
          navigatorObservers: [Bist.navigatorObserver],
          home: Scaffold(
            resizeToAvoidBottomInset: false,
            body: Align(
              alignment: covered ? Alignment.bottomCenter : Alignment.topCenter,
              child: Builder(
                builder: (context) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(key: const ValueKey('note'), focusNode: focus),
                    TextButton(
                      key: const ValueKey('next'),
                      onPressed: () {
                        focus.unfocus();
                        openPage(context);
                      },
                      child: const Text('Next'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      final r = await run(
        tester,
        Bist.components.keyboard(
          id: 'note',
          leave: [b.tap(b.BistFinder(id: 'next'))],
        ),
      );
      expect(r.cases.map((c) => c.unit.name.split(' ').first), ['IKB-0110', 'IKB-0101', 'IKB-0401', 'IKB-0303']);
      expect(failures(r).keys, covered ? ['IKB-0401'] : isEmpty);
      focus.unfocus();
      await tester.pump();
    }
  });

  group('cases a tester does', () {
    test('without steps BIST asks; with steps it runs them', () {
      final steps = Bist.testcase.ITA_0102(seconds: 5);
      expect(steps.map((s) => s.cmd), ['confirm', 'wait', 'confirm']);
      expect(steps.first.message, allOf(contains('Do: 1. Press the element'), contains('5 seconds')));
      expect(steps[1].ms, 5000);
      expect(BistCase(name: 'x', steps: steps).needsTester, isTrue);
      expect(Bist.testcase.ITA_0102(steps: [b.tap(b.BistFinder(id: 'go'))]).single.cmd, 'tap');
    });

    testWidgets('nothing passes by itself: "No" fails, "Yes" passes', (tester) async {
      for (final yes in [true, false]) {
        await show(tester, const Text('Home'));
        BistResult? r;
        final unit = BistCase(name: 'ITA-0102', steps: Bist.testcase.ITA_0102(seconds: 1));
        Bist.instance.add(BistSuite(id: 'tester$yes', name: 'T', units: [unit]));
        Bist.instance.run(unit).then((x) => r = x).ignore();
        for (final answer in ['Start', yes ? 'Yes' : 'No']) {
          for (var i = 0; i < 60 && find.text(answer).evaluate().isEmpty; i++) {
            await tester.pump(const Duration(milliseconds: 50));
          }
          await tester.pump(const Duration(milliseconds: 500));
          await tester.tap(find.text(answer));
        }
        for (var i = 0; i < 100 && r == null; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(r!.status, yes ? b.BistStatus.passed : b.BistStatus.failed);
      }
    });

    test('a component: steps by code, tester adds the rest of its checklist', () {
      List<String> codes(BistSuite s) => [for (final c in s.cases) c.tags.single];
      final plain = Bist.components.button(id: 'go', shows: page);
      final own = Bist.components.button(
        id: 'go',
        shows: page,
        steps: {
          'ITA-0102': [b.tap(b.BistFinder(id: 'go'))],
        },
      );
      expect(codes(own), [...codes(plain), 'ITA-0102']);
      final all = Bist.components.button(id: 'go', shows: page, tester: true, name: 'Comment button', skip: {'ITA-0202': 'alone on its row'});
      expect(codes(all).toSet().length, codes(all).length);
      expect(all.cases.singleWhere((c) => c.tags.single == 'ITA-0102').steps.first.message, contains('Widget: Comment button'));
      expect(all.cases.where((c) => c.steps.isEmpty && c.manual == null), isEmpty);
      expect(() => Bist.components.button(id: 'go', shows: page, steps: {'ITA-9999': []}), throwsArgumentError);
      expect(BistScript.validate(BistScript(id: 's', name: 'S', units: [all]).toRootJson()), isEmpty);
    });
  });

  group('the same codes as docs/testcase (else run tools/update_testcase.py)', () {
    Set<String> codesIn(String s, RegExp r) => {for (final m in r.allMatches(s)) m[1]!.replaceAll('_', '-')};

    test('testcase.dart: every case of the catalog, once', () {
      final catalog = <String>{
        for (final f in Directory('docs/testcase/catalog').listSync(recursive: true).whereType<File>())
          if (f.path.endsWith('.md')) ...codesIn(f.readAsStringSync(), RegExp(r'^\| ([A-Z]{3}-\d{4}) \|', multiLine: true)),
      };
      final dart = File('lib/src/testcase.dart').readAsStringSync();
      expect(catalog.length, greaterThan(1500));
      expect(codesIn(dart, RegExp(r'^  List<BistAction> ([A-Z]{3}_\d{4})\(', multiLine: true)), catalog);
    });

    test('component.dart: every component, with its whole checklist', () {
      final dart = File('lib/src/component.dart').readAsStringSync();
      final files = Directory('docs/testcase/components').listSync().whereType<File>().where((f) => f.path.endsWith('.md') && !f.path.endsWith('README.md'));
      for (final f in files) {
        final name = f.uri.pathSegments.last;
        final listed = codesIn(f.readAsStringSync().split('\n## Cases of its own').first, RegExp(r'^\s*- \[([A-Z]{3}-\d{4})\. ', multiLine: true));
        final at = dart.indexOf('/// components/$name\n');
        expect(at, isNot(-1), reason: name);
        expect(codesIn(dart.substring(at, dart.indexOf('};', at)), RegExp(r"^  '([A-Z]{3}-\d{4})': ", multiLine: true)), listed, reason: name);
      }
      expect(RegExp('/// components/').allMatches(dart).length, files.length);
    });
  });
}
