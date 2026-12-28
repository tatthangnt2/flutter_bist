import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bist/flutter_bist.dart' hide expect;
import 'package:flutter_bist/flutter_bist.dart' as b;
import 'package:flutter_test/flutter_test.dart';

final _locale = ValueNotifier('vi');

class _Provider extends BistProvider {
  final _tmp = Directory.systemTemp.createTempSync('bist_variant');
  @override
  Future<Directory> tempDir() async => _tmp;
  @override
  String? get currentLocale => _locale.value;
  @override
  Future<String?> switchLocale(String code) async => _locale.value = code;
}

const _close = {'vi': 'Đóng', 'en': 'Close', 'ja': '閉じる'};

/// Runs of a script in its languages and screen sizes
void main() {
  /// Each tap: `<language> <width the app sees>`
  final taps = <String>[];
  var starts = 0;
  Widget Function(BuildContext)? extra;

  setUp(() {
    taps.clear();
    starts = 0;
    extra = null;
    _locale.value = 'vi';
    Bist.init(provider: _Provider());
    Bist.instance
      ..screenshots = false
      ..clearResults();
    BistTouch.wait = (d) => Future<void>.delayed(d);
  });

  BistScript load({List<BistUnit>? screens, List<BistUnit>? flows, List<String>? sizes, List<String>? locales = const ['vi', 'en', 'ja']}) {
    final s = BistScript(
      id: 'p',
      name: 'P',
      locale: 'vi',
      locales: locales,
      sizes: sizes ?? ['phone', 'desktop'],
      texts: {'close': _close},
      units: [
        BistSuite(
          id: 'p.screens',
          name: 'screens',
          units:
              screens ??
              [
                BistCase(
                  id: 'home',
                  name: 'home',
                  steps: [b.tap(b.BistFinder(label: '{{arb.close}}'))],
                ),
              ],
        ),
        BistSuite(
          id: 'p.workflows',
          name: 'workflows',
          units:
              flows ??
              [
                BistCase(
                  id: 'flow',
                  name: 'flow',
                  steps: [b.tap(b.BistFinder(id: 'flow'))],
                ),
              ],
        ),
      ],
    );
    expect(BistScript.validate(s.toRootJson()), isEmpty);
    expect(BistScript.fromJson(s.toRootJson()).toRootJson(), s.toRootJson());
    Bist.instance
      ..clear()
      ..add(s);
    return s;
  }

  Future<T> wait<T>(WidgetTester tester, Future<T> f) async {
    T? rs;
    Object? error;
    f
        .then<void>(
          (r) => rs = r,
          onError: (Object e) {
            error = e;
          },
        )
        .ignore();
    final until = DateTime.now().add(const Duration(seconds: 60));
    while (rs == null && error == null && DateTime.now().isBefore(until)) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    if (error != null) throw error!;
    return rs as T;
  }

  Future<void> open(WidgetTester tester, {bool overlay = true}) => tester.pumpWidget(
    ValueListenableBuilder(
      valueListenable: _locale,
      builder: (_, locale, _) => MaterialApp(
        builder: overlay ? BistView.overlay : null,
        home: _Home(
          onStart: () => starts++,
          child: Builder(
            builder: (context) => Column(
              children: [
                TextButton(onPressed: () => taps.add('$locale ${MediaQuery.sizeOf(context).width.round()}'), child: Text(_close[locale]!)),
                TextButton(key: const Key('flow'), onPressed: () => taps.add('flow $locale'), child: const Text('1')),
                ?extra?.call(context),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  testWidgets('first language in every size, the others in phone; only the first goes through the workflows', (tester) async {
    final s = load();
    await open(tester);
    final rs = await wait(tester, Bist.instance.runVariants(s));
    expect([for (final r in rs) r.variant!.label], ['vi · phone', 'vi · desktop', 'en · phone', 'ja · phone']);
    expect([for (final r in rs) r.status], everyElement(BistStatus.passed));
    expect(taps, ['vi 390', 'flow vi', 'vi 1280', 'en 390', 'ja 390']);
    expect(starts, 1, reason: 'the app keeps its state');
    expect(_locale.value, 'vi');
    expect(BistScreenFrame.size, isNull);
    expect(rs[1].find(s.findId('flow')!)?.status ?? BistStatus.none, BistStatus.none);
    expect(rs[2].toJUnit(), allOf(contains('name="locale" value="en"'), contains('(en · phone)')));
  });

  testWidgets('quick: the first one only; chosen languages, sizes', (tester) async {
    final s = load();
    List<String> of({BistRunMode mode = BistRunMode.full, List<String>? locales, List<String>? sizes}) => [
      for (final v in Bist.instance.variantsOf(s, mode: mode, locales: locales, sizes: sizes)) v.label,
    ];
    expect(of(mode: BistRunMode.quick), ['vi · phone']);
    expect(of(locales: ['en']), ['en · phone', 'en · desktop']);
    expect(of(locales: ['vi', 'en'], sizes: ['desktop']), ['vi · desktop', 'en · desktop']);
    expect(Bist.instance.variantErrors(s, locales: ['fr'], sizes: ['watch']), [contains('vi, en, ja'), contains('phone, desktop')]);
    await open(tester);
    final rs = await wait(tester, Bist.instance.runVariants(s, locales: ['en'], sizes: ['desktop']));
    expect(rs, hasLength(1));
    expect(taps, ['en 1280', 'flow en']);
  });

  testWidgets('a test for one size, one language', (tester) async {
    final s = load(
      sizes: ['phone', 'desktop'],
      locales: ['vi', 'en'],
      screens: [
        BistCase(
          id: 'wide',
          name: 'wide',
          sizes: ['desktop'],
          steps: [b.tap(b.BistFinder(label: '{{arb.close}}'))],
        ),
        BistCase(
          id: 'after',
          name: 'after',
          needs: ['wide'],
          steps: [b.tap(b.BistFinder(id: 'flow'))],
        ),
        BistCase(
          id: 'ja',
          name: 'ja',
          locale: 'ja',
          steps: [b.tap(b.BistFinder(label: '閉じる'))],
        ),
      ],
      flows: [
        BistCase(
          id: 'wideflow',
          name: 'wideflow',
          sizes: ['desktop'],
          steps: [b.tap(b.BistFinder(id: 'flow'))],
        ),
      ],
    );
    await open(tester);
    final rs = await wait(tester, Bist.instance.runVariants(s));
    BistStatus? at(int i, String id) => rs[i].find(s.findId(id)!)?.status;
    expect(
      [
        for (final id in ['wide', 'after', 'ja', 'wideflow']) at(0, id),
      ],
      [BistStatus.notApplicable, BistStatus.notApplicable, BistStatus.passed, BistStatus.notApplicable],
    );
    expect(
      [
        for (final id in ['wide', 'after', 'ja', 'wideflow']) at(1, id),
      ],
      [BistStatus.passed, BistStatus.passed, BistStatus.passed, BistStatus.passed],
    );
    expect(at(2, 'ja'), BistStatus.notApplicable);
    expect(Bist.instance.lastStatus(s.findId('wide')!), BistStatus.passed, reason: 'what ran counts, not where it does not apply');
  });

  testWidgets('env.size, env.locale; a test that fails gives its language back', (tester) async {
    final s = load(
      locales: ['vi', 'en'],
      screens: [
        BistCase(
          id: 'said',
          name: 'said',
          steps: [
            b.getEnv('s', 'size'),
            b.getEnv('l', 'locale'),
            b.log('is {{s}} {{l}}'),
            b.locale('ja'),
            b.tap(b.BistFinder(id: 'none'), timeout: 100),
          ],
        ),
        BistCase(
          id: 'after',
          name: 'after',
          steps: [b.tap(b.BistFinder(label: '{{arb.close}}'))],
        ),
      ],
    );
    await open(tester);
    final printed = <String>[];
    await wait(tester, runZoned(() => Bist.instance.runVariants(s), zoneSpecification: ZoneSpecification(print: (_, _, _, line) => printed.add(line))));
    expect([for (final m in printed) ?RegExp(r'is (\w+ \w+)').firstMatch(m)?[1]], containsAll(<String>['phone vi', 'desktop vi', 'phone en']));
    expect(taps.where((t) => !t.startsWith('flow')).toSet(), {'vi 390', 'vi 1280', 'en 390'});
  });

  testWidgets('needs review: text cut, not translated, a screen that overflows', (tester) async {
    final s = load(sizes: ['phone'], locales: ['vi', 'en']);
    extra = (context) => _locale.value == 'vi'
        ? const SizedBox()
        : Column(
            children: [
              const Text('Đóng'),
              const SizedBox(width: 40, height: 10, child: Text('A text that is long', softWrap: false)),
              const SizedBox(width: 100, child: Row(children: [SizedBox(width: 160, height: 5)])),
            ],
          );
    await open(tester);
    final old = FlutterError.onError;
    FlutterError.onError = (_) {};
    final rs = await wait(tester, Bist.instance.runVariants(s));
    FlutterError.onError = old;
    expect(rs.first.status, BistStatus.passed);
    final r = rs[1].find(s.findId('home')!)!;
    expect(r.status, BistStatus.review);
    expect(r.error, allOf(contains('text in vi: "Đóng"'), contains('text cut: "A text that is long"'), contains('overflowed')));
    expect(rs[1].status, BistStatus.review);
  });

  testWidgets('a test that failed in one language stays failed in the list', (tester) async {
    final s = load(
      sizes: ['phone'],
      screens: [
        BistCase(
          id: 'x',
          name: 'x',
          steps: [b.tap(b.BistFinder(label: 'Close'), timeout: 300)],
        ),
      ],
    );
    await open(tester);
    final rs = await wait(tester, Bist.instance.runVariants(s));
    expect([for (final r in rs) r.find(s.findId('x')!)!.status], [BistStatus.failed, BistStatus.passed, BistStatus.failed]);
    expect(Bist.instance.lastStatus(s.findId('x')!), BistStatus.failed);
  });

  testWidgets('without BistView.overlay: the first run on the screen as it is, said; no other size', (tester) async {
    final s = load(locales: null);
    await open(tester, overlay: false);
    final rs = await wait(tester, Bist.instance.runVariants(s));
    expect(taps, ['vi 800', 'flow vi']);
    expect(rs.first.warnings, contains(contains('BistView.overlay')));
    expect(rs[1].error, contains('BistView.overlay'));
  });

  testWidgets('sizes are measured as laid out, not as drawn', (tester) async {
    final s = load(
      locales: null,
      sizes: ['desktop'],
      screens: [
        BistCase(
          id: 'w',
          name: 'w',
          steps: [
            BistAction.fromJson(const {'cmd': 'expect', 'id': 'box', 'width': 1200, 'height': 50}),
          ],
        ),
      ],
    );
    extra = (_) => const SizedBox(key: Key('box'), width: 1200, height: 50, child: Text('.'));
    await open(tester);
    expect((await wait(tester, Bist.instance.runVariants(s))).single.status, BistStatus.passed);
  });

  testWidgets('the run dialog: languages and sizes to choose from', (tester) async {
    load();
    await open(tester);
    await tester.tap(find.text('BIST'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.play_arrow_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('All in vi · phone, then the screens in vi · desktop, en · phone, ja · phone'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('bist-locale-vi')));
    await tester.tap(find.byKey(const ValueKey('bist-locale-ja')));
    await tester.tap(find.byKey(const ValueKey('bist-size-desktop')));
    await tester.pump();
    expect(find.text('Runs in en · phone'), findsOneWidget);
  });

  testWidgets('the run dialog with many choices: all or only the first language, Run stays in sight', (tester) async {
    load(locales: ['vi', 'en', 'ja', 'km', 'ko', 'lo', 'my', 'si', 'th', 'zh']);
    await open(tester);
    await tester.tap(find.text('BIST'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.play_arrow_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('Languages (10/10)', findRichText: true), findsOneWidget);
    expect(find.text('11 runs: all in vi · phone, then only the screens in the other 10'), findsOneWidget);
    final run = find.byKey(const ValueKey('bist-run'));
    expect(run.hitTestable(), findsOneWidget, reason: 'above what scrolls');

    await tester.tap(find.byKey(const ValueKey('bist-locale-all')));
    await tester.pump();
    expect(find.text('Languages (1/10)', findRichText: true), findsOneWidget);
    expect(find.text('All in vi · phone, then the screens in vi · desktop'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('bist-locale-all')));
    await tester.pump();
    expect(find.text('Languages (10/10)', findRichText: true), findsOneWidget);
  });

  test('sizes, locales, texts: checked', () {
    List<String> of(Map<String, Object?> more, [Map<String, Object?> unit = const {}]) => BistScript.validate({
      'bist': '1.1',
      'type': 'script',
      'id': 'a',
      'name': 'A',
      ...more,
      'units': [
        {
          'type': 'case',
          'name': 'T',
          ...unit,
          'steps': [
            {'cmd': 'back'},
          ],
        },
      ],
    });
    expect(
      of(
        {
          'locale': 'vi',
          'locales': ['vi', 'en'],
          'sizes': ['phone', 'fold=344x882'],
          'texts': {'close': _close},
        },
        {
          'sizes': ['fold'],
        },
      ),
      isEmpty,
    );
    expect(
      of({
        'sizes': ['watch'],
      }).single,
      contains('size "watch" must be phone, tablet, desktop'),
    );
    expect(
      of(
        {
          'sizes': ['phone'],
        },
        {
          'sizes': ['desktop'],
        },
      ).single,
      contains('is not one of the script: phone'),
    );
    expect(
      of({
        'locales': ['vi'],
      }).single,
      contains('needs locale'),
    );
    expect(
      of({
        'texts': {'close': <String, String>{}},
      }).single,
      contains('arb.close has no text'),
    );
  });

  test('localeWarnings: steps of screens found by a text of the first language', () {
    final s = load(
      screens: [
        BistCase(
          id: 'x',
          name: 'x',
          steps: [
            b.tap(b.BistFinder(label: 'Đóng')),
            b.tap(b.BistFinder(label: '{{arb.close}}')),
          ],
        ),
      ],
    );
    expect(localeWarnings(s.toRootJson()).single, contains('1 steps of screens find by a text written in vi, not found in en, ja'));
  });
}

class _Home extends StatefulWidget {
  final VoidCallback onStart;
  final Widget child;
  const _Home({required this.onStart, required this.child});
  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  @override
  void initState() {
    super.initState();
    widget.onStart();
  }

  @override
  Widget build(BuildContext context) => Scaffold(body: widget.child);
}
