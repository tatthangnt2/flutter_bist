import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bist/flutter_bist.dart' hide expect;
import 'package:flutter_bist/flutter_bist.dart' as b;
import 'package:flutter_test/flutter_test.dart';

const _brand = Color(0xFF8A3324);

Widget _app({double gap = 12, bool enabled = true}) => MaterialApp(
  home: Scaffold(
    backgroundColor: const Color(0xFFFFFBF5),
    body: Column(
      children: [
        const Text(
          'Title',
          key: ValueKey('title'),
          style: TextStyle(color: Color(0xFF1D1D1F), fontFamily: 'BeVietnamPro_700', fontSize: 20, fontWeight: FontWeight.w700),
        ),
        const Text(
          'Faint',
          key: ValueKey('faint'),
          style: TextStyle(color: Color(0xFFCCCCCC), fontSize: 14),
        ),
        FilledButton(
          key: const ValueKey('save'),
          style: FilledButton.styleFrom(backgroundColor: _brand, foregroundColor: Colors.white, disabledBackgroundColor: const Color(0xFFDDDDDD)),
          onPressed: enabled ? () {} : null,
          child: const Text('Save'),
        ),
        SizedBox(height: gap),
        OutlinedButton(key: const ValueKey('pin'), onPressed: () {}, child: const Text('Change PIN')),
        Container(
          key: const ValueKey('card'),
          padding: const EdgeInsets.all(16),
          color: const Color(0xFFEEEEEE),
          child: Container(key: const ValueKey('dot'), width: 24, height: 24, color: _brand),
        ),
        Stack(
          children: [
            Container(width: 200, height: 40, color: const Color(0xFF000000)),
            const Positioned(
              left: 8,
              top: 8,
              child: Text(
                'On photo',
                key: ValueKey('over'),
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        Container(
          width: 200,
          height: 40,
          decoration: const BoxDecoration(gradient: LinearGradient(colors: [Colors.red, Colors.blue])),
          child: const Text(
            'Gradient',
            key: ValueKey('gradient'),
            style: TextStyle(color: Colors.white),
          ),
        ),
        const Icon(Icons.star, key: ValueKey('star'), color: _brand),
        TextField(
          key: const ValueKey('name'),
          controller: TextEditingController(text: 'An'),
          style: const TextStyle(color: _brand, fontSize: 18),
        ),
      ],
    ),
  ),
);

class _Provider extends BistProvider {
  final _tmp = Directory.systemTemp.createTempSync('bist_look');
  @override
  Future<Directory> tempDir() async => _tmp;
}

var _gid = 0;

/// Runs [steps] as one test on [app]
Future<BistResult> _run(WidgetTester tester, Widget app, List<BistAction> steps, {Map<String, Object?>? data}) async {
  await tester.pumpWidget(app);
  final s = BistScript(
    id: 'look',
    name: 'Look ${_gid++}',
    data: data,
    units: [BistCase(id: 'c', name: 'c', steps: steps)],
  );
  expect(BistScript.validate(s.toRootJson()), isEmpty);
  Bist.instance
    ..clear()
    ..add(s);
  BistResult? rs;
  Bist.instance.run(s).then((r) => rs = r).ignore();
  final until = DateTime.now().add(const Duration(seconds: 30));
  while (rs == null && DateTime.now().isBefore(until)) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  return rs!.cases.firstWhere((c) => c.unit.id == 'c');
}

/// `expect` on how a widget looks: colour, contrast, font, size, space
void main() {
  final p = _Provider();
  setUp(() {
    Bist.init(provider: p);
    Bist.instance.screenshots = false;
    BistTouch.wait = (d) => Future<void>.delayed(d);
  });

  BistAction look(String id, {String? color, String? background, num? contrast, num? minGap, String? gapTo}) => b.expect(
    b.BistFinder(id: id),
    color: color,
    background: background,
    contrast: contrast,
    minGap: minGap,
    gapTo: gapTo,
    timeout: 100,
  );

  testWidgets('what matches the design passes', (tester) async {
    final r = await _run(
      tester,
      _app(),
      data: {'brand': '#8A3324'},
      [
        b.expect(
          b.BistFinder(id: 'title'),
          color: '#1D1D1F',
          background: '#FFFBF5',
          font: 'Be Vietnam Pro',
          fontSize: 20,
          fontWeight: 700,
          contrast: 4.5,
        ),
        b.expect(
          b.BistFinder(id: 'save'),
          color: '#FFFFFF',
          background: '{{data.brand}}',
          minHeight: 48,
          enabled: true,
        ),
        look('save', minGap: 12, gapTo: 'pin'),
        look('dot', background: '#8A3324', minGap: 16, gapTo: 'card'),
        b.expect(b.BistFinder(id: 'dot'), width: 24, height: 24),
        look('over', background: '#000000', contrast: 20),
        look('star', color: '#8A3324'),
        b.expect(
          b.BistFinder(id: 'name'),
          color: '#8A3324',
          fontSize: 18,
          value: 'An',
        ),
        b.notExpect(b.BistFinder(id: 'title'), color: '#8A3324', timeout: 100),
      ],
    );
    expect(r.error, isNull);
    expect(r.status, BistStatus.passed);
  });

  testWidgets('a disabled button has its own colour', (tester) async {
    final r = await _run(tester, _app(enabled: false), [b.expect(b.BistFinder(id: 'save'), enabled: false, background: '#DDDDDD', timeout: 100)]);
    expect(r.error, isNull);
  });

  for (final (name, step, error) in <(String, BistAction, String)>[
    ('colour', look('title', color: '#8A3324'), 'color #1D1D1F (expected #8A3324)'),
    ('contrast', look('faint', contrast: 4.5), RegExp.escape('contrast 1.')),
    ('font', b.expect(b.BistFinder(id: 'title'), font: 'Nunito', timeout: 100), 'font BeVietnamPro_700 (expected Nunito)'),
    ('size', b.expect(b.BistFinder(id: 'dot'), minHeight: 48, timeout: 100), 'height 24 (expected ≥ 48)'),
    ('gap', look('save', minGap: 24, gapTo: 'pin'), 'gap to "pin"'),
    ('padding', look('dot', minGap: 20, gapTo: 'card'), 'gap to "card" 16 (expected ≥ 20)'),
    ('a gradient is not guessed', look('gradient', background: '#FF0000'), 'background can not be read'),
    ('no such widget', look('save', minGap: 8, gapTo: 'nope'), 'gapTo "nope" is not on screen'),
  ]) {
    testWidgets('fails and says what it is now: $name', (tester) async {
      final r = await _run(tester, _app(), [step]);
      expect(r.status, BistStatus.failed);
      expect(r.error, contains(error.replaceAll(r'\', '')));
    });
  }

  testWidgets('two buttons with no space between them', (tester) async {
    final r = await _run(tester, _app(gap: 0), [look('save', minGap: 12, gapTo: 'pin')]);
    expect(r.error, contains('(expected ≥ 12)'));
  });

  group('long text', () {
    const long = 'Nguyễn Thị Phượng Quỳnh Như Trần Đặng Khánh Huyền';
    Widget page(Widget child) => MaterialApp(
      home: Scaffold(
        body: Align(alignment: Alignment.topLeft, child: child),
      ),
    );
    const text = Text(long, key: ValueKey('t'));

    for (final (name, widget, error) in <(String, Widget, String?)>[
      ('wraps', const SizedBox(width: 150, child: text), null),
      ('a box too low', const SizedBox(width: 150, height: 20, child: text), 'text cut: "Nguyễn Thị Phượng Quỳnh Như Tr…" (needs '),
      ('one line, no sign that there is more', const SizedBox(width: 150, child: Text(long, key: ValueKey('t'), maxLines: 1)), 'text cut: "Nguyễn'),
      (
        'shortened on purpose',
        const SizedBox(
          width: 150,
          child: Text(long, key: ValueKey('t'), maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        null,
      ),
      (
        'a clip around it',
        const ClipRect(
          child: SizedBox(width: 400, height: 30, child: OverflowBox(maxHeight: 60, minHeight: 60, child: text)),
        ),
        'outside the box around it',
      ),
      (
        'the edge of the screen',
        Transform.translate(
          offset: const Offset(-20, 0),
          child: const Text('Tên', key: ValueKey('t')),
        ),
        '20 outside the screen',
      ),
      ('half scrolled away', SizedBox(height: 10, child: ListView(children: const [text])), null),
      (
        'an input too low for its line',
        SizedBox(
          width: 200,
          height: 12,
          child: TextField(
            key: const ValueKey('t'),
            controller: TextEditingController(text: 'Ệ'),
            decoration: const InputDecoration.collapsed(hintText: ''),
          ),
        ),
        'typed text (a line needs ',
      ),
    ]) {
      testWidgets(name, (tester) async {
        final r = await _run(tester, page(widget), [b.expect(b.BistFinder(id: 't'), clipped: false, timeout: 100)]);
        expect(r.error, error == null ? isNull : contains(error));
      });
    }

    testWidgets('ellipsis: false asks for the whole text', (tester) async {
      const t = SizedBox(
        width: 150,
        child: Text(long, key: ValueKey('t'), maxLines: 1, overflow: TextOverflow.ellipsis),
      );
      final r = await _run(tester, page(t), [b.expect(b.BistFinder(id: 't'), ellipsis: false, timeout: 100)]);
      expect(r.error, contains('text shortened: "Nguyễn'));
    });

    testWidgets('a layout overflow is told in every mode', (tester) async {
      await tester.pumpWidget(page(const SizedBox()));
      final old = FlutterError.onError;
      FlutterError.onError = (_) {};
      final s = BistScript(
        id: 'overflow',
        name: 'Overflow',
        units: [
          BistCase(
            id: 'c',
            name: 'c',
            steps: [b.expect(b.BistFinder(id: 't'))],
          ),
        ],
      );
      Bist.instance
        ..clear()
        ..add(s);
      BistResult? rs;
      Bist.instance.run(s).then((r) => rs = r).ignore();
      await tester.pump(const Duration(milliseconds: 10));
      await tester.pumpWidget(
        page(
          const SizedBox(
            width: 60,
            child: Row(children: [Text('Một dòng dài', key: ValueKey('t'))]),
          ),
        ),
      );
      for (var i = 0; i < 100 && rs == null; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      FlutterError.onError = old;
      expect(rs!.warnings.join(), contains('RenderFlex overflowed'));
    });
  });

  group('keyboard', () {
    // 800 x 600 at 1.0, the keyboard takes the lower 300; the page does not make room for it
    Widget page() => MaterialApp(
      home: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Column(
          children: [
            const TextField(key: ValueKey('name'), autofocus: true),
            const SizedBox(height: 330),
            FilledButton(key: const ValueKey('send'), onPressed: () {}, child: const Text('Send')),
          ],
        ),
      ),
    );

    Future<BistResult> run(WidgetTester tester, List<BistAction> steps, {bool open = true}) {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(800, 600)
        ..viewInsets = FakeViewPadding(bottom: open ? 300 : 0);
      addTearDown(tester.view.reset);
      return _run(tester, page(), steps);
    }

    testWidgets('open, the input is above it and the button is under it', (tester) async {
      final ok = await run(tester, [
        b.expect(b.BistFinder(id: 'name'), keyboard: true, aboveKeyboard: true, focused: true, timeout: 200),
        b.expect(b.BistFinder(id: 'send'), aboveKeyboard: false, timeout: 200),
      ]);
      expect(ok.error, isNull);
    });

    testWidgets('a covered button fails and the keyboard stays open', (tester) async {
      final r = await run(tester, [b.expect(b.BistFinder(id: 'send'), aboveKeyboard: true, timeout: 800)]);
      expect(r.error, contains('the keyboard covers '));
      expect(FocusManager.instance.primaryFocus?.context?.findAncestorWidgetOfExactType<TextField>()?.key, const ValueKey('name'));
    });

    testWidgets('closed', (tester) async {
      expect((await run(tester, [b.expect(b.BistFinder(id: 'name'), keyboard: false, timeout: 200)], open: false)).error, isNull);
      expect(
        (await run(tester, [b.expect(b.BistFinder(id: 'name'), aboveKeyboard: true, timeout: 200)], open: false)).error,
        contains('the keyboard is closed'),
      );
    });
  });

  test('wrong values are refused when the script loads', () {
    String err(Map<String, Object?> args) {
      try {
        BistAction.custom('expect', args);
        return BistScript.validate({
          'bist': '1.1',
          'type': 'script',
          'id': 's',
          'name': 'S',
          'units': [
            {
              'type': 'case',
              'name': 'C',
              'steps': [
                {'cmd': 'expect', ...args},
              ],
            },
          ],
        }).join('\n');
      } on ArgumentError catch (e) {
        return '$e';
      }
    }

    expect(err({'id': 'a', 'color': 'red'}), contains('color must be a colour like'));
    expect(err({'id': 'a', 'color': '{{data.brand}}'}), isEmpty);
    expect(err({'id': 'a', 'contrast': 40}), contains('contrast must be 1..21'));
    expect(err({'id': 'a', 'fontWeight': 50}), contains('fontWeight must be 100..900'));
    expect(err({'id': 'a', 'minGap': 8}), contains('minGap and gapTo go together'));
    expect(err({'id': 'a', 'clipped': 'no'}), contains('clipped must be true / false'));
    expect(err({'id': 'a', 'aboveKeyboard': true, 'keyboard': false}), contains('aboveKeyboard needs the keyboard open'));
    expect(err({'route': '/a', 'color': '#FFFFFF'}), contains('color needs a widget to check'));
  });

  test('written as format 1.1 only when used', () {
    String format(BistAction s) =>
        '${BistScript(
          name: 'S',
          units: [
            BistCase(name: 'C', steps: [s]),
          ],
        ).toRootJson()['bist']}';
    expect(format(b.expect(b.BistFinder(id: 'a'))), '1.0');
    expect(format(b.expect(b.BistFinder(id: 'a'), color: '#FFFFFF')), '1.1');
  });
}
