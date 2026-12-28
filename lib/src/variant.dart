part of '../flutter_bist.dart';

/// One way to go through a script: a language of its `locales` and a screen size of its `sizes` ([Bist.variantsOf])
class BistVariant {
  /// Language the app is put in for the run; `null`: the script has none, the app stays as it is
  final String? locale;

  /// Screen size the app is shown at; `null`: the screen as it is
  final BistSize? size;

  /// The first one of a run goes through everything asked for; the others only through the screens, and look for texts that are
  /// cut, not translated, and screens that overflow
  final bool isFirst;

  const BistVariant({this.locale, this.size, this.isFirst = true});

  /// `en · desktop`; empty when it has neither
  String get label => [?locale, ?size?.name].join(' · ');

  @override
  String toString() => 'BistVariant($label)';
}

/// The runs that cover the languages and screen sizes of a script
extension BistVariants on Bist {
  /// What a run of [node] goes through: the first language in every size, then each other language in `phone` (else in the first
  /// size). [locales], [sizes]: only these of the script. A [BistRunMode.quick] run: the first one only.
  List<BistVariant> variantsOf(BistUnit node, {BistRunMode mode = BistRunMode.full, List<String>? locales, List<String>? sizes}) {
    final script = _unwrap(node).script;
    if (script == null) return const [BistVariant()];
    final all = [
      ?script.locale,
      for (final l in script.locales)
        if (script.locale == null || !sameLocale(l, script.locale!)) l,
    ];
    final l = locales == null
        ? all
        : [
            for (final x in all)
              if (locales.any((y) => sameLocale(x, y))) x,
          ];
    final own = [for (final x in script.sizes) ?BistSize.parse(x)];
    final s = sizes == null
        ? own
        : [
            for (final x in own)
              if (sizes.contains(x.name)) x,
          ];
    final first = l.firstOrNull ?? script.locale;
    final small = s.where((x) => x.name == 'phone').firstOrNull ?? s.firstOrNull;
    return [
      BistVariant(locale: first, size: s.firstOrNull),
      if (mode != BistRunMode.quick) ...[
        for (final x in s.skip(1)) BistVariant(locale: first, size: x, isFirst: false),
        for (final x in l.skip(1)) BistVariant(locale: x, size: small, isFirst: false),
      ],
    ];
  }

  /// What is wrong with the languages, sizes asked for ([variantsOf]); empty: nothing
  List<String> variantErrors(BistUnit node, {List<String>? locales, List<String>? sizes}) {
    final script = _unwrap(node).script;
    final l = {?script?.locale, ...?script?.locales}, s = {for (final x in script?.sizes ?? const <String>[]) x.split('=').first};
    return [
      if (locales != null && locales.isEmpty) 'locales: choose at least one',
      if (sizes != null && sizes.isEmpty) 'sizes: choose at least one',
      for (final x in locales ?? const <String>[])
        if (!l.any((y) => sameLocale(x, y))) 'locale "$x" is not one of the script: ${l.isEmpty ? 'it has none' : l.join(', ')}',
      for (final x in sizes ?? const <String>[])
        if (!s.contains(x)) 'size "$x" is not one of the script: ${s.isEmpty ? 'it has none' : s.join(', ')}',
    ];
  }

  /// What the run of [v], not the first one, goes through of [asked]: the parts in the group of screens (a script without that
  /// group: all of it), and what is only for a size the first run did not have
  List<BistUnit> _partsFor(BistVariant v, List<BistUnit> asked, BistVariant first) {
    final script = asked.first.script!;
    final screens = script.units.where((u) => script.id != null && u.id == '${script.id}.screens').firstOrNull;
    final parts = <BistUnit>[];
    void add(BistUnit u) {
      if (!parts.any((p) => u.path.any((x) => identical(x, p)))) parts.add(u);
    }

    for (final u in asked) {
      if (screens == null || u.path.any((x) => identical(x, screens))) {
        u.runParts.forEach(add);
      } else if (identical(u, script)) {
        add(screens);
      }
    }
    if (v.size != null && v.locale == first.locale) {
      for (final u in asked) {
        for (final p in u.runParts) {
          for (final c in p is BistSuite ? p.cases : [p as BistCase]) {
            final only = c.effectiveSizes;
            if (only.isNotEmpty && !only.contains(first.size?.name) && only.contains(v.size!.name)) add(c);
          }
        }
      }
    }
    return parts;
  }

  /// Runs [node] in each language and screen size of its script ([variantsOf]), one run after the other: the first one as [run]
  /// does, the others only through its screens. A script without `locales`, `sizes`: the one run.
  Future<List<BistResult>> runVariants(
    BistUnit node, {
    Map<String, Object?>? settings,
    Iterable<BistUnit>? only,
    BistRunMode mode = BistRunMode.full,
    List<String>? locales,
    List<String>? sizes,
  }) async {
    node = _unwrap(node);
    final all = variantsOf(node, mode: mode, locales: locales, sizes: sizes);
    final results = [await run(node, settings: settings, only: only, mode: mode, variant: all.first)];
    if (!_results.contains(results.first)) return results; // not run: wrong settings, another run in progress…
    for (final v in all.skip(1)) {
      if (results.last.stopped) break;
      final parts = _partsFor(v, only?.toList() ?? [node], all.first);
      if (parts.isEmpty) continue;
      results.add(await run(node, settings: settings, only: parts, variant: v));
    }
    return results;
  }
}

/// Shows the app ([child]) at a screen size of the script while it is tested: laid out as on that screen, made smaller when the
/// window has less room, on a dark background. Part of `BistView.overlay`; the app is never built again when it changes.
///
/// The app sees the size in `MediaQuery`. Code that reads the window itself (`View.of(context).physicalSize`) sees the real one.
class BistScreenFrame extends StatelessWidget {
  final Widget child;

  const BistScreenFrame({super.key, required this.child});

  static final _size = ValueNotifier<BistSize?>(null);
  static _RenderFrame? _render;

  /// The size the app is shown at now; `null`: that of the screen
  static BistSize? get size => _render == null ? null : _size.value;

  /// Where the app is in the window; `null`: everywhere
  static Rect? get rect => size == null ? null : _render?._frame;

  /// How much smaller the app is drawn than it is laid out (1: as it is)
  static double get scale => size == null ? 1 : _render!._scale;

  /// The kind of screen the window is: a real phone runs the `phone` size as it is
  static String _kindOf(Size s) => s.width >= 1024 && s.height >= 600
      ? 'desktop'
      : s.shortestSide >= 600
      ? 'tablet'
      : 'phone';

  /// `{{env:size}}`: the size of the run, else the kind of screen the window is
  static String? sizeName(BistSize? size) {
    final window = WidgetsBinding.instance.platformDispatcher.views.firstOrNull;
    return size?.name ?? (window == null ? null : _kindOf(window.physicalSize / window.devicePixelRatio));
  }

  /// Shows the app at [size] (`null`: as the window is). Returns why it can't
  static String? _show(BistSize? size, Size? window) {
    // The screen is one of that kind already: tested as it really is
    if (size != null && kBistSizes.containsKey(size.name) && window != null && _kindOf(window) == size.name) size = null;
    if (size != null && _render == null) return 'The size "${size.name}" needs BistView.overlay around the app (MaterialApp.builder)';
    _size.value = size;
    return null;
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _size,
    child: child,
    builder: (context, size, child) {
      // Always the same widgets around the app, so that it keeps its state
      final data = MediaQuery.maybeOf(context) ?? MediaQueryData.fromView(View.of(context));
      var framed = data;
      if (size != null) {
        final (frame, scale) = _place(data.size, size);
        framed = data.copyWith(
          size: Size(size.width, size.height),
          padding: EdgeInsets.zero,
          viewPadding: EdgeInsets.zero,
          viewInsets: EdgeInsets.only(bottom: math.max(0, data.viewInsets.bottom - (data.size.height - frame.bottom)) / scale),
        );
      }
      return _Frame(
        size: size,
        child: MediaQuery(data: framed, child: child!),
      );
    },
  );

  static (Rect, double) _place(Size window, BistSize size) {
    final scale = math.min(1.0, math.min(window.width / size.width, window.height / size.height));
    final own = Size(size.width, size.height) * scale;
    return (Offset((window.width - own.width) / 2, (window.height - own.height) / 2) & own, scale);
  }
}

class _Frame extends SingleChildRenderObjectWidget {
  final BistSize? size;

  const _Frame({required this.size, required super.child});

  @override
  _RenderFrame createRenderObject(BuildContext context) => _RenderFrame(size);

  @override
  void updateRenderObject(BuildContext context, _RenderFrame renderObject) => renderObject.own = size;
}

class _RenderFrame extends RenderProxyBox {
  _RenderFrame(this._own);

  BistSize? _own;
  double _scale = 1;
  Offset _offset = Offset.zero;

  set own(BistSize? v) {
    if (v == _own) return;
    _own = v;
    markNeedsLayout();
  }

  /// In the window
  Rect get _frame => MatrixUtils.transformRect(getTransformTo(null), _offset & Size(_own?.width ?? 0, _own?.height ?? 0) * _scale);

  Matrix4 get _matrix => Matrix4.diagonal3Values(_scale, _scale, 1)..setTranslationRaw(_offset.dx, _offset.dy, 0);

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    BistScreenFrame._render = this;
  }

  @override
  void detach() {
    super.detach();
    if (identical(BistScreenFrame._render, this)) BistScreenFrame._render = null;
  }

  @override
  void performLayout() {
    final own = _own;
    if (own == null) {
      _scale = 1;
      _offset = Offset.zero;
      super.performLayout();
      return;
    }
    size = constraints.biggest;
    final (frame, scale) = BistScreenFrame._place(size, own);
    _scale = scale;
    _offset = frame.topLeft;
    child?.layout(BoxConstraints.tight(Size(own.width, own.height)));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (_own == null) return super.hitTestChildren(result, position: position);
    return result.addWithPaintTransform(
      transform: _matrix,
      position: position,
      hitTest: (result, p) => (Offset.zero & Size(_own!.width, _own!.height)).contains(p) && (child?.hitTest(result, position: p) ?? false),
    );
  }

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) {
    if (_own != null) transform.multiply(_matrix);
  }

  @override
  Rect? describeApproximatePaintClip(RenderObject child) => _own == null ? null : _offset & Size(_own!.width, _own!.height) * _scale;

  @override
  bool get alwaysNeedsCompositing => _own != null;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_own == null) {
      layer = null;
      return super.paint(context, offset);
    }
    context.canvas.drawRect(offset & size, Paint()..color = const Color(0xFF263238));
    layer = context.pushTransform(true, offset, _matrix, (context, offset) {
      context.pushClipRect(true, offset, Offset.zero & Size(_own!.width, _own!.height), super.paint);
    }, oldLayer: layer as TransformLayer?);
  }
}

/// Runs that are not the first one ([BistVariant.isFirst]): what looks wrong on the screens the steps go through, said once a run
extension _BistVariantLook on _BistExecutor {
  /// Looks at the screen after a step of [r]; [before]: errors of the app the run had before it
  Future<void> _lookOver(BistResult r, String step) async {
    final found = <String>[];
    void add(String s) {
      if (_seenLooks.add(s)) found.add(s);
    }

    for (final e in _variantErrors?.found ?? const <String>[]) {
      add('the app: $e');
    }
    final others = _otherTexts;
    for (final e in _BistExecutor._all((e) => e.widget is Text || e.widget is EditableText)) {
      final isText = e.widget is Text;
      final says = isText ? _W.textOf(e)?.trim() ?? '' : '';
      if (isText && says.isEmpty || _BistExecutor._visible([e]).isEmpty) continue;
      for (final c in _Look.unreadTexts(e).cut) {
        add('text cut: ${_mask(c)}');
      }
      if (others[says] case final locale?) add('text in $locale: "$says"');
    }
    if (found.isEmpty) return;
    final shot = bist.screenshots ? await _shot(r, 'shot_look_$step.jpg') : null;
    (_looks[r] ??= []).addAll(found);
    _write(r, 'step', ['$step ! ${found.join('\n   ! ')}', if (shot != null) '   shot: shot_look_$step.jpg'].join('\n'));
    Bist._print({'case': r.number, 'step': step, 'look': found, 'shot': ?shot});
  }

  /// Texts of the script in the language it is written for that say something else in the one of this run → that language
  Map<String, String> get _otherTexts => _others ??= {
    if (result.unit.script case final s?)
      if ((s.locale, result.variant?.locale) case (final from?, final to?) when !sameLocale(from, to))
        for (final t in s.texts.values)
          if ((_textIn(t, from), _textIn(t, to)) case (final a?, final b?) when a != b && !a.contains('{{') && !s.texts.values.any((x) => _textIn(x, to) == a))
            a: from,
  };
}

/// The text of [of] (language → text) in [locale]: that very language, else one it is a part of (`vi` for `vi-VN`)
String? _textIn(Map<String, String> of, String locale) {
  final key =
      of.keys.where((k) => k.toLowerCase().replaceAll('_', '-') == locale.toLowerCase().replaceAll('_', '-')).firstOrNull ??
      of.keys.where((k) => sameLocale(k, locale)).firstOrNull;
  return key == null ? null : of[key];
}
