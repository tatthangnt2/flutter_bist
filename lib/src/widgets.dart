part of '../flutter_bist.dart';

/// Reads widgets: the app's [BistProvider] first, then the built-in Material / Cupertino rules
class _W {
  _W._();

  static BistProvider get _p => Bist.instance.provider;

  static List<String?> textsOf(Element e) {
    final w = e.widget;
    return _p.textsOf(w) ??
        switch (w) {
          Text() || RichText() => [textOf(e)],
          Tooltip() => [w.message],
          Semantics() => [w.properties.label],
          TextField() => [w.decoration?.labelText, w.decoration?.hintText],
          _ => const [],
        };
  }

  /// Visible text of a `Text` or `RichText` widget (also used for "inside" and screen dumps) – not of the `RichText` that
  /// a `Text` or an `Icon` draws: the text would be found twice
  static String? textOf(Element e) => switch (e.widget) {
    final Text w => w.data ?? w.textSpan?.toPlainText(),
    final RichText w when w.runtimeType != RichText || !_drawnByText(e) => w.text.toPlainText(),
    _ => null,
  };

  /// A `Text` / `Icon` puts only a few widgets of its own above its `RichText`
  static bool _drawnByText(Element e) {
    var drawn = false;
    var left = 16;
    e.visitAncestorElements((a) {
      final w = a.widget;
      drawn = w is Text || w is Icon;
      return !drawn && w is! RichText && --left > 0;
    });
    return drawn;
  }

  static WidgetType? widgetOf(Widget w) => _p.widgetOf(w);

  static bool isButton(Widget w) => widgetOf(w) == WidgetType.button;

  static bool isInput(Widget w) => widgetOf(w) == WidgetType.input;

  static bool isImage(Widget w) => widgetOf(w) == WidgetType.image;

  static bool isDropdown(Widget w) => widgetOf(w) == WidgetType.dropdown;

  /// Where `input` types / picks: a text input or a dropdown
  static bool isField(Widget w) => switch (widgetOf(w)) {
    WidgetType.input || WidgetType.dropdown => true,
    _ => false,
  };

  static bool? isEnabled(Widget w) =>
      _p.isEnabled(w) ??
      switch (w) {
        ButtonStyleButton() => w.enabled,
        IconButton() => w.onPressed != null,
        FloatingActionButton() => w.onPressed != null,
        CupertinoButton() => w.onPressed != null,
        InkWell() => w.onTap != null || w.onLongPress != null,
        GestureDetector() => w.onTap != null || w.onLongPress != null,
        TextField() => w.enabled != false,
        Checkbox() => w.onChanged != null,
        CheckboxListTile() => w.enabled != false && w.onChanged != null,
        CupertinoCheckbox() => w.onChanged != null,
        Switch() => w.onChanged != null,
        SwitchListTile() => w.onChanged != null,
        CupertinoSwitch() => w.onChanged != null,
        _ => null,
      };

  static bool? checkedOf(Widget w) =>
      _p.checkedOf(w) ??
      switch (w) {
        Checkbox() => w.value ?? false,
        CheckboxListTile() => w.value ?? false,
        Switch() => w.value,
        SwitchListTile() => w.value,
        CupertinoSwitch() => w.value,
        CupertinoCheckbox() => w.value ?? false,
        // In a RadioGroup the group has the value: read from the Semantics inside
        // ignore: deprecated_member_use
        Radio() when w.groupValue == null && w.onChanged == null => null,
        // ignore: deprecated_member_use
        RadioListTile() when w.groupValue == null && w.onChanged == null => null,
        // ignore: deprecated_member_use
        Radio() => w.value == w.groupValue,
        // ignore: deprecated_member_use
        RadioListTile() => w.value == w.groupValue,
        Semantics() => w.properties.checked ?? w.properties.toggled,
        _ => null,
      };

  static bool? selectedOf(Widget w) =>
      _p.selectedOf(w) ??
      switch (w) {
        ChoiceChip() => w.selected,
        FilterChip() => w.selected,
        InputChip() => w.selected,
        ListTile() => w.selected,
        Semantics() => w.properties.selected,
        _ => null,
      };

  /// Material icon names usable in `icon:` – for icon-only buttons without text / tooltip / `Key`
  static final icons = <String, IconData>{
    'add': Icons.add,
    'add_circle': Icons.add_circle,
    'arrow_back': Icons.arrow_back,
    'arrow_back_ios': Icons.arrow_back_ios,
    'arrow_back_ios_new': Icons.arrow_back_ios_new,
    'arrow_forward': Icons.arrow_forward,
    'calendar_month': Icons.calendar_month,
    'calendar_today': Icons.calendar_today,
    'camera_alt': Icons.camera_alt,
    'check': Icons.check,
    'chevron_left': Icons.chevron_left,
    'chevron_right': Icons.chevron_right,
    'clear': Icons.clear,
    'close': Icons.close,
    'delete': Icons.delete,
    'edit': Icons.edit,
    'favorite': Icons.favorite,
    'filter_list': Icons.filter_list,
    'first_page': Icons.first_page,
    'home': Icons.home,
    'keyboard_arrow_left': Icons.keyboard_arrow_left,
    'keyboard_arrow_right': Icons.keyboard_arrow_right,
    'last_page': Icons.last_page,
    'logout': Icons.logout,
    'menu': Icons.menu,
    'more_horiz': Icons.more_horiz,
    'more_vert': Icons.more_vert,
    'navigate_before': Icons.navigate_before,
    'navigate_next': Icons.navigate_next,
    'notifications': Icons.notifications,
    'person': Icons.person,
    'refresh': Icons.refresh,
    'search': Icons.search,
    'send': Icons.send,
    'settings': Icons.settings,
    'share': Icons.share,
  };
}

/// BIST's own UI drawn over the app – the floating button and the box of [BistView.overlay], its popups, a [BistView]:
/// steps never find what is inside (a step aimed at it fails with "cannot tap the BIST button / panel from a script"
/// instead of "Covered") and MCP `snapshot` leaves it out. While [onClose] is set (an open box or popup), every run –
/// started from the box, MCP `run` / `run_steps`, `BIST_RUN_IDS` – and MCP `tap_ref` call it first, so BIST never covers
/// the app it tests.
class BistOwnUi extends StatefulWidget {
  /// Closes / minimizes this UI (`null`: nothing to close, e.g. the floating button)
  final VoidCallback? onClose;
  final Widget child;

  const BistOwnUi({super.key, this.onClose, required this.child});

  /// Calls [onClose] of every BIST UI shown that has one; true when there was one (wait a frame before touching the app)
  static bool closeAll() {
    var closed = false;
    for (final s in _BistOwnUiState._shown.toList()) {
      final close = s.mounted ? s.widget.onClose : null;
      if (close == null) continue;
      close();
      closed = true;
    }
    return closed;
  }

  /// A BIST box / popup that covers the app is open
  static bool get isOpen => _BistOwnUiState._shown.any((s) => s.mounted && s.widget.onClose != null);

  @override
  State<BistOwnUi> createState() => _BistOwnUiState();
}

class _BistOwnUiState extends State<BistOwnUi> {
  static final _shown = <_BistOwnUiState>{};

  @override
  void initState() {
    super.initState();
    _shown.add(this);
  }

  @override
  void dispose() {
    _shown.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// A floating button of a debug tool: the tester's finger presses it, the touches of a script go through it to the app under it.
/// Such a button can stay on the screen while a script runs, e.g. to pause it ([Bist.pause]).
class BistTouchThrough extends SingleChildRenderObjectWidget {
  const BistTouchThrough({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTouchThrough();
}

class _RenderTouchThrough extends RenderProxyBox {
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) => !BistTouch._touching && super.hitTest(result, position: position);
}
