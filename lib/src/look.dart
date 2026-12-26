part of '../flutter_bist.dart';

/// Reads how a widget is drawn from the widget tree: text style, colour behind it, size, distance to another widget.
/// What it can not read (an image, a gradient, a shader behind the text) is said so, never guessed.
abstract final class _Look {
  static const _unreadable = Object();

  static final _hexColor = RegExp(r'^#([0-9A-Fa-f]{6}|[0-9A-Fa-f]{8})$');

  static String hex(Color c) {
    final v = c.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase();
    return '#${v.startsWith('FF') ? v.substring(2) : v}';
  }

  static Color? _parse(String s) => _hexColor.hasMatch(s) ? Color(int.parse(s.substring(1).padLeft(8, 'F'), radix: 16)) : null;

  static bool _same(Color a, Color b) {
    final x = a.toARGB32(), y = b.toARGB32();
    return [0, 8, 16, 24].every((i) => (((x >> i) & 0xFF) - ((y >> i) & 0xFF)).abs() <= 1);
  }

  /// The first text drawn in [e] (what is typed, for an input) with its full style; an icon when there is no text
  static (Element, TextStyle)? textOf(Element e) {
    (Element, TextStyle)? typed, text, icon;
    void visit(Element x, bool inIcon) {
      if (typed != null) return;
      final w = x.widget;
      if (w is Offstage && w.offstage) return;
      if (w is EditableText) {
        typed = (x, w.style);
        return;
      }
      if (w is RichText) {
        final style = _leaf(w.text, const TextStyle());
        if (style != null) inIcon ? icon ??= (x, style) : text ??= (x, style);
      }
      x.visitChildren((c) => visit(c, inIcon || w is Icon));
    }

    visit(e, false);
    return typed ?? text ?? icon;
  }

  static TextStyle? _leaf(InlineSpan s, TextStyle base) {
    if (s is! TextSpan) return null;
    final style = base.merge(s.style);
    if ((s.text ?? '').isNotEmpty) return style;
    for (final c in s.children ?? const <InlineSpan>[]) {
      final r = _leaf(c, style);
      if (r != null) return r;
    }
    return null;
  }

  /// What [w] paints behind its child: a [Color], [_unreadable], or null
  static Object? _paint(Widget w) => switch (w) {
    ColoredBox() => w.color,
    PhysicalModel() => w.color,
    PhysicalShape() => w.color,
    DecoratedBox() => w.position == DecorationPosition.background ? _decoration(w.decoration) : null,
    Ink() => _decoration(w.decoration),
    BackdropFilter() || ShaderMask() => _unreadable,
    _ => null,
  };

  static Object? _decoration(Decoration? d) => switch (d) {
    BoxDecoration() => d.image != null || d.gradient != null ? _unreadable : d.color,
    ShapeDecoration() => d.image != null || d.gradient != null ? _unreadable : d.color,
    null => null,
    _ => _unreadable,
  };

  static bool _visiblePaint(Object? p) => p == _unreadable || p is Color && p.a > 0;

  /// The colour behind the text of [e] (or behind [e] when it has none), and the opacity the text is drawn with; the colour
  /// is null when it can not be read
  static (Color?, double) backgroundOf(Element e) {
    var from = textOf(e)?.$1;
    if (from == null) {
      // No text: what the widget itself paints
      void down(Element x) {
        if (from != null) return;
        if (_visiblePaint(_paint(x.widget))) {
          from = x;
          return;
        }
        x.visitChildren(down);
      }

      down(e);
    }
    final start = from ?? e;
    final at = BistTouch.rectOf(start)?.center;
    final layers = <Color>[];
    var opacity = 1.0;
    var done = false, unreadable = false;

    void take(Object? p) {
      if (done || !_visiblePaint(p)) return;
      if (p == _unreadable) {
        done = unreadable = true;
      } else {
        layers.add(p! as Color);
        done = (p as Color).a >= .999;
      }
    }

    take(_paint(start.widget));
    var child = start;
    start.visitAncestorElements((a) {
      final w = a.widget;
      if (w is Stack && at != null) {
        // What lies under it in a Stack: the children before it
        final before = <Element>[];
        var found = false;
        a.visitChildren((c) {
          if (c == child) found = true;
          if (!found) before.add(c);
        });
        for (final c in before.reversed) {
          for (final p in _paintsAt(c, at).reversed) {
            take(p);
          }
        }
      }
      if (!done) {
        if (w is Opacity) opacity *= w.opacity;
        if (w is FadeTransition) opacity *= w.opacity.value;
      }
      take(_paint(w));
      child = a;
      return !done;
    });
    if (unreadable || !done) return (null, opacity);
    var c = layers.last;
    for (final l in layers.reversed.skip(1)) {
      c = Color.alphaBlend(l, c);
    }
    return (c, opacity);
  }

  /// What [root] and the widgets in it paint at [at], in painting order
  static List<Object> _paintsAt(Element root, Offset at) {
    final rs = <Object>[];
    void visit(Element x) {
      final w = x.widget;
      if (w is Offstage && w.offstage) return;
      final p = w is RawImage || w is CustomPaint && w.painter != null || w is Texture ? _unreadable : _paint(w);
      if (_visiblePaint(p) && (BistTouch.rectOf(x)?.contains(at) ?? false)) rs.add(p!);
      x.visitChildren(visit);
    }

    visit(root);
    return rs;
  }

  /// WCAG contrast between the text (or icon) and what is behind it; null when one of them can not be read
  static double? contrastOf(Element e) {
    final fg = textOf(e)?.$2.color;
    final (bg, opacity) = backgroundOf(e);
    if (fg == null || bg == null) return null;
    final a = Color.alphaBlend(fg.withValues(alpha: fg.a * opacity), bg).computeLuminance(), b = bg.computeLuminance();
    return (math.max(a, b) + .05) / (math.min(a, b) + .05);
  }

  /// Rectangle seen by the user: for a button, what it paints, without the invisible margin that makes it easier to tap
  static Rect? _seen(Element e) {
    Element? button = e;
    for (var i = 0; i < 12 && button != null && !_W.isButton(button.widget); i++) {
      final children = <Element>[];
      button.visitChildren(children.add);
      button = children.length == 1 ? children.single : null;
    }
    Rect? r;
    void visit(Element x) {
      if (r != null) return;
      if (_visiblePaint(_paint(x.widget))) {
        r = BistTouch.rectOf(x);
        return;
      }
      x.visitChildren(visit);
    }

    if (button != null && _W.isButton(button.widget)) visit(button);
    return r ?? BistTouch.rectOf(e);
  }

  /// Distance between two widgets; one inside the other: the smallest distance between their edges (its padding)
  static double? gap(Element a, Element b) {
    final g = _gap(a, b);
    return g == null ? null : g / BistScreenFrame.scale;
  }

  static double? _gap(Element a, Element b) {
    final x = _seen(a), y = _seen(b);
    if (x == null || y == null) return null;
    bool holds(Rect o, Rect i) => o.left <= i.left && o.top <= i.top && o.right >= i.right && o.bottom >= i.bottom;
    double inset(Rect o, Rect i) => [i.left - o.left, i.top - o.top, o.right - i.right, o.bottom - i.bottom].reduce(math.min);
    if (holds(x, y)) return inset(x, y);
    if (holds(y, x)) return inset(y, x);
    final dx = math.max(0.0, math.max(x.left - y.right, y.left - x.right)), dy = math.max(0.0, math.max(x.top - y.bottom, y.top - x.bottom));
    return dx > 0 && dy > 0 ? math.sqrt(dx * dx + dy * dy) : math.max(dx, dy);
  }

  /// Texts in [e] the user can not read whole: `cut` in the middle with no sign of it (a box too low or too narrow, an edge),
  /// and `shortened` by an ellipsis on purpose. A list or page scrolled halfway over a text does not cut it.
  static ({List<String> cut, List<String> shortened}) unreadTexts(Element e) {
    final cut = <String>[], shortened = <String>[];
    void visit(Element x) {
      final w = x.widget;
      if (w is Icon || w is Offstage && w.offstage) return;
      if (w is Opacity && w.opacity == 0 || w is FadeTransition && w.opacity.value == 0) return;
      if (w is EditableText) {
        final r = x is StatefulElement && x.state is EditableTextState ? (x.state as EditableTextState).renderEditable : null;
        if (r == null || !r.hasSize) return;
        final line = r.preferredLineHeight;
        if (r.size.height < line - .5) {
          cut.add('typed text (a line needs ${_num(line)}, has ${_num(r.size.height)})');
        } else if (_clipOf(r, r.size) case final why?) {
          cut.add('typed text ($why)');
        }
        return;
      }
      final p = x is RenderObjectElement && w is RichText ? x.renderObject : null;
      if (p is RenderParagraph && p.hasSize && !p.size.isEmpty) {
        final text = p.text.toPlainText(includePlaceholders: false).trim();
        if (text.isNotEmpty) {
          final name = '"${text.length > 30 ? '${text.substring(0, 30)}…' : text}"';
          final need = p.textSize, has = p.size;
          if (p.didExceedMaxLines) {
            (p.overflow == TextOverflow.ellipsis ? shortened : cut).add(name);
          } else if (need.height > has.height + .5 || need.width > has.width + .5) {
            cut.add('$name (needs ${_num(need.width)}x${_num(need.height)}, has ${_num(has.width)}x${_num(has.height)})');
          } else if (_clipOf(p, need) case final why?) {
            cut.add('$name ($why)');
          }
        }
      }
      x.visitChildren(visit);
    }

    visit(e);
    return (cut: cut, shortened: shortened);
  }

  /// What cuts the box of [r] (its content is [content] big): a clip around it or the edge of the screen; null when nothing
  /// does, when a scrolling list is around it, or when it is hidden completely
  static String? _clipOf(RenderBox r, Size content) {
    final box = Offset.zero & content;
    RenderObject child = r;
    for (var a = r.parent; a != null; child = a, a = a.parent) {
      if (a is RenderAbstractViewport) return null;
      final clip = a is RenderView ? Offset.zero & a.size : a.describeApproximatePaintClip(child);
      if (clip == null) continue;
      // In logical pixels for the screen too: the matrix of a RenderView is not part of localToGlobal
      final rect = a is RenderView ? MatrixUtils.transformRect(r.getTransformTo(null), box) : MatrixUtils.transformRect(r.getTransformTo(a), box);
      if (!clip.overlaps(rect)) return null;
      final over = [clip.left - rect.left, clip.top - rect.top, rect.right - clip.right, rect.bottom - clip.bottom].reduce(math.max);
      if (over > .5) return '${_num(over)} outside ${a is RenderView || a is _RenderFrame ? 'the screen' : 'the box around it'}';
    }
    return null;
  }

  /// `packages/ui/Be Vietnam Pro`, `BeVietnamPro_700` (google_fonts) → `bevietnampro`
  static String _font(String f) =>
      f.replaceFirst(RegExp(r'^packages/[^/]+/'), '').replaceFirst(RegExp(r'_(regular|italic|\d{3}(italic)?)$'), '').replaceAll(' ', '').toLowerCase();

  static String _num(double v) => v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);

  /// How [e] looks, short: `color #1D1D1F on #FFFFFF, font Nunito 16 w700, size 120x48`
  static String describe(Element e) {
    final style = textOf(e)?.$2;
    final bg = backgroundOf(e).$1;
    final contrast = contrastOf(e);
    final size = BistTouch.sizeOf(e);
    final unread = unreadTexts(e);
    return [
      if (style?.color != null) 'color ${hex(style!.color!)}',
      'background ${bg == null ? '?' : hex(bg)}',
      if (contrast != null) 'contrast ${contrast.toStringAsFixed(1)}',
      if (style != null) 'font ${style.fontFamily ?? 'default'} ${_num(style.fontSize ?? 14)} w${(style.fontWeight ?? FontWeight.w400).value}',
      if (size != null) 'size ${_num(size.width)}x${_num(size.height)}',
      if (unread.cut.isNotEmpty) 'text cut: ${unread.cut.join('; ')}',
      if (unread.shortened.isNotEmpty) 'text shortened: ${unread.shortened.join('; ')}',
    ].join(', ');
  }

  /// What does not match the look conditions of [step], e.g. `color #1D1D1F (expected #8A3324)`; empty = all match
  static List<String> mismatches(Element e, BistAction step, String Function(String) value, Element? Function(String id) byId) {
    final rs = <String>[];
    void check(String what, String? actual, Object expected, bool ok) {
      if (!ok) rs.add('$what ${actual ?? 'can not be read'} (expected $expected)');
    }

    T? get<T>(String k) => step[k] as T?;
    final text = textOf(e);
    final style = text?.$2;
    if (get<String>('color') case final raw?) {
      final want = value(raw), c = style?.color;
      final w = _parse(want);
      check('color', c == null ? null : hex(c), w == null ? '$want, not a colour' : want, w != null && c != null && _same(c, w));
    }
    if (get<String>('background') case final raw?) {
      final want = value(raw), c = backgroundOf(e).$1;
      final w = _parse(want);
      check('background', c == null ? null : hex(c), w == null ? '$want, not a colour' : want, w != null && c != null && _same(c, w));
    }
    if (get<num>('contrast') case final want?) {
      final c = contrastOf(e);
      check('contrast', c?.toStringAsFixed(2), '≥ $want', c != null && c >= want - .005);
    }
    if (get<String>('font') case final raw?) {
      final want = value(raw), f = style?.fontFamily;
      check('font', style == null ? null : f ?? 'default', want, style != null && _font(f ?? 'default') == _font(want));
    }
    if (get<num>('fontSize') case final want?) {
      final s = style == null ? null : style.fontSize ?? 14;
      check('fontSize', s == null ? null : _num(s), want, s != null && (s - want).abs() < .05);
    }
    if (get<num>('fontWeight') case final want?) {
      final w = style == null ? null : (style.fontWeight ?? FontWeight.w400).value;
      check('fontWeight', w?.toString(), want, w == want);
    }
    final size = BistTouch.sizeOf(e);
    for (final (k, v) in [('width', size?.width), ('height', size?.height)]) {
      final min = 'min${k[0].toUpperCase()}${k.substring(1)}';
      if (get<num>(k) case final want?) check(k, v == null ? null : _num(v), want, v != null && (v - want).abs() <= .5);
      if (get<num>(min) case final want?) check(k, v == null ? null : _num(v), '≥ $want', v != null && v >= want - .5);
    }
    if (step['clipped'] != null || step['ellipsis'] != null) {
      final (:cut, :shortened) = unreadTexts(e);
      for (final (k, what, list) in [('clipped', 'text cut', cut), ('ellipsis', 'text shortened', shortened)]) {
        final want = get<bool>(k);
        if (want == null || want == list.isNotEmpty) continue;
        rs.add(want ? 'no $what' : '$what: ${list.join('; ')}');
      }
    }
    if (get<num>('minGap') case final want?) {
      final id = value(get<String>('gapTo')!);
      final other = byId(id);
      final g = other == null ? null : gap(e, other);
      other == null ? rs.add('gapTo "$id" is not on screen') : check('gap to "$id"', g == null ? null : _num(g), '≥ $want', g != null && g >= want - .5);
    }
    return rs;
  }
}
