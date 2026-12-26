// ignore_for_file: non_constant_identifier_names
part of '../flutter_bist.dart';

/// How to find a widget, kept in one value: a test case takes it once and uses it for every step
class _Finder extends BistFinder {
  /// How long [expect] waits, in ms
  final int? timeout;

  const _Finder({super.label, super.id, super.type, super.icon, super.route, super.inside, super.match, this.timeout});

  /// The widget of an `expect` step
  factory _Finder.of(BistAction step) {
    final json = step.toJson();
    final other = json.keys.toSet().difference(const {'cmd', 'label', 'id', 'type', 'icon', 'route', 'inside', 'match', 'timeout'});
    if (step.cmd != 'expect' || other.isNotEmpty) {
      throw ArgumentError('give an expect(…) that only finds the widget (label, id, type, icon, route, inside, match) and timeout, not $json');
    }
    return _Finder(
      label: step.label,
      id: step.id,
      type: step.type,
      icon: step.icon,
      route: step.route,
      inside: step.inside,
      match: step.match,
      timeout: step.timeout,
    );
  }

  /// The same widget, which must also show [label]
  _Finder withLabel(String label, {TextMatch? match}) =>
      _Finder(label: label, id: id, type: type, icon: icon, route: route, inside: inside, match: match, timeout: timeout);

  BistAction _step(String cmd, {Map<String, Object?> args = const {}, int? timeout, String? note, bool shot = false}) =>
      BistAction(cmd, args: args, finder: this, timeout: timeout, note: note, shot: shot);

  BistAction tap({String? note}) => _step('tap', note: note);
  BistAction tapDouble({String? note}) => _step('tapDouble', note: note);
  BistAction touchDown({String? note}) => _step('touchDown', note: note);

  /// Moves the finger off this widget
  BistAction touchMove({String? note}) => _step('touchMove', note: note);
  BistAction swipe(SwipeDirection direction, {String? note}) => _step('swipe', args: {'direction': direction}, note: note);
  BistAction input(String value, {String? note}) => _step('input', args: {'value': value}, note: note);

  /// The widget is shown and meets the conditions, the same ones as the command `expect`
  BistAction expect({
    bool? enabled,
    String? value,
    bool? focused,
    int? count,
    bool? checked,
    String? color,
    String? background,
    num? contrast,
    String? font,
    num? fontSize,
    int? fontWeight,
    num? width,
    num? height,
    num? minWidth,
    num? minHeight,
    bool? clipped,
    bool? ellipsis,
    bool? keyboard,
    bool? aboveKeyboard,
    int? timeout,
    String? note,
    bool shot = false,
  }) => _step(
    'expect',
    args: {
      'enabled': enabled,
      'value': value,
      'focused': focused,
      'count': count,
      'checked': checked,
      'color': color,
      'background': background,
      'contrast': contrast,
      'font': font,
      'fontSize': fontSize,
      'fontWeight': fontWeight,
      'width': width,
      'height': height,
      'minWidth': minWidth,
      'minHeight': minHeight,
      'clipped': clipped,
      'ellipsis': ellipsis,
      'keyboard': keyboard,
      'aboveKeyboard': aboveKeyboard,
    },
    timeout: timeout ?? this.timeout,
    note: note,
    shot: shot,
  );

  /// The widget is not shown
  BistAction notExpect({int? timeout, String? note}) => _step('notExpect', timeout: timeout, note: note);
}

/// The test cases of the catalog (`docs/testcase/catalog`), one function for each code: it finds the widget like a command
/// does (`label`, `id`, `type`…) and returns the steps. The steps start and end on the same page. Use [Bist.testcase];
/// [Bist.components] puts together the cases of a kind of widget.
///
/// ```dart
/// BistCase(name: 'Comment', steps: Bist.testcase.ITA_0301(id: 'comment', shows: expect(BistFinder(id: 'comment-input'))));
/// ```
///
/// - `shows`: an `expect` of what the user sees once the action of the widget has run – how a script knows that it ran, or
///   that it did not. `error`, `other`: an `expect` too. They only say how to find the widget, and `timeout`.
/// - `submit`, `clear`, `close`: the step that does it, such as `tap(BistFinder(id: 'send'))`.
/// - `undo`: the steps back to the page (default: `back()`).
///
/// Every case of the catalog is here, in two kinds:
/// - Those that take a widget: BIST does the steps and checks the result.
/// - Those that take `steps`: BIST cannot do them by itself yet, or they depend on the app. Give the `steps` that do **and**
///   check the case in your app; without them a tester does it: BIST says what to do, leaves the app free for `seconds`, then
///   asks whether the result is right ([confirm], so [Bist.skipTester] skips the test and nobody answering fails it).
class _TestCase {
  const _TestCase([this._on, this._name]);

  /// The widget, when a component already knows it; else each function takes it
  final _Finder? _on;

  /// What a tester is told the widget is
  final String? _name;

  _Finder _at(String? label, String? id, WidgetType? type, String? icon, String? route, String? inside, TextMatch? match) =>
      _on ?? _Finder(label: label, id: id, type: type, icon: icon, route: route, inside: inside, match: match);

  /// Time a tester has to do the steps of a case, in seconds
  static const _testerTime = 30;

  /// A case done by a tester: what to do, time to do it, then the question. A dialog covers the app, so it cannot stay open.
  List<BistAction> _byTester(String title, String given, String todo, String expected, int seconds) => [
    confirm(
      [
        title,
        if (_name != null) 'Widget: $_name',
        if (given.isNotEmpty) 'Before: $given',
        'Do: $todo',
        'Expected: $expected',
        'You have $seconds seconds after Start.',
      ].join('\n\n'),
      yes: 'Start',
      no: 'Cannot do it',
    ),
    wait(seconds * 1000),
    confirm('$title\n\nExpected: $expected\n\nIs that what happened?'),
  ];

  /// Long enough for an action that should not run to show itself
  static List<BistAction> _didNotRun(BistAction shows) => [wait(500), _Finder.of(shows).notExpect(note: 'The action did not run')];

  // ==== Touch (ITA), repeated touch (IDB) ====

  /// ITA-0101: one tap runs the action. Without [shows] it only taps.
  List<BistAction> ITA_0101({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    BistAction? shows,
    List<BistAction>? undo,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [
      finder.tap(),
      if (shows != null) ...[
        _Finder.of(shows).expect(note: 'The action ran'),
        ...undo ?? [back()],
      ],
    ];
  }

  /// ITA-0201: the touch area is large enough: 44 on iOS, 48 on Android, 24 on the web
  List<BistAction> ITA_0201({String? label, String? id, WidgetType? type, String? icon, String? route, String? inside, TextMatch? match, num min = 44}) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [finder.expect(minWidth: min, minHeight: min)];
  }

  /// ITA-0301: sliding off before lifting the finger does not run the action
  List<BistAction> ITA_0301({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required BistAction shows,
    List<BistAction>? undo,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [
      // 1. Put a finger on the widget
      finder.touchDown(),
      // 2. Slide off it
      finder.touchMove(),
      // 3. Lift the finger
      touchUp(),
      ..._didNotRun(shows),
      // The widget is not stuck: a normal tap still works
      ..._TestCase(finder).ITA_0101(shows: shows, undo: undo),
    ];
  }

  /// ITA-0302: the action runs when the finger lifts, not when it goes down
  List<BistAction> ITA_0302({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required BistAction shows,
    List<BistAction>? undo,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [
      // 1. Press and hold (shorter than a long press)
      finder.touchDown(),
      wait(200),
      _Finder.of(shows).notExpect(note: 'The action waits for the finger to lift'),
      // 2. Lift the finger
      touchUp(),
      _Finder.of(shows).expect(note: 'The action ran'),
      ...undo ?? [back()],
    ];
  }

  /// ITA-0303: a touch that scrolls does not run the action. [unchanged]: checks that nothing happened; [dy]: how far the
  /// finger moves (negative: up).
  List<BistAction> ITA_0303({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required List<BistAction> unchanged,
    num dy = -120,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [
      // 1. Put a finger on the widget
      finder.touchDown(),
      // 2. Drag to scroll
      touchMove(dy: dy),
      touchUp(),
      wait(500),
      ...unchanged,
    ];
  }

  /// ITA-0501: a disabled widget does nothing when tapped. [unchanged]: checks that nothing happened.
  List<BistAction> ITA_0501({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required List<BistAction> unchanged,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [finder.expect(enabled: false), finder.tap(), wait(500), ...unchanged];
  }

  /// IDB-0301: a quick double tap on a normal button runs the action once: one [shows], and none left after one [undo]
  List<BistAction> IDB_0301({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required BistAction shows,
    List<BistAction>? undo,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [
      finder.tapDouble(),
      _Finder.of(shows).expect(count: 1),
      ...undo ?? [back()],
      _Finder.of(shows).notExpect(note: 'It did not open twice'),
    ];
  }

  /// IDB-0302: a quick double tap on a switch brings it back to [checked], its state now
  List<BistAction> IDB_0302({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required bool checked,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [finder.expect(checked: checked), finder.tapDouble(), finder.expect(checked: checked)];
  }
  // ==== Text (UTX, UTY), colours (UCO, UAC), icons (UIC) ====

  /// UTX-0101: the text is the one of the design. With `id`, that widget must say [label]; without it, [label] finds the widget.
  List<BistAction> UTX_0101({required String label, String? id, WidgetType? type, String? icon, String? route, String? inside, TextMatch? match}) {
    final finder = _at(id == null ? label : null, id, type, icon, route, inside, match);
    return [finder.withLabel(label, match: finder.match).expect()];
  }

  /// UTX-0105: no technical text (`null`, `undefined`, an exception).
  List<BistAction> UTX_0105({String? id, WidgetType? type, String? icon, String? route, String? inside}) {
    final finder = _at(null, id, type, icon, route, inside, null);
    return [finder.expect(), finder.withLabel(r'\b(null|undefined|NaN|\w*Exception)\b', match: TextMatch.regex).notExpect()];
  }

  /// UTX-0201: long text wraps or ends with "…", it is not cut. Run it with long data.
  List<BistAction> UTX_0201({String? label, String? id, WidgetType? type, String? icon, String? route, String? inside, TextMatch? match}) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [finder.expect(clipped: false)];
  }

  /// UTX-0203: a long button label can be read in full
  List<BistAction> UTX_0203({String? label, String? id, WidgetType? type, String? icon, String? route, String? inside, TextMatch? match}) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [finder.expect(clipped: false, ellipsis: false)];
  }

  /// UTX-0302: the empty input shows its [placeholder]
  List<BistAction> UTX_0302({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required String placeholder,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [finder.input(''), finder.withLabel(placeholder).expect(value: '')];
  }

  /// UTY-0101: the type style is the one of the design
  List<BistAction> UTY_0101({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    String? font,
    num? fontSize,
    int? fontWeight,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [finder.expect(font: font, fontSize: fontSize, fontWeight: fontWeight)];
  }

  /// UCO-0101: the colours are those of the design
  List<BistAction> UCO_0101({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    String? color,
    String? background,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [finder.expect(color: color, background: background)];
  }

  /// UAC-0401: enough contrast for text: 4.5, or 3 for large text
  List<BistAction> UAC_0401({String? label, String? id, WidgetType? type, String? icon, String? route, String? inside, TextMatch? match, num min = 4.5}) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [finder.expect(contrast: min)];
  }

  /// UIC-0401: the icon has the size and colour of the design
  List<BistAction> UIC_0401({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    num? size,
    String? color,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [finder.expect(width: size, height: size, color: color)];
  }

  /// UIC-0504: enough contrast for an icon
  List<BistAction> UIC_0504({String? label, String? id, WidgetType? type, String? icon, String? route, String? inside, TextMatch? match, num min = 3}) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [finder.expect(contrast: min)];
  }
  // ==== Inputs (IFC, IIP), values (DNL, DVL) ====

  /// IFC-0101: tapping the input gives it focus
  List<BistAction> IFC_0101({String? label, String? id, WidgetType? type, String? icon, String? route, String? inside, TextMatch? match}) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [finder.tap(), finder.expect(focused: true)];
  }

  /// IIP-0101: the typed text is shown as typed
  List<BistAction> IIP_0101({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required String value,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [finder.input(value), finder.expect(value: value)];
  }

  /// IIP-0103: the clear button in the input empties it
  List<BistAction> IIP_0103({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required BistAction clear,
    required String value,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [finder.input(value), clear, finder.expect(value: '')];
  }

  /// IIP-0201: typing stops at [maxLength]. [char]: a character the input accepts.
  List<BistAction> IIP_0201({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required int maxLength,
    String char = 'a',
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [
      // 1. Type up to the limit
      finder.input(char * maxLength),
      finder.expect(value: char * maxLength),
      // 2. Type one more
      finder.input(char * (maxLength + 1)),
      finder.expect(value: char * maxLength),
    ];
  }

  /// IIP-0501: the picked [value] is shown in the closed dropdown. Give the `id` of the dropdown, or `inside`: the text next to it.
  List<BistAction> IIP_0501({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required String value,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [finder.input(value), _Finder(label: value, inside: finder.id ?? finder.inside).expect()];
  }

  /// IIP-0601: a checkbox or switch changes with every tap. [checked]: its state now.
  List<BistAction> IIP_0601({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required bool checked,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [finder.expect(checked: checked), finder.tap(), finder.expect(checked: !checked), finder.tap(), finder.expect(checked: checked)];
  }

  /// IIP-0602: only one radio button of a group is chosen. [other]: another one of the group, `expect(BistFinder(id: …))`.
  List<BistAction> IIP_0602({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required BistAction other,
  }) {
    final a = _at(label, id, type, icon, route, inside, match), b = _Finder.of(other);
    return [a.tap(), a.expect(checked: true), b.expect(checked: false), b.tap(), b.expect(checked: true), a.expect(checked: false)];
  }

  /// IIP-0802: a disabled input does not take focus
  List<BistAction> IIP_0802({String? label, String? id, WidgetType? type, String? icon, String? route, String? inside, TextMatch? match}) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [finder.expect(enabled: false), finder.tap(), finder.expect(focused: false)];
  }

  /// DNL-0101: a required input left empty: [error] is shown
  List<BistAction> DNL_0101({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required BistAction submit,
    required BistAction error,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [finder.input(''), submit, _Finder.of(error).expect()];
  }

  /// DNL-0102: spaces only count as empty
  List<BistAction> DNL_0102({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required BistAction submit,
    required BistAction error,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [finder.input('   '), submit, _Finder.of(error).expect()];
  }

  /// DVL-0202: a value in the wrong form is refused with [error]
  List<BistAction> DVL_0202({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required String invalid,
    required BistAction submit,
    required BistAction error,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [finder.input(invalid), submit, _Finder.of(error).expect()];
  }

  /// DVL-0303: [error] goes away as soon as the value is right, without submitting again
  List<BistAction> DVL_0303({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required String invalid,
    required String valid,
    required BistAction submit,
    required BistAction error,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [..._TestCase(finder).DVL_0202(invalid: invalid, submit: submit, error: error), finder.input(valid), _Finder.of(error).notExpect()];
  }

  /// DVL-0305: the typed value is kept when it is refused
  List<BistAction> DVL_0305({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required String invalid,
    required BistAction submit,
    required BistAction error,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [..._TestCase(finder).DVL_0202(invalid: invalid, submit: submit, error: error), finder.expect(value: invalid)];
  }
  // ==== Sliders, images ====

  /// IIP-0605: dragging the slider goes to both ends. [atMin], [atMax]: an `expect` of what shows the value there. [dx]: how far the
  /// finger moves, at least the length of the slider.
  List<BistAction> IIP_0605({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required BistAction atMin,
    required BistAction atMax,
    num dx = 1000,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [
      // 1. Drag to the min
      finder.touchDown(), touchMove(dx: -dx), touchUp(), _Finder.of(atMin).expect(),
      // 2. Drag to the max
      finder.touchDown(), touchMove(dx: dx), touchUp(), _Finder.of(atMax).expect(),
    ];
  }

  /// UIC-0202: a broken image shows a fallback. [open]: the steps that open it with a broken address, such as a [mockApi]; the
  /// widget is the fallback.
  List<BistAction> UIC_0202({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required List<BistAction> open,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [...open, finder.expect()];
  }

  // ==== Lists, scrolling (ISC, DDU) ====

  /// ISC-0102: content shorter than the screen stays where it is. The widget is one of its elements.
  List<BistAction> ISC_0102({String? label, String? id, WidgetType? type, String? icon, String? route, String? inside, TextMatch? match}) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [finder.swipe(SwipeDirection.up), finder.expect(count: 1), finder.swipe(SwipeDirection.down), finder.expect(count: 1)];
  }

  /// ISC-0401: opening an item and going back keeps the position: the item is still on the screen. Take one far down.
  List<BistAction> ISC_0401({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required BistAction shows,
    List<BistAction>? undo,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [
      ...ITA_0101(label: label, id: id, type: type, icon: icon, route: route, inside: inside, match: match, shows: shows, undo: undo),
      finder.expect(count: 1),
    ];
  }

  /// ISC-0501: pulling down refreshes. The widget is an item at the top; [refreshing]: the sign shown meanwhile; [refreshed]: the
  /// new data; [timeout]: how long it may take, in ms.
  /// The swipe waits until the page is still, so a fast refresh hides its sign before the check, which then fails: make the
  /// refresh take 3 seconds, with `mockApi(…, delay: 3000)` in `pre`.
  List<BistAction> ISC_0501({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required BistAction refreshing,
    required BistAction refreshed,
    int timeout = 15000,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [
      finder.swipe(SwipeDirection.down),
      _Finder.of(refreshing).expect(),
      _Finder.of(refreshing).notExpect(timeout: timeout),
      _Finder.of(refreshed).expect(),
    ];
  }

  /// DDU-0202: refreshing several times does not repeat an item. The widget is an item at the top, there once.
  List<BistAction> DDU_0202({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required BistAction refreshing,
    int timeout = 15000,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [
      loop(1, 3, [finder.swipe(SwipeDirection.down), _Finder.of(refreshing).notExpect(timeout: timeout)]),
      wait(500),
      finder.expect(count: 1),
    ];
  }

  // ==== On-screen keyboard (IKB): on a device, a simulator without a hardware keyboard ====

  /// IKB-0101: the first tap on an input opens the keyboard
  List<BistAction> IKB_0101({String? label, String? id, WidgetType? type, String? icon, String? route, String? inside, TextMatch? match}) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [finder.expect(keyboard: false), finder.tap(), finder.expect(focused: true, keyboard: true)];
  }

  /// IKB-0102: the main input has focus and the keyboard is open as soon as the page opens
  List<BistAction> IKB_0102({String? label, String? id, WidgetType? type, String? icon, String? route, String? inside, TextMatch? match}) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [finder.expect(focused: true, keyboard: true)];
  }

  /// IKB-0110: the page does not open the keyboard by itself
  List<BistAction> IKB_0110({String? label, String? id, WidgetType? type, String? icon, String? route, String? inside, TextMatch? match}) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [finder.expect(focused: false, keyboard: false)];
  }

  /// IKB-0303: opening another page and going back keeps the text, with the keyboard closed. [leave]: the steps that open it.
  List<BistAction> IKB_0303({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required String value,
    required List<BistAction> leave,
    List<BistAction>? undo,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [
      finder.input(value),
      ...leave,
      ...undo ?? [back()],
      finder.expect(value: value, keyboard: false),
    ];
  }

  /// IKB-0401: the keyboard does not cover the input being typed in
  List<BistAction> IKB_0401({String? label, String? id, WidgetType? type, String? icon, String? route, String? inside, TextMatch? match}) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [finder.tap(), finder.expect(focused: true, aboveKeyboard: true)];
  }

  // ==== Dialogs (UDG), loading (ULD) ====

  /// UDG-0101: [open] shows the dialog
  List<BistAction> UDG_0101({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required List<BistAction> open,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [...open, finder.expect()];
  }

  /// UDG-0201: the close / cancel button closes it
  List<BistAction> UDG_0201({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required List<BistAction> open,
    required BistAction close,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [..._TestCase(finder).UDG_0101(open: open), close, finder.notExpect()];
  }

  /// UDG-0203: Back closes it
  List<BistAction> UDG_0203({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required List<BistAction> open,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [..._TestCase(finder).UDG_0101(open: open), back(), finder.notExpect()];
  }

  /// UDG-0205: nothing is left over the page after it closes: [open] works again
  List<BistAction> UDG_0205({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required List<BistAction> open,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [..._TestCase(finder).UDG_0203(open: open), ..._TestCase(finder).UDG_0203(open: open)];
  }

  /// ULD-0101: [start] shows a loading sign
  List<BistAction> ULD_0101({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required List<BistAction> start,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [...start, finder.expect()];
  }

  /// ULD-0501: the loading sign is gone when the work is done. [timeout]: how long the work may take, in ms.
  List<BistAction> ULD_0501({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required List<BistAction> start,
    int timeout = 15000,
  }) {
    final finder = _at(label, id, type, icon, route, inside, match);
    return [..._TestCase(finder).ULD_0101(start: start), finder.notExpect(timeout: timeout)];
  }

  // ==== From the catalog, written by tools/update_testcase.py: do not edit below ====

  // Tap (interaction/tap.md)

  /// ITA-0102: Pressing gives visual feedback. P2 · All · Manual
  List<BistAction> ITA_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ITA-0102 · Pressing gives visual feedback',
        'A tappable element',
        '1. Press the element and keep the finger on it for a moment 2. Release',
        'While pressed, it shows an effect (ripple, background change, dimming) as designed; on release it goes back to normal',
        seconds,
      );

  /// ITA-0103: The response to a tap is fast. P1 · All · Manual
  List<BistAction> ITA_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ITA-0103 · The response to a tap is fast',
        'A tappable element',
        '1. Tap 2. Watch how long it takes until there is a response',
        'There is a response (visual or the action itself) within about 100 ms; a long task shows a processing indicator',
        seconds,
      );

  /// ITA-0104: Vibration feedback on tap (if the design has it). P3 · Android, iOS · Real device
  List<BistAction> ITA_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ITA-0104 · Vibration feedback on tap (if the design has it)',
        'An element with vibration feedback',
        '1. Tap',
        'The device vibrates lightly as designed; with vibration turned off in the system settings, it does not vibrate',
        seconds,
      );

  /// ITA-0105: Clicking with a mouse / trackpad pointer. P2 · Web, iOS · Manual
  List<BistAction> ITA_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ITA-0105 · Clicking with a mouse / trackpad pointer',
        'Web, computer, iPad with a mouse',
        '1. Click the element',
        'The action is the same as for a tap; the pointer changes to a hand while it is over the element',
        seconds,
      );

  /// ITA-0202: A tap on one of two elements that are close together does not hit the other. P1 · All · Manual
  List<BistAction> ITA_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ITA-0202 · A tap on one of two elements that are close together does not hit the other',
        'Two buttons placed close together',
        '1. Tap the center of each button several times',
        'The button that is tapped is always the one that is activated',
        seconds,
      );

  /// ITA-0203: Tapping close to the edge of the screen. P2 · Android, iOS · Real device
  List<BistAction> ITA_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ITA-0203 · Tapping close to the edge of the screen',
        'An element close to the edge of the screen / near a system bar',
        '1. Tap the element',
        'The element receives the tap; no system gesture is triggered',
        seconds,
      );

  /// ITA-0204: The whole visible area of an element can be tapped. P2 · All · Manual
  List<BistAction> ITA_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ITA-0204 · The whole visible area of an element can be tapped',
        'A tappable card or list row',
        '1. Tap several points on the card (text, image, empty space inside the card)',
        'As designed: the whole card can be tapped, with no dead spots',
        seconds,
      );

  /// ITA-0401: Only the button receives the tap when it is on a layer with gestures. P1 · All · Manual
  List<BistAction> ITA_0401({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ITA-0401 · Only the button receives the tap when it is on a layer with gestures',
        'A button placed on an area with gestures (video, map, zoomable image)',
        '1. Tap the button',
        'Only the button\'s action runs; the layer below does not receive the tap (no seeking, no zooming)',
        seconds,
      );

  /// ITA-0402: A covered element does not receive taps. P1 · All · Manual
  List<BistAction> ITA_0402({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ITA-0402 · A covered element does not receive taps',
        'An element covered by another layer (dialog, overlay, message)',
        '1. Tap where the covered element is',
        'The covered element is not activated',
        seconds,
      );

  /// ITA-0403: A child element inside a tappable element. P1 · All · Manual
  List<BistAction> ITA_0403({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ITA-0403 · A child element inside a tappable element',
        'A tappable card with child buttons (Like, ⋯)',
        '1. Tap a child button 2. Tap the rest of the card',
        'Tapping the child button runs only that button\'s action; tapping the card runs the card\'s action',
        seconds,
      );

  /// ITA-0404: Tapping two buttons at the same time with two fingers. P3 · Android, iOS · Real device
  List<BistAction> ITA_0404({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ITA-0404 · Tapping two buttons at the same time with two fingers',
        'Two buttons are visible at the same time',
        '1. Tap both buttons at the same time with two fingers',
        'Only one action runs; there is no error and two screens do not open',
        seconds,
      );

  /// ITA-0502: Tapping while loading. P1 · All · Manual
  List<BistAction> ITA_0502({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ITA-0502 · Tapping while loading',
        'The screen / button is loading',
        '1. Tap the button during loading',
        'A tap during loading does not run the action again; once loading is finished, the button can be used again',
        seconds,
      );

  /// ITA-0503: Tapping a list during momentum scrolling. P2 · Android, iOS · Manual
  List<BistAction> ITA_0503({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ITA-0503 · Tapping a list during momentum scrolling',
        'The list is still moving after a swipe',
        '1. Tap an item while the list is still moving',
        'The list stops; the item does not open (as is standard on the operating system)',
        seconds,
      );

  /// ITA-0504: Tapping an element while its entrance animation is running. P3 · All · Manual
  List<BistAction> ITA_0504({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ITA-0504 · Tapping an element while its entrance animation is running',
        'The screen has just opened and the element is sliding / fading in',
        '1. Tap the element as soon as you see it',
        'The action runs correctly, or the element does not accept taps until the animation is finished; the tap does not hit another element by mistake',
        seconds,
      );

  /// ITA-0601: Tapping an empty area does nothing unexpected. P2 · All · Manual
  List<BistAction> ITA_0601({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ITA-0601 · Tapping an empty area does nothing unexpected',
        'A screen with empty space',
        '1. Tap the empty space',
        'No action runs unexpectedly (except hiding the keyboard or closing a menu, as designed)',
        seconds,
      );

  /// ITA-0602: Tapping the backdrop behind a dialog or bottom sheet. P1 · All · Manual
  List<BistAction> ITA_0602({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ITA-0602 · Tapping the backdrop behind a dialog or bottom sheet',
        'A dialog / sheet is open',
        '1. Tap the dark area behind it',
        'The top layer closes and the screen below does not receive that tap; the cases where it does not close are in cluster UDG-07',
        seconds,
      );

  /// ITA-0603: Tapping outside a menu or tooltip. P2 · All · Manual
  List<BistAction> ITA_0603({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ITA-0603 · Tapping outside a menu or tooltip',
        'A menu / tooltip is open',
        '1. Tap outside it',
        'The menu / tooltip closes; the element under the tap is not activated (as designed)',
        seconds,
      );

  // Double tap (interaction/double_tap.md)

  /// IDB-0101: A double tap runs its own action. P1 · All · Manual
  List<BistAction> IDB_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IDB-0101 · A double tap runs its own action',
        'An element with a double-tap action (Like, zoom in, seek)',
        '1. Double-tap',
        'The double-tap action runs once',
        seconds,
      );

  /// IDB-0102: The animation appears exactly where you tap. P3 · All · Manual
  List<BistAction> IDB_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IDB-0102 · The animation appears exactly where you tap',
        'A double-tap action with an animation (heart, flying leaves)',
        '1. Double-tap in several places',
        'The animation appears exactly at the tapped place',
        seconds,
      );

  /// IDB-0103: Double-tapping many times in a row. P2 · All · Manual
  List<BistAction> IDB_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IDB-0103 · Double-tapping many times in a row',
        'An element with a double-tap action',
        '1. Double-tap, and repeat this many times in a row',
        'Every double tap is received and shows its animation; the state (liked) is not reversed unless the design says so',
        seconds,
      );

  /// IDB-0104: Double-tapping zooms an image in / out. P2 · All · Manual
  List<BistAction> IDB_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IDB-0104 · Double-tapping zooms an image in / out',
        'An image or map that can be zoomed',
        '1. Double-tap 2. Double-tap again',
        'It zooms in around the tapped point; the second time it goes back to the previous size (as designed)',
        seconds,
      );

  /// IDB-0105: Double-tapping the left / right side to seek. P2 · All · Manual
  List<BistAction> IDB_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IDB-0105 · Double-tapping the left / right side to seek',
        'A video player that seeks with a double tap',
        '1. Double-tap the right side 2. Double-tap the left side',
        'It seeks forward / backward by the number of seconds set in the design; the number of seconds is shown',
        seconds,
      );

  /// IDB-0201: A double tap does not run the single-tap action. P1 · All · Manual
  List<BistAction> IDB_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IDB-0201 · A double tap does not run the single-tap action',
        'An element with both a tap and a double-tap action',
        '1. Double-tap',
        'Only the double-tap action runs, or as designed (e.g. a single-tap action that shows the controls is still allowed); if the project has not recorded its choice, the result is "not tested"',
        seconds,
      );

  /// IDB-0202: A single tap still responds quickly. P2 · All · Manual
  List<BistAction> IDB_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IDB-0202 · A single tap still responds quickly',
        'An element with both a tap and a double-tap action',
        '1. Tap once',
        'The single-tap action runs after a short delay (no more than about 300 ms)',
        seconds,
      );

  /// IDB-0203: Two taps far apart in time. P2 · All · Manual
  List<BistAction> IDB_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IDB-0203 · Two taps far apart in time',
        'An element with a double-tap action',
        '1. Tap 2. Wait about 1 second 3. Tap',
        'They count as two single taps',
        seconds,
      );

  /// IDB-0204: Two taps far apart in position. P3 · All · Manual
  List<BistAction> IDB_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IDB-0204 · Two taps far apart in position',
        'A large element with a double-tap action',
        '1. Tap one place, then tap another place far from it',
        'They do not count as a double tap (as is standard on the operating system)',
        seconds,
      );

  /// IDB-0303: Double-tapping text in a text field. P3 · All · Manual
  List<BistAction> IDB_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IDB-0303 · Double-tapping text in a text field',
        'A text field with text',
        '1. Double-tap a word',
        'That word is selected (as is standard on the operating system)',
        seconds,
      );

  /// IDB-0304: Web: a double-click does not select text unexpectedly. P3 · Web · Manual
  List<BistAction> IDB_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IDB-0304 · Web: a double-click does not select text unexpectedly',
        'Web, a button / card',
        '1. Double-click',
        'The text of the button / card is not selected, as designed',
        seconds,
      );

  // Long press (interaction/long_press.md)

  /// ILP-0101: A long press opens the context menu. P1 · All · Manual, Widget
  List<BistAction> ILP_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ILP-0101 · A long press opens the context menu',
        'An element with a long-press action',
        '1. Long-press for about 0.5 seconds',
        'The menu / action appears as designed; the menu is in the right place and does not overflow the screen',
        seconds,
      );

  /// ILP-0102: There is feedback once the press is long enough. P2 · Android, iOS · Real device
  List<BistAction> ILP_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ILP-0102 · There is feedback once the press is long enough',
        'An element with a long-press action',
        '1. Long-press',
        'There is a light vibration / an effect (the element grows, the background blurs) at the moment it triggers, as designed',
        seconds,
      );

  /// ILP-0103: A long press starts multi-select mode. P2 · All · Manual
  List<BistAction> ILP_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ILP-0103 · A long press starts multi-select mode',
        'A list that supports multi-select',
        '1. Long-press an item 2. Tap other items',
        'Selection mode starts; the first item is selected; tapping other items selects / deselects them; there is a way to leave selection mode',
        seconds,
      );

  /// ILP-0104: Long-pressing text. P2 · All · Manual
  List<BistAction> ILP_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ILP-0104 · Long-pressing text',
        'Text content that can be selected',
        '1. Long-press a word',
        'The word is selected and the operating system\'s copy / paste menu appears',
        seconds,
      );

  /// ILP-0105: Long-pressing an image or link. P3 · All · Manual
  List<BistAction> ILP_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ILP-0105 · Long-pressing an image or link',
        'An image / link in the content',
        '1. Long-press',
        'As designed: a menu to save the image, copy the link or show a preview; the link does not open right away',
        seconds,
      );

  /// ILP-0106: An element with no long-press action. P3 · All · Manual
  List<BistAction> ILP_0106({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ILP-0106 · An element with no long-press action',
        'An element with only a tap action',
        '1. Long-press',
        'No strange action runs; releasing may count as a tap (as is standard on the operating system)',
        seconds,
      );

  /// ILP-0201: Releasing before the threshold is a normal tap. P1 · All · Manual
  List<BistAction> ILP_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ILP-0201 · Releasing before the threshold is a normal tap',
        'An element with both a tap and a long-press action',
        '1. Press, then release quickly',
        'The tap action runs; the long-press menu does not open',
        seconds,
      );

  /// ILP-0202: Releasing after the menu appears. P1 · All · Manual
  List<BistAction> ILP_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ILP-0202 · Releasing after the menu appears',
        'A long press was made and the menu is already showing',
        '1. Release',
        'The menu stays open; the tap action does not also run',
        seconds,
      );

  /// ILP-0203: Long-pressing while scrolling. P3 · All · Manual
  List<BistAction> ILP_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ILP-0203 · Long-pressing while scrolling',
        'A list that scrolls, whose items have a long-press action',
        '1. Drag to scroll 2. Stop on an item without lifting the finger and hold for more than 1 second',
        'The long-press action does not run, because the finger is still scrolling',
        seconds,
      );

  /// ILP-0204: Holding for a long time does not repeat the action. P2 · All · Manual
  List<BistAction> ILP_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ILP-0204 · Holding for a long time does not repeat the action',
        'An element with a long-press action',
        '1. Hold for a very long time (5 seconds)',
        'The action runs only once, except for buttons designed to repeat (increase / decrease a number)',
        seconds,
      );

  /// ILP-0205: Buttons that repeat while held (increase, decrease). P3 · All · Manual
  List<BistAction> ILP_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ILP-0205 · Buttons that repeat while held (increase, decrease)',
        'A + / − button that repeats while held',
        '1. Hold the button',
        'The value keeps changing and may speed up; it stops exactly on release and does not go past the limit',
        seconds,
      );

  /// ILP-0301: Long-pressing, then dragging to reorder. P2 · All · Manual
  List<BistAction> ILP_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ILP-0301 · Long-pressing, then dragging to reorder',
        'A list that is reordered by dragging',
        '1. Long-press an item 2. Drag it to a new position 3. Release',
        'The item moves to the correct place (details in IDR)',
        seconds,
      );

  /// ILP-0302: Long-pressing, then dragging to choose in the menu. P3 · iOS · Manual
  List<BistAction> ILP_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ILP-0302 · Long-pressing, then dragging to choose in the menu',
        'A context menu opened with a long press',
        '1. Long-press 2. Without releasing, drag to a menu item 3. Release',
        'The menu item under the finger on release runs (as is standard on iOS / as designed)',
        seconds,
      );

  /// ILP-0303: Long-pressing, then dragging outside cancels the action. P1 · All · Manual
  List<BistAction> ILP_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ILP-0303 · Long-pressing, then dragging outside cancels the action',
        'A button that must be held to do something (e.g. hold to record audio)',
        '1. Long-press 2. Drag to the cancel area / outside 3. Release',
        'It cancels as designed; the action is not carried out',
        seconds,
      );

  /// ILP-0304: Hold to record, release to send. P1 · All · Manual
  List<BistAction> ILP_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ILP-0304 · Hold to record, release to send',
        'A button that is held to record audio / video',
        '1. Press and hold 2. Release 3. Press and hold again, swipe to the lock icon, then release (if the design has a lock)',
        'It starts when held and ends / sends when released; after swiping to the lock it continues when released and is not sent by itself',
        seconds,
      );

  /// ILP-0401: There is an alternative to the long press. P2 · All · Manual
  List<BistAction> ILP_0401({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ILP-0401 · There is an alternative to the long press',
        'An action that is opened with a long press',
        '1. Look for another button (⋯, a button for selecting) for the same action',
        'There is a way to do it with a single tap',
        seconds,
      );

  /// ILP-0402: The screen reader can open the long-press action. P2 · Android, iOS · Real device
  List<BistAction> ILP_0402({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ILP-0402 · The screen reader can open the long-press action',
        'VoiceOver / TalkBack is on',
        '1. Open the element\'s list of actions',
        'The long-press action is in the screen reader\'s list of actions',
        seconds,
      );

  /// ILP-0403: Web: right-click replaces the long press. P2 · Web · Manual
  List<BistAction> ILP_0403({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ILP-0403 · Web: right-click replaces the long press',
        'Web, computer; an element that has a long-press menu in the app',
        '1. Right-click the element',
        'The app\'s menu appears; the browser\'s menu does not',
        seconds,
      );

  /// ILP-0404: Web on a phone: a long press does not open the browser menu unexpectedly. P3 · Web · Manual
  List<BistAction> ILP_0404({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ILP-0404 · Web on a phone: a long press does not open the browser menu unexpectedly',
        'Web on a phone, an element with a long-press action',
        '1. Long-press',
        'The app\'s action runs; the browser\'s copy / save menu does not get in the way (as designed)',
        seconds,
      );

  /// ILP-0405: Web: right-click where the app has no menu. P2 · Web · Manual
  List<BistAction> ILP_0405({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ILP-0405 · Web: right-click where the app has no menu',
        'Web, computer; a place where the app has no menu (a paragraph, an empty area)',
        '1. Right-click there',
        'The browser\'s menu appears',
        seconds,
      );

  // Swipe on an item (interaction/swipe.md)

  /// ISW-0101: Swiping sideways reveals the action buttons. P1 · All · Manual
  List<BistAction> ISW_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISW-0101 · Swiping sideways reveals the action buttons',
        'A list item with swipe actions',
        '1. Swipe the item sideways',
        'The buttons are revealed as designed (delete, mark as read…), in the correct direction',
        seconds,
      );

  /// ISW-0102: An item that is not swiped far enough springs back. P2 · All · Manual
  List<BistAction> ISW_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISW-0102 · An item that is not swiped far enough springs back',
        'A list item with swipe actions',
        '1. Swipe a short distance 2. Release',
        'The item slides back to its place; no action runs',
        seconds,
      );

  /// ISW-0103: A full swipe runs the main action. P1 · All · Manual
  List<BistAction> ISW_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISW-0103 · A full swipe runs the main action',
        'An item with a full-swipe action',
        '1. Swipe all the way',
        'The main action runs once; if it is a deletion, the app asks for confirmation first or offers Undo afterwards',
        seconds,
      );

  /// ISW-0104: Revealing the buttons of another item closes the previous item. P2 · All · Manual
  List<BistAction> ISW_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISW-0104 · Revealing the buttons of another item closes the previous item',
        'One item has its buttons revealed',
        '1. Swipe another item',
        'The previous item closes',
        seconds,
      );

  /// ISW-0105: Tapping outside closes the revealed buttons. P2 · All · Manual
  List<BistAction> ISW_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISW-0105 · Tapping outside closes the revealed buttons',
        'One item has its buttons revealed',
        '1. Tap somewhere else / scroll',
        'The item closes; no action runs unexpectedly at the tapped place',
        seconds,
      );

  /// ISW-0201: Swiping changes the tab / page. P1 · All · Manual
  List<BistAction> ISW_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISW-0201 · Swiping changes the tab / page',
        'An area with several pages that can be swiped',
        '1. Swipe left / right',
        'It goes to the correct adjacent page; the page indicator (dots, tabs) updates',
        seconds,
      );

  /// ISW-0202: Swiping past the first or last page. P2 · All · Manual
  List<BistAction> ISW_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISW-0202 · Swiping past the first or last page',
        'On the first / last page of a set that does not loop',
        '1. Swipe past that page',
        'It does not go past the end; there is an edge effect',
        seconds,
      );

  /// ISW-0203: Swiping to go back / close the viewer. P1 · All · Manual
  List<BistAction> ISW_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISW-0203 · Swiping to go back / close the viewer',
        'An image or video viewer that closes / goes back with a swipe',
        '1. Swipe down / right',
        'It closes / goes back as designed',
        seconds,
      );

  /// ISW-0204: Swiping quickly through many pages. P3 · All · Manual
  List<BistAction> ISW_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISW-0204 · Swiping quickly through many pages',
        'Many pages',
        '1. Swipe again and again, very fast',
        'Each swipe moves by one page; no page is skipped strangely; it does not get stuck between two pages',
        seconds,
      );

  /// ISW-0205: Looping set: swiping past the first or last page. P2 · All · Manual
  List<BistAction> ISW_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISW-0205 · Looping set: swiping past the first or last page',
        'A set of pages / images that loops',
        '1. On the last page, swipe to the next page 2. On the first page, swipe to the previous page',
        'The last page leads to the first page and the first page leads back to the last; the page indicator is correct',
        seconds,
      );

  /// ISW-0301: Scrolling vertically does not trigger a sideways swipe. P1 · All · Manual
  List<BistAction> ISW_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISW-0301 · Scrolling vertically does not trigger a sideways swipe',
        'A vertical list with items that swipe sideways',
        '1. Scroll vertically at a slight angle',
        'The list scrolls; no item reveals its buttons',
        seconds,
      );

  /// ISW-0302: Swiping sideways does not make the list scroll. P2 · All · Manual
  List<BistAction> ISW_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISW-0302 · Swiping sideways does not make the list scroll',
        'A vertical list with items that swipe sideways',
        '1. Swipe an item sideways',
        'The list does not scroll vertically along with the swipe',
        seconds,
      );

  /// ISW-0303: The app does not take over swipes from the edge of the screen. P1 · Android, iOS · Real device
  List<BistAction> ISW_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISW-0303 · The app does not take over swipes from the edge of the screen',
        'A screen with a sideways swipe area close to the edge',
        '1. Swipe from the left edge (iOS) / use the Back gesture (Android)',
        'The system gesture runs (goes back), except on screens that block it on purpose',
        seconds,
      );

  /// ISW-0304: The swipe direction controls movement correctly. P2 · All · Manual
  List<BistAction> ISW_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISW-0304 · The swipe direction controls movement correctly',
        'A 3D scene or map controlled by swiping',
        '1. Swipe in every direction',
        'The direction of movement is as designed, not reversed',
        seconds,
      );

  /// ISW-0401: Swipe actions have a button as an alternative. P2 · All · Manual
  List<BistAction> ISW_0401({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISW-0401 · Swipe actions have a button as an alternative',
        'An action that is done by swiping',
        '1. Look for another way (long press, the ⋯ button, opening the details)',
        'There is a way to do it by tapping',
        seconds,
      );

  /// ISW-0402: The screen reader offers the swipe actions. P2 · Android, iOS · Real device
  List<BistAction> ISW_0402({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISW-0402 · The screen reader offers the swipe actions',
        'VoiceOver / TalkBack is on',
        '1. Open the item\'s list of actions',
        'The corresponding actions are in the list',
        seconds,
      );

  /// ISW-0403: Web: a mouse drag or the arrow buttons change the page. P2 · Web · Manual
  List<BistAction> ISW_0403({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISW-0403 · Web: a mouse drag or the arrow buttons change the page',
        'Web, an area where swiping changes the page',
        '1. Drag with the mouse / click an arrow',
        'The page changes',
        seconds,
      );

  // Drag and drop (interaction/drag.md)

  /// IDR-0101: Dragging an item to a new position. P1 · All · Manual
  List<BistAction> IDR_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IDR-0101 · Dragging an item to a new position',
        'A list that can be reordered by dragging',
        '1. Long-press the item / grab its handle 2. Drag 3. Release',
        'The item is in the new position; the other items shift correctly; the item has a shadow / is raised while it is dragged',
        seconds,
      );

  /// IDR-0102: The new order of the items is saved. P1 · All · Manual
  List<BistAction> IDR_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IDR-0102 · The new order of the items is saved',
        'The items have been put in a new order',
        '1. Leave the screen 2. Go back / reload',
        'The new order is still there',
        seconds,
      );

  /// IDR-0103: Dropping outside the allowed area. P2 · All · Manual
  List<BistAction> IDR_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IDR-0103 · Dropping outside the allowed area',
        'An item is being dragged',
        '1. Drag it out of the drop area 2. Release',
        'The item goes back to its old place and is not lost',
        seconds,
      );

  /// IDR-0104: Dragging near the edge scrolls the list by itself. P2 · All · Manual
  List<BistAction> IDR_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IDR-0104 · Dragging near the edge scrolls the list by itself',
        'A list longer than the screen',
        '1. Drag an item close to the top / bottom edge',
        'The list scrolls by itself so that the item can be dropped at a position off the screen',
        seconds,
      );

  /// IDR-0105: A drag is interrupted. P3 · Android, iOS · Real device
  List<BistAction> IDR_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IDR-0105 · A drag is interrupted',
        'An item is being dragged',
        '1. Receive a call / go to the background while dragging',
        'The item goes to a sensible place and is not stuck in the dragging state',
        seconds,
      );

  /// IDR-0201: Dragging moves only the end you hold. P1 · All · Manual
  List<BistAction> IDR_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IDR-0201 · Dragging moves only the end you hold',
        'A trim bar with two handles',
        '1. Drag the start handle 2. Drag the end handle',
        'Only the end being dragged changes; the other end stays the same',
        seconds,
      );

  /// IDR-0202: The handles do not pass each other. P2 · All · Manual
  List<BistAction> IDR_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IDR-0202 · The handles do not pass each other',
        'A trim bar with two handles',
        '1. Drag the start handle past the end handle',
        'It stops at the minimum gap; the start and the end are not reversed',
        seconds,
      );

  /// IDR-0203: Dragging to resize or crop an image. P2 · All · Manual
  List<BistAction> IDR_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IDR-0203 · Dragging to resize or crop an image',
        'A crop / resize frame',
        '1. Drag the corners and sides',
        'The size changes correctly; the aspect ratio is kept if the design locks it; the frame does not go outside the image',
        seconds,
      );

  /// IDR-0204: Dragging the playback progress bar. P2 · All · Manual
  List<BistAction> IDR_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IDR-0204 · Dragging the playback progress bar',
        'An audio / video player',
        '1. Drag the thumb of the progress bar',
        'Playback seeks to the position where it is released; the time is shown while dragging',
        seconds,
      );

  /// IDR-0301: Dragging a file from the computer to the drop area. P2 · Web · Manual
  List<BistAction> IDR_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IDR-0301 · Dragging a file from the computer to the drop area',
        'Web / computer, an area that accepts files',
        '1. Drag a file in from a folder',
        'The drop area lights up while the file is dragged over it; dropping the file adds it the same way as choosing a file',
        seconds,
      );

  /// IDR-0302: Dragging several files, some of them not allowed. P2 · Web · Manual
  List<BistAction> IDR_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IDR-0302 · Dragging several files, some of them not allowed',
        'Web / computer, an area that accepts files',
        '1. Drag several files, some of the wrong type',
        'The valid files are accepted; the invalid files are reported',
        seconds,
      );

  /// IDR-0303: Dragging a list / images with the mouse. P2 · Web · Manual
  List<BistAction> IDR_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IDR-0303 · Dragging a list / images with the mouse',
        'Web, a horizontal list / row of images',
        '1. Hold the mouse button and drag 2. Turn the scroll wheel 3. Click the arrow buttons, if there are any',
        'There is at least one way to scroll with the mouse: dragging, the scroll wheel or arrow buttons',
        seconds,
      );

  /// IDR-0304: Drag and drop between apps (iPad, Android). P3 · Android, iOS · Real device
  List<BistAction> IDR_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IDR-0304 · Drag and drop between apps (iPad, Android)',
        'A tablet that supports dragging between apps',
        '1. Drag an image / text in from another app',
        'It is received correctly (if supported), or nothing happens; no error',
        seconds,
      );

  /// IDR-0401: There is an alternative to dragging. P2 · All · Manual
  List<BistAction> IDR_0401({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IDR-0401 · There is an alternative to dragging',
        'A feature that uses drag and drop',
        '1. Look for up / down buttons, a "Move" menu',
        'There is a way to do it with a single tap',
        seconds,
      );

  /// IDR-0402: Reordering works with a screen reader. P3 · Android, iOS · Real device
  List<BistAction> IDR_0402({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IDR-0402 · Reordering works with a screen reader',
        'VoiceOver / TalkBack is on',
        '1. Use the move action',
        'The item can be moved, and its new position is read',
        seconds,
      );

  // Scroll (interaction/scroll.md)

  /// ISC-0101: Scrolling to the end shows all the content. P0 · All · Manual
  List<BistAction> ISC_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0101 · Scrolling to the end shows all the content',
        'Content longer than the screen',
        '1. Scroll to the end',
        'The last element is fully visible; it is not covered by the bottom bar, a floating button, the home indicator or the keyboard',
        seconds,
      );

  /// ISC-0103: Scrolling horizontally to the end. P1 · All · Manual
  List<BistAction> ISC_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0103 · Scrolling horizontally to the end',
        'A horizontal list (cards, images, filters)',
        '1. Swipe horizontally to the end',
        'The last item is fully visible; the item is not cut off at the edge',
        seconds,
      );

  /// ISC-0104: Content in a dialog or sheet can be scrolled. P1 · All · Manual
  List<BistAction> ISC_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0104 · Content in a dialog or sheet can be scrolled',
        'A dialog / sheet with long content',
        '1. Scroll inside the dialog',
        'It scrolls to the end; the action buttons can always be tapped',
        seconds,
      );

  /// ISC-0105: The drop-down list of a select can be scrolled. P1 · All · Manual
  List<BistAction> ISC_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0105 · The drop-down list of a select can be scrolled',
        'A select with a long list (day, month, year)',
        '1. Open the select 2. Scroll',
        'It can be scrolled by swiping, with the scroll wheel, with the keyboard',
        seconds,
      );

  /// ISC-0201: A flick scrolls with momentum, then stops correctly. P2 · All · Real device
  List<BistAction> ISC_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0201 · A flick scrolls with momentum, then stops correctly',
        'A long list',
        '1. Flick the list 2. Watch it',
        'The list keeps moving, slows down and stops naturally; no stutter',
        seconds,
      );

  /// ISC-0202: A tap stops momentum scrolling. P2 · Android, iOS · Manual
  List<BistAction> ISC_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0202 · A tap stops momentum scrolling',
        'The list is still moving with momentum',
        '1. Tap the list',
        'The list stops at once; the tapped item does not open',
        seconds,
      );

  /// ISC-0203: The effect when scrolling reaches the edge. P3 · Android, iOS · Manual
  List<BistAction> ISC_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0203 · The effect when scrolling reaches the edge',
        'Scrolled to the top / bottom',
        '1. Keep dragging after reaching the edge',
        'A bounce (iOS) or a stretch / glow effect (Android), as is standard; no strange background appears',
        seconds,
      );

  /// ISC-0204: Tapping the status bar scrolls to the top. P3 · iOS · Real device
  List<BistAction> ISC_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0204 · Tapping the status bar scrolls to the top',
        'iOS, a list that is scrolled far down',
        '1. Tap the status bar',
        'The list scrolls to the top (as designed)',
        seconds,
      );

  /// ISC-0205: Scrolling by page (one item at a time). P2 · All · Manual
  List<BistAction> ISC_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0205 · Scrolling by page (one item at a time)',
        'A list / images that move one page at a time',
        '1. Swipe once',
        'It stops exactly on the next page, not between two pages',
        seconds,
      );

  /// ISC-0301: Horizontal scrolling inside a vertical scroll area. P1 · All · Manual
  List<BistAction> ISC_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0301 · Horizontal scrolling inside a vertical scroll area',
        'A horizontally scrolling row inside a vertically scrolling page',
        '1. Swipe horizontally on the row 2. Swipe vertically on the row',
        'A horizontal swipe scrolls only the row; a vertical swipe scrolls the page',
        seconds,
      );

  /// ISC-0302: A child list that cannot scroll any further. P2 · All · Manual
  List<BistAction> ISC_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0302 · A child list that cannot scroll any further',
        'A child list inside a scrolling page, already at its end',
        '1. Keep scrolling on the child list',
        'As designed: the parent page goes on scrolling, or does not; if the project has not recorded its choice, the result is "not tested"',
        seconds,
      );

  /// ISC-0303: A page with a collapsing header and a list. P2 · All · Manual
  List<BistAction> ISC_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0303 · A page with a collapsing header and a list',
        'A header that shrinks when scrolling, with a list / tabs below it',
        '1. Scroll up and down several times',
        'The header collapses and expands smoothly; the list does not jump to another position',
        seconds,
      );

  /// ISC-0304: A map or zoomable image inside a scrolling page. P2 · All · Manual
  List<BistAction> ISC_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0304 · A map or zoomable image inside a scrolling page',
        'A component with its own gestures inside a scrolling page',
        '1. Drag on the component 2. Drag outside the component',
        'Dragging on the component controls the component (as designed); dragging outside it scrolls the page',
        seconds,
      );

  /// ISC-0305: The correct area scrolls when two scroll areas are side by side. P1 · Web, iOS · Manual
  List<BistAction> ISC_0305({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0305 · The correct area scrolls when two scroll areas are side by side',
        'A wide screen with two columns that scroll separately',
        '1. Scroll in the left column 2. Scroll in the right column',
        'Only the column being used scrolls',
        seconds,
      );

  /// ISC-0402: Switching tabs and coming back keeps the position. P2 · All · Manual
  List<BistAction> ISC_0402({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0402 · Switching tabs and coming back keeps the position',
        'Tab A is scrolled',
        '1. Go to tab B 2. Go back to tab A',
        'Tab A keeps its position (as designed)',
        seconds,
      );

  /// ISC-0403: Tapping the selected tab again scrolls to the top. P3 · All · Manual
  List<BistAction> ISC_0403({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0403 · Tapping the selected tab again scrolls to the top',
        'The selected tab is scrolled',
        '1. Tap that tab again',
        'The content scrolls to the top (as designed)',
        seconds,
      );

  /// ISC-0404: A data update does not make the position jump. P2 · All · Manual
  List<BistAction> ISC_0404({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0404 · A data update does not make the position jump',
        'You are viewing the middle of the list',
        '1. Have a new item added at the top (silent refresh, real time)',
        'The item being viewed stays still; there is a "new items" indicator',
        seconds,
      );

  /// ISC-0405: Going to the background or rotating the screen keeps the position. P2 · Android, iOS · Manual
  List<BistAction> ISC_0405({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0405 · Going to the background or rotating the screen keeps the position',
        'The content is scrolled far down',
        '1. Send the app to the background and come back 2. Rotate the screen, then rotate it back',
        'The position is kept both times (as designed)',
        seconds,
      );

  /// ISC-0502: Pull to refresh while offline. P1 · All · Manual
  List<BistAction> ISC_0502({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0502 · Pull to refresh while offline',
        'Offline',
        '1. Pull to refresh',
        'A clear error, the old data is still there, the loading indicator goes away',
        seconds,
      );

  /// ISC-0503: Loading more when scrolling to the end. P1 · All · Manual
  List<BistAction> ISC_0503({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0503 · Loading more when scrolling to the end',
        'A list with several pages',
        '1. Scroll to the end',
        'More items load by themselves, with a loading indicator at the end; the new items follow the old ones, no duplicates',
        seconds,
      );

  /// ISC-0504: Scrolling fast to the end many times. P2 · All · Manual
  List<BistAction> ISC_0504({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0504 · Scrolling fast to the end many times',
        'A list with several pages',
        '1. Flick to the end again and again',
        'No duplicate load requests, no duplicate items',
        seconds,
      );

  /// ISC-0601: The scrollbar has the correct position and length. P3 · All · Manual
  List<BistAction> ISC_0601({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0601 · The scrollbar has the correct position and length',
        'A long list',
        '1. Scroll and watch the scrollbar',
        'The scrollbar appears when scrolling, its position and length are in the correct proportion, and it sits directly against the edge (not floating)',
        seconds,
      );

  /// ISC-0602: Dragging the scrollbar. P2 · Web · Manual
  List<BistAction> ISC_0602({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ?? _byTester('ISC-0602 · Dragging the scrollbar', 'Web / computer, a long list', '1. Drag the scrollbar', 'The list scrolls with it', seconds);

  /// ISC-0603: The pinned header while scrolling. P2 · All · Manual
  List<BistAction> ISC_0603({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0603 · The pinned header while scrolling',
        'A screen with a pinned header / pinned tabs',
        '1. Scroll down',
        'The header stays pinned at the top and does not cover the first content when back at the top; its background changes when there is content under it (as designed)',
        seconds,
      );

  /// ISC-0604: The back-to-top button. P3 · All · Manual
  List<BistAction> ISC_0604({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0604 · The back-to-top button',
        'A screen that shows a "back to top" button after scrolling far',
        '1. Scroll far down 2. Tap the button',
        'The button appears after scrolling far, tapping it goes to the top, the button is hidden at the top',
        seconds,
      );

  /// ISC-0701: On a small screen, every button can still be reached by scrolling. P1 · All · Manual
  List<BistAction> ISC_0701({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0701 · On a small screen, every button can still be reached by scrolling',
        'The smallest supported screen / a web window made small',
        '1. Open the screen 2. Scroll',
        'Every button and tab can be tapped; an area that does not scroll has no content out of sight',
        seconds,
      );

  /// ISC-0702: Scrolling still works in landscape. P1 · Android, iOS · Manual
  List<BistAction> ISC_0702({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0702 · Scrolling still works in landscape',
        'A phone in landscape',
        '1. Rotate to landscape 2. Scroll',
        'Every button can be reached by scrolling',
        seconds,
      );

  /// ISC-0703: With enlarged system text, the content still scrolls to the end. P1 · All · Manual
  List<BistAction> ISC_0703({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0703 · With enlarged system text, the content still scrolls to the end',
        'The largest system font size',
        '1. Open the screen 2. Scroll',
        'The content gets longer but still scrolls to the end and is not cut off',
        seconds,
      );

  /// ISC-0801: A chat that is at the end scrolls along with new messages. P1 · All · Manual, Widget
  List<BistAction> ISC_0801({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0801 · A chat that is at the end scrolls along with new messages',
        'A chat screen, at the last message',
        '1. Receive 3 messages in a row',
        'The list scrolls by itself, and the newest message is always visible',
        seconds,
      );

  /// ISC-0802: A chat where old messages are being read does not scroll to new ones. P1 · All · Manual, Widget
  List<BistAction> ISC_0802({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0802 · A chat where old messages are being read does not scroll to new ones',
        'A chat screen, scrolled up to read old messages',
        '1. Receive a new message',
        'The place being read stays still; there is a new message indicator, and tapping it goes to the new message',
        seconds,
      );

  /// ISC-0803: Sending a message while reading old messages. P1 · All · Manual, Widget
  List<BistAction> ISC_0803({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0803 · Sending a message while reading old messages',
        'A chat screen, scrolled up to read old messages',
        '1. Type and send a message',
        'The list scrolls to the message just sent',
        seconds,
      );

  /// ISC-0804: Loading more at the top keeps the place being read. P1 · All · Manual, Widget
  List<BistAction> ISC_0804({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0804 · Loading more at the top keeps the place being read',
        'A list that loads more when scrolled up to the top (old messages)',
        '1. Scroll up to the top and wait for more items to load',
        'The item being viewed stays still, and the older items are added above it',
        seconds,
      );

  /// ISC-0805: Images that finish loading above the place being read do not push it. P2 · All · Manual
  List<BistAction> ISC_0805({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0805 · Images that finish loading above the place being read do not push it',
        'A list with images, slow network',
        '1. Scroll past an area of images that have not finished loading 2. Wait for the images to finish loading',
        'The item being viewed stays still',
        seconds,
      );

  /// ISC-0806: Deleting or hiding an item keeps the place being read. P1 · All · Manual
  List<BistAction> ISC_0806({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0806 · Deleting or hiding an item keeps the place being read',
        'You are in the middle of a long list',
        '1. Delete or hide an item',
        'That item is gone; the list does not jump to the top',
        seconds,
      );

  /// ISC-0807: Changing the filter, sort order or search term goes to the top of the list. P2 · All · Manual, Widget
  List<BistAction> ISC_0807({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISC-0807 · Changing the filter, sort order or search term goes to the top of the list',
        'The list is scrolled far down',
        '1. Change the filter, the sort order or the search term',
        'The new list is shown from its first item',
        seconds,
      );

  // Pinch and multi-finger gestures (interaction/pinch.md)

  /// IPN-0101: Spreading two fingers zooms in. P1 · Android, iOS · Real device
  List<BistAction> IPN_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IPN-0101 · Spreading two fingers zooms in',
        'An image / map / document that can be zoomed',
        '1. Put two fingers down and spread them',
        'It zooms in smoothly around the midpoint between the two fingers',
        seconds,
      );

  /// IPN-0102: Pinching zooms out. P1 · Android, iOS · Real device
  List<BistAction> IPN_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IPN-0102 · Pinching zooms out',
        'Already zoomed in',
        '1. Pinch with two fingers',
        'It zooms out; it does not get smaller than the minimum level (usually the size that fits the frame)',
        seconds,
      );

  /// IPN-0103: Zoom level limit. P2 · Android, iOS · Real device
  List<BistAction> IPN_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IPN-0103 · Zoom level limit',
        'An image that can be zoomed',
        '1. Zoom in as far as possible',
        'It stops at the maximum level set in the design, with a slight bounce when you go past it; the image is still sharp enough',
        seconds,
      );

  /// IPN-0104: Releasing keeps the zoom level. P2 · Android, iOS · Manual
  List<BistAction> IPN_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester('IPN-0104 · Releasing keeps the zoom level', 'Zooming is in progress', '1. Lift both fingers', 'The current zoom level is kept', seconds);

  /// IPN-0105: Resetting the zoom level when leaving the image. P3 · All · Manual
  List<BistAction> IPN_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IPN-0105 · Resetting the zoom level when leaving the image',
        'An image has been zoomed in',
        '1. Switch to another image / close it and reopen it',
        'As designed (usually reset to fit the frame)',
        seconds,
      );

  /// IPN-0201: Dragging with one finger while zoomed in. P1 · All · Manual
  List<BistAction> IPN_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IPN-0201 · Dragging with one finger while zoomed in',
        'An image is zoomed in',
        '1. Drag',
        'The visible area moves; it does not go past the edges of the image',
        seconds,
      );

  /// IPN-0202: Dragging with two fingers on a map / 3D scene. P2 · Android, iOS · Real device
  List<BistAction> IPN_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IPN-0202 · Dragging with two fingers on a map / 3D scene',
        'A map / 3D scene',
        '1. Drag with two fingers in every direction',
        'It moves / tilts in the direction set in the design, not reversed',
        seconds,
      );

  /// IPN-0203: Rotating with two fingers (if supported). P3 · Android, iOS · Real device
  List<BistAction> IPN_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IPN-0203 · Rotating with two fingers (if supported)',
        'A map / image that can be rotated',
        '1. Rotate with two fingers',
        'It rotates with the fingers; there is a way to return to the default orientation',
        seconds,
      );

  /// IPN-0301: Swiping while zoomed in does not switch to another image. P2 · All · Manual
  List<BistAction> IPN_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IPN-0301 · Swiping while zoomed in does not switch to another image',
        'A row of images that can be swiped, with the current image zoomed in',
        '1. Swipe sideways inside the image',
        'The view moves inside the image; the image changes only after the edge is reached (as designed)',
        seconds,
      );

  /// IPN-0302: Zooming inside a scrolling page. P2 · All · Manual
  List<BistAction> IPN_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IPN-0302 · Zooming inside a scrolling page',
        'A zoomable image inside a scrolling page',
        '1. Pinch on the image 2. Scroll the page outside the image',
        'The pinch controls the image; the page can still be scrolled',
        seconds,
      );

  /// IPN-0303: There are zoom in and zoom out buttons as an alternative. P2 · All · Manual
  List<BistAction> IPN_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IPN-0303 · There are zoom in and zoom out buttons as an alternative',
        'A component that can be zoomed',
        '1. Look for + / − buttons or a double tap',
        'There is a way to zoom that does not need two fingers',
        seconds,
      );

  /// IPN-0304: Web: zooming with Ctrl + scroll wheel / a trackpad pinch. P3 · Web · Manual
  List<BistAction> IPN_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IPN-0304 · Web: zooming with Ctrl + scroll wheel / a trackpad pinch',
        'Web, a component that can be zoomed',
        '1. Ctrl + scroll wheel 2. Pinch on the trackpad',
        'The component zooms (if designed); the whole page does not zoom unexpectedly',
        seconds,
      );

  // Keyboard (interaction/keyboard.md)

  /// IKB-0103: Numeric keyboard for a number field. P1 · Android, iOS · Manual
  List<BistAction> IKB_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0103 · Numeric keyboard for a number field',
        'A field that accepts only numbers (quantity, OTP, PIN)',
        '1. Tap the field',
        'The numeric keyboard opens; letters cannot be typed',
        seconds,
      );

  /// IKB-0104: The right keyboard type for email, URL and phone number. P2 · Android, iOS · Manual
  List<BistAction> IKB_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0104 · The right keyboard type for email, URL and phone number',
        'An email / URL / phone number field',
        '1. Tap each field',
        'The keyboard has an @ key for email and a / key for URL; phone numbers get the phone number keyboard',
        seconds,
      );

  /// IKB-0105: Tapping a date field opens the date picker. P1 · All · Manual
  List<BistAction> IKB_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0105 · Tapping a date field opens the date picker',
        'A date field with a date picker',
        '1. Tap the date field',
        'The date picker opens; the keyboard does not open',
        seconds,
      );

  /// IKB-0106: A password field turns off suggestions and autocorrect. P1 · All · Manual
  List<BistAction> IKB_0106({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0106 · A password field turns off suggestions and autocorrect',
        'A password field',
        '1. Tap the field and type a few characters',
        'The characters are hidden; there are no word suggestions and no autocorrect',
        seconds,
      );

  /// IKB-0107: The Return key label matches the action. P2 · Android, iOS · Manual
  List<BistAction> IKB_0107({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0107 · The Return key label matches the action',
        'A field with a Return key (Search, Send, Next, Done)',
        '1. Tap the field 2. Look at the Return key',
        'The key label matches the action of the field',
        seconds,
      );

  /// IKB-0108: Emoji keyboard. P2 · Android, iOS · Manual
  List<BistAction> IKB_0108({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0108 · Emoji keyboard',
        'A field that allows emoji',
        '1. Open the emoji keyboard 2. Choose a few emoji',
        'The emoji go into the field at the cursor; if the field does not limit emoji, they are not blocked',
        seconds,
      );

  /// IKB-0109: A read-only field does not open the keyboard. P2 · All · Manual, Widget
  List<BistAction> IKB_0109({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0109 · A read-only field does not open the keyboard',
        'A read-only / disabled field',
        '1. Tap the field',
        'The keyboard does not open; text can be selected if the design allows it',
        seconds,
      );

  /// IKB-0201: Closing the keyboard with the Back button. P0 · Android · Manual
  List<BistAction> IKB_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0201 · Closing the keyboard with the Back button',
        'A field has focus, the keyboard is open',
        '1. Press Back (button or gesture)',
        'The keyboard closes; the screen does not close',
        seconds,
      );

  /// IKB-0202: Closing the keyboard with the Done key. P1 · All · Manual
  List<BistAction> IKB_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0202 · Closing the keyboard with the Done key',
        'A single-line field has focus',
        '1. Press Done on the keyboard',
        'The keyboard closes if the field is the last one, as designed',
        seconds,
      );

  /// IKB-0203: Tapping an empty area outside the field. P1 · All · Manual, Widget
  List<BistAction> IKB_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0203 · Tapping an empty area outside the field',
        'The keyboard is open',
        '1. Tap an empty area with no button',
        'The field loses focus and the keyboard hides; the typed text is still there',
        seconds,
      );

  /// IKB-0204: Pressing Back twice in a row. P1 · Android · Manual
  List<BistAction> IKB_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0204 · Pressing Back twice in a row',
        'The keyboard is open',
        '1. Press Back 2. Press Back again at once',
        'The first press closes the keyboard, the second goes to the previous screen; the keyboard does not open again',
        seconds,
      );

  /// IKB-0205: Tapping a button or image outside the field. P1 · All · Manual, Widget
  List<BistAction> IKB_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0205 · Tapping a button or image outside the field',
        'The keyboard is open',
        '1. Tap a button, image, switch or list row outside the field',
        'The action runs on that same tap; the field loses focus and the keyboard hides',
        seconds,
      );

  /// IKB-0206: There is at least one obvious way to close the keyboard. P1 · iOS · Manual
  List<BistAction> IKB_0206({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0206 · There is at least one obvious way to close the keyboard',
        'A multi-line field (Return adds a new line), a screen with many components',
        '1. Look for a way to close the keyboard without a special key',
        'There is at least one way: dragging the list, tapping an empty area, or a button that hides the keyboard',
        seconds,
      );

  /// IKB-0207: The keyboard of a number field on iOS can be closed. P1 · iOS · Manual
  List<BistAction> IKB_0207({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0207 · The keyboard of a number field on iOS can be closed',
        'A number / OTP / PIN field has focus on iOS',
        '1. Tap outside or look for a Done button',
        'The keyboard can be closed (the iOS numeric keyboard has no Return key)',
        seconds,
      );

  /// IKB-0208: Closing the keyboard with the operating system's hide button. P0 · Android, iOS · Real device
  List<BistAction> IKB_0208({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0208 · Closing the keyboard with the operating system\'s hide button',
        'A keyboard with a hide button (Gboard, iPad) is open',
        '1. Tap the button that hides the keyboard 2. Tap the field again',
        'The keyboard closes; tapping the field again opens it at once, and the focus state matches the keyboard',
        seconds,
      );

  /// IKB-0301: Opening a new screen while typing. P0 · All · Manual, Widget
  List<BistAction> IKB_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0301 · Opening a new screen while typing',
        'The keyboard is open',
        '1. Tap a button that opens another screen',
        'The keyboard closes before or at the same time as the screen changes; the new screen has no keyboard (unless it focuses a field by itself)',
        seconds,
      );

  /// IKB-0302: Going back to the previous screen while typing. P0 · All · Manual
  List<BistAction> IKB_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0302 · Going back to the previous screen while typing',
        'The keyboard is open',
        '1. Tap the back button on the screen',
        'The app goes to the previous screen and the keyboard closes',
        seconds,
      );

  /// IKB-0304: Switching tabs while typing. P1 · All · Manual
  List<BistAction> IKB_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0304 · Switching tabs while typing',
        'The keyboard is open in one tab',
        '1. Tap another tab',
        'The keyboard closes; going back to the original tab does not open the keyboard by itself (as designed)',
        seconds,
      );

  /// IKB-0305: Edge swipe to go back while typing. P1 · Android, iOS · Real device
  List<BistAction> IKB_0305({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0305 · Edge swipe to go back while typing',
        'The keyboard is open',
        '1. Swipe from the left edge (iOS) / use the Back gesture (Android)',
        'The app goes to the previous screen; the keyboard is gone',
        seconds,
      );

  /// IKB-0306: Going back with unsaved changes. P1 · All · Manual
  List<BistAction> IKB_0306({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0306 · Going back with unsaved changes',
        'In the middle of typing on a compose screen',
        '1. Tap back 2. Choose "Discard" / "Save draft" 3. Another time, choose "Keep editing"',
        'Discard / Save: the app goes to the previous screen, the keyboard closes. Keep editing: the cursor returns to the field and typing can continue',
        seconds,
      );

  /// IKB-0307: Opening a deep link or notification while typing. P2 · Android, iOS · Manual
  List<BistAction> IKB_0307({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0307 · Opening a deep link or notification while typing',
        'The keyboard is open',
        '1. Tap a notification / link that opens another screen',
        'The target screen opens and the keyboard is gone',
        seconds,
      );

  /// IKB-0402: Dragging the list while typing. P1 · Android, iOS · Manual, Widget
  List<BistAction> IKB_0402({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0402 · Dragging the list while typing',
        'A field inside a scrolling list, the keyboard is open',
        '1. Drag the list',
        'The list scrolls, the keyboard hides, the typed text is still there',
        seconds,
      );

  /// IKB-0403: Scrolling to the last button while the keyboard is open. P1 · All · Manual
  List<BistAction> IKB_0403({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0403 · Scrolling to the last button while the keyboard is open',
        'A long screen, the keyboard is open',
        '1. Scroll down to the end',
        'The last button (e.g. Save) can be seen and tapped',
        seconds,
      );

  /// IKB-0404: The cursor is always visible while typing many lines. P1 · All · Manual
  List<BistAction> IKB_0404({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0404 · The cursor is always visible while typing many lines',
        'A multi-line field',
        '1. Type until the field is taller than the remaining part of the screen',
        'The line being typed is always above the keyboard',
        seconds,
      );

  /// IKB-0405: Toolbar above the keyboard. P2 · All · Manual
  List<BistAction> IKB_0405({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0405 · Toolbar above the keyboard',
        'A screen with a toolbar attached to the top of the keyboard',
        '1. Open the keyboard 2. Close the keyboard',
        'The toolbar moves with the keyboard, is not covered, and is not left floating when the keyboard is closed',
        seconds,
      );

  /// IKB-0406: The keyboard height changes. P2 · Android, iOS · Manual
  List<BistAction> IKB_0406({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0406 · The keyboard height changes',
        'The keyboard is open',
        '1. Switch to the emoji keyboard / an input method with a suggestion bar',
        'The content moves to fit the new height, the field is not covered',
        seconds,
      );

  /// IKB-0407: Scrolling fast many times while typing. P1 · All · Manual
  List<BistAction> IKB_0407({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0407 · Scrolling fast many times while typing',
        'The keyboard is open, a long list',
        '1. Swipe to scroll fast up and down many times',
        'The keyboard does not open again by itself after it has closed; the list does not stutter',
        seconds,
      );

  /// IKB-0408: Scrolling a list with many text fields. P1 · All · Manual, Widget
  List<BistAction> IKB_0408({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0408 · Scrolling a list with many text fields',
        'A long form / list with many fields, one field has focus',
        '1. Scroll past the other fields',
        'Focus does not jump to another field by itself; the field being typed in keeps its text when it is scrolled out of view',
        seconds,
      );

  /// IKB-0409: Scrolling a screen with a collapsing header while typing. P1 · All · Manual
  List<BistAction> IKB_0409({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0409 · Scrolling a screen with a collapsing header while typing',
        'A screen with a collapsing header (NestedScrollView) and a text field',
        '1. Focus the field 2. Scroll so that the header collapses / expands',
        'The keyboard hides once during the drag and does not open again; when the field is tapped again, it is not covered',
        seconds,
      );

  /// IKB-0501: Opening a dialog without a text field while typing. P1 · All · Manual
  List<BistAction> IKB_0501({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0501 · Opening a dialog without a text field while typing',
        'The keyboard is open',
        '1. Open a dialog / confirmation dialog',
        'As designed: the keyboard closes; the dialog is not covered by the keyboard',
        seconds,
      );

  /// IKB-0502: Closing a dialog and returning to the field. P1 · All · Manual
  List<BistAction> IKB_0502({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0502 · Closing a dialog and returning to the field',
        'A dialog was opened while typing',
        '1. Close the dialog',
        'Back on the original screen, the typed text is still there; the keyboard is closed and opens again only when the field is tapped',
        seconds,
      );

  /// IKB-0503: A dialog with a text field. P0 · All · Manual
  List<BistAction> IKB_0503({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0503 · A dialog with a text field',
        'A dialog / bottom sheet with a text field',
        '1. Tap the field in the dialog',
        'The keyboard opens, the dialog / sheet moves up, the action buttons are not covered',
        seconds,
      );

  /// IKB-0504: Closing a bottom sheet while typing in its field. P0 · All · Manual
  List<BistAction> IKB_0504({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0504 · Closing a bottom sheet while typing in its field',
        'A bottom sheet with a focused field',
        '1. Swipe down / tap the backdrop to close the sheet',
        'The sheet and the keyboard close together; no keyboard is left on the screen below',
        seconds,
      );

  /// IKB-0505: Opening a menu while typing. P2 · All · Manual
  List<BistAction> IKB_0505({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0505 · Opening a menu while typing',
        'The keyboard is open',
        '1. Open a ⋯ menu / drop-down menu',
        'The menu appears in the right place and is not covered by the keyboard',
        seconds,
      );

  /// IKB-0506: Going to the background with a bottom sheet and the keyboard open. P1 · iOS · Real device
  List<BistAction> IKB_0506({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0506 · Going to the background with a bottom sheet and the keyboard open',
        'A sheet with a focused field',
        '1. Send the app to the background 2. Come back',
        'The sheet and the keyboard are in the correct state and not out of position',
        seconds,
      );

  /// IKB-0507: Closing a dialog by tapping outside it. P1 · All · Manual
  List<BistAction> IKB_0507({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0507 · Closing a dialog by tapping outside it',
        'A dialog was opened while typing',
        '1. Tap the area outside the dialog',
        'The dialog closes; the keyboard does not open by itself and opens again only when the field is tapped',
        seconds,
      );

  /// IKB-0508: Opening a bottom sheet without a text field while typing. P1 · All · Manual
  List<BistAction> IKB_0508({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0508 · Opening a bottom sheet without a text field while typing',
        'The keyboard is open',
        '1. Open a bottom sheet that has only options',
        'The keyboard closes; the whole sheet is shown and is not covered by the keyboard',
        seconds,
      );

  /// IKB-0509: A bottom sheet with a text field. P1 · All · Manual
  List<BistAction> IKB_0509({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0509 · A bottom sheet with a text field',
        'A bottom sheet with a text field',
        '1. Open the sheet 2. Tap the field',
        'The sheet is pushed up above the keyboard; the field and the sheet\'s confirm button are not covered',
        seconds,
      );

  /// IKB-0601: Moving to the next field with the Next key. P1 · All · Manual
  List<BistAction> IKB_0601({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0601 · Moving to the next field with the Next key',
        'A form with several fields',
        '1. Type in the first field 2. Press Next',
        'Focus moves to the next field in a sensible order; the keyboard type changes to match the new field',
        seconds,
      );

  /// IKB-0602: Pressing Done in the last field. P1 · All · Manual
  List<BistAction> IKB_0602({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0602 · Pressing Done in the last field',
        'A long form (3 fields or more), the last field has focus',
        '1. Press Done',
        'The keyboard closes; the form is not submitted yet',
        seconds,
      );

  /// IKB-0603: Tapping from one field to another. P1 · All · Manual
  List<BistAction> IKB_0603({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0603 · Tapping from one field to another',
        'The keyboard is open for field A',
        '1. Tap field B',
        'Focus moves to B; the keyboard does not close and open again (no flicker)',
        seconds,
      );

  /// IKB-0604: Switching between a text field and a number field. P2 · Android, iOS · Manual
  List<BistAction> IKB_0604({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0604 · Switching between a text field and a number field',
        'Field A is for text, field B is for numbers',
        '1. Tap A 2. Tap B',
        'The keyboard type changes at once, without closing and opening',
        seconds,
      );

  /// IKB-0605: A field is hidden / deleted while it has focus. P1 · All · Manual, Widget
  List<BistAction> IKB_0605({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0605 · A field is hidden / deleted while it has focus',
        'The focused field is one that hides under some condition',
        '1. Make that condition true so the field hides',
        'The keyboard closes; it is not stuck',
        seconds,
      );

  /// IKB-0606: Deleting all the text while typing. P1 · All · Manual
  List<BistAction> IKB_0606({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0606 · Deleting all the text while typing',
        'A focused field with text in it',
        '1. Delete the characters one by one until none are left',
        'The keyboard stays open, the field keeps focus, typing can continue',
        seconds,
      );

  /// IKB-0607: Tapping the clear button in a field. P1 · All · Manual
  List<BistAction> IKB_0607({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0607 · Tapping the clear button in a field',
        'A field with a clear button (×), text is being typed',
        '1. Tap ×',
        'All the text is cleared; the field keeps focus, the keyboard stays open, typing can continue',
        seconds,
      );

  /// IKB-0608: The app moves or clears focus by itself. P1 · All · Widget, Manual
  List<BistAction> IKB_0608({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0608 · The app moves or clears focus by itself',
        'A screen where the app moves focus by itself (after scanning a code, after choosing an item)',
        '1. Do the action that makes focus move',
        'The keyboard follows the new field correctly; if focus is cleared, the keyboard closes',
        seconds,
      );

  /// IKB-0609: Tapping Send on a form while typing. P1 · All · Manual
  List<BistAction> IKB_0609({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0609 · Tapping Send on a form while typing',
        'A form with a field being typed in',
        '1. Tap Send with valid data 2. Tap Send with invalid data',
        'The keyboard closes; when an error is shown it does not open again by itself, unless the design moves focus to the field with the error',
        seconds,
      );

  /// IKB-0610: Short form: pressing Send in the last field submits it. P1 · All · Manual
  List<BistAction> IKB_0610({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0610 · Short form: pressing Send in the last field submits it',
        'A form with one or two fields (sign in, search), the last field has focus',
        '1. Press Send / Search on the keyboard',
        'The form is submitted as if the main button had been tapped; the keyboard closes',
        seconds,
      );

  /// IKB-0701: Going to the background and coming back at once. P0 · Android, iOS · Real device
  List<BistAction> IKB_0701({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0701 · Going to the background and coming back at once',
        'The keyboard is open',
        '1. Swipe to the home screen / switch to another app 2. Come back at once',
        'The text is still there; the keyboard is in the correct state (open again with the same field focused, or closed) and is not stuck',
        seconds,
      );

  /// IKB-0702: Leaving the app in the background for a long time. P1 · Android, iOS · Real device
  List<BistAction> IKB_0702({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0702 · Leaving the app in the background for a long time',
        'The keyboard is open',
        '1. Send the app to the background for 1 minute or more 2. Come back',
        'The typed text is still there; the keyboard is open again with the same field focused, or closed; it is not stuck',
        seconds,
      );

  /// IKB-0703: Locking the device while typing. P1 · Android, iOS · Real device
  List<BistAction> IKB_0703({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0703 · Locking the device while typing',
        'The keyboard is open',
        '1. Lock the device 2. Unlock it',
        'Unlocking returns to the correct screen, the typed text is still there; the keyboard is open again with the same field focused, or closed; it is not stuck',
        seconds,
      );

  /// IKB-0704: Switching apps quickly many times. P2 · iOS · Real device
  List<BistAction> IKB_0704({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0704 · Switching apps quickly many times',
        'The keyboard is open',
        '1. Switch back and forth between the app and another app 5 times in a row',
        'The keyboard is not stuck and does not flicker',
        seconds,
      );

  /// IKB-0705: Rotating the screen while typing. P2 · Android, iOS · Manual
  List<BistAction> IKB_0705({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0705 · Rotating the screen while typing',
        'The keyboard is open',
        '1. Rotate the device',
        'The keyboard changes to the new orientation, the field still has focus and is not covered',
        seconds,
      );

  /// IKB-0706: An incoming call while typing. P2 · Android, iOS · Real device
  List<BistAction> IKB_0706({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0706 · An incoming call while typing',
        'The keyboard is open',
        '1. Receive a call 2. End it and come back to the app',
        'The text is still there; the keyboard is in the correct state',
        seconds,
      );

  /// IKB-0801: No keyboard when no field has focus. P0 · All · Manual
  List<BistAction> IKB_0801({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0801 · No keyboard when no field has focus',
        'Any screen',
        '1. Watch the screen after every action in the clusters above',
        'The keyboard is never seen when no field has focus (no cursor, no border)',
        seconds,
      );

  /// IKB-0802: The keyboard does not open again by itself. P0 · All · Manual
  List<BistAction> IKB_0802({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0802 · The keyboard does not open again by itself',
        'A field has focus, the keyboard is open',
        '1. Close the keyboard 2. Do something else (scroll, tap a button)',
        'The keyboard does not open again by itself when no field is tapped',
        seconds,
      );

  /// IKB-0803: The keyboard does not flicker. P1 · All · Manual
  List<BistAction> IKB_0803({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0803 · The keyboard does not flicker',
        'Moving between fields, opening a dialog',
        '1. Watch while moving between fields and opening / closing layers',
        'The keyboard does not keep closing and opening',
        seconds,
      );

  /// IKB-0804: Safety net for an orphaned keyboard. P1 · iOS · Real device
  List<BistAction> IKB_0804({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0804 · Safety net for an orphaned keyboard',
        'The keyboard was found open with no field focused',
        '1. Tap an empty area 2. Drag the list 3. Go back to the previous screen',
        'The keyboard closes by itself within about 1 second (if the app has a safety net); the app does not have to be closed',
        seconds,
      );

  /// IKB-0805: Leaving a screen does not carry its keyboard to another screen. P0 · All · Manual
  List<BistAction> IKB_0805({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0805 · Leaving a screen does not carry its keyboard to another screen',
        'The keyboard is open',
        '1. Leave the screen in every way (button, gesture, notification)',
        'The new screen does not have the keyboard of the old screen',
        seconds,
      );

  /// IKB-0806: The keyboard is closed but the field still has focus. P0 · Android, iOS · Real device
  List<BistAction> IKB_0806({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0806 · The keyboard is closed but the field still has focus',
        'The keyboard is open',
        '1. Close the keyboard with the system button / Back 2. Tap the field again',
        'Tapping the field again opens the keyboard at once',
        seconds,
      );

  /// IKB-0807: Empty space left after the keyboard closes. P0 · All · Manual, Widget
  List<BistAction> IKB_0807({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0807 · Empty space left after the keyboard closes',
        'A screen whose content reaches the bottom edge',
        '1. Close the keyboard in each way (Back, Done, tapping outside)',
        'The layout returns to what it was; no empty space is left where the keyboard was',
        seconds,
      );

  /// IKB-0808: Tapping close repeatedly while the keyboard is opening / closing. P1 · Android, iOS · Real device
  List<BistAction> IKB_0808({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0808 · Tapping close repeatedly while the keyboard is opening / closing',
        'The keyboard is playing its opening or closing animation',
        '1. Tap close many times, very fast',
        'No hang; the screen still responds to taps',
        seconds,
      );

  /// IKB-0809: Opening and closing the keyboard 20 times. P1 · All · Manual
  List<BistAction> IKB_0809({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0809 · Opening and closing the keyboard 20 times',
        'A screen with a text field',
        '1. Tap the field, then close the keyboard, 20 times',
        'No focus errors, the keyboard is not stuck, nothing in the UI is out of place',
        seconds,
      );

  /// IKB-0901: Opening the photo picker while typing. P0 · iOS 26+ · Real device
  List<BistAction> IKB_0901({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0901 · Opening the photo picker while typing',
        'A field has focus, the keyboard is open',
        '1. Type a few words 2. Tap the photo button 3. Choose a photo and confirm',
        'Back on the original screen: the keyboard is closed, or the field still has focus and the keyboard can be closed; it is not stuck',
        seconds,
      );

  /// IKB-0902: Canceling the photo picker while typing. P0 · iOS 26+ · Real device
  List<BistAction> IKB_0902({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0902 · Canceling the photo picker while typing',
        'A field has focus, the keyboard is open',
        '1. Tap the photo button 2. Tap Cancel / ✕',
        'Back on the original screen with no new photo; the keyboard is closed, or the field still has focus and the keyboard can be closed; it is not stuck',
        seconds,
      );

  /// IKB-0903: Opening the camera while typing. P1 · iOS 26+ · Real device
  List<BistAction> IKB_0903({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0903 · Opening the camera while typing',
        'A field has focus, the keyboard is open',
        '1. Tap the camera button 2. Take a photo and confirm; another time, cancel',
        'Back on the original screen with the photo just taken (or without it, when canceled); the keyboard is closed or the field still has focus; the keyboard is not stuck',
        seconds,
      );

  /// IKB-0904: Opening the file picker while typing. P1 · iOS 26+ · Real device
  List<BistAction> IKB_0904({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0904 · Opening the file picker while typing',
        'A field has focus, the keyboard is open',
        '1. Tap attach file 2. Choose a file or cancel',
        'Back on the original screen with the chosen file (or without it, when canceled); the keyboard is closed or the field still has focus; the keyboard is not stuck',
        seconds,
      );

  /// IKB-0905: Opening the share sheet or the in-app browser while typing. P1 · iOS 26+ · Real device
  List<BistAction> IKB_0905({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0905 · Opening the share sheet or the in-app browser while typing',
        'A field has focus, the keyboard is open',
        '1. Open the share sheet / a link inside the app 2. Close it',
        'Closing the share sheet / browser returns to the original screen; the keyboard is closed or the field still has focus; the keyboard is not stuck',
        seconds,
      );

  /// IKB-0906: Opening the system Settings while typing. P2 · iOS 26+ · Real device
  List<BistAction> IKB_0906({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0906 · Opening the system Settings while typing',
        'A field has focus, the keyboard is open',
        '1. Tap a button that opens Settings (e.g. to grant a permission) 2. Come back to the app',
        'The app comes back to the original screen, the text is still there; the keyboard is closed or the field still has focus; the keyboard is not stuck',
        seconds,
      );

  /// IKB-0907: Adding a photo, going to the background, then leaving and discarding. P0 · iOS 26+ · Real device
  List<BistAction> IKB_0907({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0907 · Adding a photo, going to the background, then leaving and discarding',
        'Content is being written, the keyboard is open',
        '1. Type a few words 2. Choose a photo to add 3. Send the app to the background 4. Open it again 5. Leave, choose "Discard"',
        'The app goes to the previous screen, the keyboard is gone',
        seconds,
      );

  /// IKB-0908: Permission dialog while typing. P2 · Android, iOS · Real device
  List<BistAction> IKB_0908({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0908 · Permission dialog while typing',
        'A feature asks for a permission for the first time while a field has focus',
        '1. Start the feature 2. Allow / deny',
        'Back on the original screen, the keyboard is not stuck',
        seconds,
      );

  /// IKB-0909: Sending a message while typing. P1 · All · Manual, Widget
  List<BistAction> IKB_0909({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0909 · Sending a message while typing',
        'A chat screen, a message is being typed',
        '1. Tap Send',
        'The message is sent, the field is empty; the field keeps focus and the keyboard stays open so that typing can continue at once',
        seconds,
      );

  /// IKB-0910: An error message / short message appears while typing. P1 · All · Manual
  List<BistAction> IKB_0910({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0910 · An error message / short message appears while typing',
        'Text is being typed',
        '1. Cause a validation error or a short message',
        'The field keeps focus, the keyboard does not close and open; the message is not covered by the keyboard',
        seconds,
      );

  /// IKB-0911: Receiving a push notification while typing. P2 · Android, iOS · Real device
  List<BistAction> IKB_0911({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0911 · Receiving a push notification while typing',
        'Text is being typed',
        '1. Receive a notification and do not tap it',
        'The keyboard and the field stay as they are, typing can continue',
        seconds,
      );

  /// IKB-0912: Turning on item selection mode while typing. P2 · All · Manual
  List<BistAction> IKB_0912({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0912 · Turning on item selection mode while typing',
        'A screen with a multi-select mode',
        '1. Turn on selection mode',
        'The keyboard closes, the field no longer has focus',
        seconds,
      );

  /// IKB-0913: Selecting text and using the Copy / Paste menu while typing. P2 · All · Manual
  List<BistAction> IKB_0913({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-0913 · Selecting text and using the Copy / Paste menu while typing',
        'A field with text in it, text is being typed',
        '1. Select text 2. Copy, paste',
        'The menu appears in the right place and is not covered by the keyboard; after pasting, the keyboard is still open',
        seconds,
      );

  /// IKB-1001: Typing Vietnamese with diacritics. P0 · All · Manual
  List<BistAction> IKB_1001({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-1001 · Typing Vietnamese with diacritics',
        'A Vietnamese input method (Telex, VNI, system keyboard)',
        '1. Type a sentence with diacritics 2. Edit the middle of the sentence',
        'The diacritics are correct, no characters are repeated, no text is lost when editing the middle of the sentence',
        seconds,
      );

  /// IKB-1002: Switching the input method in the middle of typing. P2 · Android, iOS · Manual
  List<BistAction> IKB_1002({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-1002 · Switching the input method in the middle of typing',
        'Text is being typed',
        '1. Switch to a keyboard for another language 2. Keep typing',
        'Typing works correctly in the new language; the text already typed is unchanged',
        seconds,
      );

  /// IKB-1003: Word suggestions, autocorrect. P2 · Android, iOS · Manual
  List<BistAction> IKB_1003({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-1003 · Word suggestions, autocorrect',
        'A normal field, a keyboard with suggestions',
        '1. Type a word and choose a suggestion',
        'The word is replaced correctly, no strange characters are inserted',
        seconds,
      );

  /// IKB-1004: Input method that composes characters (CJK). P3 · Android, iOS · Manual
  List<BistAction> IKB_1004({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-1004 · Input method that composes characters (CJK)',
        'A Japanese / Chinese / Korean keyboard',
        '1. Type, then choose the characters in the candidate list',
        'The characters go into the field only after they are chosen; the length limit does not truncate them while they are being composed',
        seconds,
      );

  /// IKB-1005: A physical keyboard does not open the on-screen keyboard. P2 · Android, iOS · Real device
  List<BistAction> IKB_1005({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-1005 · A physical keyboard does not open the on-screen keyboard',
        'A tablet / phone connected to a physical keyboard',
        '1. Tap the field 2. Type on the physical keyboard',
        'Typing works; the on-screen keyboard does not cover the screen (as is standard on the operating system)',
        seconds,
      );

  /// IKB-1006: Floating or split keyboard on iPad. P3 · iOS · Real device
  List<BistAction> IKB_1006({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-1006 · Floating or split keyboard on iPad',
        'iPad, floating / split keyboard',
        '1. Switch to the floating / split keyboard 2. Type',
        'The content does not move to the wrong place, the field is not covered',
        seconds,
      );

  /// IKB-1007: Keyboard on the mobile web. P1 · Web · Manual
  List<BistAction> IKB_1007({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-1007 · Keyboard on the mobile web',
        'A browser on a phone',
        '1. Tap the field 2. Type 3. Close the keyboard',
        'The field is not covered; the page does not zoom in and move out of place when the field is tapped; closing the keyboard restores the layout',
        seconds,
      );

  /// IKB-1008: Enter does not send while the input method is composing characters. P1 · Web · Manual
  List<BistAction> IKB_1008({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-1008 · Enter does not send while the input method is composing characters',
        'A field where Enter sends, the input method is composing characters (Japanese, Chinese, Korean)',
        '1. Type part of a word 2. Press Enter to confirm the word',
        'The confirmed word goes into the field, the message is not sent yet; only pressing Enter again sends it',
        seconds,
      );

  /// IKB-1101: Opening another screen in the app, coming back, pressing Back. P1 · Android, iOS · Real device
  List<BistAction> IKB_1101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-1101 · Opening another screen in the app, coming back, pressing Back',
        'A field has focus, the keyboard is open',
        '1. Tap a button that opens another screen in the app 2. Come back to the screen where you were typing 3. Press Back (on-screen button, gesture, system button)',
        'The keyboard is not stuck: it is never open with no field focused; Back goes to the correct previous screen, and that screen has no keyboard (Android: the first Back may only close the keyboard)',
        seconds,
      );

  /// IKB-1102: Opening another screen in the app, coming back, scrolling and tapping. P1 · Android, iOS · Real device
  List<BistAction> IKB_1102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-1102 · Opening another screen in the app, coming back, scrolling and tapping',
        'A field has focus, the keyboard is open',
        '1. Tap a button that opens another screen in the app 2. Come back to the screen where you were typing 3. Scroll the content 4. Tap an empty area, tap a button',
        'The keyboard is not stuck: it is never open with no field focused; the list scrolls, scrolling or tapping outside hides the keyboard, the button works',
        seconds,
      );

  /// IKB-1103: Opening a system screen, coming back, pressing Back. P0 · Android, iOS · Real device
  List<BistAction> IKB_1103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-1103 · Opening a system screen, coming back, pressing Back',
        'A field has focus, the keyboard is open',
        '1. Open a system screen from the app (photo picker, camera, file picker, share sheet, Settings), one round for each type 2. Come back to the screen where you were typing 3. Press Back (on-screen button, gesture, system button)',
        'The keyboard is not stuck: it is never open with no field focused; Back goes to the correct previous screen, and that screen has no keyboard (Android: the first Back may only close the keyboard)',
        seconds,
      );

  /// IKB-1104: Opening a system screen, coming back, scrolling and tapping. P0 · Android, iOS · Real device
  List<BistAction> IKB_1104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-1104 · Opening a system screen, coming back, scrolling and tapping',
        'A field has focus, the keyboard is open',
        '1. Open a system screen from the app (photo picker, camera, file picker, share sheet, Settings), one round for each type 2. Come back to the screen where you were typing 3. Scroll the content 4. Tap an empty area, tap a button',
        'The keyboard is not stuck: it is never open with no field focused; the list scrolls, scrolling or tapping outside hides the keyboard, the button works',
        seconds,
      );

  /// IKB-1105: Opening another app, coming back, pressing Back. P1 · Android, iOS · Real device
  List<BistAction> IKB_1105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-1105 · Opening another app, coming back, pressing Back',
        'A field has focus, the keyboard is open',
        '1. From the app, open another app (a link that opens the browser, maps, phone, email) 2. Come back to the screen where you were typing 3. Press Back (on-screen button, gesture, system button)',
        'The keyboard is not stuck: it is never open with no field focused; Back goes to the correct previous screen, and that screen has no keyboard (Android: the first Back may only close the keyboard)',
        seconds,
      );

  /// IKB-1106: Opening another app, coming back, scrolling and tapping. P1 · Android, iOS · Real device
  List<BistAction> IKB_1106({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-1106 · Opening another app, coming back, scrolling and tapping',
        'A field has focus, the keyboard is open',
        '1. From the app, open another app (a link that opens the browser, maps, phone, email) 2. Come back to the screen where you were typing 3. Scroll the content 4. Tap an empty area, tap a button',
        'The keyboard is not stuck: it is never open with no field focused; the list scrolls, scrolling or tapping outside hides the keyboard, the button works',
        seconds,
      );

  /// IKB-1107: Sending the app to the background, coming back, pressing Back. P0 · Android, iOS · Real device
  List<BistAction> IKB_1107({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-1107 · Sending the app to the background, coming back, pressing Back',
        'A field has focus, the keyboard is open',
        '1. Send the app to the background (go to the home screen, switch to another app); in another round, leave it in the background for 1 minute 2. Open the app again 3. Press Back (on-screen button, gesture, system button)',
        'The keyboard is not stuck: it is never open with no field focused; Back goes to the correct previous screen, and that screen has no keyboard (Android: the first Back may only close the keyboard)',
        seconds,
      );

  /// IKB-1108: Sending the app to the background, coming back, scrolling and tapping. P0 · Android, iOS · Real device
  List<BistAction> IKB_1108({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-1108 · Sending the app to the background, coming back, scrolling and tapping',
        'A field has focus, the keyboard is open',
        '1. Send the app to the background (go to the home screen, switch to another app); in another round, leave it in the background for 1 minute 2. Open the app again 3. Scroll the content 4. Tap an empty area, tap a button',
        'The keyboard is not stuck: it is never open with no field focused; the list scrolls, scrolling or tapping outside hides the keyboard, the button works',
        seconds,
      );

  /// IKB-1109: Coming back, then tapping the field again to keep typing. P1 · Android, iOS · Real device
  List<BistAction> IKB_1109({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-1109 · Coming back, then tapping the field again to keep typing',
        'A field has focus, the keyboard is open',
        '1. Leave the screen in each of the ways in IKB-1101, IKB-1103, IKB-1105, IKB-1107 2. Come back 3. Tap the field again and type 4. Close the keyboard',
        'The keyboard opens at once on the first tap, the text goes into the correct field, the earlier text is still there; the keyboard can be closed',
        seconds,
      );

  /// IKB-1110: Coming back, then going on to another screen or tab. P1 · Android, iOS · Real device
  List<BistAction> IKB_1110({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-1110 · Coming back, then going on to another screen or tab',
        'A field has focus, the keyboard is open',
        '1. Leave the screen in each of the ways in IKB-1101, IKB-1103, IKB-1105, IKB-1107 2. Come back 3. Open another screen or switch tabs',
        'The new screen does not have the keyboard of the old screen and works normally',
        seconds,
      );

  /// IKB-1201: Sending several messages in a row. P1 · All · Manual, Widget
  List<BistAction> IKB_1201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-1201 · Sending several messages in a row',
        'A chat screen, the message field has focus',
        '1. Type, tap Send 2. Keep typing at once, without tapping the field again 3. Repeat 5 times',
        'The keyboard stays open the whole time and does not flicker; each time, the typed text goes into the field at once; all 5 messages are sent, in the correct order',
        seconds,
      );

  /// IKB-1202: Sending with the Send key on the keyboard. P1 · Android, iOS · Manual, Widget
  List<BistAction> IKB_1202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-1202 · Sending with the Send key on the keyboard',
        'A chat screen, the Return key is "Send"',
        '1. Type 2. Press the Send key on the keyboard 3. Keep typing',
        'The message is sent, the keyboard stays open, typing can continue at once',
        seconds,
      );

  /// IKB-1203: Sending on a slow network or when sending fails. P1 · All · Manual
  List<BistAction> IKB_1203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-1203 · Sending on a slow network or when sending fails',
        'A chat screen, a message is being typed, slow network / offline',
        '1. Tap Send 2. Keep typing while the previous message is not sent yet or shows an error',
        'The keyboard stays open while waiting and when the error is shown; the text being typed is not lost',
        seconds,
      );

  /// IKB-1204: Every form of the Send button keeps the keyboard open. P1 · All · Manual, Widget
  List<BistAction> IKB_1204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-1204 · Every form of the Send button keeps the keyboard open',
        'An app with several types of conversation, or a Send button that has a long-press menu or changes into another button when the field is empty',
        '1. In each type of conversation, type and then tap Send 2. Repeat with each form of the button',
        'Every type and every form keeps the keyboard open in the same way',
        seconds,
      );

  /// IKB-1205: Buttons that serve the field being typed in keep the keyboard open. P1 · All · Manual, Widget
  List<BistAction> IKB_1205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-1205 · Buttons that serve the field being typed in keep the keyboard open',
        'A field has focus, there are buttons for text formatting, mention suggestions, showing the password',
        '1. Tap each button 2. Keep typing',
        'The button works; the field keeps focus, the keyboard stays open, the cursor is in the right place',
        seconds,
      );

  /// IKB-1206: A list that scrolls by itself does not hide the keyboard. P1 · All · Manual, Widget
  List<BistAction> IKB_1206({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-1206 · A list that scrolls by itself does not hide the keyboard',
        'A chat screen, a message is being typed',
        '1. Receive a new message 2. Send a message so that the list scrolls to the end by itself',
        'The list scrolls by itself; the keyboard and the field stay as they are because the user did not drag',
        seconds,
      );

  /// IKB-1207: Chat screen: tapping or dragging outside the message composer hides the keyboard. P1 · Android, iOS · Manual, Widget
  List<BistAction> IKB_1207({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-1207 · Chat screen: tapping or dragging outside the message composer hides the keyboard',
        'A chat screen, in the middle of typing a message',
        '1. Drag the message list 2. Tap the field again 3. Tap an empty area or a message',
        'The keyboard hides, following the general rule; the text being typed is still there',
        seconds,
      );

  /// IKB-1208: Sending while the keyboard is hidden. P2 · Android, iOS · Manual, Widget
  List<BistAction> IKB_1208({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-1208 · Sending while the keyboard is hidden',
        'A chat screen, the field has text, the keyboard is hidden',
        '1. Tap Send',
        'The message is sent; the keyboard does not open by itself',
        seconds,
      );

  /// IKB-1209: The keyboard stays open after sending a comment. P1 · All · Manual, Widget
  List<BistAction> IKB_1209({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IKB-1209 · The keyboard stays open after sending a comment',
        'The composer for comments and replies under a post, the field has focus',
        '1. Type, tap Send 2. Keep typing at once, without tapping the field again',
        'The comment is sent; the keyboard stays open, the field is empty and still has focus, typing can continue at once',
        seconds,
      );

  // Focus (interaction/focus.md)

  /// IFC-0102: Focus is visible when using the keyboard. P1 · Web, Android, iOS · Manual
  List<BistAction> IFC_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IFC-0102 · Focus is visible when using the keyboard',
        'Web / a device with a physical keyboard',
        '1. Press Tab through the elements',
        'The focused element has a clear indicator (border, background) with enough contrast',
        seconds,
      );

  /// IFC-0103: The focused element is not covered. P1 · All · Manual
  List<BistAction> IFC_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IFC-0103 · The focused element is not covered',
        'An element near the bottom bar, a pinned header or the keyboard',
        '1. Move focus to that element',
        'The screen scrolls by itself until the focused element can be seen; the bottom bar, pinned header and keyboard do not cover it completely',
        seconds,
      );

  /// IFC-0104: Focus is set when the screen opens. P2 · All · Manual, Widget
  List<BistAction> IFC_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IFC-0104 · Focus is set when the screen opens',
        'A screen with one main task (search, writing a message)',
        '1. Open the screen',
        'The main field has focus as soon as the screen opens',
        seconds,
      );

  /// IFC-0105: The screen reader reads the focused element. P1 · All · Real device
  List<BistAction> IFC_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IFC-0105 · The screen reader reads the focused element',
        'VoiceOver / TalkBack is on',
        '1. Move the screen reader focus through the elements',
        'It reads the correct name, role and state of the focused element',
        seconds,
      );

  /// IFC-0201: The Tab / Next order makes sense. P1 · All · Manual
  List<BistAction> IFC_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IFC-0201 · The Tab / Next order makes sense',
        'A form with several fields',
        '1. From the first field, keep pressing Tab (physical keyboard) or Next (on-screen keyboard)',
        'Focus follows the reading order (top to bottom, left to right) and does not jump around',
        seconds,
      );

  /// IFC-0202: Shift+Tab goes backward. P2 · Web · Manual
  List<BistAction> IFC_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester('IFC-0202 · Shift+Tab goes backward', 'Web / physical keyboard', '1. Press Shift+Tab', 'Focus goes back in the correct order', seconds);

  /// IFC-0203: Focus is never trapped. P1 · Web · Manual
  List<BistAction> IFC_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IFC-0203 · Focus is never trapped',
        'Web / physical keyboard',
        '1. Press Tab through the whole screen, including embedded components (map, video, editor)',
        'Focus can leave every component and never gets stuck in one place',
        seconds,
      );

  /// IFC-0204: Hidden and disabled elements are skipped. P2 · All · Manual
  List<BistAction> IFC_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IFC-0204 · Hidden and disabled elements are skipped',
        'There are hidden / disabled elements between the fields',
        '1. Press Tab / Next through that area',
        'Focus does not stop on a hidden or disabled element',
        seconds,
      );

  /// IFC-0205: Every clickable element can be reached with the keyboard. P1 · Web · Manual
  List<BistAction> IFC_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IFC-0205 · Every clickable element can be reached with the keyboard',
        'Web / physical keyboard',
        '1. Press Tab through the whole screen',
        'Every button, link and text field gets focus and can be activated with Enter / Space',
        seconds,
      );

  /// IFC-0301: Opening a dialog moves focus into it. P1 · All · Manual
  List<BistAction> IFC_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IFC-0301 · Opening a dialog moves focus into it',
        'A screen with a button that opens a dialog',
        '1. Open the dialog with the keyboard / a screen reader',
        'Focus is inside the dialog; Tab does not reach the elements behind it',
        seconds,
      );

  /// IFC-0302: Closing a dialog returns focus to where it was. P2 · All · Manual
  List<BistAction> IFC_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IFC-0302 · Closing a dialog returns focus to where it was',
        'The dialog was opened from a button',
        '1. Close the dialog',
        'Focus returns to the button that opened the dialog (or to a sensible element)',
        seconds,
      );

  /// IFC-0303: Esc closes a dialog or menu. P2 · Web · Manual
  List<BistAction> IFC_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IFC-0303 · Esc closes a dialog or menu',
        'Web / physical keyboard, a dialog or menu is open',
        '1. Press Esc',
        'The top layer closes, as designed',
        seconds,
      );

  /// IFC-0304: Closing a sheet that has a focused field. P1 · All · Manual, Widget
  List<BistAction> IFC_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IFC-0304 · Closing a sheet that has a focused field',
        'A bottom sheet with a focused field',
        '1. Close the sheet',
        'The field loses focus; the keyboard is gone; no field on the screen below gets focus unexpectedly',
        seconds,
      );

  /// IFC-0305: Going back to a screen does not focus a field unexpectedly. P1 · All · Manual
  List<BistAction> IFC_0305({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IFC-0305 · Going back to a screen does not focus a field unexpectedly',
        'You left a screen where a field had focus',
        '1. Go back to that screen',
        'As designed; the keyboard does not open unexpectedly',
        seconds,
      );

  /// IFC-0401: The focused element is hidden. P1 · All · Manual, Widget
  List<BistAction> IFC_0401({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IFC-0401 · The focused element is hidden',
        'The focused element is one that hides under some condition',
        '1. Make that condition true so the element hides',
        'Focus moves to a sensible element; no orphaned keyboard is left',
        seconds,
      );

  /// IFC-0402: The focused item is deleted from the list. P2 · All · Manual
  List<BistAction> IFC_0402({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IFC-0402 · The focused item is deleted from the list',
        'A list of 3 or more items; one item has focus',
        '1. Delete an item in the middle while it has focus 2. Delete the last item while it has focus',
        'Focus moves to the next item; if it was the last one, to the previous item',
        seconds,
      );

  /// IFC-0403: The focused element is disabled. P2 · All · Manual
  List<BistAction> IFC_0403({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IFC-0403 · The focused element is disabled',
        'A field / button has focus',
        '1. Make true the condition that disables it (e.g. while sending)',
        'It can no longer be typed in / tapped; focus is in a sensible place',
        seconds,
      );

  /// IFC-0404: Data reloads while a field has focus. P1 · All · Manual
  List<BistAction> IFC_0404({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IFC-0404 · Data reloads while a field has focus',
        'A field in a list / form has focus',
        '1. Let the data refresh (pull to refresh, sync)',
        'The field keeps focus; the typed text and the cursor position are unchanged',
        seconds,
      );

  /// IFC-0501: Data is checked when leaving the field (if designed). P2 · All · Manual, Widget
  List<BistAction> IFC_0501({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IFC-0501 · Data is checked when leaving the field (if designed)',
        'A field that is checked when it loses focus',
        '1. Type a wrong value 2. Move to another field',
        'The error appears when leaving the field, not from the first character',
        seconds,
      );

  /// IFC-0502: Tapping outside clears focus. P2 · All · Manual
  List<BistAction> IFC_0502({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IFC-0502 · Tapping outside clears focus',
        'A field has focus',
        '1. Tap an empty area',
        'The field loses focus and the keyboard hides, except for the exceptions in cluster 12 of IKB',
        seconds,
      );

  /// IFC-0503: Going to the background and coming back while typing. P1 · Android, iOS · Real device
  List<BistAction> IFC_0503({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IFC-0503 · Going to the background and coming back while typing',
        'A field has focus and some text has been typed',
        '1. Send the app to the background 2. Come back',
        'The keyboard is never open with no field focused; the typed text is still there',
        seconds,
      );

  /// IFC-0504: Web: the window loses focus and gets it back. P3 · Web · Manual
  List<BistAction> IFC_0504({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IFC-0504 · Web: the window loses focus and gets it back',
        'Web, a field has focus',
        '1. Switch to another tab / window 2. Come back',
        'The field still has focus, with the cursor in the same place',
        seconds,
      );

  // Navigation (interaction/navigation.md)

  /// INV-0101: The back button on the screen goes to the previous screen. P0 · All · Manual, BIST
  List<BistAction> INV_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0101 · The back button on the screen goes to the previous screen',
        'A child screen is open',
        '1. Tap the back button on the screen',
        'The app goes back to the correct previous screen, in the correct state',
        seconds,
      );

  /// INV-0102: System Back goes to the previous screen. P0 · Android, iOS · Manual
  List<BistAction> INV_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0102 · System Back goes to the previous screen',
        'A child screen is open',
        '1. Use the Android Back button / gesture 2. Swipe from the left edge on iOS',
        'The app goes back to the correct previous screen, in the correct state; it does not exit before the root screen is reached',
        seconds,
      );

  /// INV-0103: Back on the root screen. P1 · Android · Manual
  List<BistAction> INV_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0103 · Back on the root screen',
        'The app\'s main screen is open',
        '1. Press Back (Android)',
        'The app exits / the device\'s home screen opens / the app asks before exiting, as designed; it does not go back to the sign-in screen',
        seconds,
      );

  /// INV-0104: Back closes the top layer first. P1 · Android, Web · Manual
  List<BistAction> INV_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0104 · Back closes the top layer first',
        'A dialog / sheet / menu / keyboard is open',
        '1. Press Back',
        'Only the top layer closes (details in UDG-0203, IKB-0201)',
        seconds,
      );

  /// INV-0105: Back with unsaved changes. P1 · All · Manual
  List<BistAction> INV_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0105 · Back with unsaved changes',
        'An edit is in progress',
        '1. Press Back',
        'The app asks whether to discard / save a draft / keep editing, as designed',
        seconds,
      );

  /// INV-0106: Back after signing out / completing a flow. P1 · All · Manual
  List<BistAction> INV_0106({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0106 · Back after signing out / completing a flow',
        'You have just signed out / just placed an order',
        '1. Press Back',
        'The app does not return to a screen that needs sign-in / a screen that was already submitted',
        seconds,
      );

  /// INV-0107: The back button works on every screen. P1 · All · Manual
  List<BistAction> INV_0107({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0107 · The back button works on every screen',
        'The screens that have a back button',
        '1. Open each screen and tap the back button',
        'On every screen the back button is visible, not covered, and goes to the previous screen',
        seconds,
      );

  /// INV-0108: Predictive back previews the correct screen. P3 · Android 14+ · Real device
  List<BistAction> INV_0108({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0108 · Predictive back previews the correct screen',
        'Android 14+, predictive back is on',
        '1. Swipe back slowly, without releasing',
        'The preview shows the correct screen that Back will go to; the gesture can be canceled',
        seconds,
      );

  /// INV-0201: Each tab opens the correct screen. P0 · All · Manual, BIST
  List<BistAction> INV_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0201 · Each tab opens the correct screen',
        'A tab bar at the bottom / top',
        '1. Tap each tab',
        'The correct screen opens and the correct tab is highlighted',
        seconds,
      );

  /// INV-0202: Each tab keeps its own state. P2 · All · Manual
  List<BistAction> INV_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0202 · Each tab keeps its own state',
        'You are several screens deep in tab A',
        '1. Go to tab B 2. Go back to tab A',
        'Tab A shows the same screen at the same position as before (as designed)',
        seconds,
      );

  /// INV-0203: Tapping the selected tab again. P3 · All · Manual
  List<BistAction> INV_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0203 · Tapping the selected tab again',
        'A child screen is open / the content is scrolled in the tab',
        '1. Tap that tab again',
        'The tab goes to its root screen / scrolls to the top, as designed',
        seconds,
      );

  /// INV-0204: Back after switching tabs. P2 · Android · Manual
  List<BistAction> INV_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0204 · Back after switching tabs',
        'You have switched from tab A to tab B',
        '1. Press Back (Android) 2. Press Back again',
        'The app goes back to tab A (the first tab); only pressing Back once more exits the app',
        seconds,
      );

  /// INV-0301: Opening a screen from every entry point. P1 · All · Manual
  List<BistAction> INV_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0301 · Opening a screen from every entry point',
        'A screen with several entry points (menu, button, list)',
        '1. Open it from each entry point',
        'The correct screen opens with the correct data; Back returns to the exact place it was opened from',
        seconds,
      );

  /// INV-0303: Closing the screen after saving. P1 · All · Manual
  List<BistAction> INV_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0303 · Closing the screen after saving',
        'An edit screen',
        '1. Save',
        'The app goes back to the previous screen, and the data on that screen is updated',
        seconds,
      );

  /// INV-0304: A deep stack of screens. P2 · All · Manual
  List<BistAction> INV_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0304 · A deep stack of screens',
        'Many screens opened one after another (profile → post → profile → …)',
        '1. Go 10 screens deep 2. Press Back until the first screen',
        'Back follows the correct order, with no errors, without getting slower',
        seconds,
      );

  /// INV-0305: Opening a screen without permission. P1 · All · Manual
  List<BistAction> INV_0305({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0305 · Opening a screen without permission',
        'A screen that needs a permission the user does not have',
        '1. Open it',
        'Access is blocked / the user is asked to sign in, as designed',
        seconds,
      );

  /// INV-0401: Deep link when the app is closed. P1 · All · Real device
  List<BistAction> INV_0401({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0401 · Deep link when the app is closed',
        'The app has been force-quit',
        '1. Open the link',
        'The app opens directly on the correct screen; Back goes to the app\'s main screen and does not leave the app',
        seconds,
      );

  /// INV-0402: Deep link when the app is in the background. P1 · All · Real device
  List<BistAction> INV_0402({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0402 · Deep link when the app is in the background',
        'The app is in the background',
        '1. Open the link',
        'The correct screen opens',
        seconds,
      );

  /// INV-0403: Deep link when not signed in. P2 · All · Manual
  List<BistAction> INV_0403({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0403 · Deep link when not signed in',
        'Not signed in',
        '1. Open a link to a screen that needs sign-in',
        'After signing in, the app goes to the correct screen for the link',
        seconds,
      );

  /// INV-0404: Link to content that was deleted or that the user has no permission to see. P2 · All · Manual
  List<BistAction> INV_0404({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0404 · Link to content that was deleted or that the user has no permission to see',
        'A link to a record that was deleted / that the user has no permission for',
        '1. Open the link',
        'A clear message, no blank screen',
        seconds,
      );

  /// INV-0405: Link when the app is not installed. P3 · Android, iOS · Real device
  List<BistAction> INV_0405({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0405 · Link when the app is not installed',
        'The app is not installed on the device',
        '1. Open the link',
        'The web page / the store opens, as designed',
        seconds,
      );

  /// INV-0501: The URL matches the screen. P1 · Web · Manual
  List<BistAction> INV_0501({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0501 · The URL matches the screen',
        'Web',
        '1. Go through the screens 2. Copy the URL and open it in a new tab',
        'The URL changes with the screen; opening that URL in a new tab leads to the correct screen',
        seconds,
      );

  /// INV-0502: The back / forward buttons of the browser. P1 · Web · Manual
  List<BistAction> INV_0502({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0502 · The back / forward buttons of the browser',
        'Web, after visiting a few screens',
        '1. Click back 2. Click forward',
        'They move in the correct order, like the app\'s Back',
        seconds,
      );

  /// INV-0503: Reloading the page keeps the screen. P2 · Web · Manual
  List<BistAction> INV_0503({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0503 · Reloading the page keeps the screen',
        'Web, a child screen is open',
        '1. Reload the page',
        'The app stays on the correct screen (according to the URL) and does not go to the main screen',
        seconds,
      );

  /// INV-0504: Opening a link in a new tab. P3 · Web · Manual
  List<BistAction> INV_0504({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0504 · Opening a link in a new tab',
        'Web',
        '1. Middle-click / Ctrl+click a link',
        'A new tab opens on the correct screen (as designed)',
        seconds,
      );

  /// INV-0601: Back while selecting several items. P1 · All · Manual, Widget
  List<BistAction> INV_0601({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0601 · Back while selecting several items',
        'A list in multi-select mode',
        '1. Press Back',
        'Selection mode ends and the same screen stays open; only pressing Back once more goes to the previous screen',
        seconds,
      );

  /// INV-0602: Back while searching inside a screen. P2 · All · Manual
  List<BistAction> INV_0602({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0602 · Back while searching inside a screen',
        'The search field is open inside the list screen and has a search term',
        '1. Press Back (the keyboard is already hidden)',
        'The search closes, the full list is shown again, and the same screen stays open',
        seconds,
      );

  /// INV-0603: Back in the middle of a multi-step flow. P1 · All · Manual
  List<BistAction> INV_0603({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0603 · Back in the middle of a multi-step flow',
        'You are at step 3, with steps 1, 2, 3 filled in',
        '1. Press Back 2. Go forward again',
        'Back goes one step back and does not exit the whole flow; the data entered in the steps is still there',
        seconds,
      );

  /// INV-0604: Back while viewing a web page in the app. P2 · Android, iOS · Manual
  List<BistAction> INV_0604({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0604 · Back while viewing a web page in the app',
        'A web page screen in the app, after visiting a few pages',
        '1. Press the system Back',
        'Back goes through the web pages first and closes the screen only when there are no more pages; the ✕ button closes the screen at once',
        seconds,
      );

  /// INV-0605: Every way of leaving the screen asks when there are unsaved changes. P1 · All · Manual
  List<BistAction> INV_0605({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0605 · Every way of leaving the screen asks when there are unsaved changes',
        'An edit is in progress',
        '1. Leave in turn with the back button, system Back, an edge swipe, switching tabs, tapping a notification, closing the browser tab',
        'Every way asks before discarding, or a draft with all the data is there when the screen is reopened; no way loses data',
        seconds,
      );

  /// INV-0606: Back does not ask when nothing is left unsaved. P2 · All · Manual, Widget
  List<BistAction> INV_0606({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0606 · Back does not ask when nothing is left unsaved',
        'An edit screen',
        '1. Edit, then restore the exact old value, press Back 2. Edit, save, press Back',
        'Both times the app goes back to the previous screen at once, without asking',
        seconds,
      );

  /// INV-0607: Choosing Save when leaving the screen, but saving fails. P1 · All · Manual
  List<BistAction> INV_0607({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INV-0607 · Choosing Save when leaving the screen, but saving fails',
        'An edit is in progress, and the device is offline or the server has an error',
        '1. Press Back 2. Choose Save',
        'The screen stays open, an error is shown, the data is still there; the screen does not close as if the data had been saved',
        seconds,
      );

  // Input and value selection (interaction/input.md)

  /// IIP-0102: Editing in the middle of the text. P1 · All · Manual
  List<BistAction> IIP_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0102 · Editing in the middle of the text',
        'A field that already has text',
        '1. Place the cursor in the middle of the text 2. Type more, delete some',
        'Text is inserted / deleted exactly at the cursor; the cursor does not jump to the end',
        seconds,
      );

  /// IIP-0104: Holding the delete key keeps deleting. P3 · All · Manual
  List<BistAction> IIP_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0104 · Holding the delete key keeps deleting',
        'A field with long text',
        '1. Hold the delete key',
        'The text is deleted continuously, speeding up as is standard for the keyboard; no hang',
        seconds,
      );

  /// IIP-0105: Undo and redo. P3 · All · Manual
  List<BistAction> IIP_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0105 · Undo and redo',
        'Text has been typed / deleted',
        '1. Undo: shake the device (iOS) / press Ctrl+Z (web, physical keyboard) 2. Redo: shake the device again and choose redo (iOS) / press Ctrl+Shift+Z (web, physical keyboard)',
        'Undo and redo work as is standard on the operating system',
        seconds,
      );

  /// IIP-0106: A typed value is kept while it is not saved yet. P1 · All · Manual
  List<BistAction> IIP_0106({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0106 · A typed value is kept while it is not saved yet',
        'Text has been typed in a field',
        '1. Scroll the field off the screen 2. Scroll back',
        'The text is still there',
        seconds,
      );

  /// IIP-0202: Pasting text longer than the limit. P1 · All · Manual
  List<BistAction> IIP_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0202 · Pasting text longer than the limit',
        'A field with a maximum length',
        '1. Paste text longer than the limit',
        'The text is truncated exactly at the limit and a message says it was truncated; no error',
        seconds,
      );

  /// IIP-0203: The character counter updates. P2 · All · Manual
  List<BistAction> IIP_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0203 · The character counter updates',
        'A field with a character counter',
        '1. Type, delete, paste',
        'The counter is correct after each action, including with emoji and text with diacritics',
        seconds,
      );

  /// IIP-0204: The field blocks characters that are not allowed. P1 · All · Manual, Widget
  List<BistAction> IIP_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0204 · The field blocks characters that are not allowed',
        'A field that accepts only numbers / text without diacritics; in the design, characters that are not allowed are blocked',
        '1. Type a character that is not allowed 2. Paste text that contains characters that are not allowed',
        'Characters that are not allowed do not get into the field; the remaining valid text is not lost',
        seconds,
      );

  /// IIP-0205: The field formats the value while typing. P2 · All · Manual
  List<BistAction> IIP_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0205 · The field formats the value while typing',
        'A money, phone number or card number field that adds separators by itself',
        '1. Type 2. Edit in the middle of the text',
        'The separators are correct; the cursor does not jump to the wrong place when editing in the middle',
        seconds,
      );

  /// IIP-0301: New line in a multi-line field. P1 · All · Manual
  List<BistAction> IIP_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0301 · New line in a multi-line field',
        'A multi-line field',
        '1. Type 2. Press Return',
        'A new line starts (nothing is sent), as designed',
        seconds,
      );

  /// IIP-0302: The field grows with its content. P2 · All · Manual
  List<BistAction> IIP_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0302 · The field grows with its content',
        'A multi-line field whose height grows by itself',
        '1. Type many lines',
        'The field gets taller up to its limit, then the text scrolls inside it',
        seconds,
      );

  /// IIP-0303: Web: Enter sends, Shift+Enter starts a new line. P2 · Web · Manual
  List<BistAction> IIP_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0303 · Web: Enter sends, Shift+Enter starts a new line',
        'A message composer on the web',
        '1. Press Enter 2. Press Shift+Enter',
        'As designed',
        seconds,
      );

  /// IIP-0401: Choosing a date with the date picker. P1 · All · Manual, BIST
  List<BistAction> IIP_0401({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0401 · Choosing a date with the date picker',
        'A date field',
        '1. Open the picker 2. Choose a date 3. Confirm',
        'The field shows the chosen date in the correct format',
        seconds,
      );

  /// IIP-0402: Canceling the date picker keeps the old value. P2 · All · Manual
  List<BistAction> IIP_0402({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0402 · Canceling the date picker keeps the old value',
        'A date field that already has a value',
        '1. Open the picker 2. Change the date 3. Cancel',
        'The old value is unchanged',
        seconds,
      );

  /// IIP-0403: Dates that cannot be chosen are locked. P1 · All · Manual
  List<BistAction> IIP_0403({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0403 · Dates that cannot be chosen are locked',
        'A picker with an allowed range (e.g. past dates cannot be chosen)',
        '1. Open the picker 2. Try to choose a date outside the range',
        'Dates outside the range cannot be chosen and clearly look locked',
        seconds,
      );

  /// IIP-0404: Choosing a range from a start date to an end date. P1 · All · Manual
  List<BistAction> IIP_0404({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0404 · Choosing a range from a start date to an end date',
        'A date range field',
        '1. Choose the start date 2. Try to choose an end date before the start date 3. Choose an end date after the start date',
        'An end date before the start date cannot be chosen; a valid range is accepted',
        seconds,
      );

  /// IIP-0405: Choosing a time. P2 · All · Manual
  List<BistAction> IIP_0405({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0405 · Choosing a time',
        'A time field',
        '1. Choose the hour and the minute 2. Confirm',
        'The correct time is shown, in 12 / 24-hour format according to the settings',
        seconds,
      );

  /// IIP-0406: Typing a date by hand (if allowed). P2 · All · Manual
  List<BistAction> IIP_0406({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0406 · Typing a date by hand (if allowed)',
        'A date field that allows typing',
        '1. Type a date in the correct format 2. Type one in the wrong format',
        'The correct format is accepted; the wrong format is reported as invalid',
        seconds,
      );

  /// IIP-0502: The drop-down list opens in the right place and does not overflow the screen. P2 · All · Manual
  List<BistAction> IIP_0502({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0502 · The drop-down list opens in the right place and does not overflow the screen',
        'A select near the bottom / edge of the screen',
        '1. Open the list',
        'The whole list is inside the screen and can be scrolled if it is long',
        seconds,
      );

  /// IIP-0503: Searching in a drop-down list. P2 · All · Manual
  List<BistAction> IIP_0503({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0503 · Searching in a drop-down list',
        'A drop-down list with a search field',
        '1. Type a search term',
        'The list is filtered correctly; searching with / without diacritics works as designed',
        seconds,
      );

  /// IIP-0504: Selecting several values. P2 · All · Manual
  List<BistAction> IIP_0504({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0504 · Selecting several values',
        'A select that allows several values',
        '1. Select a few values 2. Deselect one',
        'The field shows exactly the values that are selected; deselecting works correctly',
        seconds,
      );

  /// IIP-0505: Clearing the choice leaves the field empty (if allowed). P3 · All · Manual
  List<BistAction> IIP_0505({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0505 · Clearing the choice leaves the field empty (if allowed)',
        'An optional select that already has a value',
        '1. Clear the choice',
        'The field goes back to empty / "All", as designed',
        seconds,
      );

  /// IIP-0506: A long drop-down list can be scrolled. P1 · All · Manual
  List<BistAction> IIP_0506({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0506 · A long drop-down list can be scrolled',
        'A list with many values',
        '1. Open it 2. Scroll by swiping, with the scroll wheel, with the arrow keys',
        'Every value can be reached by scrolling',
        seconds,
      );

  /// IIP-0507: A multi-select list does not close after each choice. P1 · All · Manual, Widget
  List<BistAction> IIP_0507({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0507 · A multi-select list does not close after each choice',
        'A select that allows several values',
        '1. Open it 2. Select 3 values one after another',
        'The list stays open and keeps its scroll position; all 3 values are selected',
        seconds,
      );

  /// IIP-0603: Dragging a switch. P3 · Android, iOS · Manual
  List<BistAction> IIP_0603({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0603 · Dragging a switch',
        'A switch that supports dragging',
        '1. Drag the thumb to the other side',
        'The state changes on release, as is standard on the operating system',
        seconds,
      );

  /// IIP-0604: Dragging a slider. P2 · All · Manual
  List<BistAction> IIP_0604({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0604 · Dragging a slider',
        'A slider',
        '1. Drag the thumb 2. Tap a point on the track',
        'The value changes to match the position; the thumb stops on the steps (if any); the value is shown (as designed)',
        seconds,
      );

  /// IIP-0606: Changing a value with a screen reader or the keyboard. P2 · All · Real device
  List<BistAction> IIP_0606({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0606 · Changing a value with a screen reader or the keyboard',
        'VoiceOver / TalkBack is on, or web',
        '1. Change a switch and a slider with screen reader gestures / the arrow keys',
        'They can be changed; the screen reader reads the new value',
        seconds,
      );

  /// IIP-0701: Autofill of the account and password. P1 · All · Real device
  List<BistAction> IIP_0701({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0701 · Autofill of the account and password',
        'The password manager of the operating system / browser has a saved account',
        '1. Tap the account field 2. Choose the autofill suggestion',
        'Both fields are filled in correctly; signing in works',
        seconds,
      );

  /// IIP-0702: Saving the password after signing in. P3 · All · Manual
  List<BistAction> IIP_0702({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0702 · Saving the password after signing in',
        'The first sign-in with a new account',
        '1. Sign in',
        'The operating system / browser asks whether to save the password (as designed)',
        seconds,
      );

  /// IIP-0703: Autofill of an OTP code. P2 · Android, iOS · Real device
  List<BistAction> IIP_0703({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0703 · Autofill of an OTP code',
        'The OTP arrives by SMS / email',
        '1. Open the OTP field',
        'The code is suggested / filled in from the correct channel, at the right time; it is not filled into another field',
        seconds,
      );

  /// IIP-0704: Suggestions while typing (autocomplete). P2 · All · Manual
  List<BistAction> IIP_0704({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0704 · Suggestions while typing (autocomplete)',
        'A field with suggestions (address, name, tag)',
        '1. Type a few letters 2. Choose a suggestion',
        'The suggestions match the typed text; the chosen one is filled in correctly; typing fast does not show old suggestions',
        seconds,
      );

  /// IIP-0801: A read-only field cannot be edited. P1 · All · Manual, Widget
  List<BistAction> IIP_0801({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0801 · A read-only field cannot be edited',
        'A read-only field',
        '1. Tap it, try to type, try to paste',
        'It cannot be edited; the text can be selected / copied if the design allows it',
        seconds,
      );

  /// IIP-0803: Hiding / showing the password. P1 · All · Manual, Widget
  List<BistAction> IIP_0803({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0803 · Hiding / showing the password',
        'A password field with an eye button',
        '1. Type 2. Tap show 3. Tap hide',
        'The characters are hidden by default; showing / hiding works correctly; the cursor does not disappear',
        seconds,
      );

  /// IIP-0804: Field with a default value, field with a placeholder. P2 · All · Manual
  List<BistAction> IIP_0804({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0804 · Field with a default value, field with a placeholder',
        'One field with a default value, one empty field with a placeholder',
        '1. Open the screen and look at the field with the default value 2. Type in the empty field 3. Delete everything',
        'The default value is correct and can be edited; the placeholder disappears when typing and comes back when everything is deleted',
        seconds,
      );

  /// IIP-0805: Fields are locked while the form is being submitted. P2 · All · Manual
  List<BistAction> IIP_0805({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IIP-0805 · Fields are locked while the form is being submitted',
        'A form being submitted',
        '1. Tap the submit button 2. Try to type during submission',
        'The fields are locked during submission; the submitted data is exactly what was there when the button was tapped',
        seconds,
      );

  // Selecting, copying and pasting text (interaction/select_copy.md)

  /// ICP-0101: Selecting text in a text field. P1 · All · Manual
  List<BistAction> ICP_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ICP-0101 · Selecting text in a text field',
        'A field with text',
        '1. Long-press / double-tap a word 2. Drag the handles',
        'The selection is correct, and the handles can be dragged; the text selection menu appears',
        seconds,
      );

  /// ICP-0102: Selecting all the text in a field. P2 · All · Manual
  List<BistAction> ICP_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ICP-0102 · Selecting all the text in a field',
        'A field with long text',
        '1. Choose "Select all" / press Ctrl+A',
        'All the text in the field is selected (not the whole page)',
        seconds,
      );

  /// ICP-0103: Selecting text in read-only content. P2 · All · Manual
  List<BistAction> ICP_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ICP-0103 · Selecting text in read-only content',
        'The content of a post or message that allows selection',
        '1. Long-press',
        'The text can be selected (as designed); content that does not allow selection is not highlighted',
        seconds,
      );

  /// ICP-0104: The text selection menu is not covered and is in the right place. P2 · All · Manual
  List<BistAction> ICP_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ICP-0104 · The text selection menu is not covered and is in the right place',
        'Text is being selected near the edge / near the keyboard',
        '1. Select text at the top of the screen, at the bottom, and close to the left and right edges',
        'The whole menu is visible; it is not covered and does not cover the selected text',
        seconds,
      );

  /// ICP-0105: Tapping outside clears the selection. P3 · All · Manual
  List<BistAction> ICP_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ICP-0105 · Tapping outside clears the selection',
        'Text is selected and the copy menu is showing',
        '1. Tap somewhere else',
        'The selection and the menu disappear; the text does not change',
        seconds,
      );

  /// ICP-0201: Copying text, then pasting it. P1 · All · Manual
  List<BistAction> ICP_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ICP-0201 · Copying text, then pasting it',
        'Text to copy, another field to paste into',
        '1. Copy 2. Paste into another field / another app',
        'The pasted text is correct and complete, with the correct Vietnamese diacritics',
        seconds,
      );

  /// ICP-0202: Cutting text. P2 · All · Manual
  List<BistAction> ICP_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ICP-0202 · Cutting text',
        'A field with text',
        '1. Select 2. Cut 3. Paste somewhere else',
        'The text is gone from the old field and appears in the new place',
        seconds,
      );

  /// ICP-0203: Pasting replaces the selection. P2 · All · Manual
  List<BistAction> ICP_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ICP-0203 · Pasting replaces the selection',
        'A field with text, part of it selected',
        '1. Paste',
        'The selection is replaced by the pasted text',
        seconds,
      );

  /// ICP-0204: The app's "Copy" button. P1 · All · Manual
  List<BistAction> ICP_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ICP-0204 · The app\'s "Copy" button',
        'A copy button (code, link, account number)',
        '1. Tap it 2. Paste somewhere else',
        'The correct value is copied; a "Copied" message appears',
        seconds,
      );

  /// ICP-0205: iOS asks for permission to paste. P3 · iOS · Real device
  List<BistAction> ICP_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ICP-0205 · iOS asks for permission to paste',
        'iOS 16+, an app that reads the clipboard',
        '1. Paste with the app\'s button',
        'The system dialog that asks to allow pasting appears; if it is denied, there is no error',
        seconds,
      );

  /// ICP-0301: Pasting formatted text. P2 · All · Manual
  List<BistAction> ICP_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ICP-0301 · Pasting formatted text',
        'An editor field that supports formatting; text with bold, italic, links and color copied from the web / Word',
        '1. Paste it into the field',
        'The formatting that the field supports is kept (bold, italic, links) and unsupported formatting is dropped; no strange characters appear',
        seconds,
      );

  /// ICP-0303: Pasting several lines into a single-line field. P2 · All · Manual
  List<BistAction> ICP_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ICP-0303 · Pasting several lines into a single-line field',
        'Text with several lines has been copied',
        '1. Paste it into a single-line field',
        'The line breaks are dropped / replaced with spaces, as designed',
        seconds,
      );

  /// ICP-0304: Pasting an image or file. P2 · All · Manual
  List<BistAction> ICP_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ICP-0304 · Pasting an image or file',
        'The clipboard has an image',
        '1. Paste it into the message / post composer',
        'The image is accepted as an attachment (if supported), or nothing happens; no error',
        seconds,
      );

  /// ICP-0305: Pasting an OTP code. P2 · All · Manual
  List<BistAction> ICP_0305({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ICP-0305 · Pasting an OTP code',
        'An OTP code has been copied',
        '1. Paste it into an OTP input made of several fields',
        'The code fills all the fields',
        seconds,
      );

  /// ICP-0306: Pasting formatted text into a plain text field. P2 · All · Manual
  List<BistAction> ICP_0306({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ICP-0306 · Pasting formatted text into a plain text field',
        'A plain text field with no formatting support; text with bold, italic, links and color copied from the web / Word',
        '1. Paste it into the field',
        'Only the plain text is accepted, without formatting; no strange characters appear',
        seconds,
      );

  /// ICP-0401: Text in a password field cannot be copied. P1 · All · Manual
  List<BistAction> ICP_0401({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ICP-0401 · Text in a password field cannot be copied',
        'A password field with text',
        '1. Try to select and copy',
        'It cannot be copied',
        seconds,
      );

  /// ICP-0402: Copying sensitive content is blocked as designed. P2 · All · Manual
  List<BistAction> ICP_0402({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ICP-0402 · Copying sensitive content is blocked as designed',
        'A screen with a recovery key or secret code',
        '1. Try to copy',
        'As designed (blocked, or copying is allowed with a warning and the clipboard is cleared after a while); if the project has not recorded its choice, the result is "not tested"',
        seconds,
      );

  // Hardware buttons and physical keyboard (interaction/hardware_key.md)

  /// IHW-0102: Back while playing in full screen. P2 · Android · Manual
  List<BistAction> IHW_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IHW-0102 · Back while playing in full screen',
        'A full-screen video',
        '1. Press Back',
        'It leaves full screen first; the screen itself does not close',
        seconds,
      );

  /// IHW-0103: Back while a task is running. P1 · Android · Manual
  List<BistAction> IHW_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IHW-0103 · Back while a task is running',
        'An upload / audio recording is in progress',
        '1. Press Back',
        'The app asks / continues in the background / cancels, as designed; no data is lost silently',
        seconds,
      );

  /// IHW-0201: The volume buttons adjust the correct stream. P2 · Android, iOS · Real device
  List<BistAction> IHW_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IHW-0201 · The volume buttons adjust the correct stream',
        'Audio / a video is playing / a call is in progress',
        '1. Press volume up / down',
        'The volume of the stream that is playing changes (media / call)',
        seconds,
      );

  /// IHW-0202: The volume buttons take a photo (if designed). P3 · Android, iOS · Real device
  List<BistAction> IHW_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IHW-0202 · The volume buttons take a photo (if designed)',
        'The app\'s camera screen',
        '1. Press a volume button',
        'A photo is taken, as designed',
        seconds,
      );

  /// IHW-0203: Pressing the power button in the middle of an action. P2 · Android, iOS · Real device
  List<BistAction> IHW_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IHW-0203 · Pressing the power button in the middle of an action',
        'Entering data, playing media or in a call',
        '1. Press the power button to lock the device 2. Unlock it',
        'As in RLC (lifecycle); the call is not cut off',
        seconds,
      );

  /// IHW-0302: Enter / Space activates the focused element. P1 · All · Manual
  List<BistAction> IHW_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IHW-0302 · Enter / Space activates the focused element',
        'An element has focus',
        '1. Press Enter / Space',
        'It is activated as if it were tapped',
        seconds,
      );

  /// IHW-0304: Arrow keys in lists, selects and sliders. P2 · All · Manual
  List<BistAction> IHW_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IHW-0304 · Arrow keys in lists, selects and sliders',
        'The component has focus',
        '1. Press the arrow keys',
        'The position / value changes correctly',
        seconds,
      );

  /// IHW-0305: Keyboard shortcuts. P3 · Web · Manual
  List<BistAction> IHW_0305({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IHW-0305 · Keyboard shortcuts',
        'An app with keyboard shortcuts (Ctrl+Enter to send, / to search)',
        '1. Use the shortcuts',
        'They work correctly; they do not conflict with the shortcuts of the browser / operating system',
        seconds,
      );

  /// IHW-0306: Typing with a physical keyboard on a tablet. P2 · Android, iOS · Real device
  List<BistAction> IHW_0306({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IHW-0306 · Typing with a physical keyboard on a tablet',
        'An iPad / Android tablet connected to a keyboard',
        '1. Type, delete, press Enter',
        'The typed text is correct; Enter works as designed (send / new line)',
        seconds,
      );

  // System gestures (interaction/system_gesture.md)

  /// ISG-0101: Swiping from the left edge goes back (iOS). P1 · iOS · Real device
  List<BistAction> ISG_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISG-0101 · Swiping from the left edge goes back (iOS)',
        'A child screen on iOS',
        '1. Swipe from the left edge',
        'It goes back to the previous screen, following the finger; if the swipe is canceled halfway, it stays on the current screen',
        seconds,
      );

  /// ISG-0103: A screen that deliberately blocks the swipe back. P2 · Android, iOS · Real device
  List<BistAction> ISG_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISG-0103 · A screen that deliberately blocks the swipe back',
        'A screen designed not to allow the swipe (recording audio, drawing)',
        '1. Swipe from the edge',
        'It does not go back; there is still a clear way out (a button)',
        seconds,
      );

  /// ISG-0104: An app swipe area close to the edge does not take over the gesture. P1 · Android, iOS · Real device
  List<BistAction> ISG_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISG-0104 · An app swipe area close to the edge does not take over the gesture',
        'A screen with a row that swipes sideways / a map close to the edge',
        '1. Swipe from the edge',
        'The system gesture wins, except on screens that block it on purpose',
        seconds,
      );

  /// ISG-0201: Swiping up from the bottom goes to the home screen. P1 · Android, iOS · Real device
  List<BistAction> ISG_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISG-0201 · Swiping up from the bottom goes to the home screen',
        'The app is open',
        '1. Swipe up from the bottom',
        'It goes to the device\'s home screen; the app\'s buttons / bottom bar are not activated',
        seconds,
      );

  /// ISG-0202: Swiping sideways at the bottom switches apps. P2 · Android, iOS · Real device
  List<BistAction> ISG_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISG-0202 · Swiping sideways at the bottom switches apps',
        'The app is open',
        '1. Swipe sideways on the bar at the bottom edge',
        'It switches to the previous app; when you come back, the app is in the correct state',
        seconds,
      );

  /// ISG-0203: The app's bottom bar does not overlap the home indicator. P1 · iOS · Real device
  List<BistAction> ISG_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISG-0203 · The app\'s bottom bar does not overlap the home indicator',
        'A device with a home indicator',
        '1. Tap a button close to the bottom',
        'The button is inside the safe area; tapping it does not trigger a system gesture',
        seconds,
      );

  /// ISG-0301: Pulling down the notification center, then closing it. P2 · Android, iOS · Real device
  List<BistAction> ISG_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISG-0301 · Pulling down the notification center, then closing it',
        'The app is open',
        '1. Pull down from the top 2. Close it',
        'The app\'s state does not change strangely; anything that was playing keeps playing',
        seconds,
      );

  /// ISG-0302: Pulling down from the top does not activate a header button. P3 · Android, iOS · Real device
  List<BistAction> ISG_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISG-0302 · Pulling down from the top does not activate a header button',
        'A button close to the top of the screen',
        '1. Pull down from the top',
        'Only the notification center opens; the button is not activated',
        seconds,
      );

  /// ISG-0303: In full screen (video, image), system gestures need two swipes. P3 · Android, iOS · Real device
  List<BistAction> ISG_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ISG-0303 · In full screen (video, image), system gestures need two swipes',
        'Full-screen mode that hides the system bars',
        '1. Swipe from the bottom / top',
        'As designed: the bars appear first, and only another swipe performs the gesture',
        seconds,
      );

  // Native OS UI (interaction/native_ui.md)

  /// INU-0101: Choosing one photo. P0 · All · Real device
  List<BistAction> INU_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INU-0101 · Choosing one photo',
        'A button that opens the photo picker',
        '1. Open the picker 2. Choose a photo and confirm',
        'The correct photo is added to the app, in the correct orientation',
        seconds,
      );

  /// INU-0102: Canceling the photo picker. P1 · All · Real device
  List<BistAction> INU_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INU-0102 · Canceling the photo picker',
        'A button that opens the photo picker',
        '1. Open the picker 2. Cancel',
        'Back in the app, nothing has changed, no error',
        seconds,
      );

  /// INU-0104: A photo on iCloud / Google Photos that is not downloaded yet. P2 · Android, iOS · Real device
  List<BistAction> INU_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INU-0104 · A photo on iCloud / Google Photos that is not downloaded yet',
        'A photo that is only in the cloud',
        '1. Choose that photo',
        'Download progress is shown; when done, the photo is added to the app; if it fails, a message says so',
        seconds,
      );

  /// INU-0105: Photo permission for selected photos only. P2 · Android, iOS · Real device
  List<BistAction> INU_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INU-0105 · Photo permission for selected photos only',
        'iOS 14+ / Android 14+, access to only some photos is granted',
        '1. Open the app\'s picker',
        'Only the granted photos are shown; there is a way to choose more photos',
        seconds,
      );

  /// INU-0106: Choosing a long video or an animated image. P2 · All · Real device
  List<BistAction> INU_0106({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INU-0106 · Choosing a long video or an animated image',
        'The photo library has a long video, a Live Photo and a GIF',
        '1. Choose them',
        'They are handled correctly (trimmed, a message about the limit, a still image used), no hang',
        seconds,
      );

  /// INU-0201: Taking a photo and using it. P1 · Android, iOS · Real device
  List<BistAction> INU_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INU-0201 · Taking a photo and using it',
        'A camera button',
        '1. Open the camera 2. Take a photo 3. Use the photo',
        'The photo is added to the app in the correct orientation',
        seconds,
      );

  /// INU-0202: Retaking a photo, canceling. P2 · Android, iOS · Real device
  List<BistAction> INU_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INU-0202 · Retaking a photo, canceling',
        'A camera button',
        '1. Take a photo 2. Retake it 3. Cancel',
        'Back in the app with no photo, no error',
        seconds,
      );

  /// INU-0203: Recording a video and using it. P1 · Android, iOS · Real device
  List<BistAction> INU_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INU-0203 · Recording a video and using it',
        'A camera that records video',
        '1. Record 2. Tap the button that uses the video (OK / Use Video)',
        'The video is added to the app; no crash',
        seconds,
      );

  /// INU-0204: The device has no camera / the permission is denied. P1 · All · Manual
  List<BistAction> INU_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INU-0204 · The device has no camera / the permission is denied',
        'An emulator or simulator without a camera / the permission is denied',
        '1. Tap the camera button',
        'A clear message, with a button that opens Settings; no crash',
        seconds,
      );

  /// INU-0301: Choosing a file from the device / the cloud. P1 · All · Real device
  List<BistAction> INU_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INU-0301 · Choosing a file from the device / the cloud',
        'A button that attaches a file',
        '1. Open the file picker 2. Choose a file from the device storage, Drive, iCloud',
        'The file is added to the app with the correct name and the correct size',
        seconds,
      );

  /// INU-0302: Filtering by file type. P2 · All · Manual
  List<BistAction> INU_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INU-0302 · Filtering by file type',
        'The app accepts only some file types',
        '1. Open the picker',
        'Only the allowed file types can be chosen in the picker',
        seconds,
      );

  /// INU-0303: The file picker on the web. P1 · Web · Manual
  List<BistAction> INU_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INU-0303 · The file picker on the web',
        'Web',
        '1. Click the attach button 2. Choose / cancel',
        'The file is added to the app with the correct name and size, and only allowed types can be chosen; canceling causes no error',
        seconds,
      );

  /// INU-0401: The system share sheet. P1 · All · Real device
  List<BistAction> INU_0401({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INU-0401 · The system share sheet',
        'A share button',
        '1. Open the share sheet 2. Choose the app that receives the content 3. Another time, cancel',
        'The shared content is correct; canceling returns to the app normally',
        seconds,
      );

  /// INU-0402: Opening a link in the in-app browser. P2 · Android, iOS · Real device
  List<BistAction> INU_0402({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INU-0402 · Opening a link in the in-app browser',
        'An external link',
        '1. Open it 2. Close the browser',
        'The page is shown; closing returns to the correct screen',
        seconds,
      );

  /// INU-0403: Opening another app (maps, phone, email). P2 · Android, iOS · Real device
  List<BistAction> INU_0403({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INU-0403 · Opening another app (maps, phone, email)',
        'A button for directions, calling or sending an email',
        '1. Tap it',
        'The correct app opens with the correct data; if the device does not have the app, a message says so / a web page opens',
        seconds,
      );

  /// INU-0404: Opening the app's page in Settings. P2 · Android, iOS · Real device
  List<BistAction> INU_0404({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INU-0404 · Opening the app\'s page in Settings',
        'An "Open Settings" button (to grant a permission)',
        '1. Tap it 2. Change the permission 3. Come back',
        'The correct Settings page of the app opens; after coming back, the app gets the new permission',
        seconds,
      );

  /// INU-0501: The keyboard is not stuck after returning. P0 · iOS 26+ · Real device
  List<BistAction> INU_0501({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INU-0501 · The keyboard is not stuck after returning',
        'You are typing in a field when native UI opens',
        '1. Open any native UI 2. Return',
        'The keyboard is never open with no field focused (details in IKB-0901–IKB-0907)',
        seconds,
      );

  /// INU-0502: The data being entered is still there after returning. P1 · All · Real device
  List<BistAction> INU_0502({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INU-0502 · The data being entered is still there after returning',
        'You are in the middle of writing something',
        '1. Open native UI 2. Return',
        'All the text and photos already added are still there',
        seconds,
      );

  /// INU-0503: The operating system kills the app while native UI is open. P2 · Android · Real device
  List<BistAction> INU_0503({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'INU-0503 · The operating system kills the app while native UI is open',
        'A device with little memory, the camera stays open for a long time',
        '1. Open the camera, leave it open for a long time / take a photo 2. Return',
        'The app restores the correct screen and gets the photo or shows a message; the data being written is not lost',
        seconds,
      );

  // Rapid, repeated and overlapping actions (interaction/rapid_repeat.md)

  /// IRP-0101: Tapping Save / Send many times quickly. P0 · All · Manual, Widget
  List<BistAction> IRP_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IRP-0101 · Tapping Save / Send many times quickly',
        'A valid form',
        '1. Tap Save / Send 3–5 times in a row, very quickly',
        'Only one request and one record are created; there is one result message',
        seconds,
      );

  /// IRP-0102: Tapping twice on a button that opens a screen. P1 · All · Manual, Widget
  List<BistAction> IRP_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IRP-0102 · Tapping twice on a button that opens a screen',
        'A button / item that opens another screen',
        '1. Quickly tap twice',
        'Only one screen opens; pressing Back once returns to the previous screen',
        seconds,
      );

  /// IRP-0103: Tapping twice on a button that opens a dialog. P1 · All · Manual
  List<BistAction> IRP_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IRP-0103 · Tapping twice on a button that opens a dialog',
        'A button that opens a dialog / sheet',
        '1. Quickly tap twice',
        'Only one dialog / sheet opens',
        seconds,
      );

  /// IRP-0104: Tapping a like / follow button repeatedly. P1 · All · Manual
  List<BistAction> IRP_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IRP-0104 · Tapping a like / follow button repeatedly',
        'A button that changes a state and calls the server',
        '1. Quickly tap 5 times',
        'The final state on the screen matches the server after a reload; the count is correct',
        seconds,
      );

  /// IRP-0105: Tapping many times on a payment / an action that costs money. P0 · All · Manual
  List<BistAction> IRP_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IRP-0105 · Tapping many times on a payment / an action that costs money',
        'A button to pay, send an SMS or buy',
        '1. Quickly tap many times',
        'Only one transaction is made',
        seconds,
      );

  /// IRP-0106: Buttons meant for repeated tapping register every tap. P1 · All · Manual, Widget
  List<BistAction> IRP_0106({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IRP-0106 · Buttons meant for repeated tapping register every tap',
        'A button to increase or decrease a quantity, a counter, a 10-second seek, a backspace',
        '1. Tap 10 times very quickly',
        'The value changes by exactly 10 steps; no tap is dropped by the protection against repeated taps',
        seconds,
      );

  /// IRP-0107: The button can be used again after an error. P1 · All · Manual, Widget
  List<BistAction> IRP_0107({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IRP-0107 · The button can be used again after an error',
        'A button that is locked while processing; the server fails or the connection is lost',
        '1. Tap, wait for the error 2. Once back online, tap again',
        'The button unlocks after the error; the next tap runs and succeeds',
        seconds,
      );

  /// IRP-0108: Tapping the back button many times quickly. P1 · Android, iOS · Manual, Widget
  List<BistAction> IRP_0108({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IRP-0108 · Tapping the back button many times quickly',
        'On a child screen directly above the root screen',
        '1. Tap the on-screen back button 3 times very quickly',
        'It stops at the root screen; no black or white screen appears',
        seconds,
      );

  /// IRP-0201: Tapping two different navigation buttons one right after the other. P2 · All · Manual
  List<BistAction> IRP_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IRP-0201 · Tapping two different navigation buttons one right after the other',
        'A screen with two buttons that open two different screens',
        '1. Tap button A, then button B, very quickly',
        'Only one screen opens (usually the first one); two screens are not stacked',
        seconds,
      );

  /// IRP-0202: Tapping Save, then Back right away. P1 · All · Manual
  List<BistAction> IRP_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IRP-0202 · Tapping Save, then Back right away',
        'A form that is being edited',
        '1. Tap Save 2. Tap Back right away',
        'The data is saved once, and the new data is still there when the form is reopened; if saving fails, there is a message',
        seconds,
      );

  /// IRP-0203: Tapping Save and Delete at almost the same time. P3 · All · Manual
  List<BistAction> IRP_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IRP-0203 · Tapping Save and Delete at almost the same time',
        'A record with both Save and Delete',
        '1. Tap Save 2. Tap Delete right away',
        'Only one of the two actions is carried out; the result is consistent',
        seconds,
      );

  /// IRP-0204: The same task started in two ways at almost the same time. P2 · All · Manual
  List<BistAction> IRP_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IRP-0204 · The same task started in two ways at almost the same time',
        'A form that can be sent with both a button and the Enter key',
        '1. Press Enter, then tap the Send button right away',
        'It is sent only once',
        seconds,
      );

  /// IRP-0301: The button is blocked while processing. P1 · All · Manual, Widget
  List<BistAction> IRP_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IRP-0301 · The button is blocked while processing',
        'An action that calls the server and takes a few seconds',
        '1. Tap 2. Watch the button while waiting',
        'The button changes to a processing / disabled state; more taps have no effect',
        seconds,
      );

  /// IRP-0302: Changing filters repeatedly while loading. P1 · All · Manual
  List<BistAction> IRP_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IRP-0302 · Changing filters repeatedly while loading',
        'A list with filters',
        '1. Switch to filter A, then B, then C, very quickly',
        'The final results are those of filter C; mixed results are not shown',
        seconds,
      );

  /// IRP-0303: Typing quickly in search. P1 · All · Manual
  List<BistAction> IRP_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IRP-0303 · Typing quickly in search',
        'A search field that searches as each letter is typed',
        '1. Quickly type a long word',
        'The final results match the final word; they do not jump back to old results',
        seconds,
      );

  /// IRP-0304: Switching tabs repeatedly while they are loading. P2 · All · Manual
  List<BistAction> IRP_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IRP-0304 · Switching tabs repeatedly while they are loading',
        'Tabs that each load their own data',
        '1. Tap back and forth between the tabs very quickly',
        'Each tab shows its own correct data; no error',
        seconds,
      );

  /// IRP-0305: Closing the screen before a server call has finished. P1 · All · Manual, Widget
  List<BistAction> IRP_0305({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IRP-0305 · Closing the screen before a server call has finished',
        'An action has been started and is still waiting for the server',
        '1. Go back right away',
        'No error when the result arrives later; the result message (if any) does not appear on the wrong screen',
        seconds,
      );

  /// IRP-0401: Turning a switch on / off repeatedly. P2 · All · Manual
  List<BistAction> IRP_0401({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IRP-0401 · Turning a switch on / off repeatedly',
        'A switch that saves to the server',
        '1. Tap it quickly 5 times',
        'The state saved on the server is the one shown after the last tap',
        seconds,
      );

  /// IRP-0402: Tapping play / pause repeatedly. P1 · All · Manual
  List<BistAction> IRP_0402({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IRP-0402 · Tapping play / pause repeatedly',
        'An audio / video player',
        '1. Quickly tap play / pause many times',
        'The final state is correct; two streams do not play on top of each other',
        seconds,
      );

  /// IRP-0403: Opening / closing a menu or sheet repeatedly. P2 · All · Manual
  List<BistAction> IRP_0403({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IRP-0403 · Opening / closing a menu or sheet repeatedly',
        'A button that opens a menu / sheet',
        '1. Quickly open and close it many times',
        'The overlay does not get stuck; no faded sheet is left on the screen',
        seconds,
      );

  // Pointer: mouse, trackpad, scroll wheel, hover (interaction/pointer.md)

  /// IPT-0101: The scroll wheel scrolls the area under the pointer. P1 · Web · Manual
  List<BistAction> IPT_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IPT-0101 · The scroll wheel scrolls the area under the pointer',
        'A screen with several scrollable areas',
        '1. Put the pointer over each area 2. Turn the wheel',
        'Only the area under the pointer scrolls',
        seconds,
      );

  /// IPT-0102: Scrolling is correct when the screen is zoomed in. P1 · Web · Manual
  List<BistAction> IPT_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IPT-0102 · Scrolling is correct when the screen is zoomed in',
        'Windows scaled to 125% / a Retina display / the browser zoomed in',
        '1. Turn the wheel over the areas',
        'Only the area under the pointer scrolls at every zoom level; the scrolling does not shift to the area next to it',
        seconds,
      );

  /// IPT-0103: Horizontal scrolling with Shift + scroll wheel and with two fingers on the trackpad. P1 · Web · Manual
  List<BistAction> IPT_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IPT-0103 · Horizontal scrolling with Shift + scroll wheel and with two fingers on the trackpad',
        'A horizontal list',
        '1. Shift + scroll wheel 2. Swipe sideways with two fingers on the trackpad',
        'The horizontal list scrolls',
        seconds,
      );

  /// IPT-0104: The scroll wheel in a drop-down list or small panel. P1 · Web · Manual
  List<BistAction> IPT_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IPT-0104 · The scroll wheel in a drop-down list or small panel',
        'A date select, an emoji panel',
        '1. Turn the wheel inside the list',
        'The list can be scrolled',
        seconds,
      );

  /// IPT-0105: Rolling the wheel when a child list cannot scroll any further. P2 · Web · Manual
  List<BistAction> IPT_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IPT-0105 · Rolling the wheel when a child list cannot scroll any further',
        'The child list is already at its end',
        '1. Keep turning the wheel',
        'As designed (whether or not the parent page scrolls along); if the project has not recorded its choice, the result is "not tested"',
        seconds,
      );

  /// IPT-0201: Dragging a list or row of images with the mouse. P2 · Web · Manual
  List<BistAction> IPT_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IPT-0201 · Dragging a list or row of images with the mouse',
        'A horizontal list, a row of images',
        '1. Hold the mouse button and drag',
        'It scrolls with the drag; if it cannot be dragged, there must be arrow buttons or a scrollbar',
        seconds,
      );

  /// IPT-0203: Dragging to select text with the mouse. P3 · Web · Manual
  List<BistAction> IPT_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IPT-0203 · Dragging to select text with the mouse',
        'Text content',
        '1. Drag to select',
        'The correct text is selected (as designed); the page is not dragged',
        seconds,
      );

  /// IPT-0302: Hand pointer over clickable elements. P3 · Web · Manual
  List<BistAction> IPT_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IPT-0302 · Hand pointer over clickable elements',
        'Web / a device with a mouse, a clickable element',
        '1. Move the pointer over it',
        'The pointer changes to a hand; over a text field it is a text cursor',
        seconds,
      );

  /// IPT-0303: Tooltip on hover. P2 · Web · Manual
  List<BistAction> IPT_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IPT-0303 · Tooltip on hover',
        'An icon with a tooltip',
        '1. Hover 2. Move away',
        'The tooltip appears after a moment, hides when the pointer leaves, and does not cover the button you need to click',
        seconds,
      );

  /// IPT-0304: Content shown only on hover can be reached another way on touch screens. P2 · All · Manual
  List<BistAction> IPT_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IPT-0304 · Content shown only on hover can be reached another way on touch screens',
        'A button that appears only on hover (an edit button on a row)',
        '1. Use it on a touch device',
        'That button can still be reached (tap, long press)',
        seconds,
      );

  /// IPT-0306: iPad / Android with a mouse or trackpad. P3 · Android, iOS · Real device
  List<BistAction> IPT_0306({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'IPT-0306 · iPad / Android with a mouse or trackpad',
        'A tablet connected to a mouse',
        '1. Click, scroll, hover',
        'Works the same as on the web',
        seconds,
      );

  // Layout, alignment, safe area (ui/layout.md)

  /// ULY-0101: The layout is the same as in the design. P1 · All · Manual
  List<BistAction> ULY_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULY-0101 · The layout is the same as in the design',
        'The design is available',
        '1. Compare the position, order and alignment of the components',
        'As designed',
        seconds,
      );

  /// ULY-0102: Components in the same row are aligned. P2 · All · Manual
  List<BistAction> ULY_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULY-0102 · Components in the same row are aligned',
        'A row with several components (icon, text, button)',
        '1. Look at the vertical and horizontal alignment',
        'Aligned as designed (centered / on the text baseline)',
        seconds,
      );

  /// ULY-0103: The layout is consistent across screens of the same kind. P2 · All · Manual
  List<BistAction> ULY_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULY-0103 · The layout is consistent across screens of the same kind',
        'Several list / detail screens',
        '1. Compare them',
        'The title and the primary button are in the same position, and the margins are the same',
        seconds,
      );

  /// ULY-0104: The layout does not jump when loading finishes. P2 · All · Manual
  List<BistAction> ULY_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULY-0104 · The layout does not jump when loading finishes',
        'A screen that loads data / images / fonts',
        '1. Open the screen on a slow network',
        'Components do not suddenly change position',
        seconds,
      );

  /// ULY-0201: Nothing is covered by the notch, Dynamic Island or punch-hole camera. P1 · Android, iOS · Real device
  List<BistAction> ULY_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULY-0201 · Nothing is covered by the notch, Dynamic Island or punch-hole camera',
        'A device with a notch / Dynamic Island / punch-hole camera',
        '1. Look at the top of the screen in portrait and in landscape',
        'Content and buttons are inside the safe area',
        seconds,
      );

  /// ULY-0202: Nothing is covered by the home indicator or the navigation bar. P1 · Android, iOS · Real device
  List<BistAction> ULY_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULY-0202 · Nothing is covered by the home indicator or the navigation bar',
        'A device with a home indicator / navigation bar',
        '1. Look at the bottom of the screen, scroll to the end',
        'The last button and the bottom bar are not covered',
        seconds,
      );

  /// ULY-0203: Edge-to-edge display is correct (Android 15+). P1 · Android 15+ · Real device
  List<BistAction> ULY_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULY-0203 · Edge-to-edge display is correct (Android 15+)',
        'Android 15+',
        '1. Look at the screens',
        'The background extends edge to edge; no content is under the status / navigation bar',
        seconds,
      );

  /// ULY-0204: The status bar color fits the background. P2 · Android, iOS · Manual
  List<BistAction> ULY_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULY-0204 · The status bar color fits the background',
        'A screen with a light / dark / image background',
        '1. Look at the status bar icons',
        'The icons are readable (light on a dark background, dark on a light background)',
        seconds,
      );

  /// ULY-0301: Components do not overlap. P1 · All · Manual
  List<BistAction> ULY_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester('ULY-0301 · Components do not overlap', 'Long data, enlarged text', '1. Use the longest data 2. Look at the screens', 'No overlap', seconds);

  /// ULY-0302: Floating buttons do not cover information. P1 · All · Manual
  List<BistAction> ULY_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULY-0302 · Floating buttons do not cover information',
        'A screen with a floating button / floating layer (Back, ⋯, create button)',
        '1. Scroll and look at the information under the button',
        'The button does not cover important information',
        seconds,
      );

  /// ULY-0303: Content does not overflow its container. P2 · All · Manual
  List<BistAction> ULY_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULY-0303 · Content does not overflow its container',
        'A block with a border / rounded corners',
        '1. Use large content (an image, long text)',
        'The content is clipped to the container and is not drawn outside it',
        seconds,
      );

  /// ULY-0304: No layout overflow warning. P1 · All · Widget
  List<BistAction> ULY_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULY-0304 · No layout overflow warning',
        'A debug build / widget test',
        '1. Open the screens at a small size',
        'No yellow and black layout overflow stripes',
        seconds,
      );

  /// ULY-0305: Messages and labels show in the correct position. P2 · All · Manual
  List<BistAction> ULY_0305({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULY-0305 · Messages and labels show in the correct position',
        'A screen with short messages and status labels',
        '1. Trigger the message',
        'They show in the designed position, not shifted',
        seconds,
      );

  // Size and spacing (ui/size_spacing.md)

  /// USZ-0101: Sizes are as designed. P2 · All · Manual, Tool
  List<BistAction> USZ_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'USZ-0101 · Sizes are as designed',
        'The design is available',
        '1. Compare the height, width and corner radius of the components',
        'As designed (any difference is within the allowed tolerance)',
        seconds,
      );

  /// USZ-0102: Components of the same kind have the same size. P2 · All · Manual
  List<BistAction> USZ_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'USZ-0102 · Components of the same kind have the same size',
        'Several buttons / cards of the same kind on different screens',
        '1. Compare their sizes',
        'The same size and the same corner radius',
        seconds,
      );

  /// USZ-0104: Images and cards keep their aspect ratio. P2 · All · Manual
  List<BistAction> USZ_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'USZ-0104 · Images and cards keep their aspect ratio',
        'A card with an image of a fixed aspect ratio',
        '1. View it with an image of a different aspect ratio',
        'The frame keeps the designed aspect ratio, and the image is not distorted',
        seconds,
      );

  /// USZ-0201: Spacing follows one consistent rhythm. P3 · All · Manual, Tool
  List<BistAction> USZ_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'USZ-0201 · Spacing follows one consistent rhythm',
        'A screen with several blocks',
        '1. Measure the spacing between the blocks',
        'It follows the rhythm of the design (e.g. multiples of 4 / 8) and is consistent across screens',
        seconds,
      );

  /// USZ-0202: The margins on both sides are equal. P2 · All · Manual
  List<BistAction> USZ_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'USZ-0202 · The margins on both sides are equal',
        'A screen with content',
        '1. Compare the left and right margins',
        'They are equal, as designed; the content is not too close to the edge',
        seconds,
      );

  /// USZ-0203: Spacing between tappable elements. P2 · All · Manual
  List<BistAction> USZ_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'USZ-0203 · Spacing between tappable elements',
        'Two buttons / links close to each other',
        '1. Measure the spacing',
        'Enough to avoid tapping the wrong one (related: ITA-0202)',
        seconds,
      );

  /// USZ-0204: Spacing between text and icon, text and border. P3 · All · Manual
  List<BistAction> USZ_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'USZ-0204 · Spacing between text and icon, text and border',
        'A button with an icon and text',
        '1. Look at it',
        'Evenly spaced, as designed; the text is not too close to the border',
        seconds,
      );

  /// USZ-0301: Components grow to fit long text. P1 · All · Manual
  List<BistAction> USZ_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'USZ-0301 · Components grow to fit long text',
        'A button / label with long text',
        '1. Use long text / a language with long text',
        'No overflow, and the text is not cut off in a way that loses its meaning',
        seconds,
      );

  /// USZ-0302: Sizes follow the system font size. P1 · All · Manual
  List<BistAction> USZ_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'USZ-0302 · Sizes follow the system font size',
        'A large system font size',
        '1. Look at the buttons, text fields and cards',
        'They get taller with the text, and the text is not cut off',
        seconds,
      );

  /// USZ-0303: The size does not jump when the state changes. P2 · All · Manual
  List<BistAction> USZ_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'USZ-0303 · The size does not jump when the state changes',
        'A button that changes to processing / selected',
        '1. Change the state',
        'The size stays the same and does not push the surrounding elements',
        seconds,
      );

  /// USZ-0304: Components on a wide screen do not stretch too far. P2 · All · Manual
  List<BistAction> USZ_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'USZ-0304 · Components on a wide screen do not stretch too far',
        'A tablet, web on a wide screen',
        '1. Look at the buttons, text fields and cards',
        'They have a sensible maximum width, as designed',
        seconds,
      );

  // Color, light and dark mode (ui/color.md)

  /// UCO-0102: Colors are right for their role. P2 · All · Manual
  List<BistAction> UCO_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UCO-0102 · Colors are right for their role',
        'Success, error and warning messages; primary, secondary and destructive buttons',
        '1. Make each kind appear',
        'Each has the color of its role, consistent across screens',
        seconds,
      );

  /// UCO-0201: No hard-coded colors are left in dark mode. P1 · All · Manual
  List<BistAction> UCO_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UCO-0201 · No hard-coded colors are left in dark mode',
        'Dark mode is on',
        '1. Go through every screen, dialog, sheet and menu',
        'There is no hard-coded white background / black text left that looks out of place; text is readable',
        seconds,
      );

  /// UCO-0204: Native system components follow the mode. P3 · Android, iOS · Manual
  List<BistAction> UCO_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UCO-0204 · Native system components follow the mode',
        'Dark mode is on',
        '1. Open a date picker, the keyboard and a permission dialog',
        'They have the same tone as the app and are not glaring',
        seconds,
      );

  /// UCO-0205: The app's mode is different from the device's mode. P2 · All · Manual
  List<BistAction> UCO_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UCO-0205 · The app\'s mode is different from the device\'s mode',
        'The app has the options Light / Dark / System default',
        '1. Choose each option',
        'Each option is applied correctly; "System default" changes with the device',
        seconds,
      );

  /// UCO-0206: QR codes and images are not recolored in dark mode. P1 · All · Manual
  List<BistAction> UCO_0206({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UCO-0206 · QR codes and images are not recolored in dark mode',
        'Dark mode is on; a screen with a QR code and photos',
        '1. Look at the screen 2. Scan the QR code with another device',
        'Images have their original colors; the QR code has a light background and can be scanned',
        seconds,
      );

  /// UCO-0301: Switching the device's mode while the app is open. P2 · Android, iOS · Manual
  List<BistAction> UCO_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UCO-0301 · Switching the device\'s mode while the app is open',
        'The app is open in light mode',
        '1. Switch the device to dark mode (iOS: Control Center; Android: Quick Settings) 2. Come back to the app',
        'The app switches at once, with no need to reopen it; the data being entered is not lost',
        seconds,
      );

  /// UCO-0302: Switching automatically by the time of day. P3 · Android, iOS · Manual
  List<BistAction> UCO_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UCO-0302 · Switching automatically by the time of day',
        'Automatic dark mode is set on the device',
        '1. Wait until the switching time has passed',
        'The app switches too',
        seconds,
      );

  /// UCO-0303: Web follows the mode of the operating system. P3 · Web · Manual
  List<BistAction> UCO_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UCO-0303 · Web follows the mode of the operating system',
        'Web',
        '1. Switch the mode of the operating system / browser',
        'The page switches too (as designed)',
        seconds,
      );

  // Typography (ui/typography.md)

  /// UTY-0102: The same type of text is consistent across screens. P2 · All · Manual
  List<BistAction> UTY_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UTY-0102 · The same type of text is consistent across screens',
        'Several screens',
        '1. Compare titles, labels and body text',
        'The same style for the same role',
        seconds,
      );

  /// UTY-0103: Text is readable at the smallest size. P2 · All · Real device
  List<BistAction> UTY_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UTY-0103 · Text is readable at the smallest size',
        'Captions, small labels',
        '1. Look at them on a real device',
        'They can be read and are not too small (as designed, usually ≥ 11 pt / 12 sp)',
        seconds,
      );

  /// UTY-0104: Text follows the system font size. P1 · Android, iOS · Manual
  List<BistAction> UTY_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UTY-0104 · Text follows the system font size',
        'The system font size was changed',
        '1. Look at the screens',
        'The text changes with it (except where the design has a reason to keep it fixed)',
        seconds,
      );

  /// UTY-0201: Vietnamese diacritics are not cut off. P1 · All · Manual
  List<BistAction> UTY_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UTY-0201 · Vietnamese diacritics are not cut off',
        'Uppercase letters with diacritics (Ở, Ữ, Ỵ), the dot below',
        '1. Look at buttons, labels and titles with a small line height',
        'The marks above and below the letters are fully visible',
        seconds,
      );

  /// UTY-0202: The font has all Vietnamese characters. P1 · All · Manual
  List<BistAction> UTY_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UTY-0202 · The font has all Vietnamese characters',
        'The app\'s own font',
        '1. Look at a sentence with all the diacritics',
        'No character falls back to another font with strokes that do not match',
        seconds,
      );

  /// UTY-0203: Emoji and unusual characters have a fallback font. P2 · All · Manual
  List<BistAction> UTY_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UTY-0203 · Emoji and unusual characters have a fallback font',
        'Content with emoji, Chinese characters, symbols',
        '1. View it',
        'Shown correctly, not as square boxes',
        seconds,
      );

  /// UTY-0204: Text in other languages is shown correctly. P3 · All · Manual
  List<BistAction> UTY_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UTY-0204 · Text in other languages is shown correctly',
        'Content in Japanese, Korean, Thai, Khmer, Lao',
        '1. View it',
        'The correct font, and no marks are cut off (Thai and Khmer have marks high above the letters)',
        seconds,
      );

  /// UTY-0301: The layout does not jump when a web font finishes loading. P3 · Web · Manual
  List<BistAction> UTY_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UTY-0301 · The layout does not jump when a web font finishes loading',
        'Web, slow network, first visit',
        '1. Open the page',
        'The text is shown in the fallback font and then changes to the web font; the layout does not jump much (as designed)',
        seconds,
      );

  /// UTY-0302: No text is missing while the font has not loaded. P2 · Web · Manual
  List<BistAction> UTY_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UTY-0302 · No text is missing while the font has not loaded',
        'Web, font loading is blocked',
        '1. Open the page',
        'The text is still shown (fallback font), with no square boxes',
        seconds,
      );

  /// UTY-0303: The web font is the same as in the app. P3 · Web · Manual
  List<BistAction> UTY_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UTY-0303 · The web font is the same as in the app',
        'The web and the app',
        '1. Compare the same screen',
        'The same font, and an equivalent size',
        seconds,
      );

  // Images and icons (ui/image_icon.md)

  /// UIC-0101: The correct image is shown. P0 · All · Manual
  List<BistAction> UIC_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UIC-0101 · The correct image is shown',
        'A screen with images from data',
        '1. Compare the image shown with the source data',
        'It is the image of that record; it is not mixed up with the image of another record (even when scrolling a list fast)',
        seconds,
      );

  /// UIC-0102: Images are sharp on a high-density screen. P2 · All · Real device
  List<BistAction> UIC_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UIC-0102 · Images are sharp on a high-density screen',
        'A device with a high-density screen (Retina, 3x)',
        '1. Look at images and logos',
        'The images are not blurry and not pixelated',
        seconds,
      );

  /// UIC-0103: Images keep their aspect ratio. P1 · All · Manual
  List<BistAction> UIC_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UIC-0103 · Images keep their aspect ratio',
        'An image whose aspect ratio differs from its frame (portrait, landscape, square)',
        '1. Look at the image in its frame',
        'The image is not distorted',
        seconds,
      );

  /// UIC-0104: Images are cropped in a sensible way. P2 · All · Manual
  List<BistAction> UIC_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UIC-0104 · Images are cropped in a sensible way',
        'An avatar or cover photo that is cropped to fit its frame',
        '1. Look at it with several kinds of original image',
        'The main part (a face, the middle of the image) is inside the frame, as designed',
        seconds,
      );

  /// UIC-0105: Images have the correct orientation. P1 · All · Manual
  List<BistAction> UIC_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UIC-0105 · Images have the correct orientation',
        'A phone photo that has rotation data (EXIF)',
        '1. Upload a photo taken in portrait / landscape 2. View it',
        'The photo is shown in the correct orientation',
        seconds,
      );

  /// UIC-0106: Viewing an image zoomed in. P2 · All · Manual
  List<BistAction> UIC_0106({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UIC-0106 · Viewing an image zoomed in',
        'An image that can be opened in full view',
        '1. Tap the image 2. Zoom in',
        'A version that is sharp enough opens; it can be zoomed and dragged; closing it goes back to the same place',
        seconds,
      );

  /// UIC-0201: A loading image has a placeholder. P2 · All · Manual
  List<BistAction> UIC_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UIC-0201 · A loading image has a placeholder',
        'Slow network',
        '1. Open a screen with images',
        'A background / a blurred image holds the space at the correct aspect ratio; the layout does not jump when the image arrives',
        seconds,
      );

  /// UIC-0203: Default avatar. P1 · All · Manual
  List<BistAction> UIC_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UIC-0203 · Default avatar',
        'The user has not set an avatar',
        '1. Look at the avatar',
        'A default image / the first letter of the name is shown, as designed',
        seconds,
      );

  /// UIC-0204: Losing the connection while an image is loading. P2 · All · Manual
  List<BistAction> UIC_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UIC-0204 · Losing the connection while an image is loading',
        'An image is loading',
        '1. Turn the network off 2. Turn it back on',
        'The image shows an error / a placeholder; when back online, it continues loading (as designed)',
        seconds,
      );

  /// UIC-0205: An image that has been loaded is not loaded again. P2 · All · Manual
  List<BistAction> UIC_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UIC-0205 · An image that has been loaded is not loaded again',
        'The image has been viewed',
        '1. Leave the screen 2. Go back to it',
        'The image appears at once from the cache',
        seconds,
      );

  /// UIC-0301: Very large image. P1 · All · Manual
  List<BistAction> UIC_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UIC-0301 · Very large image',
        'An image with a very high resolution (e.g. 8000 px)',
        '1. Open a screen with the image',
        'The image is shown, the app does not hang, and memory use does not rise too much',
        seconds,
      );

  /// UIC-0302: Very small image. P3 · All · Manual
  List<BistAction> UIC_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UIC-0302 · Very small image',
        'A very small image (e.g. 20 px) in a large frame',
        '1. View it',
        'Shown as designed (centered / enlarged), and the layout does not break',
        seconds,
      );

  /// UIC-0303: Images in special formats. P2 · All · Manual
  List<BistAction> UIC_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UIC-0303 · Images in special formats',
        'HEIC, WebP, animated GIF and transparent PNG images',
        '1. View each type',
        'Shown correctly; the GIF plays (as designed); a transparent background does not turn black',
        seconds,
      );

  /// UIC-0304: Fast scrolling in a list with many images. P2 · All · Manual
  List<BistAction> UIC_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UIC-0304 · Fast scrolling in a list with many images',
        'A long list with images',
        '1. Scroll up and down fast',
        'Images do not jump into the wrong place; no visible stutter',
        seconds,
      );

  /// UIC-0402: Icons are consistent. P2 · All · Manual
  List<BistAction> UIC_0402({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UIC-0402 · Icons are consistent',
        'Several screens use icons',
        '1. Compare icons with the same meaning across the screens',
        'Same set, same weight; icons with the same meaning look the same',
        seconds,
      );

  /// UIC-0403: Icons are not covered and do not overlap. P1 · All · Manual
  List<BistAction> UIC_0403({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UIC-0403 · Icons are not covered and do not overlap',
        'An icon on an image or next to text',
        '1. View it with long data / light and dark images',
        'The icon can be seen clearly, is not covered, and does not cover information',
        seconds,
      );

  /// UIC-0404: Directional icons are mirrored correctly. P3 · All · Manual
  List<BistAction> UIC_0404({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UIC-0404 · Directional icons are mirrored correctly',
        'A right-to-left language (if supported)',
        '1. Change the language',
        'The back / forward arrows are mirrored correctly; icons without a direction stay the same',
        seconds,
      );

  /// UIC-0405: Badge on an icon. P2 · All · Manual
  List<BistAction> UIC_0405({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UIC-0405 · Badge on an icon',
        'An icon with a number / dot badge',
        '1. Have 1, 99 and more than 99 items 2. Read them all',
        'The correct number / "99+" / a dot is shown according to the settings; it goes away once they are read',
        seconds,
      );

  /// UIC-0501: Images and icons in dark mode. P2 · All · Manual
  List<BistAction> UIC_0501({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UIC-0501 · Images and icons in dark mode',
        'Dark mode',
        '1. Look at logos, icons and illustrations',
        'They can be seen clearly, with enough contrast; a logo with a transparent background does not disappear',
        seconds,
      );

  /// UIC-0502: Icon-only buttons have a label. P1 · All · Real device
  List<BistAction> UIC_0502({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UIC-0502 · Icon-only buttons have a label',
        'VoiceOver / TalkBack is on',
        '1. Move to an icon-only button',
        'A clear label is read (e.g. "Close", "Search"), not the name of the image file',
        seconds,
      );

  /// UIC-0503: Images have alt text, and decorative images are skipped. P2 · All · Real device
  List<BistAction> UIC_0503({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UIC-0503 · Images have alt text, and decorative images are skipped',
        'The screen reader is on',
        '1. Go through content images and decorative images',
        'Content images have a description; decorative images are skipped',
        seconds,
      );

  // Text content (ui/text_content.md)

  /// UTX-0102: Correct spelling and punctuation. P2 · All · Manual
  List<BistAction> UTX_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UTX-0102 · Correct spelling and punctuation',
        'A screen with text',
        '1. Read all the text',
        'No mistakes in spelling, punctuation or capital letters; no extra spaces',
        seconds,
      );

  /// UTX-0103: Wording is consistent across screens. P2 · All · Manual
  List<BistAction> UTX_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UTX-0103 · Wording is consistent across screens',
        'The same concept appears on several screens',
        '1. Compare what it is called on each screen',
        'The same concept always uses the same word (e.g. always "Delete", never mixed with "Remove")',
        seconds,
      );

  /// UTX-0104: Button labels say clearly what the button does. P2 · All · Manual
  List<BistAction> UTX_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UTX-0104 · Button labels say clearly what the button does',
        'An action button',
        '1. Read the button label',
        'The label is a verb that says clearly what happens (Save, Send), not something vague ("OK" as the label of a cancel action)',
        seconds,
      );

  /// UTX-0202: One very long word with no spaces. P2 · All · Manual
  List<BistAction> UTX_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UTX-0202 · One very long word with no spaces',
        'A long string with no spaces (URL, code)',
        '1. View the string',
        'It is truncated or wrapped in a sensible way and does not overflow',
        seconds,
      );

  /// UTX-0204: Viewing truncated text in full. P3 · All · Manual
  List<BistAction> UTX_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UTX-0204 · Viewing truncated text in full',
        'Text truncated with "…"',
        '1. Look for a way to see all of it (tap, "See more", tooltip)',
        'There is a way to see all of it when the text is important (as designed)',
        seconds,
      );

  /// UTX-0205: Blocks of text do not overlap. P1 · All · Manual
  List<BistAction> UTX_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UTX-0205 · Blocks of text do not overlap',
        'Two blocks of text next to each other',
        '1. Use long data for both',
        'No overlap; Vietnamese text with diacritics is not cut off at the top / bottom',
        seconds,
      );

  /// UTX-0301: An empty field does not leave a strange gap. P1 · All · Manual
  List<BistAction> UTX_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UTX-0301 · An empty field does not leave a strange gap',
        'Data with an optional field missing',
        '1. View a record with a missing field',
        'That row is hidden, or "None yet" is shown, as designed; no label is left on its own, no "null"; if the project has not recorded its choice, the result is "not tested"',
        seconds,
      );

  /// UTX-0303: The number 0, a list with 0 items. P2 · All · Manual
  List<BistAction> UTX_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UTX-0303 · The number 0, a list with 0 items',
        'A counter at 0, then 1, then 2',
        '1. Look at the counter at each value',
        'At 0, "0" is shown or the counter is hidden, as designed; singular / plural is correct (1 comment, 2 comments); if the project has not recorded its choice, the result is "not tested"',
        seconds,
      );

  /// UTX-0401: No untranslated text is left. P1 · All · Manual, Widget
  List<BistAction> UTX_0401({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UTX-0401 · No untranslated text is left',
        'An app with several languages',
        '1. Switch to each language 2. Go through the screens',
        'All text is in the selected language; no other language is mixed in, no translation key is exposed',
        seconds,
      );

  /// UTX-0402: Text from the server is in the correct language. P2 · All · Manual
  List<BistAction> UTX_0402({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UTX-0402 · Text from the server is in the correct language',
        'Messages and content that come from the server',
        '1. Change the language 2. Trigger a message / an error from the server',
        'The text is in the user\'s language (as designed)',
        seconds,
      );

  /// UTX-0403: Long translated text does not break the layout. P1 · All · Manual
  List<BistAction> UTX_0403({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UTX-0403 · Long translated text does not break the layout',
        'A language with long text',
        '1. Change the language 2. Look at the main screens',
        'The text does not overflow, is not cut off in a way that loses its meaning, and does not break the layout',
        seconds,
      );

  /// UTX-0501: Numbers and money are in the correct format. P1 · All · Manual
  List<BistAction> UTX_0501({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UTX-0501 · Numbers and money are in the correct format',
        'A screen with large numbers and money',
        '1. Look at the numbers',
        'The thousands separator and the currency unit are shown in the correct format for the language',
        seconds,
      );

  /// UTX-0502: Shortened numbers. P2 · All · Manual
  List<BistAction> UTX_0502({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UTX-0502 · Shortened numbers',
        'Very large numbers (views, likes)',
        '1. Look at the numbers',
        'Shortened correctly (1.2K, 3.4M) as designed, and rounded correctly',
        seconds,
      );

  /// UTX-0503: Dates and times are in the correct format and time zone. P1 · All · Manual
  List<BistAction> UTX_0503({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UTX-0503 · Dates and times are in the correct format and time zone',
        'A screen with dates and times',
        '1. Look at the dates and times',
        'The format is correct for the language and the time follows the time zone of the device; relative times ("5 minutes ago") are correct and updated',
        seconds,
      );

  // Component states (ui/state.md)

  /// UST-0101: The normal state is as designed. P1 · All · Manual
  List<BistAction> UST_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UST-0101 · The normal state is as designed',
        'A component in the normal state',
        '1. Open the screen and look at it',
        'The color, border, text and icon are as designed',
        seconds,
      );

  /// UST-0103: Hover state. P2 · Web · Manual
  List<BistAction> UST_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UST-0103 · Hover state',
        'Web / a device with a mouse',
        '1. Move the pointer over the component',
        'The hover state is shown as designed; the pointer changes shape',
        seconds,
      );

  /// UST-0105: Error state. P1 · All · Manual, Widget
  List<BistAction> UST_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UST-0105 · Error state',
        'A component that has an error state (a field with a wrong value)',
        '1. Put the component into the error state',
        'An error border / color together with text or an icon, not color alone',
        seconds,
      );

  /// UST-0106: Processing state. P1 · All · Manual
  List<BistAction> UST_0106({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UST-0106 · Processing state',
        'A button that calls the server',
        '1. Tap it 2. Watch it while waiting',
        'The button shows that it is processing (a spinner in the button, changed text), and its size does not jump',
        seconds,
      );

  /// UST-0201: A disabled component clearly looks disabled. P1 · All · Manual
  List<BistAction> UST_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UST-0201 · A disabled component clearly looks disabled',
        'A disabled component',
        '1. Look at it',
        'It is clearly different from the normal state (faded, gray), but the text can still be read',
        seconds,
      );

  /// UST-0203: A disabled component is enabled when the conditions are met. P1 · All · Manual, Widget
  List<BistAction> UST_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UST-0203 · A disabled component is enabled when the conditions are met',
        'In the design the button is disabled until the form is valid',
        '1. Fill in everything correctly 2. Clear a required field',
        'The button is enabled as soon as the form is complete; it is disabled again when something is missing',
        seconds,
      );

  /// UST-0204: The screen reader says that a component is disabled. P2 · Android, iOS · Real device
  List<BistAction> UST_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UST-0204 · The screen reader says that a component is disabled',
        'VoiceOver / TalkBack is on',
        '1. Move to a disabled component',
        'It also reads "disabled" / "unavailable"',
        seconds,
      );

  /// UST-0301: The selected state is clearly different from the unselected state. P1 · All · Manual
  List<BistAction> UST_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UST-0301 · The selected state is clearly different from the unselected state',
        'Tabs, filter chips, list items, radio buttons',
        '1. Select an item',
        'The selected item looks clearly different, not only by color',
        seconds,
      );

  /// UST-0302: Only one item is selected in a single-choice group. P1 · All · Manual, Widget
  List<BistAction> UST_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UST-0302 · Only one item is selected in a single-choice group',
        'A single-choice group',
        '1. Select A 2. Select B',
        'Only B is shown as selected',
        seconds,
      );

  /// UST-0303: The on / off state matches the data. P1 · All · Manual
  List<BistAction> UST_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UST-0303 · The on / off state matches the data',
        'A switch, a checkbox, a like button',
        '1. Change the state 2. Reload the screen',
        'The state shown matches the saved data',
        seconds,
      );

  /// UST-0304: Partially selected state. P3 · All · Manual
  List<BistAction> UST_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UST-0304 · Partially selected state',
        'A parent checkbox whose children are partially selected',
        '1. Select some of the children',
        'The parent checkbox is in the partially selected state (as designed)',
        seconds,
      );

  /// UST-0401: The state changes as soon as the user acts. P1 · All · Manual
  List<BistAction> UST_0401({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UST-0401 · The state changes as soon as the user acts',
        'A component that changes state when tapped',
        '1. Tap it',
        'The state changes at once (optimistically); if the server rejects the change, it goes back to the old state and an error is shown',
        seconds,
      );

  /// UST-0402: The state is kept after scrolling off the screen. P2 · All · Manual
  List<BistAction> UST_0402({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UST-0402 · The state is kept after scrolling off the screen',
        'A selected item in a long list',
        '1. Scroll the item off the screen 2. Scroll back',
        'It is still selected',
        seconds,
      );

  /// UST-0403: The state is kept when going back to a screen. P2 · All · Manual
  List<BistAction> UST_0403({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UST-0403 · The state is kept when going back to a screen',
        'The value of a component was changed (switch, checkbox, slider); the screen was scrolled, another tab selected, a filter set',
        '1. Open another screen 2. Go back with Back',
        'The changed value, the scroll position, the selected tab and the filters are unchanged',
        seconds,
      );

  /// UST-0404: The state stays in sync between screens. P1 · All · Manual
  List<BistAction> UST_0404({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UST-0404 · The state stays in sync between screens',
        'The same data is shown on two screens (list, details)',
        '1. Change it on the detail screen 2. Go back to the list',
        'The list shows the new state',
        seconds,
      );

  /// UST-0405: The pressed state does not get stuck. P3 · All · Manual
  List<BistAction> UST_0405({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UST-0405 · The pressed state does not get stuck',
        'A tappable component',
        '1. Press it, then drag off it / switch screens while pressing',
        'It is not stuck in the pressed state when you go back',
        seconds,
      );

  /// UST-0501: Every state in dark mode. P2 · All · Manual
  List<BistAction> UST_0501({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UST-0501 · Every state in dark mode',
        'Dark mode',
        '1. Look at the states of the component',
        'All states are clearly different from each other and have enough contrast',
        seconds,
      );

  /// UST-0502: States with increased contrast. P3 · Android, iOS · Manual
  List<BistAction> UST_0502({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UST-0502 · States with increased contrast',
        'The system\'s increased contrast / bold text setting is on',
        '1. Look at the states',
        'They can still be told apart, as designed',
        seconds,
      );

  // Loading and progress (ui/loading.md)

  /// ULD-0102: The indicator does not flicker when loading is fast. P3 · All · Manual
  List<BistAction> ULD_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULD-0102 · The indicator does not flicker when loading is fast',
        'Fast network',
        '1. Open a screen',
        'No spinner shows for work that finishes in less than about 1 second',
        seconds,
      );

  /// ULD-0103: The indicator is in the right place. P2 · All · Manual
  List<BistAction> ULD_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULD-0103 · The indicator is in the right place',
        'Only part of the screen is loading',
        '1. Reload one part (e.g. the comments)',
        'The indicator is on the part that is loading, and the rest can be used',
        seconds,
      );

  /// ULD-0104: The screen reader announces loading. P2 · Android, iOS · Real device
  List<BistAction> ULD_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULD-0104 · The screen reader announces loading',
        'VoiceOver / TalkBack is on',
        '1. Start an action that loads something',
        'The screen reader reads the loading / loaded state',
        seconds,
      );

  /// ULD-0201: The skeleton has the same layout as the real content. P2 · All · Manual
  List<BistAction> ULD_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULD-0201 · The skeleton has the same layout as the real content',
        'A screen that uses a skeleton',
        '1. Open the screen on a slow network 2. Wait until loading finishes',
        'The layout does not jump when the real data replaces the skeleton',
        seconds,
      );

  /// ULD-0202: Images that load gradually have a placeholder. P2 · All · Manual
  List<BistAction> ULD_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULD-0202 · Images that load gradually have a placeholder',
        'Images loaded from the network',
        '1. Open a screen with many images on a slow network',
        'Each image has a background / a blurred image as a placeholder with the correct aspect ratio, and the layout does not jump',
        seconds,
      );

  /// ULD-0203: Saved data shows before the refresh. P2 · All · Manual
  List<BistAction> ULD_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULD-0203 · Saved data shows before the refresh',
        'The screen was opened before (there is saved data)',
        '1. Reopen the screen on a slow network',
        'The old data shows at once, with a refreshing indicator (as designed)',
        seconds,
      );

  /// ULD-0204: The load-more indicator shows at the end of the list. P2 · All · Manual
  List<BistAction> ULD_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULD-0204 · The load-more indicator shows at the end of the list',
        'A list with several pages',
        '1. Scroll to the end',
        'The loading indicator is at the end, does not cover the content and does not block scrolling',
        seconds,
      );

  /// ULD-0301: File upload progress. P1 · All · Manual
  List<BistAction> ULD_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULD-0301 · File upload progress',
        'Uploading a large file',
        '1. Choose the file, send it',
        'A percentage / progress bar shows and grows in line with the real progress; it does not stay at 99% for too long',
        seconds,
      );

  /// ULD-0302: Download progress. P2 · All · Manual
  List<BistAction> ULD_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULD-0302 · Download progress',
        'Downloading a large file',
        '1. Tap download',
        'The progress shows; when it finishes, a message says so and the file can be opened',
        seconds,
      );

  /// ULD-0303: Several progress indicators at the same time. P2 · All · Manual
  List<BistAction> ULD_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULD-0303 · Several progress indicators at the same time',
        'Uploading several files, one of which will fail while uploading (e.g. larger than the server accepts)',
        '1. Choose several files 2. Wait until the uploads finish',
        'It is clear which tasks are still running and which ones failed',
        seconds,
      );

  /// ULD-0304: Progress of an action with several steps. P3 · All · Manual
  List<BistAction> ULD_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULD-0304 · Progress of an action with several steps',
        'An action with several steps (compressing, uploading, processing)',
        '1. Send',
        'The current step shows (as designed); the user knows what they are still waiting for',
        seconds,
      );

  /// ULD-0401: Loading that takes too long shows a message and a retry. P1 · All · Manual
  List<BistAction> ULD_0401({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULD-0401 · Loading that takes too long shows a message and a retry',
        'Very slow network / the server does not respond',
        '1. Open a screen and wait',
        'After some time (set by the design), a message that it is taking too long and a retry button show; no endless spinner',
        seconds,
      );

  /// ULD-0402: The indicator goes away when loading fails. P1 · All · Manual
  List<BistAction> ULD_0402({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULD-0402 · The indicator goes away when loading fails',
        'The connection is lost during loading',
        '1. Turn the network off while loading',
        'The loading indicator goes away and an error with a way to retry shows (related: UER)',
        seconds,
      );

  /// ULD-0403: The user can leave while loading. P1 · All · Manual
  List<BistAction> ULD_0403({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULD-0403 · The user can leave while loading',
        'The whole screen is loading',
        '1. Tap Back / close',
        'The user can leave; the screen is not blocked',
        seconds,
      );

  /// ULD-0404: Canceling a long task. P2 · All · Manual
  List<BistAction> ULD_0404({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULD-0404 · Canceling a long task',
        'A long task with a cancel button',
        '1. Tap cancel',
        'The task stops, the indicator goes away, and a message says it was canceled',
        seconds,
      );

  /// ULD-0502: A message about finished work does not show again. P2 · All · Manual
  List<BistAction> ULD_0502({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULD-0502 · A message about finished work does not show again',
        'A "posting / posted" message has been shown',
        '1. Leave the screen 2. Go back to it',
        'The processing message is gone and does not show again',
        seconds,
      );

  /// ULD-0503: The empty / error state after loading is correct. P1 · All · Manual
  List<BistAction> ULD_0503({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'ULD-0503 · The empty / error state after loading is correct',
        'Loading finishes with no data / with an error',
        '1. Load',
        'The correct empty state (UEM) or error state (UER) shows; the screen is not left blank',
        seconds,
      );

  // Empty state (ui/empty_state.md)

  /// UEM-0101: An empty list has an explanation. P1 · All · Manual, Widget
  List<BistAction> UEM_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UEM-0101 · An empty list has an explanation',
        'An account with no data yet',
        '1. Open the list',
        'An image / text explains why it is empty, as designed; no blank screen',
        seconds,
      );

  /// UEM-0102: The empty state suggests a next step. P2 · All · Manual
  List<BistAction> UEM_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UEM-0102 · The empty state suggests a next step',
        'An account with no data yet',
        '1. Look at the empty state',
        'There is a button / suggested action (Create new, Explore) if the design has it',
        seconds,
      );

  /// UEM-0103: The empty state is different from an error. P1 · All · Manual
  List<BistAction> UEM_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UEM-0103 · The empty state is different from an error',
        'An empty list (the server returns 0 items)',
        '1. Open the list',
        'No "Retry" / error message shows when there is simply no data yet',
        seconds,
      );

  /// UEM-0104: The empty state does not show before loading finishes. P1 · All · Manual
  List<BistAction> UEM_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UEM-0104 · The empty state does not show before loading finishes',
        'Slow network',
        '1. Open the list',
        'The loading state shows first; the empty state shows only after loading finishes and the list is really empty',
        seconds,
      );

  /// UEM-0105: A guest / signed-out user sees an empty state with the right meaning. P2 · All · Manual
  List<BistAction> UEM_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UEM-0105 · A guest / signed-out user sees an empty state with the right meaning',
        'Not signed in',
        '1. Open a personal screen (blocked users, saved items)',
        'It invites the user to sign in and does not say "You have no … yet", which is misleading (as designed)',
        seconds,
      );

  /// UEM-0201: A search finds nothing. P1 · All · Manual
  List<BistAction> UEM_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UEM-0201 · A search finds nothing',
        'A search term with no results',
        '1. Search',
        'It clearly says that nothing was found and shows the search term; it suggests changing the search term (as designed)',
        seconds,
      );

  /// UEM-0202: A filter leaves no items. P2 · All · Manual
  List<BistAction> UEM_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UEM-0202 · A filter leaves no items',
        'A filter with no results',
        '1. Apply the filter',
        'It says so clearly and has a button to clear the filter',
        seconds,
      );

  /// UEM-0301: Deleting the last remaining item. P2 · All · Manual
  List<BistAction> UEM_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UEM-0301 · Deleting the last remaining item',
        'The list has one item left',
        '1. Delete it',
        'The list changes to the empty state at once',
        seconds,
      );

  /// UEM-0302: The empty state goes away when there is new data. P2 · All · Manual
  List<BistAction> UEM_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UEM-0302 · The empty state goes away when there is new data',
        'The empty state is showing',
        '1. Create a new item (on this screen / elsewhere) 2. Go back / refresh',
        'The new item shows and the empty state is gone',
        seconds,
      );

  /// UEM-0303: An empty tab on a screen with several tabs. P3 · All · Manual
  List<BistAction> UEM_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UEM-0303 · An empty tab on a screen with several tabs',
        'One tab has no data',
        '1. Open that tab',
        'The tab has its own empty state, and the other tabs are still correct',
        seconds,
      );

  // Error state (ui/error_state.md)

  /// UER-0101: The error shows next to the field. P1 · All · Manual, Widget
  List<BistAction> UER_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UER-0101 · The error shows next to the field',
        'A field with a wrong value',
        '1. Submit the form / leave the field',
        'The error text is directly below the field, and the border changes color together with an icon / text (details in DVL-0302)',
        seconds,
      );

  /// UER-0102: The error is not covered by the keyboard or a button. P1 · All · Manual
  List<BistAction> UER_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UER-0102 · The error is not covered by the keyboard or a button',
        'A field in the lower half of the screen',
        '1. Cause an error while the keyboard is open',
        'The error text is visible',
        seconds,
      );

  /// UER-0103: Long error text does not break the layout. P2 · All · Manual
  List<BistAction> UER_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UER-0103 · Long error text does not break the layout',
        'An error with a long sentence / in a language with long text',
        '1. Cause the error',
        'The text wraps and does not overlap the field below',
        seconds,
      );

  /// UER-0201: Opening a screen while offline. P1 · All · Manual
  List<BistAction> UER_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UER-0201 · Opening a screen while offline',
        'The network is off',
        '1. Open a screen that has no saved data yet',
        'The error screen clearly says that there is no connection and has a retry button; retrying when back online loads the screen',
        seconds,
      );

  /// UER-0202: Server error. P1 · All · Manual
  List<BistAction> UER_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UER-0202 · Server error',
        'The DEV server returns 500 / 503 / times out',
        '1. Open the screen',
        'A friendly message with a way to retry; no blank screen, no endless spinner',
        seconds,
      );

  /// UER-0203: A partial error does not break the whole screen. P2 · All · Manual
  List<BistAction> UER_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UER-0203 · A partial error does not break the whole screen',
        'One block of the screen fails to load',
        '1. Open the screen',
        'The failed block shows its own error / is hidden; the rest can be used',
        seconds,
      );

  /// UER-0204: A failed action shows a short message. P1 · All · Manual
  List<BistAction> UER_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UER-0204 · A failed action shows a short message',
        'An action (Like, Save) fails',
        '1. Do the action while the server has an error',
        'A clear short message; the state goes back to what it was',
        seconds,
      );

  /// UER-0205: Errors do not pile up on top of each other. P2 · All · Manual
  List<BistAction> UER_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UER-0205 · Errors do not pile up on top of each other',
        'Several requests fail at the same time',
        '1. While offline, open a screen that makes several requests',
        'One message, not a series of messages on top of each other',
        seconds,
      );

  /// UER-0301: The error says what happened and how to fix it. P1 · All · Manual
  List<BistAction> UER_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UER-0301 · The error says what happened and how to fix it',
        'Different kinds of errors',
        '1. Cause the error, read the message',
        'It is in words the user understands, gives the cause (when known) and says what to do',
        seconds,
      );

  /// UER-0302: No technical details are exposed. P1 · All · Manual
  List<BistAction> UER_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UER-0302 · No technical details are exposed',
        'A server error, an exception',
        '1. Cause the error',
        'No stack trace, no raw error code, no raw server message, no API path',
        seconds,
      );

  /// UER-0303: Errors are in the user's language. P2 · All · Manual
  List<BistAction> UER_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UER-0303 · Errors are in the user\'s language',
        'An app with several languages',
        '1. Change the language 2. Cause an error',
        'The message is in the chosen language',
        seconds,
      );

  /// UER-0304: Errors do not blame the user. P3 · All · Manual
  List<BistAction> UER_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester('UER-0304 · Errors do not blame the user', 'The error messages', '1. Read them', 'The wording is polite and does not blame the user', seconds);

  // Dialogs, popups, bottom sheets (ui/dialog_popup.md)

  /// UDG-0102: Two identical layers do not open on top of each other. P1 · All · Manual
  List<BistAction> UDG_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0102 · Two identical layers do not open on top of each other',
        'A button that opens a dialog',
        '1. Tap it twice quickly',
        'Only one layer opens',
        seconds,
      );

  /// UDG-0103: A dialog that opens by itself opens at the right time. P2 · All · Manual
  List<BistAction> UDG_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0103 · A dialog that opens by itself opens at the right time',
        'A dialog that appears by itself (announcement, rating, update)',
        '1. Meet the condition for showing it',
        'It appears at the right time, does not overlap another dialog, and does not appear again after it was closed / "don\'t ask again" was chosen',
        seconds,
      );

  /// UDG-0104: Nothing behind an open layer can be tapped. P1 · All · Manual
  List<BistAction> UDG_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0104 · Nothing behind an open layer can be tapped',
        'A modal dialog is open',
        '1. Tap an element behind it',
        'The element behind it is not activated',
        seconds,
      );

  /// UDG-0202: Closing by tapping the backdrop. P1 · All · Manual
  List<BistAction> UDG_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0202 · Closing by tapping the backdrop',
        'A dialog is open',
        '1. Tap the dimmed backdrop',
        'The dialog closes and no action runs; if it requires a choice, has unfinished input or is processing, cluster UDG-07 applies',
        seconds,
      );

  /// UDG-0204: Closing after an action is chosen. P1 · All · Manual
  List<BistAction> UDG_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0204 · Closing after an action is chosen',
        'A confirmation dialog',
        '1. Choose the action',
        'The action runs once, the layer closes, and the result is shown (related: FNT)',
        seconds,
      );

  /// UDG-0301: Long dialog content can be scrolled. P1 · All · Manual
  List<BistAction> UDG_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0301 · Long dialog content can be scrolled',
        'A dialog with long content',
        '1. Open it 2. Scroll',
        'It scrolls to the end; the action buttons can always be seen and tapped',
        seconds,
      );

  /// UDG-0302: The title, content and buttons of a dialog are clear. P2 · All · Manual
  List<BistAction> UDG_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0302 · The title, content and buttons of a dialog are clear',
        'A confirmation dialog',
        '1. Read it',
        'It says clearly what will happen; the buttons name the action (Delete / Keep), and a dangerous action has a warning color',
        seconds,
      );

  /// UDG-0303: The button order follows the platform standard. P3 · All · Manual
  List<BistAction> UDG_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0303 · The button order follows the platform standard',
        'A dialog with two buttons',
        '1. Look at the position of the buttons',
        'As designed / as is standard on the platform; consistent across dialogs',
        seconds,
      );

  /// UDG-0304: No dialog content is hidden. P1 · All · Manual
  List<BistAction> UDG_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0304 · No dialog content is hidden',
        'A dialog with an image, long text, enlarged text',
        '1. Turn on large system text 2. Open the dialog',
        'Nothing is cut off, nothing overflows; the buttons are not pushed out of view',
        seconds,
      );

  /// UDG-0401: Swiping down closes a sheet. P1 · All · Manual
  List<BistAction> UDG_0401({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0401 · Swiping down closes a sheet',
        'A sheet is open',
        '1. Swipe down from the drag handle / the top of the sheet',
        'The sheet closes (as designed)',
        seconds,
      );

  /// UDG-0402: Dragging a sheet changes its height. P2 · All · Manual
  List<BistAction> UDG_0402({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0402 · Dragging a sheet changes its height',
        'A sheet that can stop at several heights',
        '1. Drag it up 2. Drag it down',
        'It stops at the correct height; the content scrolls when the sheet is already at its tallest',
        seconds,
      );

  /// UDG-0403: Scrolling the content of a sheet does not close it by mistake. P1 · All · Manual
  List<BistAction> UDG_0403({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0403 · Scrolling the content of a sheet does not close it by mistake',
        'A sheet with a list',
        '1. Scroll the list up and down',
        'The list scrolls; the sheet closes only when the list is already at the top and is dragged down',
        seconds,
      );

  /// UDG-0404: The system bars do not cover a sheet. P1 · Android, iOS · Manual
  List<BistAction> UDG_0404({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0404 · The system bars do not cover a sheet',
        'A device with a home indicator / navigation bar',
        '1. Open the sheet',
        'The last button of the sheet is not covered by the home indicator or the navigation bar',
        seconds,
      );

  /// UDG-0501: The keyboard does not cover a dialog with a text field. P0 · All · Manual
  List<BistAction> UDG_0501({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0501 · The keyboard does not cover a dialog with a text field',
        'A dialog / sheet with a text field',
        '1. Tap the field',
        'The layer moves up, and the field and the action button can be seen (details in IKB-0503)',
        seconds,
      );

  /// UDG-0502: Closing a layer closes the keyboard. P0 · All · Manual
  List<BistAction> UDG_0502({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0502 · Closing a layer closes the keyboard',
        'A field in the layer has focus',
        '1. Close the layer',
        'The keyboard closes with it (details in IKB-0504)',
        seconds,
      );

  /// UDG-0503: Closing a layer with typed text in it. P2 · All · Manual
  List<BistAction> UDG_0503({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0503 · Closing a layer with typed text in it',
        'Text was typed in the dialog',
        '1. Close it',
        'The app asks before discarding the text; if you choose to stay, the text is unchanged',
        seconds,
      );

  /// UDG-0601: A dialog on a wide screen. P2 · All · Manual
  List<BistAction> UDG_0601({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0601 · A dialog on a wide screen',
        'A tablet / the web on a wide screen',
        '1. Open a dialog / sheet',
        'A sensible width (not stretched across the whole screen), centered, as designed',
        seconds,
      );

  /// UDG-0602: A dialog on a small screen. P1 · All · Manual
  List<BistAction> UDG_0602({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0602 · A dialog on a small screen',
        'The smallest supported screen',
        '1. Open a dialog',
        'It is fully visible, can be scrolled, and its buttons can be tapped',
        seconds,
      );

  /// UDG-0603: Rotating the screen while a dialog is open. P2 · Android, iOS · Manual
  List<BistAction> UDG_0603({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0603 · Rotating the screen while a dialog is open',
        'A dialog is open',
        '1. Rotate the device',
        'The dialog is still open, the layout is correct, and the entered data is still there',
        seconds,
      );

  /// UDG-0604: Going to the background while a dialog is open. P2 · Android, iOS · Manual
  List<BistAction> UDG_0604({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0604 · Going to the background while a dialog is open',
        'A dialog is open',
        '1. Send the app to the background 2. Come back',
        'The dialog is still open and its content is still there; no overlay is left floating',
        seconds,
      );

  /// UDG-0605: Leaving the screen while a dialog is still open. P2 · All · Manual
  List<BistAction> UDG_0605({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0605 · Leaving the screen while a dialog is still open',
        'A dialog is open and a push notification leads to another screen',
        '1. Tap the notification to open the other screen',
        'The dialog of the old screen does not cover the new screen',
        seconds,
      );

  /// UDG-0701: A dialog that requires a choice closes only after a choice is made. P1 · All · Manual, Widget
  List<BistAction> UDG_0701({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0701 · A dialog that requires a choice closes only after a choice is made',
        'A dialog that requires a choice (forced update, accepting the terms)',
        '1. Tap the backdrop 2. Press Back / Esc 3. Swipe down (if it is a sheet)',
        'The dialog is still open after all three; choosing a button closes it',
        seconds,
      );

  /// UDG-0702: Closing without using a button counts as Cancel. P1 · All · Manual, Widget
  List<BistAction> UDG_0702({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0702 · Closing without using a button counts as Cancel',
        'A confirmation dialog for an action (delete, send)',
        '1. Close it with a backdrop tap, Back, Esc or a swipe',
        'The action does not run and no data changes, the same as tapping Cancel',
        seconds,
      );

  /// UDG-0703: Every way of closing asks first when there is unfinished input. P1 · All · Manual
  List<BistAction> UDG_0703({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0703 · Every way of closing asks first when there is unfinished input',
        'A layer with a text field, where text was typed or a photo was added',
        '1. Close it with ✕, a backdrop tap, Back and a swipe down, one after the other',
        'Every way asks before discarding; if you choose to stay, all the content is still there',
        seconds,
      );

  /// UDG-0704: Closing a layer while it is processing. P1 · All · Manual
  List<BistAction> UDG_0704({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0704 · Closing a layer while it is processing',
        'The main button was tapped and the server has not answered yet',
        '1. Tap the backdrop / press Back while waiting',
        'The layer stays as it is until there is a result; the action does not run twice',
        seconds,
      );

  /// UDG-0705: A layer stays open when its action fails. P1 · All · Manual, Widget
  List<BistAction> UDG_0705({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0705 · A layer stays open when its action fails',
        'A layer with a text field; the server returns an error or the connection is lost',
        '1. Tap the main button',
        'The layer stays open, the error is shown inside it, the entered data is still there, and the button can be tapped again',
        seconds,
      );

  /// UDG-0706: Tapping an empty area inside a layer does not close it. P2 · All · Manual, Widget
  List<BistAction> UDG_0706({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0706 · Tapping an empty area inside a layer does not close it',
        'A layer is open and has empty space around its text and buttons',
        '1. Tap an empty area inside the layer',
        'The layer stays open',
        seconds,
      );

  /// UDG-0707: Selecting text and releasing the mouse outside does not close the layer. P2 · Web · Manual
  List<BistAction> UDG_0707({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0707 · Selecting text and releasing the mouse outside does not close the layer',
        'A layer with a text field, using a mouse',
        '1. Press in the field and drag to select text 2. Release the mouse over the backdrop',
        'The layer stays open and the text is selected',
        seconds,
      );

  /// UDG-0708: With two stacked layers, tapping the backdrop closes only the top one. P2 · All · Manual, Widget
  List<BistAction> UDG_0708({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0708 · With two stacked layers, tapping the backdrop closes only the top one',
        'A dialog is open on top of a sheet or another dialog',
        '1. Tap the backdrop once',
        'Only the top layer closes, and the layer below stays as it was',
        seconds,
      );

  /// UDG-0709: Two quick taps on the button that opens a layer do not close it again. P2 · All · Manual
  List<BistAction> UDG_0709({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UDG-0709 · Two quick taps on the button that opens a layer do not close it again',
        'The button that opens the layer is in a place that the backdrop will cover',
        '1. Tap the button twice very quickly',
        'The layer opens and stays open; the second tap does not land on the backdrop and close it',
        seconds,
      );

  // Menus and tooltips (ui/menu_tooltip.md)

  /// UMN-0101: The menu opens in the right place and fully on the screen. P1 · All · Manual
  List<BistAction> UMN_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UMN-0101 · The menu opens in the right place and fully on the screen',
        'Menu buttons in the middle, close to the edge and close to the bottom of the screen',
        '1. Open the menu',
        'The whole menu is on the screen, near the button that opened it',
        seconds,
      );

  /// UMN-0102: The menu items fit the context. P1 · All · Manual
  List<BistAction> UMN_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UMN-0102 · The menu items fit the context',
        'A menu with items that depend on permissions / data',
        '1. Open the menu on your own record and on another user\'s record',
        'Only the items that apply are shown (e.g. no "Delete" on another user\'s post)',
        seconds,
      );

  /// UMN-0103: Disabled items are easy to recognize. P2 · All · Manual
  List<BistAction> UMN_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UMN-0103 · Disabled items are easy to recognize',
        'A menu with a disabled item',
        '1. Open the menu',
        'The disabled item is dimmed and cannot be selected',
        seconds,
      );

  /// UMN-0104: Choosing an item runs the right action and closes the menu. P1 · All · Manual, Widget
  List<BistAction> UMN_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UMN-0104 · Choosing an item runs the right action and closes the menu',
        'The menu is open',
        '1. Choose an item',
        'The right action runs and the menu closes',
        seconds,
      );

  /// UMN-0105: Closing the menu runs no action. P2 · All · Manual
  List<BistAction> UMN_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UMN-0105 · Closing the menu runs no action',
        'The menu is open',
        '1. Tap outside / press Back / press Esc',
        'The menu closes and no action runs (related: ITA-0603)',
        seconds,
      );

  /// UMN-0106: A long menu can be scrolled. P2 · All · Manual
  List<BistAction> UMN_0106({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UMN-0106 · A long menu can be scrolled',
        'A menu with many items',
        '1. Open it on a small screen',
        'It can be scrolled to the last item',
        seconds,
      );

  /// UMN-0107: A menu inside a horizontal scroll area / a container that clips. P2 · Web · Manual
  List<BistAction> UMN_0107({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UMN-0107 · A menu inside a horizontal scroll area / a container that clips',
        'The menu opens from an element inside a horizontal scroll area or a container that clips its overflow',
        '1. Open the menu',
        'The menu is not cut off by the container',
        seconds,
      );

  /// UMN-0108: A menu with one item. P3 · All · Manual
  List<BistAction> UMN_0108({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UMN-0108 · A menu with one item',
        'A menu that has only one item',
        '1. Look at it',
        'As designed (consider replacing it with a direct button)',
        seconds,
      );

  /// UMN-0109: Controlling the menu with the keyboard. P2 · Web · Manual
  List<BistAction> UMN_0109({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UMN-0109 · Controlling the menu with the keyboard',
        'Web / physical keyboard',
        '1. Open it with Enter 2. Choose with the arrow keys 3. Press Enter / Esc',
        'It works correctly; when the menu closes, focus returns to the button that opened it',
        seconds,
      );

  /// UMN-0201: The tooltip shows on hover / long press. P2 · All · Manual
  List<BistAction> UMN_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UMN-0201 · The tooltip shows on hover / long press',
        'An element with a tooltip',
        '1. Hover over it (web) / long-press it (phone)',
        'The tooltip shows the correct content, near the element',
        seconds,
      );

  /// UMN-0202: The tooltip hides at the right time. P3 · All · Manual
  List<BistAction> UMN_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UMN-0202 · The tooltip hides at the right time',
        'The tooltip is showing',
        '1. Move the pointer away / lift the finger / scroll',
        'The tooltip hides',
        seconds,
      );

  /// UMN-0203: The tooltip does not cover a button the user needs and does not overflow the screen. P3 · All · Manual
  List<BistAction> UMN_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UMN-0203 · The tooltip does not cover a button the user needs and does not overflow the screen',
        'An element close to the edge of the screen, near another button',
        '1. Trigger the tooltip',
        'The whole tooltip is on the screen and does not cover the button the user needs',
        seconds,
      );

  /// UMN-0204: Important information is not only in a tooltip. P2 · All · Manual
  List<BistAction> UMN_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UMN-0204 · Important information is not only in a tooltip',
        'A touchscreen',
        '1. Look for the information that the tooltip holds',
        'There is a way to see it on a touch device (related: IPT-0304)',
        seconds,
      );

  // Responsive layout (ui/responsive.md)

  /// URE-0101: Narrow screen (under 600 dp). P0 · All · Manual, Widget
  List<BistAction> URE_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'URE-0101 · Narrow screen (under 600 dp)',
        'A phone / a narrow window',
        '1. Go through the main screens',
        'One column, nothing cut off, no unexpected horizontal scrolling',
        seconds,
      );

  /// URE-0102: The narrowest supported screen (320–360 px). P1 · All · Manual, Widget
  List<BistAction> URE_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'URE-0102 · The narrowest supported screen (320–360 px)',
        'A window 320–360 px wide',
        '1. Go through the screens',
        'Buttons and text do not overflow; the filter bar / tabs can be scrolled',
        seconds,
      );

  /// URE-0103: Medium screen (600–840 dp). P2 · All · Manual
  List<BistAction> URE_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'URE-0103 · Medium screen (600–840 dp)',
        'A tablet in portrait / a medium window',
        '1. Go through the screens',
        'The layout is as designed for the medium size (e.g. two columns, side navigation bar)',
        seconds,
      );

  /// URE-0104: Wide screen (over 840 dp). P1 · All · Manual
  List<BistAction> URE_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'URE-0104 · Wide screen (over 840 dp)',
        'A tablet in landscape / a computer',
        '1. Go through the screens',
        'The content does not stretch too wide; it uses the space (several columns) as designed; nothing is missing on the right side',
        seconds,
      );

  /// URE-0105: The same features at every size. P1 · All · Manual
  List<BistAction> URE_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'URE-0105 · The same features at every size',
        'Every size',
        '1. Compare the features available at the small and large sizes',
        'No feature is lost when the size changes (only the arrangement changes)',
        seconds,
      );

  /// URE-0201: Resizing the web window by dragging. P1 · Web · Manual
  List<BistAction> URE_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'URE-0201 · Resizing the web window by dragging',
        'Web, on a computer',
        '1. Drag the window gradually narrower, then gradually wider',
        'The layout changes smoothly from one size class to the next and does not break at the breakpoints',
        seconds,
      );

  /// URE-0202: Resizing does not lose the data being entered. P1 · All · Manual
  List<BistAction> URE_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'URE-0202 · Resizing does not lose the data being entered',
        'Data is being entered / a dialog is open',
        '1. Resize the window / split the screen',
        'The data and the state are unchanged',
        seconds,
      );

  /// URE-0203: Resizing keeps the screen being viewed. P2 · All · Manual
  List<BistAction> URE_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'URE-0203 · Resizing keeps the screen being viewed',
        'On a detail screen (two-column layout on a wide screen)',
        '1. Narrow the window to one column',
        'The same content is still showing, and Back behaves sensibly',
        seconds,
      );

  /// URE-0204: Split screen, Slide Over, Stage Manager. P2 · Android, iOS · Real device
  List<BistAction> URE_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'URE-0204 · Split screen, Slide Over, Stage Manager',
        'A tablet',
        '1. Open the app in split screen at different sizes',
        'The layout follows the real size of the window, not the type of device',
        seconds,
      );

  // Accessibility (ui/accessibility.md)

  /// UAC-0101: Every tappable element has a name the screen reader can read. P1 · All · Real device
  List<BistAction> UAC_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAC-0101 · Every tappable element has a name the screen reader can read',
        'VoiceOver / TalkBack / a web screen reader is on',
        '1. Go through the whole screen',
        'Hearing the name is enough to know what the button, link or text field does; if a button shows "Save", the screen reader also says "Save"',
        seconds,
      );

  /// UAC-0102: The screen reader reads the correct role. P2 · All · Real device
  List<BistAction> UAC_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAC-0102 · The screen reader reads the correct role',
        'VoiceOver / TalkBack / a web screen reader is on',
        '1. Go through buttons, links, switches, text fields and headings',
        'It also reads the role (button, switch, heading…)',
        seconds,
      );

  /// UAC-0103: The screen reader reads the state. P1 · All · Real device
  List<BistAction> UAC_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAC-0103 · The screen reader reads the state',
        'VoiceOver / TalkBack is on, components that have states (switch, checkbox, disabled button)',
        '1. Go through switches, checkboxes, tabs, selected items and disabled elements',
        'It reads the current state (on, selected, disabled), and the new state after a change',
        seconds,
      );

  /// UAC-0104: Text fields have a label, and errors are read out. P1 · All · Real device
  List<BistAction> UAC_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAC-0104 · Text fields have a label, and errors are read out',
        'VoiceOver / TalkBack is on, a form with text fields',
        '1. Go to a text field 2. Cause an error',
        'The label of the field is read (not only the hint); the error is read when it appears',
        seconds,
      );

  /// UAC-0201: The reading order makes sense. P1 · All · Real device
  List<BistAction> UAC_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAC-0201 · The reading order makes sense',
        'The screen reader is on',
        '1. Swipe forward through the elements one by one, from the start to the end of the screen',
        'The order follows the visible layout; it does not jump around and does not skip anything',
        seconds,
      );

  /// UAC-0202: The screen reader does not read covered / hidden elements. P1 · All · Real device
  List<BistAction> UAC_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAC-0202 · The screen reader does not read covered / hidden elements',
        'A screen with a button that opens a dialog and with a hidden element',
        '1. Open the dialog and go through all the elements 2. Close the dialog and go through the whole screen',
        'While the dialog is open only its content is read, not the screen behind it; the hidden element is not read',
        seconds,
      );

  /// UAC-0203: Status messages are read out. P2 · All · Real device
  List<BistAction> UAC_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAC-0203 · Status messages are read out',
        'An action that shows a message (saved, error, loading)',
        '1. Trigger it',
        'The message is heard as soon as it appears; the user stays exactly where they were working',
        seconds,
      );

  /// UAC-0204: Every function can be activated with the screen reader. P1 · All · Real device
  List<BistAction> UAC_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAC-0204 · Every function can be activated with the screen reader',
        'The screen reader is on',
        '1. Do the main flow with double tap / custom actions',
        'The whole main flow can be done, including swipe, long-press and drag actions (through alternative actions)',
        seconds,
      );

  /// UAC-0205: The screen title is read when the screen opens. P2 · All · Real device
  List<BistAction> UAC_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAC-0205 · The screen title is read when the screen opens',
        'The screen reader is on',
        '1. Open a new screen',
        'The screen title is read / focus is at the top of the screen',
        seconds,
      );

  /// UAC-0301: Largest system font size. P1 · Android, iOS · Manual
  List<BistAction> UAC_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAC-0301 · Largest system font size',
        'The system font size is set to the largest (including the accessibility sizes on iOS)',
        '1. Go through the main screens',
        'The text gets larger; nothing is cut off, nothing overlaps, no button is missing; the screen scrolls to the end',
        seconds,
      );

  /// UAC-0302: Zooming in to 200% on the web. P1 · Web · Manual
  List<BistAction> UAC_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAC-0302 · Zooming in to 200% on the web',
        'The browser is zoomed to 200%',
        '1. Go through the main screens',
        'All the text can be read and every button can be clicked, as at 100%',
        seconds,
      );

  /// UAC-0303: No horizontal scrolling at a width of 320 px. P2 · Web · Manual
  List<BistAction> UAC_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAC-0303 · No horizontal scrolling at a width of 320 px',
        'Web, a window 320 px wide (or zoomed to 400%)',
        '1. Go through the screens',
        'The content reflows into one column, with no need to scroll horizontally (except for tables and maps)',
        seconds,
      );

  /// UAC-0304: Wider line and letter spacing does not break the layout. P3 · Web · Tool
  List<BistAction> UAC_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAC-0304 · Wider line and letter spacing does not break the layout',
        'Line spacing / letter spacing is increased (tool, settings)',
        '1. Look at the screens',
        'No text is lost, nothing overlaps',
        seconds,
      );

  /// UAC-0305: System screen zoom. P3 · Android, iOS · Manual
  List<BistAction> UAC_0305({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAC-0305 · System screen zoom',
        'Screen zoom is on (Zoom, Magnification)',
        '1. Use the main flow',
        'The app can still be used; important content is not placed only at the edges',
        seconds,
      );

  /// UAC-0402: Contrast of non-text components. P2 · All · Tool
  List<BistAction> UAC_0402({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ?? _byTester('UAC-0402 · Contrast of non-text components', 'Field borders, icons, switches', '1. Measure the contrast', '≥ 3:1', seconds);

  /// UAC-0403: Information is not shown by color alone. P1 · All · Manual
  List<BistAction> UAC_0403({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAC-0403 · Information is not shown by color alone',
        'Errors, states, charts',
        '1. View them in grayscale (color off)',
        'In grayscale it is still clear which items have an error and which are done, thanks to text, icons or shapes',
        seconds,
      );

  /// UAC-0404: System color inversion and color filters. P3 · Android, iOS · Manual
  List<BistAction> UAC_0404({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAC-0404 · System color inversion and color filters',
        'Color inversion / a color blindness filter is on',
        '1. Look at the screens',
        'The screens can still be read; images and videos are not wrongly inverted (as is standard on the operating system)',
        seconds,
      );

  /// UAC-0501: Touch targets are large enough. P1 · All · Tool
  List<BistAction> UAC_0501({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAC-0501 · Touch targets are large enough',
        'A screen with tappable elements',
        '1. Check it with a scanning tool',
        'No tappable element is smaller than the minimum size',
        seconds,
      );

  /// UAC-0502: Complex gestures have an alternative. P2 · All · Manual
  List<BistAction> UAC_0502({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAC-0502 · Complex gestures have an alternative',
        'Swipe, pinch, drag and long-press actions',
        '1. Look for a way to do them with a single tap',
        'There is an alternative button / action',
        seconds,
      );

  /// UAC-0503: The app can be used with the keyboard alone. P1 · Web · Manual
  List<BistAction> UAC_0503({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAC-0503 · The app can be used with the keyboard alone',
        'Web / physical keyboard',
        '1. Do the main flow with the keyboard only',
        'The whole flow can be done; focus is visible (details in IFC-0205)',
        seconds,
      );

  /// UAC-0504: Operating the app with Switch Control / by voice. P3 · Android, iOS · Real device
  List<BistAction> UAC_0504({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAC-0504 · Operating the app with Switch Control / by voice',
        'Switch Control / Voice Control / Voice Access is on',
        '1. Do one main action',
        'Elements can be selected, and their names can be spoken as commands',
        seconds,
      );

  /// UAC-0505: The user does not have to shake or tilt the device. P3 · Android, iOS · Manual
  List<BistAction> UAC_0505({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAC-0505 · The user does not have to shake or tilt the device',
        'A feature that uses device motion',
        '1. Look for another way',
        'There is another way to do it; the response to motion can be turned off',
        seconds,
      );

  /// UAC-0601: Reduced motion is respected. P2 · All · Manual
  List<BistAction> UAC_0601({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAC-0601 · Reduced motion is respected',
        'The system\'s reduced motion setting is on',
        '1. Go to another screen, open a dialog, watch the animations',
        'Large animations are off / replaced with a fade',
        seconds,
      );

  /// UAC-0602: No dangerous flashing. P1 · All · Manual
  List<BistAction> UAC_0602({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAC-0602 · No dangerous flashing',
        'A screen with a flashing effect',
        '1. Watch it',
        'It does not flash more than 3 times per second',
        seconds,
      );

  /// UAC-0603: Messages that hide by themselves stay long enough to be read. P2 · All · Real device
  List<BistAction> UAC_0603({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAC-0603 · Messages that hide by themselves stay long enough to be read',
        'A snackbar / toast with an action button',
        '1. Turn on the screen reader 2. Trigger the message',
        'There is enough time to read it and tap the button; or there is a way to open it again',
        seconds,
      );

  /// UAC-0604: Content that plays by itself can be stopped. P2 · All · Manual
  List<BistAction> UAC_0604({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAC-0604 · Content that plays by itself can be stopped',
        'A carousel, a video that plays by itself',
        '1. Look for a way to stop it',
        'There is a stop / pause button',
        seconds,
      );

  // Short messages: snackbar, toast, banner (ui/feedback_message.md)

  /// UFB-0101: The message shows in the designed place. P2 · All · Manual
  List<BistAction> UFB_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UFB-0101 · The message shows in the designed place',
        'An action that shows a message',
        '1. Trigger the message',
        'It is in the correct position (above the bottom bar, above the keyboard…), not shifted',
        seconds,
      );

  /// UFB-0102: The message is not covered by the keyboard or the bottom bar. P1 · All · Manual
  List<BistAction> UFB_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UFB-0102 · The message is not covered by the keyboard or the bottom bar',
        'The keyboard is open / the screen has a bottom bar',
        '1. Trigger the message',
        'The whole message is visible',
        seconds,
      );

  /// UFB-0103: The message does not cover a button the user needs. P2 · All · Manual
  List<BistAction> UFB_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UFB-0103 · The message does not cover a button the user needs',
        'The message shows over an area with buttons',
        '1. Trigger the message 2. Tap the button below it',
        'The message shows above the floating button and the bottom bar; the button can still be tapped',
        seconds,
      );

  /// UFB-0104: The message stays long enough to read. P3 · All · Manual
  List<BistAction> UFB_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UFB-0104 · The message stays long enough to read',
        'A message that hides by itself',
        '1. Trigger the message, measure the time',
        'Long enough to read (usually 4–10 seconds depending on the length); it can be swiped away',
        seconds,
      );

  /// UFB-0105: The message is relevant to the current screen. P3 · All · Manual
  List<BistAction> UFB_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UFB-0105 · The message is relevant to the current screen',
        'A message caused by the previous screen',
        '1. Trigger the message, then leave the screen at once',
        'As designed: it still shows on the new screen if it is relevant, and does not show out of context',
        seconds,
      );

  /// UFB-0201: Undo works correctly. P1 · All · Manual
  List<BistAction> UFB_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UFB-0201 · Undo works correctly',
        'A message with an "Undo" button (after deleting / unblocking)',
        '1. Tap Undo',
        'The previous state is restored correctly',
        seconds,
      );

  /// UFB-0202: The button in the message is large enough and stays long enough. P2 · All · Manual
  List<BistAction> UFB_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UFB-0202 · The button in the message is large enough and stays long enough',
        'A message with an "Undo" button (after deleting / unblocking)',
        '1. Tap the button when the message is about to hide',
        'The button can be tapped; the touch target is large enough',
        seconds,
      );

  /// UFB-0203: Leaving the screen while the Undo button is still showing. P2 · All · Manual
  List<BistAction> UFB_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UFB-0203 · Leaving the screen while the Undo button is still showing',
        'An item was just deleted and the Undo button is still there',
        '1. Leave the screen or close the app without tapping Undo 2. Reopen it',
        'The item is really deleted and does not come back',
        seconds,
      );

  /// UFB-0301: Several messages one after another. P2 · All · Manual
  List<BistAction> UFB_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UFB-0301 · Several messages one after another',
        'An action repeated quickly many times',
        '1. Trigger 3 messages in a row',
        'They queue up / replace each other and do not overlap',
        seconds,
      );

  /// UFB-0302: The message does not show again when you go back to the screen. P2 · All · Manual
  List<BistAction> UFB_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UFB-0302 · The message does not show again when you go back to the screen',
        'A message has been shown',
        '1. Leave the screen 2. Go back to it',
        'The message does not show again',
        seconds,
      );

  /// UFB-0303: The message does not get stuck. P1 · All · Manual
  List<BistAction> UFB_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UFB-0303 · The message does not get stuck',
        'A processing message ("posting…")',
        '1. Wait until the work is done',
        'The message closes by itself when the work is done (related: ULD-0501)',
        seconds,
      );

  // Animations (ui/animation.md)

  /// UAN-0101: Screen transitions have the correct direction and style. P3 · All · Manual
  List<BistAction> UAN_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAN-0101 · Screen transitions have the correct direction and style',
        'A screen from which a child screen and a modal can be opened',
        '1. Open the child screen 2. Go back 3. Open the modal',
        'As is standard on the platform / as designed (slides sideways, slides up)',
        seconds,
      );

  /// UAN-0102: Animations are smooth. P2 · All · Real device
  List<BistAction> UAN_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAN-0102 · Animations are smooth',
        'A mid-range device; a screen from which a child screen and a modal can be opened',
        '1. Open the child screen 2. Go back 3. Open the modal',
        'No visible stutter, no hitch the first time',
        seconds,
      );

  /// UAN-0103: Animations do not slow actions down. P3 · All · Manual
  List<BistAction> UAN_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAN-0103 · Animations do not slow actions down',
        'A screen from which a child screen and a modal can be opened',
        '1. Open the child screen, go back and open the modal again and again without pausing',
        'The animation is short (usually under 400 ms) and does not block the next action',
        seconds,
      );

  /// UAN-0201: No flicker, no dangerous flashing. P1 · All · Manual
  List<BistAction> UAN_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAN-0201 · No flicker, no dangerous flashing',
        'A screen with lighting effects or color-changing effects',
        '1. Watch it for a long time',
        'No unexpected flicker; no more than 3 flashes per second',
        seconds,
      );

  /// UAN-0202: Looping animations stop when you leave the screen. P2 · All · Manual, Tool
  List<BistAction> UAN_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAN-0202 · Looping animations stop when you leave the screen',
        'A screen with a looping animation (loading, flying leaves, music waveform)',
        '1. Leave the screen / send the app to the background',
        'The animation stops (no CPU or battery use)',
        seconds,
      );

  /// UAN-0203: The feedback animation plays every time. P3 · All · Manual
  List<BistAction> UAN_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAN-0203 · The feedback animation plays every time',
        'An animation that plays on an action (heart, flying leaves)',
        '1. Keep repeating the action without pausing',
        'The animation plays every time; none is missing, none overlaps in a broken way',
        seconds,
      );

  /// UAN-0204: An animation does not show before its state starts. P2 · All · Manual
  List<BistAction> UAN_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAN-0204 · An animation does not show before its state starts',
        'An animation tied to a state (e.g. the sound wave while recording)',
        '1. Open the screen 2. Start that state',
        'No animation when the screen opens; it appears only when the state starts',
        seconds,
      );

  /// UAN-0302: Turning animations off does not lose information. P3 · All · Manual
  List<BistAction> UAN_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'UAN-0302 · Turning animations off does not lose information',
        'Reduced motion is on / animations are off (Android)',
        '1. Use a feature whose animation carries meaning (countdown, progress)',
        'The information is still visible (in a static form)',
        seconds,
      );

  // Valid and invalid values (data/validation.md)

  /// DVL-0101: Typical valid values are accepted. P0 · All · Manual, BIST
  List<BistAction> DVL_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DVL-0101 · Typical valid values are accepted',
        'An empty form',
        '1. Enter a typical valid value in every field 2. Submit',
        'No errors; saved correctly; the values match when read back',
        seconds,
      );

  /// DVL-0102: Only the required fields are filled in. P1 · All · Manual, BIST
  List<BistAction> DVL_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DVL-0102 · Only the required fields are filled in',
        'An empty form',
        '1. Fill in only the required fields 2. Submit',
        'The form can be submitted; the optional fields are correctly saved as empty',
        seconds,
      );

  /// DVL-0103: Valid but unusual values. P2 · All · Manual
  List<BistAction> DVL_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DVL-0103 · Valid but unusual values',
        'A field with rare valid values (a one-word name, an email address with a +)',
        '1. Enter such a value 2. Submit',
        'Accepted',
        seconds,
      );

  /// DVL-0104: Spaces at the start and end are trimmed. P2 · All · Manual, BIST
  List<BistAction> DVL_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DVL-0104 · Spaces at the start and end are trimmed',
        'A text field',
        '1. Enter " abc " 2. Submit 3. Read it back',
        '"abc" is saved (as designed)',
        seconds,
      );

  /// DVL-0201: The wrong type of data. P1 · All · Manual, BIST
  List<BistAction> DVL_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DVL-0201 · The wrong type of data',
        'A number field, a date field',
        '1. Enter letters in the number / date field (type or paste)',
        'Blocked, or a clear error is shown',
        seconds,
      );

  /// DVL-0203: A value outside the allowed range. P1 · All · Manual, BIST
  List<BistAction> DVL_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DVL-0203 · A value outside the allowed range',
        'A field with a range (age, quantity)',
        '1. Enter a value outside the range 2. Submit',
        'The error says what the allowed range is',
        seconds,
      );

  /// DVL-0204: Special characters. P2 · All · Manual, BIST
  List<BistAction> DVL_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DVL-0204 · Special characters',
        'One text field that does not allow special characters, one that does',
        '1. Enter special characters and emoji in each field',
        'The field that does not allow them: blocked or an error is shown, as designed; the field that allows them: saved correctly; if the project has not recorded its choice, the result is "not tested"',
        seconds,
      );

  /// DVL-0205: A value that is not in the list. P2 · All · Manual
  List<BistAction> DVL_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DVL-0205 · A value that is not in the list',
        'A field where a value is selected from a list but can also be typed',
        '1. Type an unknown value',
        'A value outside the list is not accepted (as designed)',
        seconds,
      );

  /// DVL-0206: A duplicate of a value that must be unique. P1 · All · Manual
  List<BistAction> DVL_0206({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DVL-0206 · A duplicate of a value that must be unique',
        'A unique field (code, sign-up email)',
        '1. Enter a value that already exists 2. Submit',
        'A clear message says it is a duplicate; no confusing message',
        seconds,
      );

  /// DVL-0301: No error appears when the first character is typed. P2 · All · Manual, Widget
  List<BistAction> DVL_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DVL-0301 · No error appears when the first character is typed',
        'A field whose format is checked',
        '1. Type a few characters in the wrong format 2. Leave the field, then tap the submit button',
        'The error does not appear while typing is unfinished; it appears when leaving the field or when tapping the submit button',
        seconds,
      );

  /// DVL-0302: The error is next to the field and says how to fix it. P1 · All · Manual
  List<BistAction> DVL_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DVL-0302 · The error is next to the field and says how to fix it',
        'A field with a wrong value',
        '1. Submit',
        'The error is directly below / next to the field, and its text says what to fix',
        seconds,
      );

  /// DVL-0304: Several invalid fields at the same time. P1 · All · Manual
  List<BistAction> DVL_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DVL-0304 · Several invalid fields at the same time',
        'A form with several invalid fields',
        '1. Submit',
        'All the errors are shown; focus moves / the screen scrolls to the first invalid field',
        seconds,
      );

  /// DVL-0306: Cancel and Back still work while there are errors. P2 · All · Manual, Widget
  List<BistAction> DVL_0306({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DVL-0306 · Cancel and Back still work while there are errors',
        'A form with an invalid field',
        '1. Tap Cancel or Back',
        'The screen can be left; there is no need to fix all the errors first',
        seconds,
      );

  /// DVL-0401: The password confirmation must match. P1 · All · Manual, BIST
  List<BistAction> DVL_0401({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DVL-0401 · The password confirmation must match',
        'A form with a confirmation field',
        '1. Enter different values in the two fields 2. Submit',
        'A message says they do not match',
        seconds,
      );

  /// DVL-0402: The start date must not be after the end date. P1 · All · Manual
  List<BistAction> DVL_0402({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DVL-0402 · The start date must not be after the end date',
        'A date range',
        '1. Select a start date that is after the end date',
        'The range is not accepted; the user knows which date to choose again',
        seconds,
      );

  /// DVL-0403: A field that is required only under a condition. P2 · All · Manual
  List<BistAction> DVL_0403({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DVL-0403 · A field that is required only under a condition',
        'A field that is required only when an option is selected',
        '1. Select the option 2. Leave the field empty 3. Clear the option',
        'Required when the condition is met; no longer required when the option is cleared',
        seconds,
      );

  /// DVL-0404: Changing one field makes a dependent field invalid. P2 · All · Manual
  List<BistAction> DVL_0404({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DVL-0404 · Changing one field makes a dependent field invalid',
        'Two fields that depend on each other (province → commune)',
        '1. Choose a province and a commune 2. Change the province',
        'The old commune is cleared / a message asks to choose again',
        seconds,
      );

  /// DVL-0501: The server rejects wrong data when the checks in the app are bypassed. P1 · All · Expert
  List<BistAction> DVL_0501({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DVL-0501 · The server rejects wrong data when the checks in the app are bypassed',
        'The DEV server, a tool that sends requests',
        '1. Send wrong data straight to the API (bypassing the app)',
        'The server rejects it with a clear error; nothing is saved',
        seconds,
      );

  /// DVL-0502: An error from the server is shown at the correct field. P2 · All · Manual
  List<BistAction> DVL_0502({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DVL-0502 · An error from the server is shown at the correct field',
        'The server returns a validation error',
        '1. Submit data that the app lets through but the server rejects',
        'The error is shown at the correct field, or there is a clear message',
        seconds,
      );

  /// DVL-0503: The rules of the app and the server match. P2 · All · Manual
  List<BistAction> DVL_0503({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DVL-0503 · The rules of the app and the server match',
        'Both sides have rules',
        '1. Try values at the boundary of a rule',
        'The app and the server both accept / both reject them',
        seconds,
      );

  // Empty, null, whitespace (data/empty_null.md)

  /// DNL-0103: Only new lines or invisible characters are entered. P2 · All · Manual
  List<BistAction> DNL_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DNL-0103 · Only new lines or invisible characters are entered',
        'A multi-line field / a text field',
        '1. Enter only new lines / invisible characters 2. Submit',
        'Treated as empty (as designed); no empty record is created',
        seconds,
      );

  /// DNL-0104: An optional field is left empty. P1 · All · Manual
  List<BistAction> DNL_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DNL-0104 · An optional field is left empty',
        'An optional field',
        '1. Leave it empty 2. Submit 3. Read it back',
        'It can be saved; it shows as empty / "None yet", not as "null"',
        seconds,
      );

  /// DNL-0105: Clearing an existing value. P1 · All · Manual
  List<BistAction> DNL_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DNL-0105 · Clearing an existing value',
        'A record that already has a value in an optional field',
        '1. Edit the record and clear the whole field 2. Save',
        'The value is really deleted (the old value is not kept)',
        seconds,
      );

  /// DNL-0106: The submit button when the form is empty. P2 · All · Manual
  List<BistAction> DNL_0106({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DNL-0106 · The submit button when the form is empty',
        'An empty form; in the design the submit button can always be tapped',
        '1. Look at / tap the submit button',
        'The button can be tapped; tapping it shows what is missing at the correct field and does not submit',
        seconds,
      );

  /// DNL-0201: An optional field is null. P1 · All · Manual
  List<BistAction> DNL_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DNL-0201 · An optional field is null',
        'A record on the server has a missing field (image, description)',
        '1. Open the list and the details',
        'No error in the app; a default is shown / the field is hidden, as designed',
        seconds,
      );

  /// DNL-0202: An old record does not have a new field. P1 · All · Manual
  List<BistAction> DNL_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DNL-0202 · An old record does not have a new field',
        'Data created before the new field existed',
        '1. Open the old record',
        'It can be shown; the new field uses the default value',
        seconds,
      );

  /// DNL-0203: A null number is different from 0. P2 · All · Manual
  List<BistAction> DNL_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DNL-0203 · A null number is different from 0',
        'A number field that may have no value yet',
        '1. View a record that has no number yet',
        'It shows "None yet" / "—", not a misleading "0" (as designed)',
        seconds,
      );

  /// DNL-0204: The related user has been deleted. P2 · All · Manual
  List<BistAction> DNL_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DNL-0204 · The related user has been deleted',
        'A record that refers to a deleted user / object',
        '1. Open the record',
        'It shows "Deleted account" / a default, with no error',
        seconds,
      );

  /// DNL-0301: An empty list. P1 · All · Manual
  List<BistAction> DNL_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester('DNL-0301 · An empty list', 'An account that has no data yet', '1. Open the list', 'The empty state is shown (UEM), with no error', seconds);

  /// DNL-0302: An empty child list in the details. P2 · All · Manual
  List<BistAction> DNL_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DNL-0302 · An empty child list in the details',
        'A record with no child items (no comments, no photos)',
        '1. Open the details',
        'The child section is hidden or shown as empty, as designed; if the project has not recorded its choice, the result is "not tested"',
        seconds,
      );

  /// DNL-0303: A search or filter finds nothing. P1 · All · Manual
  List<BistAction> DNL_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DNL-0303 · A search or filter finds nothing',
        'A search term / filter with no results',
        '1. Search / filter',
        'A message says there are no results (UEM), with no error',
        seconds,
      );

  /// DNL-0304: An empty file. P2 · All · Manual
  List<BistAction> DNL_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DNL-0304 · An empty file',
        'Uploading / importing a 0-byte file',
        '1. Choose the empty file',
        'A clear error is shown; no broken record is created',
        seconds,
      );

  // Boundaries and limits (data/boundary.md)

  /// DBV-0101: Text of exactly the maximum length. P1 · All · Manual, BIST
  List<BistAction> DBV_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DBV-0101 · Text of exactly the maximum length',
        'A field with a maximum length of N',
        '1. Enter exactly N characters 2. Submit 3. Read it back',
        'Accepted; all N characters are saved, nothing is truncated',
        seconds,
      );

  /// DBV-0103: Text at and below the minimum length. P1 · All · Manual, BIST
  List<BistAction> DBV_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DBV-0103 · Text at and below the minimum length',
        'A field with a minimum length of M (password)',
        '1. Enter M − 1 characters 2. Enter M characters',
        'M − 1 is rejected; M is accepted',
        seconds,
      );

  /// DBV-0104: Length is counted in characters as people see them. P2 · All · Manual
  List<BistAction> DBV_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DBV-0104 · Length is counted in characters as people see them',
        'A string with combined emoji and decomposed diacritics',
        '1. Enter emoji / text with diacritics up to the limit',
        'Counting and truncating do not break a character (no emoji is cut in half); the app and the server count the same way',
        seconds,
      );

  /// DBV-0105: The server has the same limit as the app. P1 · All · Manual
  List<BistAction> DBV_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DBV-0105 · The server has the same limit as the app',
        'Both sides have a limit',
        '1. Enter exactly up to the limit the app allows 2. Submit',
        'The server accepts it (no error caused by a lower limit on the server)',
        seconds,
      );

  /// DBV-0201: A number exactly at the minimum or maximum. P1 · All · Manual, BIST
  List<BistAction> DBV_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DBV-0201 · A number exactly at the minimum or maximum',
        'A number field with the range [min, max]',
        '1. Enter min 2. Enter max',
        'Both are accepted',
        seconds,
      );

  /// DBV-0202: A number just outside the range. P1 · All · Manual, BIST
  List<BistAction> DBV_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DBV-0202 · A number just outside the range',
        'A number field with the range [min, max]',
        '1. Enter min − 1 2. Enter max + 1',
        'Both are rejected with a clear error',
        seconds,
      );

  /// DBV-0203: The number 0 and negative numbers. P1 · All · Manual, BIST
  List<BistAction> DBV_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DBV-0203 · The number 0 and negative numbers',
        'A number field',
        '1. Enter 0 2. Enter a negative number',
        'As designed (allowed / not allowed)',
        seconds,
      );

  /// DBV-0204: Decimal numbers. P2 · All · Manual, BIST
  List<BistAction> DBV_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DBV-0204 · Decimal numbers',
        'An integer field / a decimal field',
        '1. Enter 1,5 / 1.5 2. Enter many digits after the decimal separator',
        'Integer: rejected / rounded as designed; decimal: the correct number of digits, the correct separator for the language',
        seconds,
      );

  /// DBV-0205: Very large numbers. P2 · All · Manual
  List<BistAction> DBV_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DBV-0205 · Very large numbers',
        'A number field or a money field',
        '1. Enter a very large number (e.g. 15 digits)',
        'Rejected or saved correctly, with no loss of precision and not shown as 1e+15',
        seconds,
      );

  /// DBV-0301: Exactly the maximum number of items. P1 · All · Manual
  List<BistAction> DBV_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DBV-0301 · Exactly the maximum number of items',
        'A limit on the number of items (attached photos, tagged people)',
        '1. Add exactly the maximum',
        'All of them can be added; the add button is locked or a message says the maximum is reached',
        seconds,
      );

  /// DBV-0302: More than the maximum number of items. P1 · All · Manual
  List<BistAction> DBV_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DBV-0302 · More than the maximum number of items',
        'A limit on the number of items (attached photos, tagged people)',
        '1. Select more than the maximum in one go (e.g. select 12 photos when the maximum is 10)',
        'No more than the maximum can be selected; a message gives the maximum; no error',
        seconds,
      );

  /// DBV-0303: No items, one item. P2 · All · Manual
  List<BistAction> DBV_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DBV-0303 · No items, one item',
        'A list / a selection',
        '1. Try with 0 items 2. Try with 1 item',
        'Shown correctly (singular / plural, empty state)',
        seconds,
      );

  /// DBV-0304: A limit per period of time. P2 · All · Manual
  List<BistAction> DBV_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DBV-0304 · A limit per period of time',
        'A limit on the number of times per day (sending an OTP, posting)',
        '1. Do it exactly the allowed number of times 2. Do it one more time',
        'The extra attempt is blocked, with a message saying when it can be done again',
        seconds,
      );

  /// DBV-0401: A file of exactly the maximum size. P1 · All · Manual
  List<BistAction> DBV_0401({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DBV-0401 · A file of exactly the maximum size',
        'A limit on file size',
        '1. Choose a file of exactly the maximum size',
        'It is accepted and can be uploaded',
        seconds,
      );

  /// DBV-0402: A file over the maximum size. P1 · All · Manual
  List<BistAction> DBV_0402({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DBV-0402 · A file over the maximum size',
        'A limit on file size',
        '1. Choose a file larger than the limit',
        'A clear message gives the limit before the upload starts',
        seconds,
      );

  /// DBV-0403: Video / audio at and over the maximum duration. P2 · All · Manual
  List<BistAction> DBV_0403({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DBV-0403 · Video / audio at and over the maximum duration',
        'A limit on duration',
        '1. Choose a video of exactly the maximum duration 2. Choose a longer video',
        'At the limit: accepted; over it: a message is shown / the video is trimmed, as designed',
        seconds,
      );

  /// DBV-0404: Recording audio / video up to the limit. P2 · All · Manual
  List<BistAction> DBV_0404({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DBV-0404 · Recording audio / video up to the limit',
        'Audio / video recording with a maximum duration',
        '1. Record up to the limit',
        'Recording stops by itself, the recorded part is kept, a message says the limit is reached',
        seconds,
      );

  // Formats (data/format.md)

  /// DFM-0101: An ordinary valid email address. P1 · All · Manual, BIST
  List<BistAction> DFM_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ?? _byTester('DFM-0101 · An ordinary valid email address', 'An email field', '1. Enter ten@mien.vn', 'Accepted', seconds);

  /// DFM-0102: A valid but unusual email address. P2 · All · Manual, BIST
  List<BistAction> DFM_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DFM-0102 · A valid but unusual email address',
        'An email field',
        '1. Enter an email address with a +, a dot, a long / new domain name (a.b+c@x.studio)',
        'Accepted',
        seconds,
      );

  /// DFM-0103: An email address in the wrong format. P1 · All · Manual, BIST
  List<BistAction> DFM_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DFM-0103 · An email address in the wrong format',
        'An email field',
        '1. Enter an address with no @, one with two @, one with a space, one with no domain name',
        'Reported as the wrong format',
        seconds,
      );

  /// DFM-0104: An email address with uppercase letters or extra spaces. P2 · All · Manual
  List<BistAction> DFM_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DFM-0104 · An email address with uppercase letters or extra spaces',
        'An email field',
        '1. Enter an address with uppercase letters and with spaces at the start and end',
        'The spaces are trimmed; checking for duplicates / signing in is not case-sensitive (as designed)',
        seconds,
      );

  /// DFM-0201: Vietnamese phone numbers in different forms. P1 · All · Manual, BIST
  List<BistAction> DFM_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DFM-0201 · Vietnamese phone numbers in different forms',
        'A phone number field',
        '1. Enter 0912345678, +84912345678, 84912345678',
        'Accepted and normalized to one form (as designed)',
        seconds,
      );

  /// DFM-0202: A phone number with spaces, dashes, dots. P2 · All · Manual
  List<BistAction> DFM_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DFM-0202 · A phone number with spaces, dashes, dots',
        'A phone number field',
        '1. Enter 091 234 5678, 091-234-5678, 091.234.5678',
        'Accepted, and the separators are removed (as designed)',
        seconds,
      );

  /// DFM-0203: A phone number with a wrong length or a wrong prefix. P1 · All · Manual, BIST
  List<BistAction> DFM_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DFM-0203 · A phone number with a wrong length or a wrong prefix',
        'A phone number field',
        '1. Enter a number that is too short / too long / has a prefix that does not exist',
        'Reported as invalid',
        seconds,
      );

  /// DFM-0204: Foreign phone numbers (if supported). P3 · All · Manual
  List<BistAction> DFM_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DFM-0204 · Foreign phone numbers (if supported)',
        'A field where the country code can be selected',
        '1. Select a country code 2. Enter a number',
        'Accepted according to the rules of that country',
        seconds,
      );

  /// DFM-0301: A password that meets the requirements. P1 · All · Manual, BIST
  List<BistAction> DFM_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DFM-0301 · A password that meets the requirements',
        'A strong password rule',
        '1. Enter a password that meets every requirement',
        'Accepted',
        seconds,
      );

  /// DFM-0302: A password that fails one requirement at a time. P1 · All · Manual, BIST
  List<BistAction> DFM_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DFM-0302 · A password that fails one requirement at a time',
        'A strong password rule',
        '1. Try passwords that each fail one requirement: length, uppercase letter, number, special character',
        'The message names the correct requirement that is not met',
        seconds,
      );

  /// DFM-0303: A password with spaces or Unicode characters. P2 · All · Manual
  List<BistAction> DFM_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DFM-0303 · A password with spaces or Unicode characters',
        'A strong password rule',
        '1. Enter a password with a space, letters with diacritics, an emoji',
        'As designed (accepted / clearly rejected); if it was accepted, signing in again with it works',
        seconds,
      );

  /// DFM-0304: Password strength indicator. P3 · All · Manual
  List<BistAction> DFM_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DFM-0304 · Password strength indicator',
        'A field with a strength indicator',
        '1. Type little by little',
        'The indicator changes correctly with the strength',
        seconds,
      );

  /// DFM-0401: Money is shown in the correct format. P1 · All · Manual
  List<BistAction> DFM_0401({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DFM-0401 · Money is shown in the correct format',
        'A screen with amounts of money',
        '1. View a large amount, a small amount and 0',
        'The thousands separator, the unit and the decimals are as designed and correct for the language',
        seconds,
      );

  /// DFM-0402: Entering money with separators. P1 · All · Manual
  List<BistAction> DFM_0402({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DFM-0402 · Entering money with separators',
        'A money field that accepts whole amounts only (e.g. VND)',
        '1. Type / paste 1.000.000, 1,000,000, 1000000',
        'All three are read as one million; the field shows the amount with the separator of the current language',
        seconds,
      );

  /// DFM-0403: Rounding money. P1 · All · Manual
  List<BistAction> DFM_0403({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DFM-0403 · Rounding money',
        'A calculation that gives decimals (division, percentage)',
        '1. Create the calculation',
        'Rounded as the business rule says; the total matches',
        seconds,
      );

  /// DFM-0404: Percentages and decimal numbers. P2 · All · Manual
  List<BistAction> DFM_0404({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DFM-0404 · Percentages and decimal numbers',
        'A percentage / decimal field',
        '1. Enter a value',
        'The correct decimal separator for the language, the correct number of digits',
        seconds,
      );

  /// DFM-0501: A URL with / without a protocol. P2 · All · Manual
  List<BistAction> DFM_0501({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DFM-0501 · A URL with / without a protocol',
        'A URL field / content with a link',
        '1. Enter vd.vn, https://vd.vn/a?b=1',
        'Recognized correctly; the link can be opened',
        seconds,
      );

  /// DFM-0502: A URL with Vietnamese or unusual characters. P3 · All · Manual
  List<BistAction> DFM_0502({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DFM-0502 · A URL with Vietnamese or unusual characters',
        'A URL field / content with a link',
        '1. Enter a URL with diacritics and spaces',
        'Encoded correctly; the correct page opens',
        seconds,
      );

  /// DFM-0503: OTP and PIN codes. P1 · All · Manual
  List<BistAction> DFM_0503({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DFM-0503 · OTP and PIN codes',
        'An OTP / PIN field',
        '1. Enter the correct number of digits 2. Enter too few digits / include letters',
        'Complete: accepted (submitted by itself if designed); incomplete / wrong: blocked',
        seconds,
      );

  /// DFM-0504: Identifiers (national ID, tax ID, license plate). P2 · All · Manual
  List<BistAction> DFM_0504({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DFM-0504 · Identifiers (national ID, tax ID, license plate)',
        'A code field that has a rule',
        '1. Enter the correct format 2. Enter a wrong length / wrong characters',
        'Correct: accepted; wrong: reported as invalid; leading zeros are not lost',
        seconds,
      );

  // Dates, times, time zones, calendars (data/datetime.md)

  /// DTZ-0101: A date that does not exist. P2 · All · Manual, BIST
  List<BistAction> DTZ_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DTZ-0101 · A date that does not exist',
        'A date field where the date is typed by hand',
        '1. Enter 30/02, 31/04',
        'Reported as invalid',
        seconds,
      );

  /// DTZ-0102: Leap years. P2 · All · Manual
  List<BistAction> DTZ_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DTZ-0102 · Leap years',
        'A date field where the date is typed by hand',
        '1. Enter 29/02 in a leap year and in a year that is not a leap year',
        'Leap year: accepted; ordinary year: reported as invalid',
        seconds,
      );

  /// DTZ-0103: Past / future dates follow the rule. P1 · All · Manual
  List<BistAction> DTZ_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DTZ-0103 · Past / future dates follow the rule',
        'A date of birth, an appointment date',
        '1. Enter a future date as the date of birth 2. Enter a past date for the appointment',
        'Blocked according to the business rule',
        seconds,
      );

  /// DTZ-0104: A date is saved and read back correctly. P0 · All · Manual
  List<BistAction> DTZ_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DTZ-0104 · A date is saved and read back correctly',
        'A record with a date',
        '1. Save it 2. Read it back on another device / on the web',
        'The same date, not shifted by one day',
        seconds,
      );

  /// DTZ-0201: Midnight and the end of the day. P1 · All · Manual
  List<BistAction> DTZ_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DTZ-0201 · Midnight and the end of the day',
        'Data created at 23:59 and at 00:00',
        '1. Create / view it',
        'It belongs to the correct day; statistics by day are correct',
        seconds,
      );

  /// DTZ-0202: The end of the month and of the year. P2 · All · Manual
  List<BistAction> DTZ_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DTZ-0202 · The end of the month and of the year',
        'Data dated 31/12, a monthly repeat on day 31',
        '1. Create / view / repeat it',
        'The month and year change correctly; in a month with 30 days, the repeat on day 31 follows the rule',
        seconds,
      );

  /// DTZ-0203: The first day of the week depends on the region. P3 · All · Manual
  List<BistAction> DTZ_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DTZ-0203 · The first day of the week depends on the region',
        'A week calendar',
        '1. View the calendar',
        'The first day of the week is as designed / correct for the region',
        seconds,
      );

  /// DTZ-0204: Lunar calendar (if there is one). P2 · All · Manual
  List<BistAction> DTZ_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DTZ-0204 · Lunar calendar (if there is one)',
        'A lunar calendar feature',
        '1. Convert some solar dates to lunar dates, including a leap month',
        'The results match the standard lunar calendar',
        seconds,
      );

  /// DTZ-0301: Times are shown in the device's time zone. P1 · All · Manual
  List<BistAction> DTZ_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DTZ-0301 · Times are shown in the device\'s time zone',
        'Data from the server',
        '1. View the time on a device in time zone +7 and on one in another time zone',
        'The correct local time of the device is shown',
        seconds,
      );

  /// DTZ-0302: Changing the time zone while the app is open. P2 · Android, iOS · Manual
  List<BistAction> DTZ_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DTZ-0302 · Changing the time zone while the app is open',
        'The app is open',
        '1. Change the device\'s time zone 2. Come back',
        'The times update correctly',
        seconds,
      );

  /// DTZ-0303: Daylight saving time. P3 · All · Manual
  List<BistAction> DTZ_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DTZ-0303 · Daylight saving time',
        'A time zone with daylight saving time',
        '1. View / schedule a time around the day the clocks change',
        'Times are not shifted / repeated',
        seconds,
      );

  /// DTZ-0304: The device clock is wrong. P2 · All · Manual
  List<BistAction> DTZ_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DTZ-0304 · The device clock is wrong',
        'Automatic time is turned off and the clock is wrong by a few hours / days',
        '1. Create a record, view the list, sign in',
        'The creation time is taken from the server; sorting is correct; sign-in / OTP gives no confusing error',
        seconds,
      );

  /// DTZ-0305: 12 / 24-hour time format. P3 · All · Manual
  List<BistAction> DTZ_0305({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DTZ-0305 · 12 / 24-hour time format',
        'The device is set to 12-hour / 24-hour time',
        '1. View the time in the app',
        'It follows the device setting (as designed)',
        seconds,
      );

  /// DTZ-0401: A scheduled action runs on time. P1 · All · Manual
  List<BistAction> DTZ_0401({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DTZ-0401 · A scheduled action runs on time',
        'A scheduling feature (posting, reminders)',
        '1. Schedule something for a few minutes from now',
        'It runs on time (within an acceptable margin)',
        seconds,
      );

  /// DTZ-0402: Scheduling too soon or too far ahead. P2 · All · Manual
  List<BistAction> DTZ_0402({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DTZ-0402 · Scheduling too soon or too far ahead',
        'A scheduling feature (posting, reminders)',
        '1. Schedule it too soon 2. Schedule it too far ahead, past the limit',
        'The message gives the correct limit',
        seconds,
      );

  /// DTZ-0403: Data expires at the right moment. P1 · All · Manual
  List<BistAction> DTZ_0403({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DTZ-0403 · Data expires at the right moment',
        'Data with an expiry time (code, session, offer)',
        '1. Use it before, at and after the expiry time',
        'Before the expiry time: it can be used; at that time and after it: a message says it has expired',
        seconds,
      );

  /// DTZ-0404: Relative time updates. P3 · All · Manual
  List<BistAction> DTZ_0404({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DTZ-0404 · Relative time updates',
        'The screen shows "just now", "5 minutes ago"',
        '1. Leave the screen open for a few minutes',
        'It updates correctly; past a certain point it changes to a specific date and time (as designed)',
        seconds,
      );

  /// DTZ-0405: A countdown is correct after going to the background. P1 · Android, iOS · Real device
  List<BistAction> DTZ_0405({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DTZ-0405 · A countdown is correct after going to the background',
        'A countdown is running (resend code, timer)',
        '1. Send the app to the background or lock the device for 30 seconds 2. Come back',
        'The remaining time agrees with real time; the 30 seconds have been subtracted from it',
        seconds,
      );

  // Data conversion (data/conversion.md)

  /// DCV-0101: Units are converted correctly. P2 · All · Manual
  List<BistAction> DCV_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCV-0101 · Units are converted correctly',
        'A feature that converts units (kg / g, km / m)',
        '1. Convert back and forth',
        'The values are correct; converting back and forth does not change them',
        seconds,
      );

  /// DCV-0102: Currency and rate conversion. P2 · All · Manual
  List<BistAction> DCV_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCV-0102 · Currency and rate conversion',
        'A conversion feature',
        '1. Convert at the current rate',
        'The correct rate, the correct rounding',
        seconds,
      );

  /// DCV-0103: Rounding is consistent. P1 · All · Manual
  List<BistAction> DCV_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCV-0103 · Rounding is consistent',
        'Totals, averages, percentages',
        '1. Compare the sum of the rounded parts with the overall total',
        'As the business rule says, with no confusing difference',
        seconds,
      );

  /// DCV-0104: Rounding down with a hidden limit. P2 · All · Manual
  List<BistAction> DCV_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCV-0104 · Rounding down with a hidden limit',
        'A calculation that rounds down (interest, reward points)',
        '1. Use a small value',
        'The result is as the business documents say; the hidden limit (upper, lower) is written in those documents',
        seconds,
      );

  /// DCV-0201: A code does not lose its leading zeros. P1 · All · Manual
  List<BistAction> DCV_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCV-0201 · A code does not lose its leading zeros',
        'A code made of digits (postal code, national ID)',
        '1. Enter, save and export it',
        'The leading zeros are kept',
        seconds,
      );

  /// DCV-0202: Large numbers do not lose precision. P2 · Web · Manual
  List<BistAction> DCV_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCV-0202 · Large numbers do not lose precision',
        'A number with 16 digits or more (a long identifier)',
        '1. Save it and read it back on the web',
        'It is not rounded',
        seconds,
      );

  /// DCV-0203: True / false and yes / no are converted correctly. P2 · All · Manual
  List<BistAction> DCV_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCV-0203 · True / false and yes / no are converted correctly',
        'A true / false field',
        '1. Save each value',
        'Each value reads back correctly; null is not confused with false',
        seconds,
      );

  /// DCV-0301: Compressing and resizing do not damage an image. P1 · All · Manual
  List<BistAction> DCV_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCV-0301 · Compressing and resizing do not damage an image',
        'Image upload with compression',
        '1. Upload a large image, an image with a transparent background and a HEIC image',
        'After compression the image has the correct orientation and is sharp enough, and a transparent background does not turn black (as designed)',
        seconds,
      );

  /// DCV-0302: Converting audio and video formats. P1 · All · Manual
  List<BistAction> DCV_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCV-0302 · Converting audio and video formats',
        'Audio / video is recorded and then sent',
        '1. Send it 2. Open it on another platform',
        'It plays on every platform',
        seconds,
      );

  /// DCV-0303: Data from an old API version. P1 · All · Manual
  List<BistAction> DCV_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCV-0303 · Data from an old API version',
        'The new app version reads data created by the old version',
        '1. Open an old record',
        'All of it can be read',
        seconds,
      );

  /// DCV-0304: An old app version reads new data. P2 · All · Manual
  List<BistAction> DCV_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCV-0304 · An old app version reads new data',
        'An old app version that is still supported; the data has a new field',
        '1. Open it with the old app',
        'No crash; unknown fields are ignored',
        seconds,
      );

  // Saving and reading back (data/storage.md)

  /// DST-0101: Every field is read back. P0 · All · Manual, BIST
  List<BistAction> DST_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DST-0101 · Every field is read back',
        'A record was saved with every field filled in',
        '1. Reopen the details and the edit screen',
        'Every field has the value that was saved',
        seconds,
      );

  /// DST-0102: Saving special characters and long text. P1 · All · Manual
  List<BistAction> DST_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DST-0102 · Saving special characters and long text',
        'Data with diacritics, emoji, new lines, a long string',
        '1. Save it 2. Read it back',
        'Unchanged, no characters are lost, no strange characters are added',
        seconds,
      );

  /// DST-0103: User settings are saved. P1 · All · Manual
  List<BistAction> DST_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DST-0103 · User settings are saved',
        'A setting is changed',
        '1. Change it 2. Close the app, reopen it',
        'The setting is still there',
        seconds,
      );

  /// DST-0104: The entered data is not lost when saving fails. P1 · All · Manual
  List<BistAction> DST_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DST-0104 · The entered data is not lost when saving fails',
        'The server has an error during saving',
        '1. Save',
        'An error is shown; the entered data is still there to try again',
        seconds,
      );

  /// DST-0201: Leaving a screen without saving. P1 · All · Manual
  List<BistAction> DST_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DST-0201 · Leaving a screen without saving',
        'Data has been partly entered',
        '1. Leave the screen (Back, switching tabs, a notification)',
        'The app asks / saves a draft by itself, as designed; nothing is lost silently',
        seconds,
      );

  /// DST-0202: A reopened draft has all its data. P1 · All · Manual
  List<BistAction> DST_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DST-0202 · A reopened draft has all its data',
        'There is a draft with text, photos, an audio recording',
        '1. Open the draft',
        'All the text and attachments are there, with the correct size / duration',
        seconds,
      );

  /// DST-0203: Drafts are not mixed up between posts. P2 · All · Manual
  List<BistAction> DST_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DST-0203 · Drafts are not mixed up between posts',
        'Several drafts / several fields for writing',
        '1. Write a draft in two places',
        'Each place keeps its own draft',
        seconds,
      );

  /// DST-0204: The draft is deleted after sending. P2 · All · Manual
  List<BistAction> DST_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ?? _byTester('DST-0204 · The draft is deleted after sending', 'Sending from a draft', '1. Send it successfully', 'The draft is deleted', seconds);

  /// DST-0205: A discarded draft does not come back. P2 · All · Manual, Widget
  List<BistAction> DST_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DST-0205 · A discarded draft does not come back',
        'Something is partly written, and the app asks when leaving the screen',
        '1. Leave the screen 2. Choose Discard 3. Reopen the compose screen',
        'The compose screen is empty',
        seconds,
      );

  /// DST-0301: Data stored on the device is kept after force-quitting the app. P1 · All · Manual
  List<BistAction> DST_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DST-0301 · Data stored on the device is kept after force-quitting the app',
        'Data stored on the device (offline data, settings)',
        '1. Force-quit the app 2. Reopen it',
        'The data is still there',
        seconds,
      );

  /// DST-0302: Data is kept after an app update. P0 · Android, iOS · Real device
  List<BistAction> DST_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DST-0302 · Data is kept after an app update',
        'The old version has data on the device',
        '1. Install the new version over the old version 2. Open it',
        'The data is still there and can be read',
        seconds,
      );

  /// DST-0303: Signing out deletes the account's data. P0 · All · Manual
  List<BistAction> DST_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DST-0303 · Signing out deletes the account\'s data',
        'Signed in, with data on the device',
        '1. Sign out 2. Sign in with another account',
        'No data of the previous account is shown',
        seconds,
      );

  /// DST-0304: Clearing the app data / uninstalling. P2 · Android, iOS · Real device
  List<BistAction> DST_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DST-0304 · Clearing the app data / uninstalling',
        'There is data on the device',
        '1. Clear the app data (Android) / uninstall and reinstall the app',
        'The app works as if it were new, with no errors; the data on the server can be loaded again',
        seconds,
      );

  /// DST-0305: Web: the browser data is cleared. P2 · Web · Manual
  List<BistAction> DST_0305({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DST-0305 · Web: the browser data is cleared',
        'Web, the site data is cleared / private mode',
        '1. Reopen the page',
        'It goes back to the signed-out state, with no errors',
        seconds,
      );

  // Sync and offline (data/sync.md)

  /// DSY-0101: Offline actions are kept. P1 · All · Manual
  List<BistAction> DSY_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DSY-0101 · Offline actions are kept',
        'The app supports offline use; the network is off',
        '1. Do an action',
        'The action is put in a queue and the UI shows "waiting to send" (as designed)',
        seconds,
      );

  /// DSY-0102: Offline actions are kept after closing the app. P1 · All · Manual
  List<BistAction> DSY_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DSY-0102 · Offline actions are kept after closing the app',
        'There are actions waiting to be sent',
        '1. Force-quit the app 2. Reopen it',
        'The queue is still there',
        seconds,
      );

  /// DSY-0103: An app without offline support says so clearly. P1 · All · Manual
  List<BistAction> DSY_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DSY-0103 · An app without offline support says so clearly',
        'The app does not support offline use; the network is off',
        '1. Try to send',
        'A message says there is no connection; the entered data is not lost',
        seconds,
      );

  /// DSY-0104: The queue is full. P3 · All · Manual
  List<BistAction> DSY_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DSY-0104 · The queue is full',
        'The queue has a limit',
        '1. Do more offline actions than the limit',
        'A message says the queue is full; the earlier actions are not lost',
        seconds,
      );

  /// DSY-0201: Waiting actions are sent automatically when back online. P1 · All · Manual
  List<BistAction> DSY_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DSY-0201 · Waiting actions are sent automatically when back online',
        'There are actions waiting to be sent',
        '1. Turn the network on',
        'Sent automatically; the UI no longer shows "waiting to send"',
        seconds,
      );

  /// DSY-0202: Resending does not create duplicates. P0 · All · Manual
  List<BistAction> DSY_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DSY-0202 · Resending does not create duplicates',
        'The network is unstable while sending',
        '1. Send while the network is unstable',
        'The server has only one record for each action',
        seconds,
      );

  /// DSY-0203: Actions are sent in the correct order. P1 · All · Manual
  List<BistAction> DSY_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DSY-0203 · Actions are sent in the correct order',
        'Several waiting actions (create, then edit)',
        '1. Turn the network on',
        'They are done in the correct order; the final result is correct',
        seconds,
      );

  /// DSY-0204: The server rejects a waiting action. P2 · All · Manual
  List<BistAction> DSY_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DSY-0204 · The server rejects a waiting action',
        'An action that is no longer valid when it is sent (the record has been deleted)',
        '1. Turn the network on',
        'The user is told which action could not be sent, and why',
        seconds,
      );

  /// DSY-0205: Sending is not repeated forever when it fails. P2 · All · Tool
  List<BistAction> DSY_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DSY-0205 · Sending is not repeated forever when it fails',
        'The server fails for a long time',
        '1. Leave the app running',
        'Retries back off with longer and longer gaps; the server is not flooded; no battery drain',
        seconds,
      );

  /// DSY-0301: An edit on one device shows on the other. P1 · All · Manual
  List<BistAction> DSY_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DSY-0301 · An edit on one device shows on the other',
        'Signed in with the same account on two devices / on the web',
        '1. Edit / delete on device A 2. Look at device B',
        'B shows the change (at once if it is real-time, or after a refresh)',
        seconds,
      );

  /// DSY-0302: Personal status is synced. P2 · All · Manual
  List<BistAction> DSY_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester('DSY-0302 · Personal status is synced', 'Items were read, liked, saved on device A', '1. Look at them on device B', 'The same status', seconds);

  /// DSY-0303: Syncing to the device's calendar and contacts. P2 · Android, iOS · Real device
  List<BistAction> DSY_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DSY-0303 · Syncing to the device\'s calendar and contacts',
        'A feature that adds to the calendar / contacts',
        '1. Add, edit, delete',
        'The device\'s calendar / contacts update correctly, with no duplicate entries',
        seconds,
      );

  /// DSY-0304: A real-time connection is lost and restored. P1 · All · Manual
  List<BistAction> DSY_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DSY-0304 · A real-time connection is lost and restored',
        'A real-time screen (chat, comments)',
        '1. Turn the network off 2. Have another user send something 3. Turn the network on',
        'All the missed content is shown, with no duplicates',
        seconds,
      );

  // Duplicates (data/duplicate.md)

  /// DDU-0101: A duplicate of a unique key is rejected. P1 · All · Manual, BIST
  List<BistAction> DDU_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DDU-0101 · A duplicate of a unique key is rejected',
        'A unique field; the value already exists',
        '1. Create a record with the same value',
        'A clear message says it is a duplicate (as in DVL-0206); no second record is created',
        seconds,
      );

  /// DDU-0103: Two users create a duplicate at the same time. P2 · All · Manual
  List<BistAction> DDU_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DDU-0103 · Two users create a duplicate at the same time',
        'Two accounts, the same unique value',
        '1. Submit from both at almost the same time',
        'Only one succeeds; the other user gets a message that it is a duplicate',
        seconds,
      );

  /// DDU-0201: Loading more does not repeat items. P1 · All · Manual
  List<BistAction> DDU_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DDU-0201 · Loading more does not repeat items',
        'A list with several pages; new items are added at the top while it is being viewed',
        '1. Scroll to load more',
        'No item appears twice',
        seconds,
      );

  /// DDU-0203: Real-time messages are not shown twice. P1 · All · Manual
  List<BistAction> DDU_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DDU-0203 · Real-time messages are not shown twice',
        'Real-time chat / comments',
        '1. Send a message 2. Lose the connection, then get it back',
        'Your own message is not shown twice',
        seconds,
      );

  /// DDU-0204: No object is shown twice on the screen. P2 · All · Manual
  List<BistAction> DDU_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DDU-0204 · No object is shown twice on the screen',
        'A screen with game characters or participants',
        '1. Go in / leave / go in again',
        'Each object is shown once',
        seconds,
      );

  /// DDU-0301: Duplicate text with precomposed and decomposed diacritics. P2 · All · Manual
  List<BistAction> DDU_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DDU-0301 · Duplicate text with precomposed and decomposed diacritics',
        'The same name entered with two input methods (precomposed / decomposed diacritics)',
        '1. Create the second record',
        'It is treated as a duplicate (as designed)',
        seconds,
      );

  /// DDU-0302: Duplicate text that differs only in uppercase / lowercase or spaces. P2 · All · Manual
  List<BistAction> DDU_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DDU-0302 · Duplicate text that differs only in uppercase / lowercase or spaces',
        'Values that differ only in uppercase / lowercase or in extra spaces',
        '1. Create the record',
        'As designed (for email addresses and usernames it is usually treated as a duplicate)',
        seconds,
      );

  // Integrity and consistency (data/integrity.md)

  /// DIT-0101: A change in one place updates the other places. P1 · All · Manual
  List<BistAction> DIT_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DIT-0101 · A change in one place updates the other places',
        'Data shown in a list, the details, another tab, the search field',
        '1. Edit it in the details 2. Look at the other places',
        'Every place shows the new value',
        seconds,
      );

  /// DIT-0102: A counter matches the list. P1 · All · Manual
  List<BistAction> DIT_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DIT-0102 · A counter matches the list',
        'A counter (number of comments, unread count, badge)',
        '1. Add / delete an item 2. Compare the counter with the list',
        'They match, and the counter updates at once',
        seconds,
      );

  /// DIT-0103: The total matches the details. P1 · All · Manual
  List<BistAction> DIT_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DIT-0103 · The total matches the details',
        'A screen with a total (money, points)',
        '1. Add up the detail rows',
        'The sum equals the total shown',
        seconds,
      );

  /// DIT-0104: The preview matches the content. P2 · All · Manual
  List<BistAction> DIT_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DIT-0104 · The preview matches the content',
        'A list with previews (last message, summary)',
        '1. Edit / delete / withdraw the original content',
        'The preview updates correctly',
        seconds,
      );

  /// DIT-0105: Changing a display name changes it everywhere. P2 · All · Manual
  List<BistAction> DIT_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DIT-0105 · Changing a display name changes it everywhere',
        'A user changes their name / photo',
        '1. Change it 2. View old posts, comments and lists',
        'As designed (every place is updated)',
        seconds,
      );

  /// DIT-0106: Data frozen at a point in time does not follow later changes. P1 · All · Manual
  List<BistAction> DIT_0106({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DIT-0106 · Data frozen at a point in time does not follow later changes',
        'An order, an invoice or a history entry that recorded the price and name at that time',
        '1. Edit the price or the name in the original record 2. View the old order again',
        'The old order keeps the values that were recorded at that time',
        seconds,
      );

  /// DIT-0201: Deleting a parent record. P1 · All · Manual
  List<BistAction> DIT_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DIT-0201 · Deleting a parent record',
        'A record with children (comments, files)',
        '1. Delete the parent',
        'The children are deleted / hidden / kept as designed; no orphaned items are left that cause errors',
        seconds,
      );

  /// DIT-0203: Changing a relationship updates both sides. P2 · All · Manual
  List<BistAction> DIT_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DIT-0203 · Changing a relationship updates both sides',
        'Follow / unfollow, add a friend',
        '1. Change it on side A 2. Look at side B',
        'Both sides match',
        seconds,
      );

  /// DIT-0301: An error in the middle of an action with several steps. P1 · All · Manual
  List<BistAction> DIT_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DIT-0301 · An error in the middle of an action with several steps',
        'An action with several steps (create a post + upload photos)',
        '1. Cut off the network partway',
        'No post without its photos / no orphaned photos are left behind silently; a clear message, and it is possible to retry',
        seconds,
      );

  /// DIT-0302: Closing the app while it is saving. P2 · Android, iOS · Real device
  List<BistAction> DIT_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DIT-0302 · Closing the app while it is saving',
        'Saving is in progress',
        '1. Force-quit the app at once',
        'Next time it opens: either everything was saved or nothing was, and nothing is corrupted',
        seconds,
      );

  // Conflicts when several places edit (data/conflict.md)

  /// DCF-0101: Two devices edit the same record. P1 · All · Manual
  List<BistAction> DCF_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCF-0101 · Two devices edit the same record',
        'The edit screen of the same record is open on devices A and B, and both edit the same field',
        '1. Save on A 2. Then save on B',
        'B is told that the data has changed and chooses which version to keep; A\'s data is not lost without a message',
        seconds,
      );

  /// DCF-0102: The conflict message is easy to understand. P2 · All · Manual
  List<BistAction> DCF_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCF-0102 · The conflict message is easy to understand',
        'Devices A and B are editing the same record, and A has already saved',
        '1. Save on B',
        'It says clearly who made the change / when it was made, and there is a way to reload without losing what B entered',
        seconds,
      );

  /// DCF-0103: Two users edit different fields. P2 · All · Manual
  List<BistAction> DCF_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCF-0103 · Two users edit different fields',
        'Two users edit two different fields of the same record',
        '1. Have both users save',
        'As designed (merged, or a conflict is reported); the other user\'s field is not lost silently; if the project has not recorded its choice, the result is "not tested"',
        seconds,
      );

  /// DCF-0104: Editing offline when the server data has changed. P2 · All · Manual
  List<BistAction> DCF_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCF-0104 · Editing offline when the server data has changed',
        'Edited while offline; in the meantime the version on the server was edited',
        '1. Go back online',
        'As designed (a conflict is reported / an overwrite rule applies); the user knows the result; if the project has not recorded its choice, the result is "not tested"',
        seconds,
      );

  /// DCF-0201: Editing a record that has been deleted. P1 · All · Manual
  List<BistAction> DCF_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCF-0201 · Editing a record that has been deleted',
        'The edit screen is open; another user deletes the record',
        '1. Save',
        'A message says the record no longer exists; it is not created again unexpectedly',
        seconds,
      );

  /// DCF-0202: Acting on a record whose status has changed. P1 · All · Manual
  List<BistAction> DCF_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCF-0202 · Acting on a record whose status has changed',
        'The record was changed to approved / closed somewhere else',
        '1. Do an action that fits the old status',
        'Rejected with a clear reason; the screen updates to the new status',
        seconds,
      );

  /// DCF-0203: Permission is revoked while editing. P2 · All · Manual
  List<BistAction> DCF_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCF-0203 · Permission is revoked while editing',
        'Editing is in progress; the permission is removed',
        '1. Save',
        'Rejected, with a message that the user no longer has permission',
        seconds,
      );

  /// DCF-0204: An old version of the configuration. P3 · All · Manual
  List<BistAction> DCF_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCF-0204 · An old version of the configuration',
        'An action based on an old configuration (a price or rule that has just changed)',
        '1. Submit',
        'As designed (the rule in force at the time of the action applies / a message says a reload is needed)',
        seconds,
      );

  // Large data (data/large_data.md)

  /// DLG-0101: Scrolling a list of thousands of items. P1 · All · Real device
  List<BistAction> DLG_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DLG-0101 · Scrolling a list of thousands of items',
        'A list of thousands of items',
        '1. Scroll and load more many times',
        'Smooth, memory does not keep growing, no crash',
        seconds,
      );

  /// DLG-0102: Searching and filtering a large list. P2 · All · Manual
  List<BistAction> DLG_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DLG-0102 · Searching and filtering a large list',
        'A list of thousands of items',
        '1. Search, filter',
        'Correct results, in an acceptable time',
        seconds,
      );

  /// DLG-0103: A drop-down list with very many values. P2 · All · Manual
  List<BistAction> DLG_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DLG-0103 · A drop-down list with very many values',
        'A select with hundreds of values',
        '1. Open it, scroll, search',
        'It opens quickly and has a search field (as designed)',
        seconds,
      );

  /// DLG-0201: A very long post / message. P2 · All · Manual
  List<BistAction> DLG_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DLG-0201 · A very long post / message',
        'Content up to the maximum limit',
        '1. Open it, scroll',
        'All of it is shown (with "See more" if designed); the app does not hang',
        seconds,
      );

  /// DLG-0202: A very long conversation. P2 · All · Manual
  List<BistAction> DLG_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DLG-0202 · A very long conversation',
        'A conversation with thousands of messages',
        '1. Open it, scroll to the top, search for an old message',
        'It loads gradually and smoothly; jumping to the old message works',
        seconds,
      );

  /// DLG-0203: Many photos in one item. P2 · All · Manual
  List<BistAction> DLG_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DLG-0203 · Many photos in one item',
        'An item with the maximum number of photos',
        '1. Open it, swipe through the photos',
        'Shown correctly; memory does not grow too much',
        seconds,
      );

  /// DLG-0301: Opening the app with an account that has a lot of data. P2 · All · Real device
  List<BistAction> DLG_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DLG-0301 · Opening the app with an account that has a lot of data',
        'An account used for a long time',
        '1. Open the app',
        'It starts within the project\'s threshold',
        seconds,
      );

  /// DLG-0302: Data stored on the device grows over time. P3 · Android, iOS · Manual
  List<BistAction> DLG_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DLG-0302 · Data stored on the device grows over time',
        'Long use, a lot of cache',
        '1. Check how much storage the app uses',
        'There is a limit / it can be cleared',
        seconds,
      );

  /// DLG-0303: Uploading and downloading large files. P1 · All · Manual
  List<BistAction> DLG_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DLG-0303 · Uploading and downloading large files',
        'A file close to the size limit',
        '1. Upload it 2. Download it',
        'Progress is shown; the transfer can finish and can be canceled',
        seconds,
      );

  // Import and export (data/import_export.md)

  /// DIE-0101: Downloading the template file. P2 · All · Manual
  List<BistAction> DIE_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DIE-0101 · Downloading the template file',
        'An import feature with a template file',
        '1. Download the template file 2. Open it',
        'It opens, has the correct columns and includes instructions',
        seconds,
      );

  /// DIE-0102: Importing a file that follows the template. P1 · All · Manual, BIST
  List<BistAction> DIE_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DIE-0102 · Importing a file that follows the template',
        'A file that follows the template, with valid data',
        '1. Import it',
        'All the rows are imported; a message gives the number of rows that succeeded',
        seconds,
      );

  /// DIE-0103: Importing a file with faulty rows. P1 · All · Manual
  List<BistAction> DIE_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DIE-0103 · Importing a file with faulty rows',
        'A file with a few rows of wrong data',
        '1. Import it',
        'Errors are reported by row, with the reason; whether the correct rows are imported is as designed (all or nothing, or row by row); if the project has not recorded its choice, the result is "not tested"',
        seconds,
      );

  /// DIE-0104: Importing a file with a wrong template, a wrong format or no data. P1 · All · Manual
  List<BistAction> DIE_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DIE-0104 · Importing a file with a wrong template, a wrong format or no data',
        'A file with a missing column / of the wrong type / with 0 rows',
        '1. Import it',
        'A clear message; nothing is imported',
        seconds,
      );

  /// DIE-0105: Importing a large file. P2 · All · Manual
  List<BistAction> DIE_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DIE-0105 · Importing a large file',
        'One file at the limit and one file over the limit on the number of rows or the size',
        '1. Import each file',
        'At the limit: it can be imported and progress is shown; over the limit: a message is shown',
        seconds,
      );

  /// DIE-0106: Importing Vietnamese text, dates and numbers. P1 · All · Manual
  List<BistAction> DIE_0106({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DIE-0106 · Importing Vietnamese text, dates and numbers',
        'A file with diacritics, dates in several formats, numbers with separators',
        '1. Import it',
        'Text, dates and numbers are read correctly',
        seconds,
      );

  /// DIE-0107: Importing duplicates. P2 · All · Manual
  List<BistAction> DIE_0107({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DIE-0107 · Importing duplicates',
        'A file with rows that duplicate each other / duplicate existing data',
        '1. Import it',
        'Duplicates are handled as designed, with a clear message',
        seconds,
      );

  /// DIE-0201: The exported file can be opened. P1 · All · Manual
  List<BistAction> DIE_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DIE-0201 · The exported file can be opened',
        'A list with data',
        '1. Export it 2. Open the file with Excel / a viewer app',
        'It opens, with the correct file name and the correct format',
        seconds,
      );

  /// DIE-0202: The export has all the data that the filter shows. P1 · All · Manual
  List<BistAction> DIE_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DIE-0202 · The export has all the data that the filter shows',
        'A filter is on',
        '1. Look at the export button 2. Export, open the file',
        'The export button states its scope; the file has exactly the filtered rows (or all rows, as designed), with all the columns; if the project has not recorded its choice, the result is "not tested"',
        seconds,
      );

  /// DIE-0203: Vietnamese text, numbers and dates in the exported file. P1 · All · Manual
  List<BistAction> DIE_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DIE-0203 · Vietnamese text, numbers and dates in the exported file',
        'Data with diacritics, amounts of money, dates',
        '1. Export 2. Open the file with Excel',
        'No garbled characters, numbers are real numbers (they can be added up), dates are in the correct format',
        seconds,
      );

  /// DIE-0204: Exporting an empty list. P3 · All · Manual
  List<BistAction> DIE_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ?? _byTester('DIE-0204 · Exporting an empty list', 'There is no data', '1. Export', 'The file has the column header row and no data rows', seconds);

  /// DIE-0205: Exporting a lot of data. P2 · All · Manual
  List<BistAction> DIE_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester('DIE-0205 · Exporting a lot of data', 'Tens of thousands of rows', '1. Export', 'It finishes, shows progress and does not hang', seconds);

  /// DIE-0206: Saving / sharing the exported file on a phone. P2 · Android, iOS · Real device
  List<BistAction> DIE_0206({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DIE-0206 · Saving / sharing the exported file on a phone',
        'A phone app',
        '1. Export 2. Save to Files / share',
        'It can be saved, and it can be opened from another app',
        seconds,
      );

  // Cache and temporary data (data/cache.md)

  /// DCH-0101: Cached data is shown first, then updated. P2 · All · Manual
  List<BistAction> DCH_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCH-0101 · Cached data is shown first, then updated',
        'The screen was opened before',
        '1. Reopen it',
        'The old data appears at once, then it is updated with the new data (as designed)',
        seconds,
      );

  /// DCH-0102: Old data is not shown forever. P1 · All · Manual
  List<BistAction> DCH_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCH-0102 · Old data is not shown forever',
        'The data has changed on the server',
        '1. Open the screen / pull to refresh',
        'The new data is shown; the cache does not hide the new data',
        seconds,
      );

  /// DCH-0103: The cache is not mixed between accounts. P0 · All · Manual
  List<BistAction> DCH_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCH-0103 · The cache is not mixed between accounts',
        'Signed out, then signed in with another account',
        '1. Open the screens',
        'No cached data of the previous account is shown',
        seconds,
      );

  /// DCH-0104: The cache while offline. P2 · All · Manual
  List<BistAction> DCH_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCH-0104 · The cache while offline',
        'There is cached data; the network is off',
        '1. Open the screen',
        'The cached data is shown with a message that the app is offline (as designed)',
        seconds,
      );

  /// DCH-0105: An image changes but its URL stays the same. P2 · All · Manual
  List<BistAction> DCH_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCH-0105 · An image changes but its URL stays the same',
        'A user has changed their avatar',
        '1. Look at it on the different screens',
        'The new image is shown (not stuck on the old one)',
        seconds,
      );

  /// DCH-0201: The new version loads after it is deployed. P1 · Web · Manual
  List<BistAction> DCH_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCH-0201 · The new version loads after it is deployed',
        'The browser has opened the old version before',
        '1. Deploy the new version 2. Reload the page',
        'The new version runs (the old version is no longer in the cache)',
        seconds,
      );

  /// DCH-0202: A page is already open when a new version comes out. P2 · Web · Manual
  List<BistAction> DCH_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCH-0202 · A page is already open when a new version comes out',
        'A tab has had the old version open for a long time',
        '1. Deploy the new version 2. Keep using the old tab',
        'A message says there is a new version / the page reloads by itself, with no errors from mixing the two versions (as in CAV)',
        seconds,
      );

  /// DCH-0301: Clearing the cache in the app. P2 · All · Manual
  List<BistAction> DCH_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCH-0301 · Clearing the cache in the app',
        'The settings have "Clear cache"',
        '1. Clear it 2. Use the app again',
        'The size goes down; the app works correctly and loads the data again',
        seconds,
      );

  /// DCH-0302: The cache is cleared from the device settings. P2 · Android · Manual
  List<BistAction> DCH_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCH-0302 · The cache is cleared from the device settings',
        'The app has data in its cache',
        '1. Clear the app\'s cache in the device settings 2. Open the app',
        'No errors, no loss of important data (data that is not cache)',
        seconds,
      );

  /// DCH-0303: The cache clears old data when it is full. P3 · All · Manual
  List<BistAction> DCH_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCH-0303 · The cache clears old data when it is full',
        'The cache has a size limit and is nearly full after viewing many images and videos',
        '1. View more images and videos 2. Look at the size of the cache',
        'Old data is cleared and the size does not go over the limit (as designed)',
        seconds,
      );

  /// DCH-0304: The storage page fits the platform. P3 · All · Manual
  List<BistAction> DCH_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DCH-0304 · The storage page fits the platform',
        'The storage management screen',
        '1. View it on the web and in the app',
        'Only the options that apply to that platform are shown',
        seconds,
      );

  // Unicode text (data/text_unicode.md)

  /// DUC-0101: Text with diacritics is saved and shown correctly. P0 · All · Manual
  List<BistAction> DUC_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DUC-0101 · Text with diacritics is saved and shown correctly',
        'A text field',
        '1. Enter a sentence with all the diacritics 2. Save 3. View it on every platform',
        'Unchanged and shown correctly',
        seconds,
      );

  /// DUC-0102: Precomposed and decomposed diacritics. P2 · All · Manual
  List<BistAction> DUC_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DUC-0102 · Precomposed and decomposed diacritics',
        'The same word entered in the two encodings',
        '1. Save 2. Search 3. Check for duplicates',
        'Searching for one finds the other; the duplicate check is correct (NFC normalization)',
        seconds,
      );

  /// DUC-0103: Searching with / without diacritics, in uppercase / lowercase. P1 · All · Manual
  List<BistAction> DUC_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DUC-0103 · Searching with / without diacritics, in uppercase / lowercase',
        'Data with diacritics',
        '1. Search using text without diacritics, using uppercase text',
        'As designed (usually the data is found)',
        seconds,
      );

  /// DUC-0104: Sorting by the Vietnamese alphabet. P2 · All · Manual
  List<BistAction> DUC_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DUC-0104 · Sorting by the Vietnamese alphabet',
        'A list of Vietnamese names',
        '1. Sort A–Z',
        'The correct Vietnamese order (Đ after D…)',
        seconds,
      );

  /// DUC-0201: Single and combined emoji. P1 · All · Manual
  List<BistAction> DUC_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DUC-0201 · Single and combined emoji',
        'A text field that allows emoji',
        '1. Enter a single emoji, a combined emoji (family, skin tone), a flag 2. Save, view',
        'Each one is shown correctly as one visible character and is not split',
        seconds,
      );

  /// DUC-0202: Truncating text that has emoji. P2 · All · Manual
  List<BistAction> DUC_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DUC-0202 · Truncating text that has emoji',
        'Long text with an emoji at the place where it is truncated',
        '1. Look at the place where the text is truncated with "…"',
        'No emoji is cut in half (no broken character appears)',
        seconds,
      );

  /// DUC-0203: Deleting an emoji. P2 · All · Manual
  List<BistAction> DUC_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ?? _byTester('DUC-0203 · Deleting an emoji', 'A field with a combined emoji', '1. Press Backspace once', 'The whole emoji is deleted', seconds);

  /// DUC-0204: Formatting text that has emoji. P2 · All · Manual
  List<BistAction> DUC_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DUC-0204 · Formatting text that has emoji',
        'An editor with bold / italic',
        '1. Select a passage with emoji 2. Apply the formatting 3. Select it again, apply it again',
        'No extra characters appear',
        seconds,
      );

  /// DUC-0301: Invisible characters. P2 · All · Manual
  List<BistAction> DUC_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DUC-0301 · Invisible characters',
        'A string with non-breaking spaces and zero-width characters',
        '1. Enter / paste it 2. Save, check for duplicates',
        'The UI does not break; the duplicate check / required check cannot be bypassed (as in DNL-0103)',
        seconds,
      );

  /// DUC-0302: Right-to-left text. P3 · All · Manual
  List<BistAction> DUC_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DUC-0302 · Right-to-left text',
        'An Arabic / Hebrew string mixed with Vietnamese',
        '1. Enter it 2. View it',
        'Shown in the correct direction; the Vietnamese part is not scrambled',
        seconds,
      );

  /// DUC-0303: Stacked combining characters (Zalgo). P3 · All · Manual
  List<BistAction> DUC_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DUC-0303 · Stacked combining characters (Zalgo)',
        'A string with many stacked marks',
        '1. Enter it 2. View it in a list',
        'It does not overflow onto other lines (as designed: truncated / limited)',
        seconds,
      );

  /// DUC-0304: Special characters used for formatting (Markdown, @, #). P2 · All · Manual
  List<BistAction> DUC_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DUC-0304 · Special characters used for formatting (Markdown, @, #)',
        'An editor that supports mentions, tags, Markdown',
        '1. Enter special characters that are not meant as formatting',
        'Shown exactly as typed; a mention / tag is made only when the syntax is correct',
        seconds,
      );

  // Files, images, audio, video (data/media_file.md)

  /// DMD-0101: Allowed file types are accepted. P1 · All · Manual
  List<BistAction> DMD_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester('DMD-0101 · Allowed file types are accepted', 'A list of allowed file types', '1. Upload each type', 'All of them are accepted', seconds);

  /// DMD-0102: File types that are not allowed are rejected. P1 · All · Manual
  List<BistAction> DMD_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DMD-0102 · File types that are not allowed are rejected',
        'A list of allowed file types',
        '1. Upload a type that is not allowed',
        'A clear message says which types are allowed',
        seconds,
      );

  /// DMD-0201: A corrupted file. P1 · All · Manual
  List<BistAction> DMD_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DMD-0201 · A corrupted file',
        'A file with corrupted content but the correct extension',
        '1. Upload / open it',
        'A message says it cannot be read; no crash',
        seconds,
      );

  /// DMD-0203: A file extension that does not match the content. P1 · All · Manual
  List<BistAction> DMD_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DMD-0203 · A file extension that does not match the content',
        'The file\'s extension was changed (e.g. .exe to .jpg)',
        '1. Upload it',
        'Rejected (the real content is checked)',
        seconds,
      );

  /// DMD-0204: Unusual file names. P2 · All · Manual
  List<BistAction> DMD_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DMD-0204 · Unusual file names',
        'File names: very long, with diacritics, with special characters, without an extension',
        '1. Upload the file 2. View it, download it',
        'The name is shown correctly (truncated with "…" if it is long); the downloaded file has the correct name',
        seconds,
      );

  /// DMD-0205: A very long video, a very large image. P2 · All · Manual
  List<BistAction> DMD_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DMD-0205 · A very long video, a very large image',
        'As in DBV-04, UIC-0301',
        '1. Choose it',
        'Handled correctly; the app does not hang',
        seconds,
      );

  /// DMD-0301: File size and duration are shown correctly. P2 · All · Manual
  List<BistAction> DMD_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DMD-0301 · File size and duration are shown correctly',
        'A file that was sent / a draft with a file',
        '1. View the file information, reopen the draft',
        'The size and duration are correct and do not become 0',
        seconds,
      );

  /// DMD-0302: A sent file opens on every platform. P1 · All · Manual
  List<BistAction> DMD_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DMD-0302 · A sent file opens on every platform',
        'A file sent from iOS and opened on Android / the web, and the other way around',
        '1. Open it',
        'It can be opened / played / downloaded',
        seconds,
      );

  /// DMD-0303: Downloading a file to the device. P2 · All · Real device
  List<BistAction> DMD_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DMD-0303 · Downloading a file to the device',
        'A download button',
        '1. Download the file 2. Open it with another app',
        'It is saved in the right place and can be opened',
        seconds,
      );

  /// DMD-0304: Previewing a file. P2 · All · Manual
  List<BistAction> DMD_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'DMD-0304 · Previewing a file',
        'A PDF file, an Office file, an image',
        '1. Tap the file',
        'The content of the file can be viewed, with no error',
        seconds,
      );

  // Startup and initialization (reliability/init.md)

  /// RIN-0101: First launch after installing. P0 · All · Real device
  List<BistAction> RIN_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RIN-0101 · First launch after installing',
        'A new install',
        '1. Open the app',
        'The welcome screen, permission requests and sign-in come in the designed order; no crash',
        seconds,
      );

  /// RIN-0102: First launch after an update. P0 · Android, iOS · Real device
  List<BistAction> RIN_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RIN-0102 · First launch after an update',
        'The new version is installed over an old version that has data',
        '1. Open the app',
        'No crash; the data is still there and the user is still signed in',
        seconds,
      );

  /// RIN-0103: The first-launch tutorial does not show again. P2 · All · Manual
  List<BistAction> RIN_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RIN-0103 · The first-launch tutorial does not show again',
        'The user has already gone through the welcome screen / tutorial',
        '1. Close the app and reopen it',
        'It does not show again (unless the design says so)',
        seconds,
      );

  /// RIN-0104: Denying permissions on the first launch. P1 · Android, iOS · Real device
  List<BistAction> RIN_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RIN-0104 · Denying permissions on the first launch',
        'First launch, the permission dialogs show',
        '1. Deny every permission',
        'The user can still get into the app, and features that need a permission show a clear message',
        seconds,
      );

  /// RIN-0201: Opening the app while offline. P1 · All · Manual
  List<BistAction> RIN_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RIN-0201 · Opening the app while offline',
        'The network is off; the user signed in earlier',
        '1. Open the app',
        'Saved data or an error screen with a way to retry shows; the app is not stuck on the startup screen',
        seconds,
      );

  /// RIN-0202: Opening the app when the server has an error / is under maintenance. P1 · All · Manual
  List<BistAction> RIN_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RIN-0202 · Opening the app when the server has an error / is under maintenance',
        'The DEV server returns an error / is in maintenance mode',
        '1. Open the app',
        'A clear message (maintenance, try again later); the app is not stuck',
        seconds,
      );

  /// RIN-0203: Opening the app on a very slow network. P2 · All · Manual
  List<BistAction> RIN_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RIN-0203 · Opening the app on a very slow network',
        'The network has limited bandwidth',
        '1. Open the app',
        'There is a loading indicator, the waiting time has a limit, the app is not stuck forever',
        seconds,
      );

  /// RIN-0204: Web: loading the page for the first time. P1 · Web · Manual
  List<BistAction> RIN_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RIN-0204 · Web: loading the page for the first time',
        'Web, a clean browser',
        '1. Open the page',
        'The startup screen is not stuck at the logo; when loading finishes, the correct screen opens',
        seconds,
      );

  /// RIN-0301: The session has expired when the app opens. P1 · All · Manual
  List<BistAction> RIN_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RIN-0301 · The session has expired when the app opens',
        'The token has expired',
        '1. Open the app',
        'The session is refreshed automatically, or the app clearly goes to the sign-in screen (no repeated errors)',
        seconds,
      );

  /// RIN-0302: The account is locked / deleted. P2 · All · Manual
  List<BistAction> RIN_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RIN-0302 · The account is locked / deleted',
        'The account was locked or deleted while the app was closed',
        '1. Open the app',
        'A clear message, and the app goes to the sign-in screen',
        seconds,
      );

  /// RIN-0303: Opening from a notification when the app is closed. P1 · Android, iOS · Real device
  List<BistAction> RIN_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RIN-0303 · Opening from a notification when the app is closed',
        'The app has been force-quit; there is a notification',
        '1. Tap the notification',
        'The correct screen for the notification opens, no crash',
        seconds,
      );

  /// RIN-0305: Reopening the app quickly again and again. P3 · Android, iOS · Manual
  List<BistAction> RIN_0305({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RIN-0305 · Reopening the app quickly again and again',
        'The app',
        '1. Open the app, force-quit it and reopen it 5 times quickly',
        'No crash, no hang',
        seconds,
      );

  // App lifecycle (reliability/lifecycle.md)

  /// RLC-0101: Coming back right away keeps everything the same. P0 · Android, iOS · Manual
  List<BistAction> RLC_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RLC-0101 · Coming back right away keeps everything the same',
        'Any screen, with entered data',
        '1. Send the app to the background 2. Come back right away',
        'The same screen, the same entered data, the same scroll position',
        seconds,
      );

  /// RLC-0102: Coming back after a few hours. P1 · Android, iOS · Real device
  List<BistAction> RLC_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RLC-0102 · Coming back after a few hours',
        'The app has been in the background for a long time',
        '1. Come back',
        'The app returns to the screen that was being viewed; an app that locks itself after some time returns to its lock screen; the data is refreshed',
        seconds,
      );

  /// RLC-0103: Switching apps quickly many times. P2 · Android, iOS · Real device
  List<BistAction> RLC_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RLC-0103 · Switching apps quickly many times',
        'The app is open',
        '1. Switch back and forth quickly 5 times',
        'No crash, no stuck keyboard / overlay',
        seconds,
      );

  /// RLC-0104: Data is refreshed when coming back. P2 · All · Manual
  List<BistAction> RLC_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RLC-0104 · Data is refreshed when coming back',
        'The data changed while the app was in the background',
        '1. Come back',
        'The data is updated (automatically / by pull to refresh, as designed)',
        seconds,
      );

  /// RLC-0105: Web: switching tabs, minimizing the window. P2 · Web · Manual
  List<BistAction> RLC_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RLC-0105 · Web: switching tabs, minimizing the window',
        'Web',
        '1. Switch to another tab for a long time, then come back 2. Minimize the window for a long time, then restore it',
        'The real-time connection is restored, the data is updated, no error',
        seconds,
      );

  /// RLC-0201: Locking and unlocking the device. P1 · Android, iOS · Real device
  List<BistAction> RLC_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RLC-0201 · Locking and unlocking the device',
        'The app is open',
        '1. Lock the device 2. Unlock it',
        'Unlocking returns to the correct screen; the data being entered and the scroll position are kept; the user is not signed out',
        seconds,
      );

  /// RLC-0202: Locking the device during playback / a countdown. P1 · Android, iOS · Real device
  List<BistAction> RLC_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RLC-0202 · Locking the device during playback / a countdown',
        'Audio is playing / a countdown is running',
        '1. Lock the device',
        'As designed (continues / stops); after unlocking, the state shown is correct',
        seconds,
      );

  /// RLC-0203: The display does not turn off by itself when it must stay on. P2 · Android, iOS · Real device
  List<BistAction> RLC_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RLC-0203 · The display does not turn off by itself when it must stay on',
        'A screen that needs the display to stay on (watching a video, a call, meditation)',
        '1. Leave the device alone for longer than its screen timeout',
        'The display stays on (as designed); after you leave the screen, the display behaves normally again',
        seconds,
      );

  /// RLC-0301: Going to the background while sending. P1 · Android, iOS · Real device
  List<BistAction> RLC_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RLC-0301 · Going to the background while sending',
        'Send was tapped, and the app was sent to the background immediately',
        '1. Come back after a few seconds',
        'Sending has finished / continues / shows a clear error; nothing is lost, nothing is duplicated',
        seconds,
      );

  /// RLC-0302: Going to the background while uploading a large file. P1 · Android, iOS · Real device
  List<BistAction> RLC_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RLC-0302 · Going to the background while uploading a large file',
        'An upload is in progress',
        '1. Send the app to the background 2. Come back',
        'As designed (continues in the background / pauses / shows a message)',
        seconds,
      );

  /// RLC-0303: Going to the background while recording audio / video. P1 · Android, iOS · Real device
  List<BistAction> RLC_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RLC-0303 · Going to the background while recording audio / video',
        'Recording is in progress',
        '1. Send the app to the background',
        'As designed (stops and keeps the recording / continues); no data is lost',
        seconds,
      );

  /// RLC-0304: Going to the background with a dialog / keyboard / sheet open. P1 · Android, iOS · Real device
  List<BistAction> RLC_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RLC-0304 · Going to the background with a dialog / keyboard / sheet open',
        'A layer is open',
        '1. Send the app to the background 2. Come back',
        'The dialog or sheet is still open, and what was entered is still there; the keyboard and the overlay are not stuck',
        seconds,
      );

  /// RLC-0402: An incoming call when the app is closed and the device is locked. P0 · Android, iOS · Real device
  List<BistAction> RLC_0402({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RLC-0402 · An incoming call when the app is closed and the device is locked',
        'The app has been closed, the device is locked',
        '1. Have another user call this account in the app',
        'The incoming call screen shows / it rings, as is standard on the operating system',
        seconds,
      );

  /// RLC-0403: Periodic background tasks. P3 · Android, iOS · Real device
  List<BistAction> RLC_0403({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RLC-0403 · Periodic background tasks',
        'An app that syncs in the background',
        '1. Leave the app in the background for a long time, with Doze / battery saving on',
        'The tasks run within the limits of the operating system; no abnormal battery drain',
        seconds,
      );

  // Interruptions (reliability/interruption.md)

  /// RIR-0101: A phone call while the app is in use. P1 · Android, iOS · Real device
  List<BistAction> RIR_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RIR-0101 · A phone call while the app is in use',
        'Something is being entered / viewed / played',
        '1. Receive a call and answer it 2. End it and come back',
        'The data is still there; playback pauses, then continues as designed',
        seconds,
      );

  /// RIR-0102: Declining a call. P2 · Android, iOS · Real device
  List<BistAction> RIR_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RIR-0102 · Declining a call',
        'Something is being entered / viewed / played, and a call comes in',
        '1. Decline the call',
        'The app does not get into a strange state',
        seconds,
      );

  /// RIR-0103: A call from another app during a call in the app. P1 · Android, iOS · Real device
  List<BistAction> RIR_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RIR-0103 · A call from another app during a call in the app',
        'A voice / video call is in progress in the app',
        '1. Receive another call',
        'It is handled in the standard way (hold / end / switch), and the sound is not lost when you come back',
        seconds,
      );

  /// RIR-0104: A call while recording audio / video. P1 · Android, iOS · Real device
  List<BistAction> RIR_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RIR-0104 · A call while recording audio / video',
        'Recording is in progress',
        '1. Receive a call',
        'Recording stops, and the part already recorded is kept (as designed)',
        seconds,
      );

  /// RIR-0201: A notification from another app shows on top. P3 · Android, iOS · Real device
  List<BistAction> RIR_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RIR-0201 · A notification from another app shows on top',
        'The app is open',
        '1. Receive a notification from another app 2. Ignore it',
        'The app\'s state does not change',
        seconds,
      );

  /// RIR-0202: Tapping another app's notification, then coming back. P2 · Android, iOS · Real device
  List<BistAction> RIR_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RIR-0202 · Tapping another app\'s notification, then coming back',
        'You are in the middle of entering something',
        '1. Tap a notification from another app 2. Come back',
        'The app comes back on the correct screen; the text being entered and the scroll position are kept',
        seconds,
      );

  /// RIR-0203: System dialog (low battery, update). P3 · Android, iOS · Real device
  List<BistAction> RIR_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RIR-0203 · System dialog (low battery, update)',
        'The app is open',
        '1. Let a system dialog appear 2. Close it',
        'The app continues normally',
        seconds,
      );

  /// RIR-0204: The device's alarm or timer rings. P3 · Android, iOS · Real device
  List<BistAction> RIR_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RIR-0204 · The device\'s alarm or timer rings',
        'Audio is playing',
        '1. Let the alarm ring 2. Turn it off',
        'The app\'s audio pauses, then continues as designed',
        seconds,
      );

  /// RIR-0205: Siri / voice assistant. P3 · Android, iOS · Real device
  List<BistAction> RIR_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RIR-0205 · Siri / voice assistant',
        'The app is open',
        '1. Start the assistant 2. Exit the assistant',
        'Leaving the assistant returns to the correct screen; the data being entered is still there',
        seconds,
      );

  /// RIR-0301: Plugging in / unplugging the charger. P3 · Android, iOS · Real device
  List<BistAction> RIR_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RIR-0301 · Plugging in / unplugging the charger',
        'The app is open',
        '1. Plug in / unplug the charger',
        'No effect (except for battery saving mode)',
        seconds,
      );

  /// RIR-0302: Unplugging the headphones during playback. P2 · Android, iOS · Real device
  List<BistAction> RIR_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RIR-0302 · Unplugging the headphones during playback',
        'Audio is playing through headphones',
        '1. Unplug the headphones',
        'Playback stops (as is standard on the operating system)',
        seconds,
      );

  /// RIR-0303: Connecting / disconnecting Bluetooth. P2 · Android, iOS · Real device
  List<BistAction> RIR_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RIR-0303 · Connecting / disconnecting Bluetooth',
        'Something is playing / a call is in progress',
        '1. Connect / disconnect Bluetooth headphones',
        'The sound moves to the correct device',
        seconds,
      );

  /// RIR-0304: Turning airplane mode on / off, changing networks. P1 · Android, iOS · Real device
  List<BistAction> RIR_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RIR-0304 · Turning airplane mode on / off, changing networks',
        'The app is in use',
        '1. Turn airplane mode on 2. Turn it off 3. Switch from Wi-Fi to mobile data',
        'The app clearly says there is no connection; once back online it reloads by itself or retrying works; the entered data is still there',
        seconds,
      );

  // Losing and regaining the network, server errors (reliability/network_recovery.md)

  /// RNW-0101: Losing the connection while a list is loading. P1 · All · Manual
  List<BistAction> RNW_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RNW-0101 · Losing the connection while a list is loading',
        'Loading is in progress',
        '1. Turn the network off',
        'Loading stops, an error with a way to retry shows; the data already there is kept',
        seconds,
      );

  /// RNW-0102: Losing the connection while sending. P0 · All · Manual
  List<BistAction> RNW_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RNW-0102 · Losing the connection while sending',
        'Send was tapped',
        '1. Turn the network off at once',
        'A message says that it could not be sent / it is put in a queue (as designed); the data is not lost',
        seconds,
      );

  /// RNW-0103: There is an offline indicator. P2 · All · Manual
  List<BistAction> RNW_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RNW-0103 · There is an offline indicator',
        'Offline',
        '1. Look at the app',
        'An offline indicator shows (as designed); actions that need the network show a clear message',
        seconds,
      );

  /// RNW-0201: Reloading works once back online. P1 · All · Manual
  List<BistAction> RNW_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RNW-0201 · Reloading works once back online',
        'A network error screen is showing',
        '1. Turn the network on',
        'It reloads automatically, or the retry button works',
        seconds,
      );

  /// RNW-0202: The real-time connection is restored. P1 · All · Manual
  List<BistAction> RNW_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RNW-0202 · The real-time connection is restored',
        'A chat / live screen',
        '1. Turn the network off 2. Turn it back on',
        'It reconnects and receives all the missed data (as in DSY-0304)',
        seconds,
      );

  /// RNW-0203: The session is still there when back online. P2 · All · Manual
  List<BistAction> RNW_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RNW-0203 · The session is still there when back online',
        'Offline for a long time',
        '1. Turn the network on',
        'The user is not signed out without a good reason',
        seconds,
      );

  /// RNW-0301: Turning the network on and off repeatedly. P2 · All · Manual
  List<BistAction> RNW_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RNW-0301 · Turning the network on and off repeatedly',
        'The app is in use',
        '1. Turn the network on / off many times within 30 seconds',
        'No crash, no duplicate data, no flood of error messages',
        seconds,
      );

  /// RNW-0302: Very slow network. P1 · All · Manual
  List<BistAction> RNW_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RNW-0302 · Very slow network',
        'Low bandwidth, high latency',
        '1. Go through the main flow',
        'A loading indicator shows, a message shows when the wait times out, no hang',
        seconds,
      );

  /// RNW-0303: Switching from Wi-Fi to mobile data partway. P2 · Android, iOS · Real device
  List<BistAction> RNW_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RNW-0303 · Switching from Wi-Fi to mobile data partway',
        'Loading / sending is in progress',
        '1. Move out of Wi-Fi range',
        'Loading / sending does not have to start over from the beginning; no data is lost',
        seconds,
      );

  /// RNW-0402: The server does not respond (timeout). P1 · All · Manual
  List<BistAction> RNW_0402({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RNW-0402 · The server does not respond (timeout)',
        'The server hangs',
        '1. Do an action',
        'A message shows when the wait times out, no endless spinner',
        seconds,
      );

  // Errors, exceptions, hangs (reliability/error_exception.md)

  /// RER-0101: An error on one screen does not crash the app. P0 · All · Manual
  List<BistAction> RER_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RER-0101 · An error on one screen does not crash the app',
        'A screen that hits an unexpected error',
        '1. Open the screen',
        'The screen shows a friendly error, and the other screens can still be used',
        seconds,
      );

  /// RER-0102: Strange data from the server. P1 · All · Manual
  List<BistAction> RER_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RER-0102 · Strange data from the server',
        'A missing field, a wrong type, an unexpected value (on DEV)',
        '1. Open the screen that shows that data',
        'No crash; a default is shown / the field is hidden (as in DNL-0201)',
        seconds,
      );

  /// RER-0103: An error while using a native feature. P2 · Android, iOS · Real device
  List<BistAction> RER_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RER-0103 · An error while using a native feature',
        'The camera, the microphone or a sensor is taken by another app / fails',
        '1. Use the feature',
        'A clear message, no crash',
        seconds,
      );

  /// RER-0104: A supporting service fails. P2 · All · Manual
  List<BistAction> RER_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RER-0104 · A supporting service fails',
        'A third-party service (maps, payment, social sign-in) fails',
        '1. Use the app',
        'The rest of the app still works',
        seconds,
      );

  /// RER-0201: A processing state always ends. P1 · All · Manual
  List<BistAction> RER_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RER-0201 · A processing state always ends',
        'An action that fails partway',
        '1. Cause the error',
        'It ends with success / an error / a cancellation; no endless spinner',
        seconds,
      );

  /// RER-0202: An overlay that blocks taps is removed when there is an error. P1 · All · Manual
  List<BistAction> RER_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RER-0202 · An overlay that blocks taps is removed when there is an error',
        'An action with a full-screen overlay',
        '1. Cause an error',
        'The overlay disappears, and the app can still be used',
        seconds,
      );

  /// RER-0203: The UI does not hang during heavy processing. P1 · All · Real device
  List<BistAction> RER_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RER-0203 · The UI does not hang during heavy processing',
        'A heavy action (compressing images, encryption)',
        '1. Do the action',
        'The UI still responds (no ANR / no hang longer than 5 seconds)',
        seconds,
      );

  /// RER-0301: Errors are sent to the monitoring system. P2 · All · Tool
  List<BistAction> RER_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RER-0301 · Errors are sent to the monitoring system',
        'A build with an error monitoring tool',
        '1. Cause an error / crash on purpose (test build)',
        'The error appears in the monitoring system with all the information (version, device)',
        seconds,
      );

  /// RER-0302: The log has no sensitive data. P1 · All · Expert
  List<BistAction> RER_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RER-0302 · The log has no sensitive data',
        'A build with an error monitoring tool',
        '1. Look at the errors that were sent',
        'No passwords, tokens or personal data',
        seconds,
      );

  // Crash and reopen (reliability/crash_restart.md)

  /// RCR-0101: Reopening after a crash does not crash again. P0 · All · Real device
  List<BistAction> RCR_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RCR-0101 · Reopening after a crash does not crash again',
        'The app has just crashed (a test build with a button that causes a crash, or a known bug that was reproduced)',
        '1. Reopen the app',
        'It opens normally and does not crash right away',
        seconds,
      );

  /// RCR-0102: Saved data is still there after a crash. P1 · All · Real device
  List<BistAction> RCR_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RCR-0102 · Saved data is still there after a crash',
        'There is saved data and an automatically saved draft',
        '1. Cause a crash 2. Reopen the app',
        'The saved data is still there; the draft is still there (as designed)',
        seconds,
      );

  /// RCR-0103: Force-stopping the app, then reopening it. P1 · Android, iOS · Manual
  List<BistAction> RCR_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RCR-0103 · Force-stopping the app, then reopening it',
        'The app is in use',
        '1. Force stop the app / swipe it away 2. Reopen it',
        'It reopens normally, no crash; saved data and automatically saved drafts are still there',
        seconds,
      );

  /// RCR-0104: Restarting the device. P2 · Android, iOS · Real device
  List<BistAction> RCR_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RCR-0104 · Restarting the device',
        'The app has notifications and background tasks',
        '1. Restart the device',
        'The app receives notifications again, and scheduled tasks are still there (as designed)',
        seconds,
      );

  /// RCR-0105: Web: the browser discards the tab / the tab crashes. P3 · Web · Manual
  List<BistAction> RCR_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RCR-0105 · Web: the browser discards the tab / the tab crashes',
        'Web, the tab has been in the background for a long time',
        '1. Go back to the tab, which then reloads',
        'The page reloads on the correct screen according to the URL; the sign-in session is still there',
        seconds,
      );

  /// RCR-0201: Repeating the steps of a crash that was fixed. P0 · All · Real device
  List<BistAction> RCR_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RCR-0201 · Repeating the steps of a crash that was fixed',
        'A list of fixed crashes (known issues, issue tracker)',
        '1. Repeat exactly the same steps',
        'It no longer crashes',
        seconds,
      );

  /// RCR-0202: Crashes reported by the monitoring system. P1 · All · Tool
  List<BistAction> RCR_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RCR-0202 · Crashes reported by the monitoring system',
        'The error monitoring system has new crashes',
        '1. Look at the most frequent crashes of the previous version',
        'They are fixed in the new version or have their own test cases',
        seconds,
      );

  // State restoration (reliability/state_restore.md)

  /// RRS-0101: The app is killed while a screen several levels deep is open. P1 · Android · Real device
  List<BistAction> RRS_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RRS-0101 · The app is killed while a screen several levels deep is open',
        'A child screen several levels deep is open',
        '1. Send the app to the background and make the system kill it 2. Come back',
        'The app returns to the correct screen, and Back follows the correct order',
        seconds,
      );

  /// RRS-0102: The app is killed while data is being entered. P1 · Android · Real device
  List<BistAction> RRS_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RRS-0102 · The app is killed while data is being entered',
        'A form is being filled in',
        '1. Send the app to the background and make the system kill it 2. Come back',
        'The data being entered is still there (as designed)',
        seconds,
      );

  /// RRS-0103: The app is killed while a task is unfinished. P2 · Android · Real device
  List<BistAction> RRS_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RRS-0103 · The app is killed while a task is unfinished',
        'An upload / sending is in progress',
        '1. Send the app to the background and make the system kill it 2. Come back',
        'The task continues / its result is reported, with nothing lost and nothing duplicated',
        seconds,
      );

  /// RRS-0104: iOS ends the app in the background. P2 · iOS · Real device
  List<BistAction> RRS_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RRS-0104 · iOS ends the app in the background',
        'The app has been in the background for a long time, on a device with many apps',
        '1. Come back',
        'The app reopens on the screen that was being viewed; the saved data is still there',
        seconds,
      );

  /// RRS-0201: Rotating the screen while entering data / with a dialog open. P1 · Android, iOS · Manual
  List<BistAction> RRS_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RRS-0201 · Rotating the screen while entering data / with a dialog open',
        'Data is being entered, a dialog is open',
        '1. Rotate the device',
        'The data, the dialog and the scroll position stay the same',
        seconds,
      );

  /// RRS-0202: Changing the device language while the app is running. P2 · Android, iOS · Manual
  List<BistAction> RRS_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RRS-0202 · Changing the device language while the app is running',
        'The app is in the background',
        '1. Change the device language 2. Come back',
        'No crash; the data is still there; the text changes as designed',
        seconds,
      );

  /// RRS-0203: Changing dark mode or the font size while the app is running. P2 · Android, iOS · Manual
  List<BistAction> RRS_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RRS-0203 · Changing dark mode or the font size while the app is running',
        'The app is in the background',
        '1. Change the mode / font size 2. Come back',
        'The UI follows the new mode / font size, without reopening the app; the data being entered is still there',
        seconds,
      );

  /// RRS-0204: Resizing the window / folding the device. P2 · Android, iOS · Real device
  List<BistAction> RRS_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RRS-0204 · Resizing the window / folding the device',
        'A tablet, a foldable',
        '1. Resize the window / fold and unfold the device',
        'The layout follows the new size; the data and the state of the work in progress stay the same',
        seconds,
      );

  /// RRS-0301: Reopening the app after closing it. P2 · All · Manual
  List<BistAction> RRS_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RRS-0301 · Reopening the app after closing it',
        'The app was force-quit while on a child screen',
        '1. Reopen it',
        'It opens on the app\'s start screen and does not restore the old screen',
        seconds,
      );

  /// RRS-0302: Web: reloading the page with unsaved data. P2 · Web · Manual
  List<BistAction> RRS_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RRS-0302 · Web: reloading the page with unsaved data',
        'Web, data is being entered',
        '1. Reload the page',
        'If there is unsaved data, the browser asks before reloading',
        seconds,
      );

  /// RRS-0303: The playback state is restored. P3 · All · Manual
  List<BistAction> RRS_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RRS-0303 · The playback state is restored',
        'You are in the middle of listening to something',
        '1. Close the app 2. Reopen it',
        'The listening position is remembered (as designed)',
        seconds,
      );

  // Repeating many times (reliability/repeat.md)

  /// RRP-0101: Opening / closing a screen 20 times. P1 · All · Real device, Tool
  List<BistAction> RRP_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RRP-0101 · Opening / closing a screen 20 times',
        'Any screen (especially a heavy one: video, map, 3D)',
        '1. Open it, then go back, 20 times',
        'It does not get slower and slower, it does not crash, memory does not keep growing',
        seconds,
      );

  /// RRP-0102: Opening / closing a dialog or sheet 20 times. P2 · All · Manual
  List<BistAction> RRP_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RRP-0102 · Opening / closing a dialog or sheet 20 times',
        'A button that opens a layer',
        '1. Open and close it 20 times',
        'The overlay does not get stuck, no slowdown',
        seconds,
      );

  /// RRP-0103: Playing / pausing media many times. P2 · All · Real device
  List<BistAction> RRP_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RRP-0103 · Playing / pausing media many times',
        'A player',
        '1. Open different media 20 times',
        'No overlapping sound, no memory leak',
        seconds,
      );

  /// RRP-0201: Creating / deleting many times. P2 · All · Manual
  List<BistAction> RRP_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RRP-0201 · Creating / deleting many times',
        'A feature to create and delete',
        '1. Create an item, then delete it, 10 times',
        'The data is correct, the counter is correct, there are no ghost items',
        seconds,
      );

  /// RRP-0202: Sending many messages / comments in a row. P1 · All · Manual
  List<BistAction> RRP_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RRP-0202 · Sending many messages / comments in a row',
        'Chat, comments',
        '1. Send 20 messages one after another (at normal speed, not fast on purpose)',
        'All 20 are there, in the correct order, with no duplicates',
        seconds,
      );

  /// RRP-0203: Refreshing a list many times. P2 · All · Manual
  List<BistAction> RRP_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RRP-0203 · Refreshing a list many times',
        'A list',
        '1. Pull to refresh 20 times',
        'Nothing is duplicated, it does not get slower and slower',
        seconds,
      );

  /// RRP-0301: Signing in / out many times. P1 · All · Manual
  List<BistAction> RRP_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RRP-0301 · Signing in / out many times',
        'Two test accounts',
        '1. Sign in as A, sign out, sign in as B, repeat 5 times',
        'The data of the two accounts is not mixed, no session error, push notifications go to the correct account',
        seconds,
      );

  /// RRP-0302: Rotating the screen many times. P3 · Android, iOS · Manual
  List<BistAction> RRP_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester('RRP-0302 · Rotating the screen many times', 'A screen with data', '1. Rotate it 10 times', 'The data is still there, no slowdown', seconds);

  /// RRP-0303: Changing the language and dark mode many times. P3 · All · Manual
  List<BistAction> RRP_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RRP-0303 · Changing the language and dark mode many times',
        'The app',
        '1. Switch back and forth many times',
        'No display error is left behind',
        seconds,
      );

  // Canceling and resuming long tasks (reliability/task_cancel.md)

  /// RCN-0101: Canceling an upload. P1 · All · Manual
  List<BistAction> RCN_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RCN-0101 · Canceling an upload',
        'A large file is being uploaded',
        '1. Tap cancel',
        'The upload stops completely; no partial file is left on the server; a message says it was canceled',
        seconds,
      );

  /// RCN-0102: Canceling a download. P2 · All · Manual
  List<BistAction> RCN_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RCN-0102 · Canceling a download',
        'A download is in progress',
        '1. Tap cancel',
        'The download stops; no broken file is left on the device',
        seconds,
      );

  /// RCN-0103: Canceling processing (compressing, exporting). P2 · All · Manual
  List<BistAction> RCN_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RCN-0103 · Canceling processing (compressing, exporting)',
        'Processing is in progress',
        '1. Tap cancel',
        'Processing stops, the UI goes back to its previous state',
        seconds,
      );

  /// RCN-0104: Canceling a task, then doing it again. P2 · All · Manual
  List<BistAction> RCN_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RCN-0104 · Canceling a task, then doing it again',
        'A task has been canceled',
        '1. Do the same task again',
        'It runs normally, with nothing mixed in from the canceled task',
        seconds,
      );

  /// RCN-0201: Losing the connection during an upload. P1 · All · Manual
  List<BistAction> RCN_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RCN-0201 · Losing the connection during an upload',
        'An upload is in progress',
        '1. Turn the network off 2. Turn it back on',
        'The upload continues / can be retried (as designed), without having to choose the file again',
        seconds,
      );

  /// RCN-0202: Going to the background during an upload / download. P1 · Android, iOS · Real device
  List<BistAction> RCN_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RCN-0202 · Going to the background during an upload / download',
        'An upload / download is in progress',
        '1. Send the app to the background for a few minutes 2. Come back',
        'As designed (continues in the background / pauses), with a clear result',
        seconds,
      );

  /// RCN-0203: Closing the app during an upload / download. P2 · Android, iOS · Manual
  List<BistAction> RCN_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RCN-0203 · Closing the app during an upload / download',
        'An upload / download is in progress',
        '1. Force-quit the app 2. Reopen it',
        'The task continues / is reported as failed; it does not hang at "loading" forever',
        seconds,
      );

  /// RCN-0301: A task keeps running after you leave the screen. P1 · All · Manual
  List<BistAction> RCN_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RCN-0301 · A task keeps running after you leave the screen',
        'A task designed to run in the background (posting before the photos have finished uploading)',
        '1. Leave the screen',
        'The task continues; there is an app-wide progress indicator; a message shows when it is done',
        seconds,
      );

  /// RCN-0302: The app asks first when leaving the screen would cancel a task. P2 · All · Manual
  List<BistAction> RCN_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RCN-0302 · The app asks first when leaving the screen would cancel a task',
        'A task that does not run in the background',
        '1. Leave the screen',
        'The app asks before canceling (as designed)',
        seconds,
      );

  /// RCN-0303: The result arrives when you are already on another screen. P2 · All · Manual
  List<BistAction> RCN_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RCN-0303 · The result arrives when you are already on another screen',
        'The task finishes while the user is on another screen',
        '1. Wait',
        'The message shows correctly and does not break the current screen',
        seconds,
      );

  // Low resources (reliability/low_resource.md)

  /// RRL-0101: Saving data when the disk is nearly full. P2 · Android, iOS · Real device
  List<BistAction> RRL_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RRL-0101 · Saving data when the disk is nearly full',
        'The device storage is nearly full',
        '1. Save a draft, download a file',
        'A clear message that there is not enough space; existing data is not corrupted',
        seconds,
      );

  /// RRL-0102: Taking photos and recording audio when the disk is nearly full. P2 · Android, iOS · Real device
  List<BistAction> RRL_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RRL-0102 · Taking photos and recording audio when the disk is nearly full',
        'The device storage is nearly full',
        '1. Take a photo / record audio',
        'A clear message, no crash',
        seconds,
      );

  /// RRL-0103: Updating the app when the disk is nearly full. P3 · Android, iOS · Real device
  List<BistAction> RRL_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RRL-0103 · Updating the app when the disk is nearly full',
        'The device storage is nearly full',
        '1. Update from the store, open the app',
        'If the update fails, the old version still works',
        seconds,
      );

  /// RRL-0201: The main flow on a device with little RAM. P1 · Android · Real device
  List<BistAction> RRL_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RRL-0201 · The main flow on a device with little RAM',
        'A low-end device (2–3 GB RAM)',
        '1. Go through the main flow, view many photos and videos',
        'No crash; the operating system does not kill the app while it is in use',
        seconds,
      );

  /// RRL-0202: Many other apps are running. P2 · Android, iOS · Real device
  List<BistAction> RRL_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RRL-0202 · Many other apps are running',
        'On a child screen with unfinished input; many heavy apps are open at the same time',
        '1. Come back to the app',
        'No crash; the app returns to the correct screen, and the data being entered is still there',
        seconds,
      );

  /// RRL-0301: Battery saving mode. P2 · Android, iOS · Real device
  List<BistAction> RRL_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RRL-0301 · Battery saving mode',
        'Battery Saver / Low Power Mode is on',
        '1. Use the app, leave it in the background',
        'It works correctly; animations and background tasks are reduced in line with the operating system; notifications still arrive (as designed)',
        seconds,
      );

  /// RRL-0302: Data saving mode. P3 · Android, iOS · Manual
  List<BistAction> RRL_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RRL-0302 · Data saving mode',
        'Data Saver / Low Data Mode is on',
        '1. Use the app',
        'Videos do not play by themselves, images use less data (as designed)',
        seconds,
      );

  /// RRL-0303: Low battery during a long task. P3 · Android, iOS · Real device
  List<BistAction> RRL_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RRL-0303 · Low battery during a long task',
        'The battery is below 5%, an upload / call is in progress',
        '1. Wait until the system warns about the low battery',
        'The task continues, or stops with a message and can be continued after the device is charged; no data is lost',
        seconds,
      );

  // Audio and video sessions (reliability/audio_media_session.md)

  /// RAU-0101: Going to the background during playback. P1 · Android, iOS · Real device
  List<BistAction> RAU_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RAU-0101 · Going to the background during playback',
        'A video, an audio preview or other audio is playing',
        '1. Send the app to the background',
        'Videos and audio previews stop; audio that is allowed to play in the background follows RAU-0402',
        seconds,
      );

  /// RAU-0102: Controls on the lock screen and in the control center. P2 · Android, iOS · Real device
  List<BistAction> RAU_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RAU-0102 · Controls on the lock screen and in the control center',
        'Background playback',
        '1. Lock the device 2. Use the play / pause / seek buttons on the lock screen',
        'They work correctly; the title and image of the track are shown correctly',
        seconds,
      );

  /// RAU-0103: Playing for a long time in the background. P3 · Android, iOS · Real device
  List<BistAction> RAU_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RAU-0103 · Playing for a long time in the background',
        'A long playlist is playing in the background',
        '1. Let it play for at least 1 hour',
        'It does not stop abnormally, no abnormal battery drain',
        seconds,
      );

  /// RAU-0201: Another app plays music. P2 · Android, iOS · Real device
  List<BistAction> RAU_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RAU-0201 · Another app plays music',
        'The app is playing something',
        '1. Open another music app and play something',
        'The app pauses (as is standard); after you come back, it continues as designed',
        seconds,
      );

  /// RAU-0202: Opening the app while another app is playing. P2 · Android, iOS · Real device
  List<BistAction> RAU_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RAU-0202 · Opening the app while another app is playing',
        'Another music app is playing',
        '1. Open the app and go to a screen with audio',
        'As designed (the other music stops / is mixed in / gets quieter)',
        seconds,
      );

  /// RAU-0204: Silent mode (iOS). P2 · iOS · Real device
  List<BistAction> RAU_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RAU-0204 · Silent mode (iOS)',
        'The silent switch is on',
        '1. Play a video / audio / an alert sound',
        'As designed (media still plays, alert sounds are off)',
        seconds,
      );

  /// RAU-0301: Turning sound off in the app makes it completely silent. P1 · All · Manual
  List<BistAction> RAU_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RAU-0301 · Turning sound off in the app makes it completely silent',
        'A setting that turns off background sound / sound effects',
        '1. Turn everything off 2. Use the screens',
        'There is no sound at all',
        seconds,
      );

  /// RAU-0302: Leaving a screen that is playing. P1 · All · Manual
  List<BistAction> RAU_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RAU-0302 · Leaving a screen that is playing',
        'Something is playing on a screen',
        '1. Leave the screen',
        'Playback stops; long audio and calls follow RAU-0401, RAU-0403; two streams never play on top of each other',
        seconds,
      );

  /// RAU-0303: The playback state is in sync between screens. P1 · All · Manual
  List<BistAction> RAU_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RAU-0303 · The playback state is in sync between screens',
        'An item is playing in a list and its details are opened',
        '1. Look at the play button and the progress',
        'The same state and the same position on every screen',
        seconds,
      );

  /// RAU-0304: The ringtone and alert sounds are correct. P1 · Android, iOS · Real device
  List<BistAction> RAU_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RAU-0304 · The ringtone and alert sounds are correct',
        'An incoming call, an incoming message',
        '1. Receive it',
        'The ringtone / alert sound plays according to the settings; it is not silenced by mistake',
        seconds,
      );

  /// RAU-0305: Web: the browser blocks autoplay. P2 · Web · Manual
  List<BistAction> RAU_0305({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RAU-0305 · Web: the browser blocks autoplay',
        'Web, no interaction with the page yet',
        '1. Open a screen that plays audio by itself',
        'No error; there is a button that the user can click to start playback',
        seconds,
      );

  /// RAU-0401: Long audio keeps playing when you leave the screen. P1 · All · Manual
  List<BistAction> RAU_0401({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RAU-0401 · Long audio keeps playing when you leave the screen',
        'The app allows background playback; music or a talk is playing',
        '1. Go to another screen in the app',
        'It keeps playing without a break; there is a mini player to pause it and go back to it',
        seconds,
      );

  /// RAU-0402: Long audio keeps playing in the background and when the device is locked. P1 · Android, iOS · Real device
  List<BistAction> RAU_0402({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RAU-0402 · Long audio keeps playing in the background and when the device is locked',
        'The app allows background playback; music or a talk is playing',
        '1. Send the app to the background 2. Lock the device',
        'It keeps playing; it can be controlled from the lock screen',
        seconds,
      );

  /// RAU-0403: A call is not cut off when you leave the call screen. P0 · All · Real device
  List<BistAction> RAU_0403({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RAU-0403 · A call is not cut off when you leave the call screen',
        'A voice call or a video call is in progress',
        '1. Go to another screen in the app 2. Send the app to the background 3. Come back',
        'The call continues; there is always a way back to the call screen',
        seconds,
      );

  /// RAU-0404: Playing another item stops the one that is playing. P1 · All · Manual
  List<BistAction> RAU_0404({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RAU-0404 · Playing another item stops the one that is playing',
        'Several voice messages or audio previews in one list',
        '1. Play item A 2. Play item B',
        'A stops, and its button goes back to the not-playing state; only B is heard',
        seconds,
      );

  /// RAU-0405: Leaving the screen while the content is still loading. P1 · All · Manual
  List<BistAction> RAU_0405({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RAU-0405 · Leaving the screen while the content is still loading',
        'Slow network, play was just tapped',
        '1. Leave the screen before any sound starts 2. Wait until loading finishes',
        'No sound starts by itself after you have left the screen',
        seconds,
      );

  /// RAU-0406: Playback that the user paused does not start again by itself. P2 · Android, iOS · Real device
  List<BistAction> RAU_0406({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RAU-0406 · Playback that the user paused does not start again by itself',
        'Pause was tapped',
        '1. Send the app to the background, then come back 2. Answer a call, then end it',
        'Still paused, at the same position as before',
        seconds,
      );

  /// RAU-0407: Opening a menu or sheet on a screen that is playing does not stop playback. P2 · All · Manual
  List<BistAction> RAU_0407({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RAU-0407 · Opening a menu or sheet on a screen that is playing does not stop playback',
        'Something is playing on a screen',
        '1. Open a menu or sheet of that same screen 2. Close it',
        'It keeps playing without a break',
        seconds,
      );

  /// RAU-0408: A video in a list stops when it is scrolled off the screen. P1 · All · Manual
  List<BistAction> RAU_0408({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'RAU-0408 · A video in a list stops when it is scrolled off the screen',
        'A list of posts with a video playing',
        '1. Scroll until the video is completely out of sight',
        'The video and its sound stop',
        seconds,
      );

  // Initialization, opening a feature (function/init.md)

  /// FIN-0102: The screen name and labels are correct. P2 · All · Manual, BIST
  List<BistAction> FIN_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FIN-0102 · The screen name and labels are correct',
        'The feature is open',
        '1. Look at the title and labels',
        'As documented / designed',
        seconds,
      );

  /// FIN-0103: Opening a feature when not signed in / as a guest. P1 · All · Manual
  List<BistAction> FIN_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FIN-0103 · Opening a feature when not signed in / as a guest',
        'Not signed in',
        '1. Open a feature that needs an account',
        'Access is blocked / the user is asked to sign in, as designed; after signing in, the app goes back to the feature',
        seconds,
      );

  /// FIN-0104: Opening a feature without enough permission. P1 · All · Manual
  List<BistAction> FIN_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FIN-0104 · Opening a feature without enough permission',
        'An account without the required permission / role',
        '1. Open the feature',
        'The entry point is hidden; opening it directly (link) shows a message that there is no permission',
        seconds,
      );

  /// FIN-0105: A feature turned off by configuration. P2 · All · Manual
  List<BistAction> FIN_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FIN-0105 · A feature turned off by configuration',
        'The feature is turned off (remote configuration, by region, by version)',
        '1. Look for the entry point',
        'It is hidden / a message shows, as designed; no error',
        seconds,
      );

  /// FIN-0201: The default values are correct. P1 · All · Manual
  List<BistAction> FIN_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FIN-0201 · The default values are correct',
        'A create / filter / settings screen',
        '1. Open it',
        'The default values are as documented',
        seconds,
      );

  /// FIN-0202: The defaults are safe for privacy. P1 · All · Manual
  List<BistAction> FIN_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FIN-0202 · The defaults are safe for privacy',
        'An option to make something public / share it',
        '1. Open it',
        'The default is the safe choice (as in SPV)',
        seconds,
      );

  /// FIN-0203: First-time guide. P3 · All · Manual
  List<BistAction> FIN_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FIN-0203 · First-time guide',
        'A feature with a guide',
        '1. Open it for the first time 2. Open it for the second time',
        'The guide shows the first time, can be skipped, and does not show again',
        seconds,
      );

  /// FIN-0204: Opening a feature when the required data is not there yet. P2 · All · Manual
  List<BistAction> FIN_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FIN-0204 · Opening a feature when the required data is not there yet',
        'Data the feature needs first is missing (no profile yet, no organization chosen yet)',
        '1. Open the feature',
        'The app guides the user to add the missing data; no error',
        seconds,
      );

  // Create (function/create.md)

  /// FCR-0101: Creating with the minimum required fields. P0 · All · Manual, BIST
  List<BistAction> FCR_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FCR-0101 · Creating with the minimum required fields',
        'The create screen',
        '1. Fill in the required fields 2. Save',
        'The record is created, with a success message',
        seconds,
      );

  /// FCR-0102: Creating with every field filled in. P1 · All · Manual, BIST
  List<BistAction> FCR_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FCR-0102 · Creating with every field filled in',
        'The create screen',
        '1. Fill in every field, add attachments 2. Save',
        'The record is created; everything can be read back (as in DST-0101)',
        seconds,
      );

  /// FCR-0103: The new record shows in the right place. P1 · All · Manual
  List<BistAction> FCR_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FCR-0103 · The new record shows in the right place',
        'A record was just created',
        '1. Go back to the list',
        'The record shows in the correct position (at the top / by the sort order), with the correct data; the counter goes up',
        seconds,
      );

  /// FCR-0104: The people involved see the new record. P1 · All · Manual
  List<BistAction> FCR_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FCR-0104 · The people involved see the new record',
        'A record that is shared with / sent to another user',
        '1. Create it 2. View it with the recipient\'s account',
        'The recipient sees it (and gets a notification, if designed)',
        seconds,
      );

  /// FCR-0105: Creating a record that is pending approval. P2 · All · Manual
  List<BistAction> FCR_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FCR-0105 · Creating a record that is pending approval',
        'A record that needs approval',
        '1. Create it',
        'A message says it is pending approval; only the creator / the approver sees it (as designed)',
        seconds,
      );

  /// FCR-0106: Save and add another. P2 · All · Manual
  List<BistAction> FCR_0106({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FCR-0106 · Save and add another',
        'The create screen has a "Save and add another" button',
        '1. Enter the data, tap "Save and add another"',
        'The record is saved; the create screen stays open with empty fields, ready for the next record',
        seconds,
      );

  /// FCR-0107: Creating a second record shows no data from the previous one. P1 · All · Manual
  List<BistAction> FCR_0107({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FCR-0107 · Creating a second record shows no data from the previous one',
        'A record with photos and selected options was just created',
        '1. Open the create screen again',
        'All fields, photos and selections are back to their defaults',
        seconds,
      );

  /// FCR-0108: A new item created directly from a select is already selected. P2 · All · Manual
  List<BistAction> FCR_0108({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FCR-0108 · A new item created directly from a select is already selected',
        'A select with an "Add new" entry',
        '1. Add a new item from the select 2. Save',
        'The app goes back to the same form, the new item is already selected, and the other data is still there',
        seconds,
      );

  /// FCR-0201: Creating with missing / wrong data. P0 · All · Manual, BIST
  List<BistAction> FCR_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FCR-0201 · Creating with missing / wrong data',
        'The create screen',
        '1. Leave a field empty / enter a wrong value 2. Save',
        'An error is shown (as in DVL, DNL); nothing is created',
        seconds,
      );

  /// FCR-0202: Server error while creating a record. P1 · All · Manual
  List<BistAction> FCR_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FCR-0202 · Server error while creating a record',
        'The DEV server has an error',
        '1. Save',
        'An error is shown; the entered data is not lost',
        seconds,
      );

  /// FCR-0302: Leaving the create screen when nothing has been entered. P3 · All · Manual
  List<BistAction> FCR_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FCR-0302 · Leaving the create screen when nothing has been entered',
        'An empty create screen',
        '1. Leave the screen',
        'The screen closes at once, without asking',
        seconds,
      );

  /// FCR-0303: Continuing from a draft. P2 · All · Manual
  List<BistAction> FCR_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FCR-0303 · Continuing from a draft',
        'There is a draft',
        '1. Open the create feature again',
        'The draft is suggested / loaded as designed (as in DST-0202)',
        seconds,
      );

  // View a list (function/list.md)

  /// FLS-0101: A list with 0, 1 and many items. P1 · All · Manual, BIST
  List<BistAction> FLS_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FLS-0101 · A list with 0, 1 and many items',
        'An account with 0 / 1 / many items',
        '1. Open the list',
        '0: the empty state; 1 and many: shown correctly',
        seconds,
      );

  /// FLS-0102: Summary information matches the data. P1 · All · Manual, BIST
  List<BistAction> FLS_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester('FLS-0102 · Summary information matches the data', 'A list with data', '1. Compare each column / row with the details', 'They match', seconds);

  /// FLS-0103: Default order of a list. P1 · All · Manual
  List<BistAction> FLS_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ?? _byTester('FLS-0103 · Default order of a list', 'A list', '1. Open it', 'The order is as documented (newest first…)', seconds);

  /// FLS-0104: Users see only the items they are allowed to see. P0 · All · Manual
  List<BistAction> FLS_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FLS-0104 · Users see only the items they are allowed to see',
        'Two accounts with different permissions',
        '1. Open the same list with each account',
        'Each account sees only its own items / items shared with it; blocked and private items do not show',
        seconds,
      );

  /// FLS-0105: Column labels and titles are correct. P2 · All · Manual, BIST
  List<BistAction> FLS_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ?? _byTester('FLS-0105 · Column labels and titles are correct', 'A list shown as a table (admin web)', '1. Look at it', 'As documented', seconds);

  /// FLS-0203: Real-time updates of a list (if any). P2 · All · Manual
  List<BistAction> FLS_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FLS-0203 · Real-time updates of a list (if any)',
        'A real-time list',
        '1. Have another user make a change',
        'The list updates without a refresh, and the viewing position does not jump (as in ISC-0404)',
        seconds,
      );

  /// FLS-0301: Scrolling, loading more and refreshing keep the selected items. P1 · All · Manual
  List<BistAction> FLS_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FLS-0301 · Scrolling, loading more and refreshing keep the selected items',
        'A few items are selected',
        '1. Scroll and load more 2. Pull to refresh',
        'The selected items are still selected, and the count does not change',
        seconds,
      );

  /// FLS-0302: Filtering or searching while several items are selected. P1 · All · Manual
  List<BistAction> FLS_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FLS-0302 · Filtering or searching while several items are selected',
        'A few items are selected',
        '1. Filter so that some of the selected items are out of sight 2. Run the bulk action',
        'The number of items given at the confirmation step is exactly the number of items processed; items out of sight are never processed silently',
        seconds,
      );

  /// FLS-0303: "Select all" makes its scope clear. P1 · All · Manual
  List<BistAction> FLS_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FLS-0303 · "Select all" makes its scope clear',
        'The list is longer than the number of loaded items',
        '1. Tap "Select all"',
        'It is clear whether this means every item or only the loaded items; the action applies to exactly that scope',
        seconds,
      );

  /// FLS-0304: Selection mode ends when the action has finished. P2 · All · Manual, Widget
  List<BistAction> FLS_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FLS-0304 · Selection mode ends when the action has finished',
        'A few items are selected',
        '1. Run an action (delete, move)',
        'Selection mode is over; the next selection starts from 0 items',
        seconds,
      );

  /// FLS-0305: A bulk action partly fails. P1 · All · Manual
  List<BistAction> FLS_0305({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FLS-0305 · A bulk action partly fails',
        'Some of the selected items cannot be processed',
        '1. Run the action',
        'A message says how many items are done and how many failed; the failed items are still selected so that they can be tried again',
        seconds,
      );

  /// FLS-0306: A selected item is deleted somewhere else. P2 · All · Manual
  List<BistAction> FLS_0306({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FLS-0306 · A selected item is deleted somewhere else',
        '3 items are selected; another device deletes 1 of them',
        '1. Refresh 2. Run the action',
        'The count is now 2; the action runs for the 2 remaining items, with no error',
        seconds,
      );

  // View details (function/detail.md)

  /// FDT-0101: The details match the data. P0 · All · Manual, BIST
  List<BistAction> FDT_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FDT-0101 · The details match the data',
        'A record with every field filled in',
        '1. Open the details',
        'Every field is correct and matches the list and the data that was entered',
        seconds,
      );

  /// FDT-0102: The available actions depend on permissions. P1 · All · Manual
  List<BistAction> FDT_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FDT-0102 · The available actions depend on permissions',
        'Your own record / another user\'s record',
        '1. Open the details',
        'Only the allowed actions show (edit and delete only for the owner…)',
        seconds,
      );

  /// FDT-0103: Actions that do not apply to yourself are hidden. P2 · All · Manual
  List<BistAction> FDT_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FDT-0103 · Actions that do not apply to yourself are hidden',
        'The details screen of your own account is open',
        '1. Look at the screen',
        'There is no "Follow" or "Message" for yourself (as designed)',
        seconds,
      );

  /// FDT-0104: The data changes while it is being viewed. P2 · All · Manual
  List<BistAction> FDT_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FDT-0104 · The data changes while it is being viewed',
        'Another user edits the record you are viewing',
        '1. Pull to refresh, or leave the screen and open it again',
        'The new data shows',
        seconds,
      );

  /// FDT-0201: Opening a record that has been deleted. P1 · All · Manual
  List<BistAction> FDT_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FDT-0201 · Opening a record that has been deleted',
        'Opened from an old link / notification',
        '1. Open it',
        'A message says it no longer exists; no blank screen',
        seconds,
      );

  /// FDT-0202: No permission to view a record. P0 · All · Manual
  List<BistAction> FDT_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FDT-0202 · No permission to view a record',
        'A private / blocked record',
        '1. Open it directly',
        'A message says there is no permission; no data is exposed',
        seconds,
      );

  /// FDT-0203: A record is deleted while it is being viewed. P2 · All · Manual
  List<BistAction> FDT_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FDT-0203 · A record is deleted while it is being viewed',
        'The record is being viewed; another user deletes it',
        '1. Do an action on the record',
        'A message says it no longer exists, and the app goes back to the list',
        seconds,
      );

  // Edit (function/update.md)

  /// FUP-0101: The edit screen opens with the current data. P1 · All · Manual, BIST
  List<BistAction> FUP_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FUP-0101 · The edit screen opens with the current data',
        'A record with data',
        '1. Open it for editing',
        'Every field has its correct current value, including the attachments',
        seconds,
      );

  /// FUP-0102: Editing each field and saving. P0 · All · Manual, BIST
  List<BistAction> FUP_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FUP-0102 · Editing each field and saving',
        'The edit screen',
        '1. Edit one field 2. Save 3. Read it back',
        'The edited field has changed; the other fields are unchanged',
        seconds,
      );

  /// FUP-0104: Adding / removing attachments while editing. P1 · All · Manual
  List<BistAction> FUP_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FUP-0104 · Adding / removing attachments while editing',
        'A record with files',
        '1. Remove one file, add one file 2. Save',
        'The files are correct after saving',
        seconds,
      );

  /// FUP-0105: "Edited" mark (if designed). P3 · All · Manual
  List<BistAction> FUP_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ?? _byTester('FUP-0105 · "Edited" mark (if designed)', 'Public content', '1. Edit it', '"Edited" shows, with the correct edit time', seconds);

  /// FUP-0201: Saving without changing anything. P3 · All · Manual
  List<BistAction> FUP_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FUP-0201 · Saving without changing anything',
        'The edit screen, with no changes',
        '1. Save',
        'As designed (the save button is disabled / a message says there are no changes / it saves with no error)',
        seconds,
      );

  /// FUP-0202: Canceling an edit. P1 · All · Manual
  List<BistAction> FUP_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FUP-0202 · Canceling an edit',
        'A few fields have been edited',
        '1. Tap Cancel / press Back 2. Choose to discard',
        'The old data is unchanged',
        seconds,
      );

  /// FUP-0203: Editing with wrong data. P1 · All · Manual
  List<BistAction> FUP_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FUP-0203 · Editing with wrong data',
        'The edit screen',
        '1. Enter a wrong value 2. Save',
        'An error is shown (as in DVL), and the old data is not overwritten',
        seconds,
      );

  /// FUP-0204: No permission to edit. P0 · All · Manual
  List<BistAction> FUP_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FUP-0204 · No permission to edit',
        'Another user\'s record',
        '1. Look for the edit button 2. Open the edit link directly',
        'There is no button; the direct link is rejected',
        seconds,
      );

  /// FUP-0205: Editing when editing is no longer allowed. P2 · All · Manual
  List<BistAction> FUP_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FUP-0205 · Editing when editing is no longer allowed',
        'A rule that allows editing only within a certain time / in a certain status',
        '1. Edit after the time is over, or after the record has moved to a status that does not allow editing',
        'Blocked, with the reason',
        seconds,
      );

  // Delete (function/delete.md)

  /// FDL-0101: Deleting with a confirmation. P0 · All · Manual, BIST
  List<BistAction> FDL_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FDL-0101 · Deleting with a confirmation',
        'Your own record',
        '1. Tap delete 2. Confirm',
        'The record is deleted; a message says it was deleted',
        seconds,
      );

  /// FDL-0102: Canceling a deletion at the confirmation step. P1 · All · Manual, BIST
  List<BistAction> FDL_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester('FDL-0102 · Canceling a deletion at the confirmation step', 'Your own record', '1. Tap delete 2. Cancel', 'The record is not deleted', seconds);

  /// FDL-0103: A deleted record disappears everywhere. P1 · All · Manual
  List<BistAction> FDL_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FDL-0103 · A deleted record disappears everywhere',
        'The record shows in a list, another tab, search results, a counter, a preview',
        '1. Delete it 2. Look at those places',
        'It no longer shows anywhere; the counter goes down',
        seconds,
      );

  /// FDL-0105: The message after deleting is correct. P3 · All · Manual
  List<BistAction> FDL_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FDL-0105 · The message after deleting is correct',
        'Your own record',
        '1. Delete a record 2. Read the message',
        'The message says correctly what was deleted and appears where the design puts it (as in UFB-0101)',
        seconds,
      );

  /// FDL-0201: Deleting several items. P2 · All · Manual
  List<BistAction> FDL_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FDL-0201 · Deleting several items',
        'Multi-select mode',
        '1. Select a few items 2. Delete them',
        'Exactly the selected items are deleted; a message gives the number',
        seconds,
      );

  /// FDL-0202: Undoing a deletion. P2 · All · Manual
  List<BistAction> FDL_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FDL-0202 · Undoing a deletion',
        'There is an undo button',
        '1. Delete 2. Undo',
        'The record is restored in the correct position, with the correct data (as in UFB-0201)',
        seconds,
      );

  /// FDL-0203: Soft delete, trash. P3 · All · Manual
  List<BistAction> FDL_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FDL-0203 · Soft delete, trash',
        'The design uses soft delete',
        '1. Delete 2. Open the trash 3. Restore / delete permanently',
        'As designed; after the time limit, the record is deleted permanently by itself',
        seconds,
      );

  /// FDL-0204: No permission to delete. P0 · All · Manual, Expert
  List<BistAction> FDL_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FDL-0204 · No permission to delete',
        'Another user\'s record',
        '1. Look for the delete button 2. Call delete directly (DEV)',
        'There is no button; the direct call is rejected',
        seconds,
      );

  /// FDL-0205: Deleting while offline. P2 · All · Manual
  List<BistAction> FDL_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FDL-0205 · Deleting while offline',
        'The network is off',
        '1. Delete',
        'An error is shown / the deletion is put in a queue (as designed); the record is not shown as deleted if it could not be deleted yet',
        seconds,
      );

  // Search (function/search.md)

  /// FSE-0101: Searching with a term that has results. P0 · All · Manual, BIST
  List<BistAction> FSE_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FSE-0101 · Searching with a term that has results',
        'The data has matching records',
        '1. Search',
        'All the matching records show, and no record that does not match',
        seconds,
      );

  /// FSE-0103: Searching with part of a word. P2 · All · Manual, BIST
  List<BistAction> FSE_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FSE-0103 · Searching with part of a word',
        'The data has "Nguyễn Văn An"',
        '1. Search for "Văn", "an"',
        'As designed (usually it is found)',
        seconds,
      );

  /// FSE-0104: Searching by several fields / criteria. P1 · All · Manual, BIST
  List<BistAction> FSE_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FSE-0104 · Searching by several fields / criteria',
        'A search screen with several fields',
        '1. Combine the criteria',
        'The results match every criterion',
        seconds,
      );

  /// FSE-0105: Search results depend on permissions. P0 · All · Manual
  List<BistAction> FSE_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FSE-0105 · Search results depend on permissions',
        'Private / blocked data that matches the search term',
        '1. Search',
        'Items the user is not allowed to see do not show',
        seconds,
      );

  /// FSE-0106: The actions in the search results are correct. P2 · All · Manual
  List<BistAction> FSE_0106({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FSE-0106 · The actions in the search results are correct',
        'Results with buttons (follow, add)',
        '1. Search for your own account',
        'There are no actions for yourself (as in FDT-0103)',
        seconds,
      );

  /// FSE-0202: Extra spaces in the search term. P2 · All · Manual, BIST
  List<BistAction> FSE_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FSE-0202 · Extra spaces in the search term',
        'A search term with spaces at the start, at the end, in the middle',
        '1. Search',
        'The results are the same as without the extra spaces',
        seconds,
      );

  /// FSE-0203: Special characters in the search term. P1 · All · Manual
  List<BistAction> FSE_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FSE-0203 · Special characters in the search term',
        'A search term with %, _, \', ", <, emoji',
        '1. Search',
        'No error; the characters are searched for literally (not treated as wildcards)',
        seconds,
      );

  /// FSE-0204: A very long search term / only spaces. P2 · All · Manual
  List<BistAction> FSE_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FSE-0204 · A very long search term / only spaces',
        'A search field',
        '1. Search for a very long string 2. Search with only spaces',
        'No error; with only spaces, the app does not search / asks for a search term',
        seconds,
      );

  /// FSE-0301: Recent search terms are saved. P2 · All · Manual
  List<BistAction> FSE_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FSE-0301 · Recent search terms are saved',
        'A feature with a search history',
        '1. Search for a few terms (with every type of search)',
        'The search terms are saved, with the newest at the top and no duplicates',
        seconds,
      );

  /// FSE-0302: Deleting the search history. P3 · All · Manual
  List<BistAction> FSE_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FSE-0302 · Deleting the search history',
        'There is a search history',
        '1. Delete the items one by one / delete them all',
        'They are deleted correctly',
        seconds,
      );

  /// FSE-0303: Clearing the search term brings back the original list. P2 · All · Manual
  List<BistAction> FSE_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FSE-0303 · Clearing the search term brings back the original list',
        'Results are showing',
        '1. Clear the search term (✕)',
        'The original list / the search history shows; the old results do not show',
        seconds,
      );

  /// FSE-0305: The keyboard of the search field. P2 · Android, iOS · Manual
  List<BistAction> FSE_0305({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FSE-0305 · The keyboard of the search field',
        'A search field',
        '1. Press the Search key 2. Scroll the results',
        'The Return key says "Search"; the keyboard closes when the results are scrolled (as designed)',
        seconds,
      );

  /// FSE-0306: Opening a search result, then going back. P1 · All · Manual, Widget
  List<BistAction> FSE_0306({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FSE-0306 · Opening a search result, then going back',
        'A search has found many results',
        '1. Open a result 2. Go back',
        'The search term, the results and the viewing position are unchanged',
        seconds,
      );

  // Filter (function/filter.md)

  /// FFL-0101: Each filter gives the correct results. P0 · All · Manual, BIST
  List<BistAction> FFL_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FFL-0101 · Each filter gives the correct results',
        'Data of every type',
        '1. Choose each filter value in turn',
        'Only matching items show; no matching item is missing',
        seconds,
      );

  /// FFL-0102: Combining several filters. P1 · All · Manual, BIST
  List<BistAction> FFL_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FFL-0102 · Combining several filters',
        'Several filters',
        '1. Choose several filters',
        'The results match all the different filters; with several values in the same filter, they match any one of those values',
        seconds,
      );

  /// FFL-0103: The "All" filter shows everything. P1 · All · Manual
  List<BistAction> FFL_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ?? _byTester('FFL-0103 · The "All" filter shows everything', 'A filter with "All"', '1. Choose "All"', 'Every item shows', seconds);

  /// FFL-0104: Filter + search + sort. P2 · All · Manual
  List<BistAction> FFL_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FFL-0104 · Filter + search + sort',
        'All three are available',
        '1. Combine them',
        'The results match all three; the sort order is correct',
        seconds,
      );

  /// FFL-0105: Filtering by a range (date, price). P2 · All · Manual
  List<BistAction> FFL_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FFL-0105 · Filtering by a range (date, price)',
        'A from – to filter',
        '1. Filter at the ends of the range',
        'Items at the ends are counted correctly (included / not included, as designed)',
        seconds,
      );

  /// FFL-0201: Clearing the filters brings back the full list. P1 · All · Manual
  List<BistAction> FFL_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FFL-0201 · Clearing the filters brings back the full list',
        'A filter is on',
        '1. Remove the filters one by one / clear them all',
        'The full list shows again',
        seconds,
      );

  /// FFL-0202: The filter is remembered when you go back. P2 · All · Manual
  List<BistAction> FFL_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FFL-0202 · The filter is remembered when you go back',
        'A filter is on',
        '1. Open the details of an item 2. Go back',
        'The filter is still on (as designed)',
        seconds,
      );

  /// FFL-0203: It is clear what is being filtered. P2 · All · Manual
  List<BistAction> FFL_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FFL-0203 · It is clear what is being filtered',
        'A filter is on',
        '1. Look at the screen',
        'The selected filters are clearly shown, with the number of active filters (as designed)',
        seconds,
      );

  /// FFL-0204: The filter bar can be used on a small screen. P1 · All · Manual
  List<BistAction> FFL_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FFL-0204 · The filter bar can be used on a small screen',
        'A small screen / a narrow web window',
        '1. Choose the last filter in the bar',
        'The bar scrolls / wraps, and every filter can be chosen',
        seconds,
      );

  /// FFL-0206: Creating or editing an item that does not match the active filter. P2 · All · Manual
  List<BistAction> FFL_0206({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FFL-0206 · Creating or editing an item that does not match the active filter',
        'A filter is on',
        '1. Create or edit an item so that it does not match the filter',
        'A message says it was saved; the item is not mixed into the filtered list, and it shows once the filter is cleared',
        seconds,
      );

  // Sort (function/sort.md)

  /// FSO-0101: Sorting ascending / descending by each criterion. P1 · All · Manual, BIST
  List<BistAction> FSO_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FSO-0101 · Sorting ascending / descending by each criterion',
        'A list with several sort criteria',
        '1. Choose each criterion, ascending and then descending',
        'The order is correct',
        seconds,
      );

  /// FSO-0102: Items with equal values keep a stable order. P3 · All · Manual
  List<BistAction> FSO_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FSO-0102 · Items with equal values keep a stable order',
        'Several items with the same value',
        '1. Sort 2. Refresh',
        'The order among the items with equal values does not jump around',
        seconds,
      );

  /// FSO-0104: Numbers and dates are sorted by value. P1 · All · Manual
  List<BistAction> FSO_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FSO-0104 · Numbers and dates are sorted by value',
        'A number column, a date column',
        '1. Sort',
        'By number / time value, not as text (10 comes after 9)',
        seconds,
      );

  /// FSO-0105: Sorting items with an empty value. P3 · All · Manual
  List<BistAction> FSO_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FSO-0105 · Sorting items with an empty value',
        'Items without a value to sort by',
        '1. Sort',
        'The empty items are consistently at the start / end (as designed)',
        seconds,
      );

  /// FSO-0106: The sort order is kept when loading more. P1 · All · Manual
  List<BistAction> FSO_0106({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FSO-0106 · The sort order is kept when loading more',
        'A list with several pages',
        '1. Sort 2. Load more',
        'The next page continues in the correct order (sorted on the server side, not only the first page)',
        seconds,
      );

  /// FSO-0107: The sort order is kept when filtering or searching. P2 · All · Manual
  List<BistAction> FSO_0107({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FSO-0107 · The sort order is kept when filtering or searching',
        'The list is sorted',
        '1. Filter / search',
        'The results still follow the chosen order',
        seconds,
      );

  /// FSO-0108: The sort choice is remembered. P3 · All · Manual
  List<BistAction> FSO_0108({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FSO-0108 · The sort choice is remembered',
        'A sort order has been chosen',
        '1. Leave the screen, go back to it',
        'The choice is kept / reset, as designed',
        seconds,
      );

  // Pagination, load more (function/pagination.md)

  /// FPG-0101: Less than one page of records. P1 · All · Manual, BIST
  List<BistAction> FPG_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPG-0101 · Less than one page of records',
        'N − 1 records',
        '1. Open the list',
        'One page, with no next-page control / no loading more',
        seconds,
      );

  /// FPG-0102: Exactly one page of records. P1 · All · Manual, BIST
  List<BistAction> FPG_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPG-0102 · Exactly one page of records',
        'N records',
        '1. Open the list, scroll to the end',
        'One page; no empty second page; load more is not called again and again',
        seconds,
      );

  /// FPG-0103: One record more than one page. P1 · All · Manual, BIST
  List<BistAction> FPG_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ?? _byTester('FPG-0103 · One record more than one page', 'N + 1 records', '1. Go to page 2 / load more', 'Page 2 has exactly 1 record', seconds);

  /// FPG-0104: Several pages of records. P1 · All · Manual, BIST
  List<BistAction> FPG_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPG-0104 · Several pages of records',
        '2N + 1 records',
        '1. Go through all the pages',
        'All the records are there, with no duplicates and none missing',
        seconds,
      );

  /// FPG-0105: Loading stops at the end of the data. P2 · All · Manual
  List<BistAction> FPG_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPG-0105 · Loading stops at the end of the data',
        'Everything has been loaded',
        '1. Keep scrolling at the end',
        'Load more is not called; there is a sign that the end has been reached (as designed)',
        seconds,
      );

  /// FPG-0201: First, previous, next and last page buttons. P2 · All · Manual, BIST
  List<BistAction> FPG_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPG-0201 · First, previous, next and last page buttons',
        'Numbered pagination (admin web)',
        '1. Tap each button on the first page, a middle page and the last page',
        'The correct page opens; buttons that do not apply are disabled',
        seconds,
      );

  /// FPG-0202: Changing the page size. P3 · All · Manual
  List<BistAction> FPG_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPG-0202 · Changing the page size',
        'The number of rows per page can be chosen',
        '1. Change the page size',
        'The correct number of rows shows, and the list goes to a sensible page',
        seconds,
      );

  /// FPG-0203: Page button tooltip, current page number. P3 · Web · Manual
  List<BistAction> FPG_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPG-0203 · Page button tooltip, current page number',
        'Web',
        '1. Hover over a page button',
        'The tooltip is correct (as in UMN-0201); the current page is clearly marked',
        seconds,
      );

  /// FPG-0302: Error while loading more. P1 · All · Manual
  List<BistAction> FPG_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPG-0302 · Error while loading more',
        'The connection is lost while the next page is loading',
        '1. Load more',
        'There is a way to retry; the part already loaded is still there',
        seconds,
      );

  /// FPG-0303: Filtering / searching goes back to the first page. P2 · All · Manual
  List<BistAction> FPG_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPG-0303 · Filtering / searching goes back to the first page',
        'Page 3 is open',
        '1. Change the filter / search term',
        'The list goes back to the first page of the new results',
        seconds,
      );

  // Conditions and business rules (function/business_rule.md)

  /// FRU-0101: Each rule has a case that meets it and a case that does not. P0 · All · Manual
  List<BistAction> FRU_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FRU-0101 · Each rule has a case that meets it and a case that does not',
        'The list of rules from the documents',
        '1. For each rule, do the action once with the rule met and once with the rule not met',
        'Met: the action is allowed; not met: the action is blocked, with the reason',
        seconds,
      );

  /// FRU-0102: Combinations of several conditions (decision table). P1 · All · Manual
  List<BistAction> FRU_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FRU-0102 · Combinations of several conditions (decision table)',
        'A rule that depends on several conditions',
        '1. Make a decision table 2. Run each column',
        'The result of each column is as documented',
        seconds,
      );

  /// FRU-0103: An action that does not apply is hidden / disabled. P2 · All · Manual
  List<BistAction> FRU_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FRU-0103 · An action that does not apply is hidden / disabled',
        'A rule makes an action not applicable',
        '1. Look at the screen',
        'The action is hidden / disabled, with an explanation (as designed)',
        seconds,
      );

  /// FRU-0104: Rules are applied both in the app and on the server. P1 · All · Expert
  List<BistAction> FRU_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FRU-0104 · Rules are applied both in the app and on the server',
        'An important rule',
        '1. Get around the rule by calling the API directly (DEV)',
        'The server blocks it',
        seconds,
      );

  /// FRU-0105: Hidden limits are written in the documents. P2 · All · Manual
  List<BistAction> FRU_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FRU-0105 · Hidden limits are written in the documents',
        'A calculation with an upper limit / a lower limit / rounding',
        '1. Compare the code / the result with the documents',
        'Every limit is written in the business documents',
        seconds,
      );

  /// FRU-0201: Every valid status change. P1 · All · Manual
  List<BistAction> FRU_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FRU-0201 · Every valid status change',
        'A record with a lifecycle (draft → pending approval → published → closed)',
        '1. Go through each status change',
        'The status changes correctly, and the right users are allowed to change it',
        seconds,
      );

  /// FRU-0202: An invalid status change is blocked. P1 · All · Manual
  List<BistAction> FRU_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FRU-0202 · An invalid status change is blocked',
        'A record with a lifecycle (draft → pending approval → published → closed)',
        '1. Try to skip a step / go back when that is not allowed',
        'Blocked',
        seconds,
      );

  /// FRU-0203: The available actions depend on the status. P2 · All · Manual
  List<BistAction> FRU_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FRU-0203 · The available actions depend on the status',
        'Each status',
        '1. Look at the actions that can be done',
        'As documented (e.g. a closed record cannot be edited)',
        seconds,
      );

  /// FRU-0301: Rules by role. P1 · All · Manual
  List<BistAction> FRU_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FRU-0301 · Rules by role',
        'Several roles',
        '1. Do the same action with each role',
        'Each role has exactly the permissions given in the documents',
        seconds,
      );

  /// FRU-0302: Rules by time. P1 · All · Manual
  List<BistAction> FRU_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FRU-0302 · Rules by time',
        'A rule tied to a point in time (deadline, opening time)',
        '1. Do the action before, exactly at and after that time',
        'As documented',
        seconds,
      );

  /// FRU-0304: Changing the configuration of a rule. P2 · All · Manual
  List<BistAction> FRU_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FRU-0304 · Changing the configuration of a rule',
        'A rule that can be configured (admin)',
        '1. Change the configuration 2. Do the action',
        'The new rule applies, from the point in time set by the design',
        seconds,
      );

  // Result messages (function/result_message.md)

  /// FNT-0101: A success is reported as a success. P1 · All · Manual, BIST
  List<BistAction> FNT_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FNT-0101 · A success is reported as a success',
        'An action that succeeds',
        '1. Do it',
        'The success message matches the action (saved / deleted / sent)',
        seconds,
      );

  /// FNT-0102: A failure is not reported as a success. P0 · All · Manual
  List<BistAction> FNT_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FNT-0102 · A failure is not reported as a success',
        'An action that fails (the server rejects it)',
        '1. Do it',
        'An error is shown; the app does not show "success" first and then the error',
        seconds,
      );

  /// FNT-0103: An intermediate result is stated clearly. P1 · All · Manual
  List<BistAction> FNT_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FNT-0103 · An intermediate result is stated clearly',
        'An action that is pending approval / being processed in the background',
        '1. Do it',
        'The message gives the correct status (pending approval, posting…) and does not say "posted"',
        seconds,
      );

  /// FNT-0104: The message names the specific object. P3 · All · Manual
  List<BistAction> FNT_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FNT-0104 · The message names the specific object',
        'An action on one object',
        '1. Do it',
        'The message clearly names the object (e.g. "Unblocked \\<name>") if the design has it',
        seconds,
      );

  /// FNT-0105: There are no unnecessary messages. P3 · All · Manual
  List<BistAction> FNT_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FNT-0105 · There are no unnecessary messages',
        'A frequent action whose result is obvious',
        '1. Do it many times',
        'No message pops up for every small action (as designed)',
        seconds,
      );

  /// FNT-0106: Messages are in the right language, with no technical wording. P2 · All · Manual
  List<BistAction> FNT_0106({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FNT-0106 · Messages are in the right language, with no technical wording',
        'The messages',
        '1. Change the language, do the actions',
        'The right language; no raw error codes (as in UER-0302)',
        seconds,
      );

  // Cancel an action (function/cancel.md)

  /// FCA-0101: Canceling before sending. P1 · All · Manual
  List<BistAction> FCA_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FCA-0101 · Canceling before sending',
        'An action with several steps, now at a middle step',
        '1. Tap Cancel',
        'The app leaves the flow and saves nothing; if data has been entered, it asks before discarding it',
        seconds,
      );

  /// FCA-0102: Canceling in the confirmation dialog. P1 · All · Manual, BIST
  List<BistAction> FCA_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FCA-0102 · Canceling in the confirmation dialog',
        'The confirmation dialog of an action',
        '1. Choose Cancel',
        'The action is not carried out; the app goes back to the correct screen, and the entered data is still there',
        seconds,
      );

  /// FCA-0103: Canceling while sending (if allowed). P2 · All · Manual
  List<BistAction> FCA_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FCA-0103 · Canceling while sending (if allowed)',
        'An action that takes a long time to send and has a cancel button',
        '1. Cancel while it is being sent',
        'No partial record is created; a clear message says that it was canceled / that it had already been sent',
        seconds,
      );

  /// FCA-0104: No partial data is left after canceling. P2 · All · Manual
  List<BistAction> FCA_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FCA-0104 · No partial data is left after canceling',
        'An action whose files are partly uploaded',
        '1. Cancel',
        'No orphaned files / records are left (as designed)',
        seconds,
      );

  /// FCA-0105: Doing the action again after canceling. P2 · All · Manual
  List<BistAction> FCA_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FCA-0105 · Doing the action again after canceling',
        'The action was just canceled',
        '1. Open the action again',
        'If you chose to discard, it starts clean; if you chose to keep a draft, the whole draft is still there; no old data is mixed in',
        seconds,
      );

  /// FCA-0106: Canceling with Back / close. P2 · All · Manual
  List<BistAction> FCA_0106({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FCA-0106 · Canceling with Back / close',
        'An action is in progress',
        '1. Press Back / tap ✕',
        'Exactly the same as the Cancel button: the app leaves the flow and saves nothing; if data has been entered, it asks before discarding it',
        seconds,
      );

  /// FCA-0107: Canceling does not affect other actions. P3 · All · Manual
  List<BistAction> FCA_0107({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FCA-0107 · Canceling does not affect other actions',
        'Another action is running in the background',
        '1. Cancel the current action',
        'The other background action keeps running',
        seconds,
      );

  // Push notifications (function/push_notification.md)

  /// FPU-0101: Receiving a notification while the app is open (in the foreground). P1 · Android, iOS, Web · Real device
  List<BistAction> FPU_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPU-0101 · Receiving a notification while the app is open (in the foreground)',
        'The app is on any screen',
        '1. Trigger an event that creates a notification',
        'As designed: a notification inside the app / a system banner; no duplicates',
        seconds,
      );

  /// FPU-0102: Receiving a notification while the app is in the background. P0 · Android, iOS, Web · Real device
  List<BistAction> FPU_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPU-0102 · Receiving a notification while the app is in the background',
        'The app is in the background',
        '1. Trigger an event',
        'A system notification shows',
        seconds,
      );

  /// FPU-0103: Receiving a notification when the app has been force-quit. P0 · Android, iOS · Real device
  List<BistAction> FPU_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPU-0103 · Receiving a notification when the app has been force-quit',
        'The app was swiped away in the app switcher / the device was just restarted',
        '1. Trigger an event',
        'The notification appears; only an app stopped with Force stop in Android Settings gets none until it is opened again',
        seconds,
      );

  /// FPU-0104: Notifications on devices whose manufacturer customizes battery saving. P2 · Android · Real device
  List<BistAction> FPU_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPU-0104 · Notifications on devices whose manufacturer customizes battery saving',
        'Xiaomi, Oppo… in the default mode',
        '1. Leave the app in the background for a long time 2. Trigger an event',
        'The notification arrives (or the app shows how to turn on the permission to run in the background)',
        seconds,
      );

  /// FPU-0105: Web: receiving a notification with the tab closed and the browser open. P2 · Web · Manual
  List<BistAction> FPU_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPU-0105 · Web: receiving a notification with the tab closed and the browser open',
        'Web, with the notification permission granted',
        '1. Close the tab 2. Trigger an event',
        'The notification shows (as designed)',
        seconds,
      );

  /// FPU-0201: The notification content is correct. P1 · All · Real device
  List<BistAction> FPU_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPU-0201 · The notification content is correct',
        'A notification with a person\'s name and content',
        '1. Read it',
        'The content is correct; the name shown is the one the recipient has for that person (nickname)',
        seconds,
      );

  /// FPU-0202: The notification content is in the recipient's language. P2 · All · Real device
  List<BistAction> FPU_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPU-0202 · The notification content is in the recipient\'s language',
        'The recipient uses a different language from the sender',
        '1. Read it',
        'In the recipient\'s language',
        seconds,
      );

  /// FPU-0203: Sensitive content is not exposed in notifications. P1 · Android, iOS · Real device
  List<BistAction> FPU_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPU-0203 · Sensitive content is not exposed in notifications',
        'An encrypted message / private content',
        '1. Look at the notification on the lock screen',
        'No sensitive content shows (as designed)',
        seconds,
      );

  /// FPU-0204: Tapping a notification opens the correct screen. P0 · All · Real device
  List<BistAction> FPU_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPU-0204 · Tapping a notification opens the correct screen',
        'A notification',
        '1. Tap it with the app in the foreground / background / closed',
        'The correct screen opens with the correct data; Back goes to a sensible place',
        seconds,
      );

  /// FPU-0205: Actions on a notification. P2 · Android, iOS · Real device
  List<BistAction> FPU_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPU-0205 · Actions on a notification',
        'A notification with buttons (reply, mark as read)',
        '1. Tap a button on the notification',
        'The action works correctly, with no need to open the app (as designed)',
        seconds,
      );

  /// FPU-0206: Grouping notifications. P3 · Android, iOS · Real device
  List<BistAction> FPU_0206({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPU-0206 · Grouping notifications',
        'Many notifications from the same source',
        '1. Trigger many notifications',
        'They are grouped correctly; no spam',
        seconds,
      );

  /// FPU-0301: Badge on the app icon. P2 · Android, iOS · Real device
  List<BistAction> FPU_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPU-0301 · Badge on the app icon',
        'There are unread notifications',
        '1. Look at the app icon 2. Read them all',
        'A number / dot shows according to the settings; it goes away once they are read',
        seconds,
      );

  /// FPU-0302: Turning off notifications in the app. P1 · All · Real device
  List<BistAction> FPU_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPU-0302 · Turning off notifications in the app',
        'The notification settings of the app',
        '1. Turn off one type 2. Trigger an event of that type',
        'No notification of that type arrives; other types still arrive',
        seconds,
      );

  /// FPU-0303: Turning off the system notification permission. P1 · Android, iOS · Real device
  List<BistAction> FPU_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPU-0303 · Turning off the system notification permission',
        'Notifications are turned off in the device settings',
        '1. Trigger an event 2. Turn the permission back on',
        'No notification arrives; once the permission is back on, notifications arrive',
        seconds,
      );

  /// FPU-0304: No notifications after signing out. P0 · All · Real device
  List<BistAction> FPU_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPU-0304 · No notifications after signing out',
        'Signed out',
        '1. Trigger an event for the previous account',
        'The device does not receive a notification',
        seconds,
      );

  /// FPU-0305: Notifications on several devices, after switching accounts. P1 · All · Real device
  List<BistAction> FPU_0305({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPU-0305 · Notifications on several devices, after switching accounts',
        'An account is signed in on two devices; a device has switched accounts',
        '1. Trigger an event',
        'The notification goes to exactly the devices that are signed in to the correct account',
        seconds,
      );

  /// FPU-0306: No notification for your own actions. P2 · All · Manual
  List<BistAction> FPU_0306({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPU-0306 · No notification for your own actions',
        'You do the action yourself',
        '1. Do it',
        'You get no notification about yourself (as designed)',
        seconds,
      );

  /// FPU-0401: No notification for the conversation that is being viewed. P1 · All · Manual
  List<BistAction> FPU_0401({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPU-0401 · No notification for the conversation that is being viewed',
        'Conversation A is open',
        '1. Receive a new message in A',
        'The message shows on the screen; no extra notification shows, and the unread count does not go up',
        seconds,
      );

  /// FPU-0402: A notification still shows while another conversation is being viewed. P1 · All · Manual
  List<BistAction> FPU_0402({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPU-0402 · A notification still shows while another conversation is being viewed',
        'Conversation A is open',
        '1. Receive a new message in B',
        'There is a notification for B; tapping it opens B',
        seconds,
      );

  /// FPU-0403: A notification still shows when the app is in the background with the conversation open. P1 · Android, iOS · Real device
  List<BistAction> FPU_0403({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPU-0403 · A notification still shows when the app is in the background with the conversation open',
        'Conversation A is open',
        '1. Send the app to the background or lock the device 2. Receive a new message in A',
        'There is a system notification',
        seconds,
      );

  /// FPU-0404: One event that matches several reasons gives only one notification. P1 · All · Manual
  List<BistAction> FPU_0404({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPU-0404 · One event that matches several reasons gives only one notification',
        'The recipient both follows the author and is tagged',
        '1. Have the author publish a post that tags the recipient',
        'One single notification, which gives the most relevant reason',
        seconds,
      );

  /// FPU-0405: Being mentioned in a group whose notifications are turned off. P1 · All · Manual
  List<BistAction> FPU_0405({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPU-0405 · Being mentioned in a group whose notifications are turned off',
        'Group notifications are turned off; the project has recorded whether a mention gives a notification or not',
        '1. Have another user mention you in the group',
        'As in the choice the project recorded; if the project has not recorded one, the result is "not tested"',
        seconds,
      );

  /// FPU-0406: Editing content notifies only the people who were newly added. P1 · All · Manual
  List<BistAction> FPU_0406({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPU-0406 · Editing content notifies only the people who were newly added',
        'A post that already tags A',
        '1. Edit the post, also tag B',
        'B gets a notification; A does not get one again',
        seconds,
      );

  /// FPU-0407: When content is withdrawn, its old notification goes away too. P2 · All · Manual
  List<BistAction> FPU_0407({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPU-0407 · When content is withdrawn, its old notification goes away too',
        'A notification about a tag or a message has been received',
        '1. Have the sender remove the tag or delete the content 2. Open the list of notifications',
        'That notification is gone; if the old notification is tapped anyway, a message says the content is no longer available, with no error',
        seconds,
      );

  /// FPU-0408: A notification already read on another device. P2 · All · Real device
  List<BistAction> FPU_0408({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FPU-0408 · A notification already read on another device',
        'Two devices with the same account both receive the notification',
        '1. Read it on device A 2. Look at device B',
        'The unread count on device B goes down too',
        seconds,
      );

  // User settings (function/settings.md)

  /// FST-0101: A setting applies immediately in every place. P1 · All · Manual
  List<BistAction> FST_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FST-0101 · A setting applies immediately in every place',
        'A settings screen with no Save button (switches, badge style, language, the app\'s font size)',
        '1. Change a setting 2. Look at the related screens',
        'It applies at once on every related screen, with no need to tap Save',
        seconds,
      );

  /// FST-0102: Settings that apply to notifications and the server. P1 · All · Manual
  List<BistAction> FST_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FST-0102 · Settings that apply to notifications and the server',
        'A setting that affects the server side (receiving notifications, privacy)',
        '1. Change it 2. Check from another account / with a notification',
        'It is applied correctly on the server side',
        seconds,
      );

  /// FST-0103: Settings that depend on each other. P2 · All · Manual
  List<BistAction> FST_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FST-0103 · Settings that depend on each other',
        'A child setting that has an effect only when its parent setting is on',
        '1. Turn the parent off',
        'The child setting is disabled / hidden, as designed',
        seconds,
      );

  /// FST-0104: Error while saving a setting. P2 · All · Manual
  List<BistAction> FST_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FST-0104 · Error while saving a setting',
        'The server has an error',
        '1. Change the setting',
        'An error is shown, and the state goes back to what it was (as in UST-0401)',
        seconds,
      );

  /// FST-0105: A setting applies when Save is tapped. P1 · All · Manual
  List<BistAction> FST_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FST-0105 · A setting applies when Save is tapped',
        'A settings screen with a Save button',
        '1. Change a setting, leave the screen and choose to discard the change, look at the related screens 2. Change it again, tap Save, look at the related screens',
        'Nothing is applied before Save is tapped; after Save is tapped, the setting applies at once on every related screen',
        seconds,
      );

  /// FST-0201: Settings are kept after closing the app. P1 · All · Manual
  List<BistAction> FST_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FST-0201 · Settings are kept after closing the app',
        'A setting has been changed',
        '1. Force-quit the app, reopen it',
        'The setting is kept',
        seconds,
      );

  /// FST-0202: Settings are kept after signing in again / changing devices. P2 · All · Manual
  List<BistAction> FST_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FST-0202 · Settings are kept after signing in again / changing devices',
        'A setting that is stored on the server',
        '1. Sign out and sign in again 2. Sign in on another device',
        'The setting is kept both times',
        seconds,
      );

  /// FST-0203: Restoring the default settings. P3 · All · Manual
  List<BistAction> FST_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FST-0203 · Restoring the default settings',
        'There is a restore button',
        '1. Tap it',
        'The settings go back to exactly the documented default values',
        seconds,
      );

  /// FST-0204: Only the settings that apply to the platform are shown. P3 · Web · Manual
  List<BistAction> FST_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FST-0204 · Only the settings that apply to the platform are shown',
        'A setting that only makes sense in the app (saving to the device, vibration)',
        '1. Open the settings on the web',
        'Options that do not apply are not shown / are disabled',
        seconds,
      );

  /// FST-0205: The settings items can be found. P2 · All · Manual
  List<BistAction> FST_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FST-0205 · The settings items can be found',
        'A settings item you need to use',
        '1. Look for it on the settings screen',
        'It is in a sensible place; no item that the documents mention is missing',
        seconds,
      );

  /// FST-0206: The settings of one account do not apply to another account. P1 · All · Manual
  List<BistAction> FST_0206({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FST-0206 · The settings of one account do not apply to another account',
        'Two accounts share one device',
        '1. With account A, change a personal setting 2. Sign in with account B',
        'B keeps B\'s own settings',
        seconds,
      );

  /// FST-0207: Settings that belong to the device are kept after signing out. P2 · All · Manual
  List<BistAction> FST_0207({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FST-0207 · Settings that belong to the device are kept after signing out',
        'A language and a light / dark mode have been chosen',
        '1. Sign out',
        'The sign-in screen still uses the chosen language and mode',
        seconds,
      );

  // Sharing (function/share.md)

  /// FSH-0101: The shared content and link are correct. P1 · All · Real device
  List<BistAction> FSH_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FSH-0101 · The shared content and link are correct',
        'A share button',
        '1. Share through an app (messaging, social network)',
        'The content and link are correct; the link preview (title, image) is correct',
        seconds,
      );

  /// FSH-0102: The share options fit the type of content. P2 · All · Manual
  List<BistAction> FSH_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FSH-0102 · The share options fit the type of content',
        'Sharing a photo, a video, a text post',
        '1. Open the share menu of each type',
        'Only the options that apply are there (no "Save photo" for a video)',
        seconds,
      );

  /// FSH-0104: Sharing private content. P1 · All · Manual
  List<BistAction> FSH_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FSH-0104 · Sharing private content',
        'Private content / a private group that the app allows sharing; an account that has no permission to view it',
        '1. Share the content 2. Open what was shared with the account that has no permission',
        'People without permission cannot view the content',
        seconds,
      );

  /// FSH-0106: Receiving content shared from another app. P2 · Android, iOS · Real device
  List<BistAction> FSH_0106({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FSH-0106 · Receiving content shared from another app',
        'The app accepts shared content (photos, links)',
        '1. Share to the app from another app',
        'The correct compose screen opens with the received content',
        seconds,
      );

  /// FSH-0203: Opening a shared link on a computer. P1 · Web · Manual
  List<BistAction> FSH_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'FSH-0203 · Opening a shared link on a computer',
        'A browser on a computer',
        '1. Open the link',
        'The web page shows the correct content',
        seconds,
      );

  // Platforms (compatibility/platform.md)

  /// CPL-0101: The main flow works on every platform. P0 · All · Manual
  List<BistAction> CPL_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CPL-0101 · The main flow works on every platform',
        'The Android, iOS and web versions',
        '1. Run the P0 cases of the main flow on each platform',
        'They pass on every platform',
        seconds,
      );

  /// CPL-0102: Data created on one platform shows correctly on another. P1 · All · Manual
  List<BistAction> CPL_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CPL-0102 · Data created on one platform shows correctly on another',
        'Posts, messages and files created on iOS',
        '1. View them on Android and the web',
        'Everything is shown, and shown correctly (text, images, files, audio)',
        seconds,
      );

  /// CPL-0103: Intended differences are recorded in the design. P2 · All · Manual
  List<BistAction> CPL_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CPL-0103 · Intended differences are recorded in the design',
        'A feature that differs between platforms',
        '1. Compare it with the documentation',
        'Every difference is in the documentation, there are no unexpected differences',
        seconds,
      );

  /// CPL-0104: The UI follows the platform standard (if designed). P3 · Android, iOS · Manual
  List<BistAction> CPL_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CPL-0104 · The UI follows the platform standard (if designed)',
        'A component with a platform-specific style (switch, date picker, dialog)',
        '1. Compare it on Android and iOS',
        'As designed (follows the platform or is the same everywhere); if the project has not recorded its choice, the result is "not tested"',
        seconds,
      );

  /// CPL-0201: A feature that is missing on one platform. P1 · Web · Manual
  List<BistAction> CPL_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CPL-0201 · A feature that is missing on one platform',
        'A feature that only the app has (phone calls, sensors)',
        '1. Open it on the web',
        'It is hidden / there is a clear message, and there is no button that does nothing',
        seconds,
      );

  /// CPL-0203: Blocking / detecting screenshots. P2 · Android, iOS · Real device
  List<BistAction> CPL_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CPL-0203 · Blocking / detecting screenshots',
        'A sensitive screen',
        '1. Take a screenshot on Android and iOS',
        'Android blocks it; iOS detects it / hides the content (as designed)',
        seconds,
      );

  /// CPL-0204: Desktop app (if available). P2 · All · Manual
  List<BistAction> CPL_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CPL-0204 · Desktop app (if available)',
        'The macOS / Windows version',
        '1. Run the main flow 2. Resize the window, use the mouse and the keyboard',
        'It works correctly, like the web / app',
        seconds,
      );

  /// CPL-0205: The web app runs like an installed app (PWA, if available). P3 · Web · Manual
  List<BistAction> CPL_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CPL-0205 · The web app runs like an installed app (PWA, if available)',
        'The web app was added to the home screen',
        '1. Open it from its icon',
        'It opens correctly, and the address bar does not show (as designed)',
        seconds,
      );

  // OS versions (compatibility/os_version.md)

  /// COV-0101: The minimum OS version the app supports. P1 · Android, iOS · Manual
  List<BistAction> COV_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'COV-0101 · The minimum OS version the app supports',
        'A device / emulator / simulator with the lowest version',
        '1. Install the app, open it, run the main flow',
        'It works correctly',
        seconds,
      );

  /// COV-0102: The latest OS version. P0 · Android, iOS · Real device
  List<BistAction> COV_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'COV-0102 · The latest OS version',
        'A device with the newest OS version (including the beta when the final OS version is about to come out)',
        '1. Run the P0 cases',
        'They pass',
        seconds,
      );

  /// COV-0103: A device below the minimum OS version. P3 · Android, iOS · Manual
  List<BistAction> COV_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'COV-0103 · A device below the minimum OS version',
        'A device with a version lower than the minimum',
        '1. Search in the store / install',
        'The store does not allow the installation, or the app says that an upgrade is needed',
        seconds,
      );

  /// COV-0104: A bug that happens on only one OS version. P1 · Android, iOS · Real device
  List<BistAction> COV_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'COV-0104 · A bug that happens on only one OS version',
        'A known bug that depends on the OS version',
        '1. Repeat the steps on that version and on other versions',
        'The version with the bug is recorded clearly; the fix works on every version',
        seconds,
      );

  /// COV-0201: Notification permission (Android 13+). P1 · Android 13+ · Real device
  List<BistAction> COV_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'COV-0201 · Notification permission (Android 13+)',
        'Android 13+, a new install',
        '1. Open the app',
        'The app asks for the notification permission at the right time; if it is denied, the app handles that correctly (as in SOP)',
        seconds,
      );

  /// COV-0204: The keyboard returns to the old field by itself (iOS 26+). P0 · iOS 26+ · Real device
  List<BistAction> COV_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ?? _byTester('COV-0204 · The keyboard returns to the old field by itself (iOS 26+)', 'iOS 26+', '1. Run IKB-0901–IKB-0907', 'They pass', seconds);

  /// COV-0206: Reviewing the release notes of a new OS version. P2 · Android, iOS · Manual
  List<BistAction> COV_0206({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'COV-0206 · Reviewing the release notes of a new OS version',
        'There is a new OS version',
        '1. Read the list of behavior changes 2. Add cases for the changes that affect the app',
        'The library has cases for the changes that affect the app',
        seconds,
      );

  // Devices and manufacturers (compatibility/device.md)

  /// CDV-0101: Low-end devices. P1 · Android, iOS · Real device
  List<BistAction> CDV_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CDV-0101 · Low-end devices',
        'An Android device with 2–3 GB RAM / the oldest supported iPhone',
        '1. Run the main flow',
        'Usable, no crash (animations may be reduced)',
        seconds,
      );

  /// CDV-0102: Devices customized by their manufacturer close background apps. P1 · Android · Real device
  List<BistAction> CDV_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CDV-0102 · Devices customized by their manufacturer close background apps',
        'Xiaomi, Oppo, Vivo, Samsung',
        '1. Leave the app in the background for a long time 2. Check notifications and sync',
        'Notifications arrive and the data is in sync when the app is reopened; or there are instructions for turning on the permission to run in the background',
        seconds,
      );

  /// CDV-0104: Tablets. P2 · Android, iOS · Real device
  List<BistAction> CDV_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CDV-0104 · Tablets',
        'An iPad, an Android tablet',
        '1. Run the main flow',
        'The layout for large screens is as designed (several columns, maximum width); no content is missing at the edges',
        seconds,
      );

  /// CDV-0201: A device without a camera / microphone. P2 · All · Manual
  List<BistAction> CDV_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CDV-0201 · A device without a camera / microphone',
        'An emulator / simulator, a computer without a camera',
        '1. Use a feature that needs the camera / microphone',
        'A clear message, no crash',
        seconds,
      );

  /// CDV-0202: A device without biometrics. P2 · Android, iOS · Real device
  List<BistAction> CDV_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CDV-0202 · A device without biometrics',
        'A device without fingerprint / face recognition',
        '1. Open the settings for biometric sign-in',
        'The setting is hidden / a message says it is not supported',
        seconds,
      );

  /// CDV-0203: A device without GPS / sensors. P3 · Android, iOS · Real device
  List<BistAction> CDV_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CDV-0203 · A device without GPS / sensors',
        'A device that lacks the sensor',
        '1. Use a feature that needs the location / a sensor',
        'A message shows / another way is used',
        seconds,
      );

  /// CDV-0204: A device without Google services. P3 · Android · Real device
  List<BistAction> CDV_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CDV-0204 · A device without Google services',
        'An Android device without Google Play (Huawei)',
        '1. Install the app, sign in, receive a notification',
        'As designed (supported / a message says it is not supported)',
        seconds,
      );

  // Screen sizes, split screen, foldables (compatibility/screen_size.md)

  /// CSZ-0101: The smallest supported phone. P1 · Android, iOS · Manual
  List<BistAction> CSZ_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CSZ-0101 · The smallest supported phone',
        'iPhone SE / a 360 dp Android phone',
        '1. Go through all the main screens',
        'No content is cut off, every button can be tapped (as in URE-0102)',
        seconds,
      );

  /// CSZ-0102: The largest phone. P2 · Android, iOS · Manual
  List<BistAction> CSZ_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CSZ-0102 · The largest phone',
        'iPhone Pro Max / an Android phone with a large screen',
        '1. Go through the screens',
        'The layout does not look strangely empty, and the buttons are within reach',
        seconds,
      );

  /// CSZ-0103: Tablets in portrait and landscape. P1 · Android, iOS · Manual
  List<BistAction> CSZ_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CSZ-0103 · Tablets in portrait and landscape',
        'iPad mini, iPad Pro 13, an Android tablet',
        '1. Go through the screens in portrait and in landscape',
        'The layout follows the size (as in URE-0103, URE-0104), no content is missing',
        seconds,
      );

  /// CSZ-0104: The web at emulated device sizes. P2 · Web · Manual
  List<BistAction> CSZ_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CSZ-0104 · The web at emulated device sizes',
        'A browser in device emulation mode',
        '1. Choose each common size',
        'At each device size: no content is cut off, every button can be clicked, the layout fits the size',
        seconds,
      );

  /// CSZ-0201: Split screen. P2 · Android, iOS · Real device
  List<BistAction> CSZ_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CSZ-0201 · Split screen',
        'iPad Split View / Android split screen',
        '1. Open the app in split screen, change the ratio',
        'The layout follows the real size of the window, no data is lost (as in URE-0204)',
        seconds,
      );

  /// CSZ-0202: Slide Over, floating window. P3 · Android, iOS · Real device
  List<BistAction> CSZ_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CSZ-0202 · Slide Over, floating window',
        'iPad / Android floating window',
        '1. Open the app in a small window',
        'It can be used as on a narrow screen',
        seconds,
      );

  /// CSZ-0203: Stage Manager, free resizing. P3 · Android, iOS · Real device
  List<BistAction> CSZ_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CSZ-0203 · Stage Manager, free resizing',
        'iPad / Android tablet',
        '1. Drag to resize the window',
        'The layout changes with the real size of the window while dragging and does not break at the breakpoints; the data being entered is still there',
        seconds,
      );

  /// CSZ-0204: Folding / unfolding a foldable while in use. P3 · Android · Real device
  List<BistAction> CSZ_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CSZ-0204 · Folding / unfolding a foldable while in use',
        'A foldable',
        '1. While entering data, fold / unfold the device',
        'The layout changes with the screen, the data is still there',
        seconds,
      );

  // Resolution, pixel density, zoom (compatibility/density.md)

  /// CDP-0101: Low-density screen. P3 · Android, Web · Manual
  List<BistAction> CDP_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CDP-0101 · Low-density screen',
        'A low-density Android device (mdpi / hdpi), a 1x computer display',
        '1. Go through the screens with images, icons and thin lines',
        '1 px lines do not disappear / blur; images are not shrunk too much',
        seconds,
      );

  /// CDP-0102: Very high-density screen. P2 · Android, iOS · Real device
  List<BistAction> CDP_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CDP-0102 · Very high-density screen',
        'A 3x / 4x device',
        '1. Go through the screens',
        'Images use a version with a suitable resolution and are not blurry; no image loads a version larger than necessary',
        seconds,
      );

  /// CDP-0103: External display with a different density. P3 · Web, iOS · Manual
  List<BistAction> CDP_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CDP-0103 · External display with a different density',
        'A computer connected to two displays with different densities / an iPad connected to an external display',
        '1. Drag the web / app window to the other display',
        'It is shown sharply and at the correct size on the new display',
        seconds,
      );

  /// CDP-0201: Display scale of 125%, 150% on Windows. P1 · Web · Manual
  List<BistAction> CDP_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CDP-0201 · Display scale of 125%, 150% on Windows',
        'A Windows computer with its display scale set to 125% / 150%',
        '1. Open the web app 2. Tap / click, scroll with the scroll wheel, drag',
        'The click position and the scrolled area match where the pointer is; text and images are not blurry',
        seconds,
      );

  /// CDP-0202: Display zoom on a phone. P2 · Android, iOS · Manual
  List<BistAction> CDP_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CDP-0202 · Display zoom on a phone',
        'iOS Display Zoom / a large Display size on Android',
        '1. Set the highest zoom level 2. Go through the main screens',
        'The layout is like that of a device with a narrower screen; no content is cut off, buttons can be tapped',
        seconds,
      );

  /// CDP-0203: Several browser zoom levels. P2 · Web · Manual
  List<BistAction> CDP_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CDP-0203 · Several browser zoom levels',
        'The browser is zoomed to 50%, 90%, 110%, 175%',
        '1. Go through the screens; click, drag a slider',
        'The layout, click position and dragging are correct at every level',
        seconds,
      );

  /// CDP-0204: Changing the zoom level while the page is open. P3 · Web · Manual
  List<BistAction> CDP_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CDP-0204 · Changing the zoom level while the page is open',
        'The web app is open',
        '1. Press Ctrl + / Ctrl −',
        'The page is laid out again at once, and the click position is not shifted',
        seconds,
      );

  // Screen rotation (compatibility/orientation.md)

  /// COR-0101: Landscape layout on a phone. P1 · Android, iOS · Manual
  List<BistAction> COR_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'COR-0101 · Landscape layout on a phone',
        'A phone in landscape',
        '1. Go through the main screens',
        'Nothing overlaps; the notch at the side does not cover content; every button can be tapped',
        seconds,
      );

  /// COR-0102: A screen with a locked orientation keeps its orientation. P2 · Android, iOS · Manual
  List<BistAction> COR_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'COR-0102 · A screen with a locked orientation keeps its orientation',
        'A screen designed for portrait only / landscape only',
        '1. Rotate the device',
        'The screen does not rotate; after going to another screen that is not locked, it rotates normally',
        seconds,
      );

  /// COR-0103: The orientation is locked only where the design says so. P2 · Android, iOS · Manual
  List<BistAction> COR_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'COR-0103 · The orientation is locked only where the design says so',
        'A tablet',
        '1. Rotate the device on every screen',
        'Every screen rotates (except screens with a reason not to), and the layout is correct',
        seconds,
      );

  /// COR-0104: Opening the app while the device is in landscape. P3 · Android, iOS · Manual
  List<BistAction> COR_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'COR-0104 · Opening the app while the device is in landscape',
        'The device is in landscape, rotation lock is off',
        '1. Open the app',
        'The startup screen and the first screen show in the correct orientation, not distorted',
        seconds,
      );

  /// COR-0105: The system's rotation lock is respected. P3 · Android, iOS · Manual
  List<BistAction> COR_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'COR-0105 · The system\'s rotation lock is respected',
        'Rotation lock is turned on in the control center',
        '1. Rotate the device',
        'The app stays in portrait (except for full-screen video, as designed)',
        seconds,
      );

  /// COR-0201: Full-screen video follows the orientation. P2 · Android, iOS · Manual
  List<BistAction> COR_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'COR-0201 · Full-screen video follows the orientation',
        'A video is being watched',
        '1. Tap full screen 2. Rotate to landscape / portrait',
        'Landscape: the video fills the screen in landscape; portrait: it returns to portrait with the correct aspect ratio; in both, the controls are in the right place, not in the middle of the screen',
        seconds,
      );

  /// COR-0202: Rotating quickly again and again. P3 · Android, iOS · Manual
  List<BistAction> COR_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'COR-0202 · Rotating quickly again and again',
        'A screen with data',
        '1. Rotate back and forth quickly 5 times',
        'No stutter, no crash, the final layout is correct',
        seconds,
      );

  /// COR-0203: Rotating while an animation is running / while loading. P3 · Android, iOS · Manual
  List<BistAction> COR_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'COR-0203 · Rotating while an animation is running / while loading',
        'A screen transition is running / loading is in progress',
        '1. Rotate the device before it finishes',
        'No error, it finishes correctly',
        seconds,
      );

  /// COR-0204: 3D scenes, maps and the camera when rotating. P2 · Android, iOS · Real device
  List<BistAction> COR_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'COR-0204 · 3D scenes, maps and the camera when rotating',
        'A screen with a 3D scene, a map or the camera',
        '1. Rotate',
        'The picture has the correct aspect ratio; the controls turn with the screen',
        seconds,
      );

  /// COR-0205: Leaving full screen restores the previous orientation. P1 · Android, iOS · Manual
  List<BistAction> COR_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'COR-0205 · Leaving full screen restores the previous orientation',
        'The device is held in portrait, a video is playing in full screen in landscape',
        '1. Leave full screen',
        'Back in portrait; the system bars show again, the layout is correct',
        seconds,
      );

  // Browsers (compatibility/browser.md)

  /// CBR-0101: New versions of Chrome and Edge. P0 · Web · Manual
  List<BistAction> CBR_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CBR-0101 · New versions of Chrome and Edge',
        'Computer',
        '1. Load the page and run the main flow',
        'It loads, with no console error that blocks a function',
        seconds,
      );

  /// CBR-0102: Safari on macOS. P1 · Web · Manual
  List<BistAction> CBR_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CBR-0102 · Safari on macOS',
        'Mac',
        '1. Load the page and run the main flow',
        'It loads; fonts, scrolling, uploading and downloading files, and sound work',
        seconds,
      );

  /// CBR-0103: Safari on iPad and iPhone. P0 · Web · Real device
  List<BistAction> CBR_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CBR-0103 · Safari on iPad and iPhone',
        'iPad / iPhone',
        '1. Load the page',
        'It gets past the startup screen and is not stuck at the logo; the main flow runs',
        seconds,
      );

  /// CBR-0104: Firefox. P2 · Web · Manual
  List<BistAction> CBR_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ?? _byTester('CBR-0104 · Firefox', 'Computer', '1. Run the main flow', 'It loads and works correctly (at the chosen level of support)', seconds);

  /// CBR-0105: Old / unsupported browser. P3 · Web · Manual
  List<BistAction> CBR_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CBR-0105 · Old / unsupported browser',
        'A browser version below the supported level',
        '1. Open the page',
        'A message says that the browser is not supported and suggests an update; no blank page',
        seconds,
      );

  /// CBR-0201: Private / incognito mode. P2 · Web · Manual
  List<BistAction> CBR_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CBR-0201 · Private / incognito mode',
        'A private window',
        '1. Sign in and use the app',
        'It works; closing the window ends the session (as designed)',
        seconds,
      );

  /// CBR-0202: Blocking third-party cookies, blocking tracking. P2 · Web · Manual
  List<BistAction> CBR_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CBR-0202 · Blocking third-party cookies, blocking tracking',
        'Blocking is on',
        '1. Sign in (including through a social network) and use the app',
        'It works, or a message says that cookies must be allowed',
        seconds,
      );

  /// CBR-0203: Ad blocker. P3 · Web · Manual
  List<BistAction> CBR_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ?? _byTester('CBR-0203 · Ad blocker', 'The ad blocker is on', '1. Use the app', 'The main functions are not blocked by mistake', seconds);

  /// CBR-0204: Browser permissions (notifications, camera, microphone, location). P2 · Web · Manual
  List<BistAction> CBR_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CBR-0204 · Browser permissions (notifications, camera, microphone, location)',
        'The permission is requested for the first time',
        '1. Allow / block it',
        'Works like the operating system permission; if blocked, a message says how to turn it back on in the browser settings',
        seconds,
      );

  /// CBR-0205: The app is open in several tabs. P2 · Web · Manual
  List<BistAction> CBR_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CBR-0205 · The app is open in several tabs',
        'Two tabs with the same account',
        '1. Do something in tab A 2. Look at tab B',
        'No session error; the data updates as designed',
        seconds,
      );

  /// CBR-0301: Opening a link in the Zalo or Facebook browser. P2 · Web · Real device
  List<BistAction> CBR_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CBR-0301 · Opening a link in the Zalo or Facebook browser',
        'A link sent through Zalo / Facebook',
        '1. Open the link in that app',
        'The page works; signing in and downloading files work, or there is a button to open the page in an external browser',
        seconds,
      );

  /// CBR-0302: Chrome on Android. P1 · Web · Real device
  List<BistAction> CBR_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CBR-0302 · Chrome on Android',
        'An Android phone',
        '1. Run the main flow by touch',
        'It works correctly; the address bar hiding / showing does not shift the layout',
        seconds,
      );

  /// CBR-0303: Tapping a text field does not zoom the page. P2 · Web · Real device
  List<BistAction> CBR_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CBR-0303 · Tapping a text field does not zoom the page',
        'Web on a phone',
        '1. Tap a text field',
        'The page does not zoom in and shift by itself (the font size of the field is large enough)',
        seconds,
      );

  // App versions, in-place updates, minimum version (compatibility/app_upgrade.md)

  /// CAV-0101: Installing over the previous version. P0 · Android, iOS · Real device
  List<BistAction> CAV_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CAV-0101 · Installing over the previous version',
        'Version N − 1 has been used, has data and is signed in',
        '1. Install version N over it 2. Open the app',
        'No crash; the user is still signed in, and the data and settings are still there',
        seconds,
      );

  /// CAV-0102: Installing over a much older version. P1 · Android, iOS · Real device
  List<BistAction> CAV_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CAV-0102 · Installing over a much older version',
        'The oldest version that still has users',
        '1. Install the new version over it 2. Open the app',
        'The data is migrated correctly across many versions; no crash',
        seconds,
      );

  /// CAV-0103: Installing the test build over the store build and the other way around. P3 · Android · Real device
  List<BistAction> CAV_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CAV-0103 · Installing the test build over the store build and the other way around',
        'The release build and the test build have the same app ID',
        '1. Install each one over the other',
        'As designed (it installs / a message says that the signature is different)',
        seconds,
      );

  /// CAV-0104: Downgrading (if allowed). P3 · Android · Real device
  List<BistAction> CAV_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CAV-0104 · Downgrading (if allowed)',
        'An older version has been installed over the new version',
        '1. Open the app',
        'The new version\'s data does not cause a crash; or a message says that the data needs to be cleared',
        seconds,
      );

  /// CAV-0105: Uninstalling and reinstalling. P2 · Android, iOS · Real device
  List<BistAction> CAV_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CAV-0105 · Uninstalling and reinstalling',
        'The app is installed and has data',
        '1. Uninstall it 2. Reinstall it',
        'Like a new install; the data on the server can be loaded again',
        seconds,
      );

  /// CAV-0201: A version below the minimum is forced to update. P1 · Android, iOS · Manual
  List<BistAction> CAV_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CAV-0201 · A version below the minimum is forced to update',
        'The server sets a minimum version that is higher than the running version',
        '1. Open the app',
        'A forced update screen with a button to the store; the app cannot be used any further',
        seconds,
      );

  /// CAV-0202: A new version that is optional. P2 · All · Manual
  List<BistAction> CAV_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CAV-0202 · A new version that is optional',
        'There is a newer version, and it is optional',
        '1. Open the app',
        'A message shows once and can be skipped; it does not keep coming back',
        seconds,
      );

  /// CAV-0203: The button that checks for updates. P3 · All · Manual
  List<BistAction> CAV_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CAV-0203 · The button that checks for updates',
        'A settings screen with a version item',
        '1. Tap the button',
        'It correctly says that this is the latest version / that there is a new version',
        seconds,
      );

  /// CAV-0204: An old version that is still supported calls the new server. P1 · Android, iOS · Manual
  List<BistAction> CAV_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CAV-0204 · An old version that is still supported calls the new server',
        'The server has been updated; the old app version is still supported',
        '1. Run the main flow with the old version',
        'It works correctly and ignores the new fields',
        seconds,
      );

  /// CAV-0205: The version number is shown correctly. P3 · All · Manual
  List<BistAction> CAV_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CAV-0205 · The version number is shown correctly',
        'The About / settings screen',
        '1. Look at it',
        'The version and the build number are those of the installed package',
        seconds,
      );

  // Network types (compatibility/network_type.md)

  /// CNW-0101: 4G / 5G mobile network. P1 · Android, iOS · Real device
  List<BistAction> CNW_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CNW-0101 · 4G / 5G mobile network',
        'Wi-Fi is off',
        '1. Run the main flow, load images and videos',
        'It works correctly; images and videos have the quality designed for mobile networks',
        seconds,
      );

  /// CNW-0102: Slow 3G-like network. P2 · All · Manual
  List<BistAction> CNW_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CNW-0102 · Slow 3G-like network',
        'The bandwidth is limited to 3G-like speed',
        '1. Run the main flow',
        'It can be used; there is a loading indicator; a message shows when the wait times out',
        seconds,
      );

  /// CNW-0103: Switching Wi-Fi ↔ mobile network during an upload, a download or a call. P2 · Android, iOS · Real device
  List<BistAction> CNW_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CNW-0103 · Switching Wi-Fi ↔ mobile network during an upload, a download or a call',
        'A file is being uploaded or downloaded / a video call is in progress',
        '1. Move out of Wi-Fi range',
        'The transfer / call does not have to start over from the beginning; no data is lost',
        seconds,
      );

  /// CNW-0104: Mobile data is restricted for the app. P3 · Android, iOS · Real device
  List<BistAction> CNW_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CNW-0104 · Mobile data is restricted for the app',
        'Mobile data is turned off for this app only',
        '1. Open the app when only a mobile network is available',
        'A clear message says there is no connection; the app does not hang',
        seconds,
      );

  /// CNW-0201: Wi-Fi that needs sign-in (captive portal). P3 · Android, iOS · Real device
  List<BistAction> CNW_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CNW-0201 · Wi-Fi that needs sign-in (captive portal)',
        'Coffee shop / hotel Wi-Fi, not signed in yet',
        '1. Open the app',
        'A clear message says there is no connection / a clear error shows; the Wi-Fi sign-in page is not mistaken for data',
        seconds,
      );

  /// CNW-0202: VPN, proxy. P2 · All · Manual
  List<BistAction> CNW_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CNW-0202 · VPN, proxy',
        'A company VPN / proxy is on',
        '1. Run the main flow',
        'It works correctly; if it is blocked, a clear error shows',
        seconds,
      );

  /// CNW-0203: The network blocks third-party domains. P3 · All · Manual
  List<BistAction> CNW_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CNW-0203 · The network blocks third-party domains',
        'A network that blocks secondary services (fonts, maps, analytics)',
        '1. Open the app',
        'The main functions still work',
        seconds,
      );

  /// CNW-0204: IPv6-only network. P2 · iOS · Expert
  List<BistAction> CNW_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CNW-0204 · IPv6-only network',
        'An IPv6-only network (an App Store requirement)',
        '1. Run the main flow',
        'The app can connect to the server',
        seconds,
      );

  // Language and region (compatibility/locale.md)

  /// CLC-0101: Changing the language in the app. P1 · All · Manual, Widget
  List<BistAction> CLC_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CLC-0101 · Changing the language in the app',
        'An app with several languages',
        '1. Change the language in the app\'s settings 2. Look at the screens 3. Force-quit the app and reopen it',
        'All text changes at once, without reopening the app; after the app is reopened, it is still in the chosen language',
        seconds,
      );

  /// CLC-0102: The default language follows the device. P2 · All · Manual
  List<BistAction> CLC_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CLC-0102 · The default language follows the device',
        'A new install; the device is set to a language the app supports',
        '1. Open the app',
        'The app uses the language of the device (as designed)',
        seconds,
      );

  /// CLC-0103: The device is set to a language the app does not support yet. P2 · All · Manual
  List<BistAction> CLC_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CLC-0103 · The device is set to a language the app does not support yet',
        'The device is set to French, which the app does not have',
        '1. Open the app',
        'The fallback language is used (as designed), with no mix of two languages',
        seconds,
      );

  /// CLC-0104: Every language is fully translated. P1 · All · Widget, Tool
  List<BistAction> CLC_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CLC-0104 · Every language is fully translated',
        'The app has a list of languages',
        '1. Check that the translation file has all the keys for each language',
        'No missing keys; no extra keys',
        seconds,
      );

  /// CLC-0105: Right-to-left writing (if supported). P3 · All · Manual
  List<BistAction> CLC_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CLC-0105 · Right-to-left writing (if supported)',
        'Arabic / Hebrew',
        '1. Change the language 2. Browse the app',
        'The layout is mirrored correctly; icons that have a direction are mirrored; digits and Latin text inside a sentence are not reversed',
        seconds,
      );

  /// CLC-0106: Content entered by users does not change with the language. P2 · All · Manual
  List<BistAction> CLC_0106({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CLC-0106 · Content entered by users does not change with the language',
        'An app with several languages that already has names and posts',
        '1. Change the app language',
        'The app\'s labels change; proper names and content entered by users stay the same',
        seconds,
      );

  /// CLC-0201: Numbers and money by region. P2 · All · Manual
  List<BistAction> CLC_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CLC-0201 · Numbers and money by region',
        'The device region is changed (Vietnam, US, Germany); the app shows numbers by the device region',
        '1. View a large number, a decimal number, an amount of money',
        'The separators are correct for the region of the device',
        seconds,
      );

  /// CLC-0202: Dates by region. P2 · All · Manual
  List<BistAction> CLC_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CLC-0202 · Dates by region',
        'The device region is changed (Vietnam, US, Germany); the app shows dates by the device region',
        '1. View a date',
        'The order of day / month / year is correct for the region of the device',
        seconds,
      );

  /// CLC-0203: Plurals by language. P3 · All · Manual
  List<BistAction> CLC_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CLC-0203 · Plurals by language',
        'A language with plural rules (English, Russian)',
        '1. View a counter at 0, 1, 2, 5',
        'The correct singular / plural form',
        seconds,
      );

  /// CLC-0204: The region affects the content. P3 · All · Manual
  List<BistAction> CLC_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CLC-0204 · The region affects the content',
        'A feature that depends on the region (price, content, legal)',
        '1. Change the region of the account / device',
        'The content for the region is as designed',
        seconds,
      );

  /// CLC-0205: Numbers and money when the app uses one format. P2 · All · Manual
  List<BistAction> CLC_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CLC-0205 · Numbers and money when the app uses one format',
        'The device region is changed (Vietnam, US, Germany); the app uses a single format for numbers and money',
        '1. View a large number, a decimal number, an amount of money',
        'The separators follow the app\'s format and do not change with the device region',
        seconds,
      );

  /// CLC-0206: Dates when the app uses one format. P2 · All · Manual
  List<BistAction> CLC_0206({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CLC-0206 · Dates when the app uses one format',
        'The device region is changed (Vietnam, US, Germany); the app uses a single date format',
        '1. View a date',
        'The order of day / month / year follows the app\'s format and does not change with the device region',
        seconds,
      );

  // System settings (compatibility/system_settings.md)

  /// CSY-0101: Bold text, increased contrast. P3 · Android, iOS · Manual
  List<BistAction> CSY_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CSY-0101 · Bold text, increased contrast',
        'Bold Text / Increase Contrast / High contrast text is on',
        '1. Go through the main screens',
        'Text and borders are clearer; the layout does not break, bold text is not cut off',
        seconds,
      );

  /// CSY-0102: Reduced transparency. P3 · iOS · Manual
  List<BistAction> CSY_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CSY-0102 · Reduced transparency',
        'Reduce Transparency is on (iOS)',
        '1. Look at the top / bottom bar and blurred sheets',
        'A solid background replaces the blur effect, text can still be read',
        seconds,
      );

  /// CSY-0103: Button shapes / underlined links. P3 · iOS · Manual
  List<BistAction> CSY_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CSY-0103 · Button shapes / underlined links',
        'Button Shapes is on (iOS)',
        '1. Look at the buttons and links',
        'As designed; the layout does not break',
        seconds,
      );

  /// CSY-0104: Animations turned off (Android: animation scale = 0). P2 · Android · Manual
  List<BistAction> CSY_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CSY-0104 · Animations turned off (Android: animation scale = 0)',
        'Animations are turned off in Developer options',
        '1. Go through the main flow',
        'Nothing is stuck halfway through an animation; everything still shows correctly',
        seconds,
      );

  /// CSY-0201: Automatic time turned off, time zone changed manually. P2 · Android, iOS · Manual
  List<BistAction> CSY_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CSY-0201 · Automatic time turned off, time zone changed manually',
        'The device clock is set by hand',
        '1. Use features that involve time, scheduling, OTP',
        'No confusing error; the server\'s time is used when needed',
        seconds,
      );

  /// CSY-0202: Background data restricted, background app refresh turned off. P2 · Android, iOS · Real device
  List<BistAction> CSY_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CSY-0202 · Background data restricted, background app refresh turned off',
        'Background App Refresh is off (iOS) / background data is restricted (Android)',
        '1. Leave the app in the background 2. Come back',
        'The data is refreshed when the app is reopened; push notifications still arrive',
        seconds,
      );

  /// CSY-0203: Focus / Do Not Disturb. P3 · Android, iOS · Real device
  List<BistAction> CSY_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CSY-0203 · Focus / Do Not Disturb',
        'Do Not Disturb / Focus is on',
        '1. Trigger a notification and a call',
        'They follow the system settings; urgent calls are as designed',
        seconds,
      );

  /// CSY-0204: Screen time / app limits. P3 · Android, iOS · Real device
  List<BistAction> CSY_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CSY-0204 · Screen time / app limits',
        'An app limit is on (Screen Time / Digital Wellbeing)',
        '1. Reach the limit while using the app',
        'The system blocks the app; when it is opened again, it continues in the correct state',
        seconds,
      );

  /// CSY-0205: A third-party keyboard as the default. P2 · Android, iOS · Real device
  List<BistAction> CSY_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CSY-0205 · A third-party keyboard as the default',
        'Gboard / Laban Key / SwiftKey is set as the default',
        '1. Type in the fields',
        'Typing works correctly; password fields use the system\'s secure keyboard (iOS)',
        seconds,
      );

  // Peripherals (compatibility/peripheral.md)

  /// CPH-0101: Stylus (Apple Pencil, S Pen). P3 · Android, iOS · Real device
  List<BistAction> CPH_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CPH-0101 · Stylus (Apple Pencil, S Pen)',
        'A tablet with a stylus',
        '1. Tap, scroll, draw (if available) with the stylus 2. Write by hand in a text field (Scribble)',
        'Tapping and scrolling work as with a finger; handwriting in the field is turned into text (as is standard on the operating system)',
        seconds,
      );

  /// CPH-0102: External camera, code reader. P3 · All · Real device
  List<BistAction> CPH_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CPH-0102 · External camera, code reader',
        'A USB camera / code scanner is connected',
        '1. Use the feature that takes photos / scans codes',
        'The device is recognized or a message says it is not supported (as designed); if the project has not recorded its choice, the result is "not tested"',
        seconds,
      );

  /// CPH-0103: Disconnecting a device while it is in use. P2 · Android, iOS · Real device
  List<BistAction> CPH_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CPH-0103 · Disconnecting a device while it is in use',
        'A physical keyboard / mouse / stylus is in use',
        '1. Disconnect the device',
        'The app goes back to touch, and the on-screen keyboard shows again when a field is tapped',
        seconds,
      );

  /// CPH-0201: Headphones with a microphone (calls, audio recording). P2 · Android, iOS · Real device
  List<BistAction> CPH_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CPH-0201 · Headphones with a microphone (calls, audio recording)',
        'Wired / Bluetooth headphones with a microphone',
        '1. Make a call, record audio',
        'The microphone of the headphones is used; the sound comes out of the headphones',
        seconds,
      );

  /// CPH-0202: Control buttons on headphones. P3 · Android, iOS · Real device
  List<BistAction> CPH_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CPH-0202 · Control buttons on headphones',
        'Headphones with a play / pause button',
        '1. Press the button during playback',
        'Play / pause / changing tracks works correctly',
        seconds,
      );

  /// CPH-0203: AirPlay, Chromecast. P3 · Android, iOS · Real device
  List<BistAction> CPH_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CPH-0203 · AirPlay, Chromecast',
        'Video / audio that supports casting',
        '1. Cast it to a TV / speaker',
        'It plays on the external device; it can be controlled from the phone or tablet (as designed)',
        seconds,
      );

  /// CPH-0204: Screen sharing, screen recording. P2 · Android, iOS · Real device
  List<BistAction> CPH_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CPH-0204 · Screen sharing, screen recording',
        'The screen is being shared in a call / recorded',
        '1. Open a sensitive screen',
        'The sensitive content is hidden (as designed)',
        seconds,
      );

  /// CPH-0205: Printing (if available). P3 · All · Real device
  List<BistAction> CPH_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'CPH-0205 · Printing (if available)',
        'A print feature',
        '1. Print through AirPrint / a network printer',
        'The printout has the correct content and the correct paper size',
        seconds,
      );

  // Authentication (security/authentication.md)

  /// SAU-0101: Signing in with the correct details. P0 · All · Manual, BIST
  List<BistAction> SAU_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAU-0101 · Signing in with the correct details',
        'A test account',
        '1. Enter the correct details 2. Sign in',
        'The app opens, signed in to the correct account',
        seconds,
      );

  /// SAU-0102: Wrong password, account that does not exist. P1 · All · Manual
  List<BistAction> SAU_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAU-0102 · Wrong password, account that does not exist',
        'A test account',
        '1. Enter a wrong password 2. Enter an account that does not exist',
        'A generic message (it does not reveal whether the account exists, as designed)',
        seconds,
      );

  /// SAU-0103: Entering a wrong password many times. P1 · All · Manual
  List<BistAction> SAU_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAU-0103 · Entering a wrong password many times',
        'A test account',
        '1. Keep entering a wrong password',
        'A temporary lock / a captcha / a delay after the threshold',
        seconds,
      );

  /// SAU-0104: An account that is locked / not activated yet. P2 · All · Manual
  List<BistAction> SAU_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAU-0104 · An account that is locked / not activated yet',
        'A locked / unverified account',
        '1. Sign in',
        'A clear message gives the account status and what to do about it',
        seconds,
      );

  /// SAU-0105: The password is not exposed when it is sent. P1 · All · Expert
  List<BistAction> SAU_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAU-0105 · The password is not exposed when it is sent',
        'A tool that shows requests (DEV)',
        '1. Sign in',
        'The password is sent only over HTTPS in the request body, not in the URL, not in a log',
        seconds,
      );

  /// SAU-0201: A forgotten password can be changed only after verification. P0 · All · Manual
  List<BistAction> SAU_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAU-0201 · A forgotten password can be changed only after verification',
        'The forgotten password feature',
        '1. Request a password reset with the email address / phone number of another user',
        'The current password does not change until the account owner completes verification (OTP / link)',
        seconds,
      );

  /// SAU-0202: A reset link / code expires and can be used only once. P1 · All · Manual
  List<BistAction> SAU_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAU-0202 · A reset link / code expires and can be used only once',
        'A reset link / code has been received',
        '1. Use it a second time 2. Use it after it has expired',
        'Rejected',
        seconds,
      );

  /// SAU-0203: Changing the password requires the old password. P1 · All · Manual
  List<BistAction> SAU_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAU-0203 · Changing the password requires the old password',
        'Signed in',
        '1. Change the password, entering a wrong old password',
        'Rejected',
        seconds,
      );

  /// SAU-0204: Changing the password ends the other sessions. P2 · All · Manual
  List<BistAction> SAU_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAU-0204 · Changing the password ends the other sessions',
        'Signed in on two devices',
        '1. Change the password on device A',
        'Device B is signed out (as designed)',
        seconds,
      );

  /// SAU-0205: A new password must follow the rules. P2 · All · Manual
  List<BistAction> SAU_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAU-0205 · A new password must follow the rules',
        'The screen for setting a password',
        '1. Set a weak password / the same password as the old one',
        'Rejected according to the rules (as designed)',
        seconds,
      );

  /// SAU-0206: Setting the first password for an external account. P2 · All · Manual
  List<BistAction> SAU_0206({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAU-0206 · Setting the first password for an external account',
        'An account created with Google or Apple that has no password yet',
        '1. Open the change password screen',
        'The old password is not asked for; the account owner is verified in another way before a password can be set',
        seconds,
      );

  /// SAU-0207: The device where the password is changed can still be used. P2 · All · Manual
  List<BistAction> SAU_0207({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAU-0207 · The device where the password is changed can still be used',
        'Signed in on two devices',
        '1. Change the password on device A',
        'Device A can still be used and is not signed out in the middle of use',
        seconds,
      );

  /// SAU-0301: An OTP is tied to its recipient. P0 · All · Manual
  List<BistAction> SAU_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ?? _byTester('SAU-0301 · An OTP is tied to its recipient', 'Two accounts both request an OTP', '1. Use A\'s OTP for B', 'Rejected', seconds);

  /// SAU-0302: An OTP can be used only once. P0 · All · Manual
  List<BistAction> SAU_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ?? _byTester('SAU-0302 · An OTP can be used only once', 'The OTP has been used', '1. Use it again', 'Rejected', seconds);

  /// SAU-0303: An expired OTP. P1 · All · Manual
  List<BistAction> SAU_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ?? _byTester('SAU-0303 · An expired OTP', 'The expiry time has passed', '1. Enter the OTP', 'Rejected, with a resend button', seconds);

  /// SAU-0304: The number of wrong OTP attempts is limited. P1 · All · Manual
  List<BistAction> SAU_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAU-0304 · The number of wrong OTP attempts is limited',
        'The OTP screen is open',
        '1. Keep entering a wrong code until the limit is reached',
        'That OTP is locked, and a new code must be requested',
        seconds,
      );

  /// SAU-0305: Resending an OTP is limited. P1 · All · Manual
  List<BistAction> SAU_0305({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAU-0305 · Resending an OTP is limited',
        'The OTP screen',
        '1. Keep tapping the resend button',
        'There is a waiting time between two sends, and the number of sends is limited',
        seconds,
      );

  /// SAU-0401: Turning biometric sign-in on / off. P2 · Android, iOS · Real device
  List<BistAction> SAU_0401({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAU-0401 · Turning biometric sign-in on / off',
        'A device with fingerprint / face recognition',
        '1. Turn it on 2. Sign in with biometrics 3. Turn it off',
        'Works; once it is off, it can no longer be used',
        seconds,
      );

  /// SAU-0402: Adding a new fingerprint / face on the device. P2 · Android, iOS · Real device
  List<BistAction> SAU_0402({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAU-0402 · Adding a new fingerprint / face on the device',
        'Biometrics is turned on in the app',
        '1. Add a new fingerprint in the device settings 2. Open the app',
        'The app asks for the password again (as designed)',
        seconds,
      );

  /// SAU-0403: Signing in with an external account. P1 · All · Real device
  List<BistAction> SAU_0403({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAU-0403 · Signing in with an external account',
        'Google / Apple / Zalo',
        '1. Sign in 2. Cancel halfway',
        'The correct account; canceling goes back to the sign-in screen with no error',
        seconds,
      );

  /// SAU-0404: Signing in with a QR code scanned by another device. P1 · All · Real device
  List<BistAction> SAU_0404({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAU-0404 · Signing in with a QR code scanned by another device',
        'A signed-in device scans the code on the new device',
        '1. Scan the code 2. Confirm / reject',
        'The new device is signed in only after confirmation; the code expires quickly; after a rejection, the new device cannot get in',
        seconds,
      );

  /// SAU-0405: Signing out of an external account. P3 · All · Manual
  List<BistAction> SAU_0405({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAU-0405 · Signing out of an external account',
        'Signed in with Google',
        '1. Sign out of the app 2. Sign in again',
        'The user can choose an account again (as designed)',
        seconds,
      );

  // Authorization (security/authorization.md)

  /// SAZ-0101: Every feature checks permissions on the server. P0 · All · Expert
  List<BistAction> SAZ_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAZ-0101 · Every feature checks permissions on the server',
        'A list of the features that need a permission',
        '1. Call the API of the feature with an account that does not have enough permission (DEV)',
        'Rejected (403); hiding the button in the app is not the only protection',
        seconds,
      );

  /// SAZ-0102: The role × feature matrix. P1 · All · Manual
  List<BistAction> SAZ_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAZ-0102 · The role × feature matrix',
        'Several roles',
        '1. Sign in with each role 2. Try each feature',
        'As in the permission matrix in the documents',
        seconds,
      );

  /// SAZ-0103: Only public features work without signing in. P0 · All · Expert
  List<BistAction> SAZ_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAZ-0103 · Only public features work without signing in',
        'A list of every API that does not require sign-in',
        '1. Go through the list 2. Call each API without a token (DEV)',
        'Only an API designed to be public returns data; no personal data is exposed, and there are no write actions / costly actions',
        seconds,
      );

  /// SAZ-0104: Access is denied by default. P1 · All · Expert
  List<BistAction> SAZ_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAZ-0104 · Access is denied by default',
        'A new endpoint that has no permission assigned yet',
        '1. Call it without a token',
        'Rejected (the server has a default policy that requires sign-in)',
        seconds,
      );

  /// SAZ-0201: Changing the record ID to view another user's record (IDOR). P0 · All · Manual, Expert
  List<BistAction> SAZ_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAZ-0201 · Changing the record ID to view another user\'s record (IDOR)',
        'You know the ID of a record that belongs to account B',
        '1. Sign in as A 2. Open a URL / open a deep link / call the API with the ID of B\'s record',
        'Rejected',
        seconds,
      );

  /// SAZ-0202: Changing the user ID in a write request. P0 · All · Expert
  List<BistAction> SAZ_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAZ-0202 · Changing the user ID in a write request',
        'An edit request that contains a user ID',
        '1. Send the edit request with the ID of another user (DEV)',
        'The server uses the signed-in user, not the ID that was sent',
        seconds,
      );

  /// SAZ-0203: Looking up personal data by an identifier. P0 · All · Manual, Expert
  List<BistAction> SAZ_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAZ-0203 · Looking up personal data by an identifier',
        'A feature that looks up data by national ID / phone number / email',
        '1. Look up data with the identifier of another user',
        'Authentication is required, and only your own data is returned',
        seconds,
      );

  /// SAZ-0204: Private attachments. P1 · All · Manual
  List<BistAction> SAZ_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAZ-0204 · Private attachments',
        'A link to a file of a private record',
        '1. Open the file link while not signed in / with another account',
        'Rejected, or the link expires and cannot be guessed',
        seconds,
      );

  /// SAZ-0205: A blocked user cannot view or contact the user who blocked them. P1 · All · Manual
  List<BistAction> SAZ_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAZ-0205 · A blocked user cannot view or contact the user who blocked them',
        'A has blocked B',
        '1. As B, search for A, view A\'s profile, send A a message, comment on A\'s content',
        'As designed for blocking',
        seconds,
      );

  /// SAZ-0301: A permission is removed while the feature is open. P1 · All · Manual
  List<BistAction> SAZ_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAZ-0301 · A permission is removed while the feature is open',
        'An admin removes the permission of a user who is using the feature',
        '1. As that user, keep using the feature',
        'Rejected at the next request; the UI updates',
        seconds,
      );

  /// SAZ-0302: A new permission is granted. P2 · All · Manual
  List<BistAction> SAZ_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAZ-0302 · A new permission is granted',
        'An admin grants an additional permission',
        '1. As that user, refresh / reopen the app',
        'The new feature is visible (as designed; no need to sign in again if the design says so)',
        seconds,
      );

  /// SAZ-0303: Leaving a group / being removed from a group. P1 · All · Manual
  List<BistAction> SAZ_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAZ-0303 · Leaving a group / being removed from a group',
        'A member of a private group',
        '1. Have the member removed from the group 2. As that member, open the group\'s content',
        'New content cannot be viewed; old links are rejected',
        seconds,
      );

  // Sign-in sessions (security/session.md)

  /// SSS-0101: Signing out ends the session on the server. P0 · All · Expert
  List<BistAction> SSS_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSS-0101 · Signing out ends the session on the server',
        'Signed in; a copy of the token has been saved (DEV)',
        '1. Sign out 2. Call the API with the old token',
        'The old token is rejected',
        seconds,
      );

  /// SSS-0102: Signing out deletes the data on the device. P0 · All · Manual
  List<BistAction> SSS_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSS-0102 · Signing out deletes the data on the device',
        'There is cached data and there are drafts',
        '1. Sign out 2. Open the app',
        'The sign-in screen is shown; no data of the previous account is left',
        seconds,
      );

  /// SSS-0103: Signing out while offline. P2 · All · Manual
  List<BistAction> SSS_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSS-0103 · Signing out while offline',
        'The network is off',
        '1. Sign out',
        'The app is still signed out on the device; the server ends the session when the device is back online / when the session expires (as designed)',
        seconds,
      );

  /// SSS-0104: Web: signing out in one tab. P2 · Web · Manual
  List<BistAction> SSS_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSS-0104 · Web: signing out in one tab',
        'Two tabs with the same session',
        '1. Sign out in tab A 2. Do something in tab B',
        'Tab B is signed out / says that the session has ended',
        seconds,
      );

  /// SSS-0105: Signing out while something is still waiting to be sent. P1 · All · Manual
  List<BistAction> SSS_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSS-0105 · Signing out while something is still waiting to be sent',
        'There is still a draft or an action waiting to be sent',
        '1. Tap Sign out',
        'The user is warned that it will be lost and can go back; nothing is deleted silently',
        seconds,
      );

  /// SSS-0106: Signing out stops everything that is running. P1 · All · Manual
  List<BistAction> SSS_0106({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSS-0106 · Signing out stops everything that is running',
        'Music is playing, a file is uploading, a real-time connection is open',
        '1. Sign out',
        'Everything stops; no more sound, no more uploading, no messages of the previous account are received',
        seconds,
      );

  /// SSS-0201: The access token expires during use. P1 · All · Manual
  List<BistAction> SSS_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSS-0201 · The access token expires during use',
        'The token is about to expire (a short lifetime is set on DEV)',
        '1. Use the app until the token expires',
        'The token is refreshed automatically, and the user notices no interruption; the data being entered is still there',
        seconds,
      );

  /// SSS-0202: Several requests at the same time when the token has expired. P2 · All · Expert
  List<BistAction> SSS_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSS-0202 · Several requests at the same time when the token has expired',
        'A screen that makes several API calls',
        '1. Let the token expire 2. Open the screen',
        'The token is refreshed only once; the requests run again correctly',
        seconds,
      );

  /// SSS-0203: The refresh token has expired. P1 · All · Manual
  List<BistAction> SSS_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSS-0203 · The refresh token has expired',
        'The app has been left unused for longer than the refresh period',
        '1. Open the app',
        'The app clearly goes back to the sign-in screen',
        seconds,
      );

  /// SSS-0204: The session lifetime is reasonable. P2 · All · Expert
  List<BistAction> SSS_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSS-0204 · The session lifetime is reasonable',
        'The session configuration',
        '1. Look up / measure the token lifetime',
        'It fits how sensitive the app is (in a sensitive app, it does not last for many days)',
        seconds,
      );

  /// SSS-0301: Signing in on several devices. P2 · All · Manual
  List<BistAction> SSS_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSS-0301 · Signing in on several devices',
        'One account on two devices',
        '1. Use both at the same time',
        'As designed (allowed / the earlier device is signed out)',
        seconds,
      );

  /// SSS-0302: Viewing the other devices and signing them out. P2 · All · Manual
  List<BistAction> SSS_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSS-0302 · Viewing the other devices and signing them out',
        'There is a screen for managing sessions',
        '1. Sign out device B from device A',
        'Device B is signed out at its next request',
        seconds,
      );

  /// SSS-0303: The account is locked / deleted while signed in. P1 · All · Manual
  List<BistAction> SSS_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSS-0303 · The account is locked / deleted while signed in',
        'An admin locks the account',
        '1. Have the user keep using the app',
        'The user is signed out, with a clear message',
        seconds,
      );

  /// SSS-0304: A result arrives after switching accounts. P1 · All · Manual
  List<BistAction> SSS_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSS-0304 · A result arrives after switching accounts',
        'A slow network; account A has just requested data',
        '1. Sign out and sign in to account B at once',
        'A\'s data is not shown and is not saved to account B',
        seconds,
      );

  // API access (security/api_access.md)

  /// SAP-0101: A request with no token / an invalid token. P0 · All · Expert
  List<BistAction> SAP_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAP-0101 · A request with no token / an invalid token',
        'An API that requires sign-in',
        '1. Call it without a token 2. Call it with a token in the wrong format / with a wrong signature',
        '401, no data is returned',
        seconds,
      );

  /// SAP-0102: A forged token signed with a guessable key. P0 · All · Expert
  List<BistAction> SAP_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAP-0102 · A forged token signed with a guessable key',
        'An API that uses JWT',
        '1. Sign a token with a default key / a key found in open-source code 2. Call the API with that token',
        'Rejected (the signing key is secret and is not in the repo)',
        seconds,
      );

  /// SAP-0103: A token from another environment. P2 · All · Expert
  List<BistAction> SAP_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ?? _byTester('SAP-0103 · A token from another environment', 'A DEV token used on a different server', '1. Make the call', 'Rejected', seconds);

  /// SAP-0201: No extra fields are returned. P0 · All · Expert
  List<BistAction> SAP_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAP-0201 · No extra fields are returned',
        'An API that returns a list of users / a user profile',
        '1. Look at the response',
        'No password hash, no token, no email address / phone number of another user beyond what the design allows',
        seconds,
      );

  /// SAP-0202: Errors do not expose internal details. P1 · All · Expert
  List<BistAction> SAP_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAP-0202 · Errors do not expose internal details',
        'A server error is caused on purpose (DEV)',
        '1. Look at the error response',
        'No stack trace, SQL statement, file path or raw ex.Message',
        seconds,
      );

  /// SAP-0203: Pagination has a page size limit. P2 · All · Expert
  List<BistAction> SAP_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAP-0203 · Pagination has a page size limit',
        'A list API',
        '1. Call it with a very large page size',
        'The server limits the page size',
        seconds,
      );

  /// SAP-0301: CORS allows only permitted origins. P1 · Web · Expert
  List<BistAction> SAP_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAP-0301 · CORS allows only permitted origins',
        'Web',
        '1. Call the API from a page on an unknown origin',
        'The browser blocks it (the server does not allow all origins)',
        seconds,
      );

  /// SAP-0302: API documentation and debug pages are not public. P1 · All · Expert
  List<BistAction> SAP_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAP-0302 · API documentation and debug pages are not public',
        'The Production version',
        '1. Try the path of the API documentation / the technical admin page',
        'It cannot be accessed from outside (as designed)',
        seconds,
      );

  /// SAP-0303: Unused HTTP methods are turned off. P3 · All · Expert
  List<BistAction> SAP_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester('SAP-0303 · Unused HTTP methods are turned off', 'An API', '1. Send an HTTP method that is not supported', '405, no 500 error', seconds);

  // Sensitive data (security/sensitive_data.md)

  /// SSD-0101: Sensitive data is partly masked. P1 · All · Manual
  List<BistAction> SSD_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSD-0101 · Sensitive data is partly masked',
        'A screen with a card number, phone number or national ID',
        '1. Look at it',
        'Masked as designed (e.g. only the last 4 digits are shown); there is a button to show it in full if the design allows it',
        seconds,
      );

  /// SSD-0102: Passwords and codes are hidden by default. P1 · All · Manual
  List<BistAction> SSD_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSD-0102 · Passwords and codes are hidden by default',
        'A field for a password, recovery code or key',
        '1. Open the screen',
        'Hidden by default; shown only when the user chooses to',
        seconds,
      );

  /// SSD-0103: Another user's data is shown only when allowed. P1 · All · Manual
  List<BistAction> SSD_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSD-0103 · Another user\'s data is shown only when allowed',
        'Another user\'s profile that has an email address and a phone number',
        '1. View the profile',
        'As set in that user\'s privacy settings',
        seconds,
      );

  /// SSD-0201: App switcher snapshot of a sensitive screen. P2 · Android, iOS · Real device
  List<BistAction> SSD_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSD-0201 · App switcher snapshot of a sensitive screen',
        'A sensitive screen is open',
        '1. Open the app switcher',
        'The content of the snapshot is hidden (as designed)',
        seconds,
      );

  /// SSD-0202: Taking a screenshot of a sensitive screen. P1 · Android, iOS · Real device
  List<BistAction> SSD_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSD-0202 · Taking a screenshot of a sensitive screen',
        'A screen with a recovery key, a password or a sign-in QR code',
        '1. Take a screenshot',
        'Android: blocked; iOS: detected / hidden, as designed',
        seconds,
      );

  /// SSD-0203: Screen recording, screen sharing. P2 · Android, iOS · Real device
  List<BistAction> SSD_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSD-0203 · Screen recording, screen sharing',
        'The screen is being recorded / shared',
        '1. Open a sensitive screen',
        'The content is hidden (as designed)',
        seconds,
      );

  /// SSD-0301: Sensitive data is not written to the log. P1 · Android, iOS · Expert
  List<BistAction> SSD_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSD-0301 · Sensitive data is not written to the log',
        'A release build, with the device log open (adb logcat, Console)',
        '1. Sign in and do sensitive actions 2. Look at the log',
        'No password, token, OTP or personal data',
        seconds,
      );

  /// SSD-0302: Sensitive data is not put in the URL. P1 · All · Manual
  List<BistAction> SSD_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSD-0302 · Sensitive data is not put in the URL',
        'Web / deep link',
        '1. Do sensitive actions 2. Look at the URL and the browser history',
        'No token, password or code in the URL',
        seconds,
      );

  /// SSD-0303: The clipboard is cleared after sensitive data is copied. P3 · All · Manual
  List<BistAction> SSD_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSD-0303 · The clipboard is cleared after sensitive data is copied',
        'Copying a recovery code / account number (if copying is allowed)',
        '1. Copy it 2. Wait for the time set by the design',
        'The clipboard is cleared (as designed)',
        seconds,
      );

  /// SSD-0304: The error tracking system does not receive sensitive data. P1 · All · Expert
  List<BistAction> SSD_0304({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSD-0304 · The error tracking system does not receive sensitive data',
        'A build that sends errors / analytics',
        '1. Cause an error on a sensitive screen 2. Look at the report',
        'It contains no sensitive data',
        seconds,
      );

  // Encryption and secure connections (security/encryption.md)

  /// SEN-0101: Every connection uses HTTPS. P0 · All · Expert
  List<BistAction> SEN_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SEN-0101 · Every connection uses HTTPS',
        'A tool that shows traffic (a proxy on DEV)',
        '1. Go through the main flow',
        'No plain HTTP requests (including images, fonts, analytics)',
        seconds,
      );

  /// SEN-0102: An invalid certificate is rejected. P1 · All · Expert
  List<BistAction> SEN_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SEN-0102 · An invalid certificate is rejected',
        'A proxy with a self-signed certificate that is not trusted',
        '1. Open the app through the proxy',
        'The app does not connect and shows an error; the certificate check is not skipped',
        seconds,
      );

  /// SEN-0103: Certificate pinning (if designed). P3 · Android, iOS · Expert
  List<BistAction> SEN_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SEN-0103 · Certificate pinning (if designed)',
        'An app that uses certificate pinning',
        '1. Use a proxy with a certificate that the device trusts',
        'Rejected',
        seconds,
      );

  /// SEN-0104: The real-time connection is secure. P1 · All · Expert
  List<BistAction> SEN_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SEN-0104 · The real-time connection is secure',
        'Chat / a live stream that uses WebSocket',
        '1. Look at the connection',
        'It uses wss / TLS',
        seconds,
      );

  /// SEN-0201: Signing in on a new device with encrypted messages. P1 · All · Manual
  List<BistAction> SEN_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SEN-0201 · Signing in on a new device with encrypted messages',
        'An account with encrypted messages, a new device',
        '1. Sign in on the new device',
        'There is a clear step to recover the key; the app does not hang at "preparing encryption"',
        seconds,
      );

  /// SEN-0202: Recovering with a recovery code / PIN. P1 · All · Manual
  List<BistAction> SEN_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SEN-0202 · Recovering with a recovery code / PIN',
        'There is a recovery code',
        '1. Enter the correct code 2. Enter a wrong code',
        'Correct: the old messages can be read; wrong: an error is shown, and the number of attempts is limited',
        seconds,
      );

  /// SEN-0203: The server cannot read the content. P1 · All · Expert
  List<BistAction> SEN_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SEN-0203 · The server cannot read the content',
        'Encrypted messages',
        '1. Look at the data stored on the server (DEV)',
        'There is only ciphertext',
        seconds,
      );

  /// SEN-0204: Verifying the security code. P2 · All · Manual
  List<BistAction> SEN_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SEN-0204 · Verifying the security code',
        'Two people in an encrypted conversation',
        '1. Compare the security codes 2. One of them changes devices',
        'The codes match; after the device change, a message says that the key has changed',
        seconds,
      );

  /// SEN-0205: Sending when the recipient's device has no key yet. P1 · All · Manual
  List<BistAction> SEN_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SEN-0205 · Sending when the recipient\'s device has no key yet',
        'The recipient has not set up encryption yet',
        '1. Send a message',
        'As designed (the app waits / shows a message); plaintext is not sent unexpectedly',
        seconds,
      );

  // Input validation (security/input_validation.md)

  /// SIV-0101: A script / HTML string is shown as text. P0 · All · Manual
  List<BistAction> SIV_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SIV-0101 · A script / HTML string is shown as text',
        'A field whose content is shown to other users (name, post, comment)',
        '1. Enter <script>alert(1)</script>, <img src=x onerror=…> 2. View it in the app, on the web, in an email',
        'It is shown unchanged as text and does not run',
        seconds,
      );

  /// SIV-0102: An SQL string does not cause a server error. P0 · All · Manual
  List<BistAction> SIV_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SIV-0102 · An SQL string does not cause a server error',
        'A search field, a text field',
        '1. Enter \' OR 1=1 --, "; DROP …',
        'It is searched for / saved as ordinary text; no 500 error, no data is exposed',
        seconds,
      );

  /// SIV-0103: Formatting / Markdown cannot be used to insert a malicious link. P1 · All · Manual
  List<BistAction> SIV_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SIV-0103 · Formatting / Markdown cannot be used to insert a malicious link',
        'An editor that supports links and Markdown',
        '1. Insert a javascript: link',
        'The link is removed / does not run',
        seconds,
      );

  /// SIV-0104: Strings injected into an exported file. P2 · All · Manual
  List<BistAction> SIV_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SIV-0104 · Strings injected into an exported file',
        'Data that starts with =, +, -, @',
        '1. Export to Excel / CSV 2. Open the file',
        'The cell shows text and does not run a formula',
        seconds,
      );

  /// SIV-0201: A file path with ../ is rejected. P0 · All · Expert
  List<BistAction> SIV_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SIV-0201 · A file path with ../ is rejected',
        'An API that takes a path to download / read a file',
        '1. Send a path with ../ (DEV)',
        'Rejected; files outside the allowed folder cannot be read',
        seconds,
      );

  /// SIV-0202: The real content of an uploaded file is checked. P1 · All · Expert
  List<BistAction> SIV_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SIV-0202 · The real content of an uploaded file is checked',
        'A file whose extension was changed (a script renamed to .jpg)',
        '1. Upload it 2. Open the file link',
        'Rejected; or returned with a safe content type and does not run',
        seconds,
      );

  /// SIV-0203: A file name with special characters. P1 · All · Expert
  List<BistAction> SIV_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SIV-0203 · A file name with special characters',
        'A file name that contains ../, control characters',
        '1. Upload the file',
        'The name is cleaned, and nothing is written outside the folder',
        seconds,
      );

  /// SIV-0204: An image that contains location metadata. P2 · All · Manual
  List<BistAction> SIV_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SIV-0204 · An image that contains location metadata',
        'An image with GPS data',
        '1. Upload it as a public image 2. Download it',
        'The location metadata has been removed (as designed)',
        seconds,
      );

  /// SIV-0301: A deep link with unexpected parameters. P1 · Android, iOS · Real device
  List<BistAction> SIV_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SIV-0301 · A deep link with unexpected parameters',
        'An app that accepts deep links',
        '1. Open deep links with wrong parameters, with parameters that are too long, with parameters that contain a script',
        'No crash; screens that are not allowed do not open',
        seconds,
      );

  /// SIV-0302: A WebView opens only trusted sources. P1 · Android, iOS · Expert
  List<BistAction> SIV_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SIV-0302 · A WebView opens only trusted sources',
        'A WebView screen',
        '1. In the WebView, tap a link that leads to an unknown site',
        'It opens in the external browser / is blocked (as designed); an unknown site cannot call the app\'s JavaScript bridge',
        seconds,
      );

  /// SIV-0303: A malicious QR code. P2 · Android, iOS · Real device
  List<BistAction> SIV_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SIV-0303 · A malicious QR code',
        'A feature that scans QR codes',
        '1. Scan a QR code that contains an unknown link / a script',
        'The content is shown, and the app asks before opening it; it does not run by itself',
        seconds,
      );

  // Tampering with data and the app (security/tampering.md)

  /// STM-0101: Changing the price, quantity or points that are sent. P0 · All · Expert
  List<BistAction> STM_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'STM-0101 · Changing the price, quantity or points that are sent',
        'A request that contains a price / quantity / points (DEV)',
        '1. Change the value in the request',
        'The server recalculates / rejects it and does not trust the value sent by the app',
        seconds,
      );

  /// STM-0102: Sending an old request again (replay). P1 · All · Expert
  List<BistAction> STM_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'STM-0102 · Sending an old request again (replay)',
        'A request that has already been carried out (a payment, claiming a reward)',
        '1. Send exactly the same request again',
        'It is not carried out a second time',
        seconds,
      );

  /// STM-0103: Changing data stored on the device. P2 · Android · Expert
  List<BistAction> STM_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'STM-0103 · Changing data stored on the device',
        'Settings / status data stored on the device (rooted device, DEV)',
        '1. Change the app\'s files / saved preferences 2. Open the app',
        'The rules cannot be bypassed (e.g. unlocking a paid feature); the app does not crash',
        seconds,
      );

  /// STM-0104: Changing the device clock to get around a time limit. P2 · All · Manual
  List<BistAction> STM_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'STM-0104 · Changing the device clock to get around a time limit',
        'A rule based on time (expiry, once a day)',
        '1. Change the device clock',
        'The limit cannot be bypassed (the server uses its own clock)',
        seconds,
      );

  /// STM-0201: Running on a rooted / jailbroken device. P3 · Android, iOS · Expert
  List<BistAction> STM_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'STM-0201 · Running on a rooted / jailbroken device',
        'A rooted / jailbroken device',
        '1. Open the app and use it',
        'As designed (a warning / sensitive features are blocked / the app is allowed to run)',
        seconds,
      );

  /// STM-0202: Running on an emulator / simulator. P3 · Android, iOS · Manual
  List<BistAction> STM_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ?? _byTester('STM-0202 · Running on an emulator / simulator', 'An Android emulator / the iOS Simulator', '1. Open the app', 'As designed', seconds);

  /// STM-0203: An app that was modified and signed again. P3 · Android · Expert
  List<BistAction> STM_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'STM-0203 · An app that was modified and signed again',
        'An app package that was signed again with a different key',
        '1. Install and open it',
        'As designed (detected / the server\'s services reject it)',
        seconds,
      );

  /// STM-0204: The release build does not allow debugging. P2 · Android, iOS · Expert
  List<BistAction> STM_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'STM-0204 · The release build does not allow debugging',
        'The store build',
        '1. Check the debuggable flag / attach a debugger',
        'It cannot be debugged',
        seconds,
      );

  // Tokens and credentials (security/token.md)

  /// STK-0101: Tokens are kept in secure storage. P1 · Android, iOS · Expert
  List<BistAction> STK_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'STK-0101 · Tokens are kept in secure storage',
        'The app is signed in (rooted device / test build)',
        '1. Look at where the token is stored',
        'Keychain / Keystore / encrypted storage; not in a plain file, not in plain preferences',
        seconds,
      );

  /// STK-0102: Signing out deletes the token on the device. P0 · All · Expert
  List<BistAction> STK_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester('STK-0102 · Signing out deletes the token on the device', 'Signed in', '1. Sign out 2. Look at the storage', 'The token is gone', seconds);

  /// STK-0103: Uninstalling the app and installing it again. P2 · Android, iOS · Real device
  List<BistAction> STK_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'STK-0103 · Uninstalling the app and installing it again',
        'Signed in, then the app was uninstalled',
        '1. Install the app again and open it',
        'It does not sign in by itself with the old token (the iOS Keychain may still have the token: as designed, and the app handles it)',
        seconds,
      );

  /// STK-0104: Web: the token cannot be read by other scripts. P2 · Web · Expert
  List<BistAction> STK_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'STK-0104 · Web: the token cannot be read by other scripts',
        'Web',
        '1. Check where the token is stored (HttpOnly cookie / memory)',
        'As designed; the token is not kept where a third-party script can read it',
        seconds,
      );

  /// STK-0105: The token is not sent to other servers. P1 · All · Expert
  List<BistAction> STK_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'STK-0105 · The token is not sent to other servers',
        'Requests to a third-party service (images, CDN)',
        '1. Look at the request headers',
        'The token is attached only to requests to the app\'s own server (same origin)',
        seconds,
      );

  /// STK-0201: Server keys are not embedded in the app. P1 · All · Expert
  List<BistAction> STK_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'STK-0201 · Server keys are not embedded in the app',
        'The app package (APK / IPA / web build)',
        '1. Search for key strings in the package',
        'No secret key of the server is found; there are only public keys that are allowed',
        seconds,
      );

  /// STK-0202: No secrets in the repo / in committed configuration files. P0 · All · Expert
  List<BistAction> STK_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'STK-0202 · No secrets in the repo / in committed configuration files',
        'The backend repo, the app repo',
        '1. Go through the configuration files (print only the key names)',
        'Signing keys and service passwords are in a secret store / in environment variables',
        seconds,
      );

  /// STK-0203: A leaked key can be rotated. P2 · All · Expert
  List<BistAction> STK_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'STK-0203 · A leaked key can be rotated',
        'A scenario in which a key has leaked',
        '1. Rotate the key by following the procedure',
        'Old tokens are no longer valid, and the app can sign in again',
        seconds,
      );

  // Privacy (security/privacy.md)

  /// SPV-0101: Options that make something public are off by default / the app asks first. P0 · All · Manual
  List<BistAction> SPV_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SPV-0101 · Options that make something public are off by default / the app asks first',
        'A feature that makes the user\'s name, location or activity public',
        '1. Use it for the first time',
        'Private by default, or the app asks and the user agrees before anything is sent',
        seconds,
      );

  /// SPV-0102: Consent comes before data collection and tracking. P1 · All · Manual
  List<BistAction> SPV_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SPV-0102 · Consent comes before data collection and tracking',
        'The app has analytics, ads, tracking',
        '1. Open the app for the first time',
        'The app asks for consent (iOS: App Tracking Transparency if it tracks); if the user refuses, nothing is collected',
        seconds,
      );

  /// SPV-0103: Withdrawing consent. P2 · All · Manual
  List<BistAction> SPV_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SPV-0103 · Withdrawing consent',
        'Consent has been given',
        '1. Withdraw it in the settings',
        'Collection stops; this applies at once',
        seconds,
      );

  /// SPV-0104: The privacy policy and terms can be opened. P2 · All · Manual
  List<BistAction> SPV_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SPV-0104 · The privacy policy and terms can be opened',
        'The sign-up / settings screen',
        '1. Open the links',
        'The correct page opens, in the correct language, in the latest version',
        seconds,
      );

  /// SPV-0105: The data declared on the store matches reality. P2 · Android, iOS · Expert
  List<BistAction> SPV_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SPV-0105 · The data declared on the store matches reality',
        'The App Privacy / Data safety declaration',
        '1. Compare it with the data the app really sends',
        'They match',
        seconds,
      );

  /// SPV-0201: Deleting the account in the app. P1 · All · Manual
  List<BistAction> SPV_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SPV-0201 · Deleting the account in the app',
        'A test account on DEV',
        '1. Find the account deletion option and delete the account',
        'The option is in the app (Apple requires it); there is a confirmation; after that, it is not possible to sign in',
        seconds,
      );

  /// SPV-0202: Data after the account is deleted. P2 · All · Manual
  List<BistAction> SPV_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SPV-0202 · Data after the account is deleted',
        'A test account on DEV',
        '1. Look at the posts, comments and messages that the account had',
        'They are deleted / anonymized as the policy says and within its time limit',
        seconds,
      );

  /// SPV-0203: Downloading your own data (if available). P3 · All · Manual
  List<BistAction> SPV_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SPV-0203 · Downloading your own data (if available)',
        'A feature that exports personal data',
        '1. Request the export',
        'You receive all of your own data, with no data of other users',
        seconds,
      );

  /// SPV-0301: The settings for who can see what are respected. P1 · All · Manual
  List<BistAction> SPV_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SPV-0301 · The settings for who can see what are respected',
        'A profile / post is set to friends only / only me',
        '1. View it from different kinds of other accounts',
        'Only the chosen audience can see it (including through search, sharing, notifications)',
        seconds,
      );

  /// SPV-0302: Online status and seen status. P2 · All · Manual
  List<BistAction> SPV_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SPV-0302 · Online status and seen status',
        'An option that hides the status',
        '1. Turn on the option 2. Look from another account',
        'The status is not exposed',
        seconds,
      );

  /// SPV-0303: The location is shared only when the user chooses to. P1 · All · Manual
  List<BistAction> SPV_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SPV-0303 · The location is shared only when the user chooses to',
        'A feature that involves location',
        '1. Use the feature',
        'The location is sent only when the user chooses to send it; public photos do not carry a location',
        seconds,
      );

  // Secure storage on the device (security/secure_storage.md)

  /// SSG-0101: Sensitive data is encrypted on the device. P1 · Android, iOS · Expert
  List<BistAction> SSG_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSG-0101 · Sensitive data is encrypted on the device',
        'Messages, encryption keys, personal data stored for offline use',
        '1. Look at the app\'s files and database (rooted device / test build)',
        'Sensitive data cannot be read as plaintext',
        seconds,
      );

  /// SSG-0102: Sensitive files are not kept in shared storage. P1 · Android · Expert
  List<BistAction> SSG_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSG-0102 · Sensitive files are not kept in shared storage',
        'Downloaded files, temporary photos',
        '1. Look at the shared storage / the photo library',
        'Sensitive files are not in a place that other apps can read (unless the user chose to save them there)',
        seconds,
      );

  /// SSG-0103: Device backup. P2 · Android, iOS · Expert
  List<BistAction> SSG_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSG-0103 · Device backup',
        'iCloud / Google backup',
        '1. Check the app\'s backup configuration',
        'Sensitive data is excluded from the backup (as designed)',
        seconds,
      );

  /// SSG-0104: Data is deleted when the account is deleted. P1 · All · Expert
  List<BistAction> SSG_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSG-0104 · Data is deleted when the account is deleted',
        'A test account',
        '1. Delete the account 2. Look at the data on the device',
        'No data of the account is left',
        seconds,
      );

  /// SSG-0201: App lock with a PIN / biometrics (if available). P2 · Android, iOS · Manual
  List<BistAction> SSG_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSG-0201 · App lock with a PIN / biometrics (if available)',
        'App lock is on',
        '1. Leave the app in the background longer than the set time 2. Come back',
        'The app must be unlocked before the content is visible',
        seconds,
      );

  /// SSG-0202: Entering a wrong app lock code many times. P2 · Android, iOS · Manual
  List<BistAction> SSG_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSG-0202 · Entering a wrong app lock code many times',
        'App lock is on',
        '1. Enter wrong codes until the threshold is reached',
        'A delay / a lock / sign-out, as designed',
        seconds,
      );

  /// SSG-0203: Content is not exposed before unlocking. P2 · Android, iOS · Manual
  List<BistAction> SSG_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSG-0203 · Content is not exposed before unlocking',
        'App lock is on',
        '1. Open the app from a notification, from the app switcher',
        'The content is not visible before the app is unlocked',
        seconds,
      );

  /// SSG-0204: App lock does not lose work in progress. P1 · Android, iOS · Real device
  List<BistAction> SSG_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SSG-0204 · App lock does not lose work in progress',
        'App lock is on; you are in the middle of writing and open the photo picker or camera',
        '1. Choose a photo and return to the app 2. Unlock the app if asked',
        'Back on the screen where you were writing; the text is still there and the photo is received',
        seconds,
      );

  // Security configuration (security/config.md)

  /// SCF-0101: No test menu or option to switch servers is left. P0 · All · Manual
  List<BistAction> SCF_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SCF-0101 · No test menu or option to switch servers is left',
        'The store build',
        '1. Look for a test menu, a button that switches servers, a secret gesture',
        'There are none (unless they are kept on purpose for testers and are protected)',
        seconds,
      );

  /// SCF-0102: The app points to the correct Production server. P0 · All · Manual
  List<BistAction> SCF_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SCF-0102 · The app points to the correct Production server',
        'The store build',
        '1. Look at the host in the log / in the requests',
        'It is the correct Production server; the test build points to DEV',
        seconds,
      );

  /// SCF-0103: Verbose logging is off. P1 · Android, iOS · Expert
  List<BistAction> SCF_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SCF-0103 · Verbose logging is off',
        'The store build',
        '1. Look at the device log',
        'No verbose log is printed, no sensitive data is printed',
        seconds,
      );

  /// SCF-0104: There is no default account / password. P0 · All · Expert
  List<BistAction> SCF_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SCF-0104 · There is no default account / password',
        'A newly installed system / a release build',
        '1. Try a default account (admin / admin)',
        'It cannot be used to sign in',
        seconds,
      );

  /// SCF-0105: Only the permissions that are needed are declared. P2 · Android, iOS · Expert
  List<BistAction> SCF_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SCF-0105 · Only the permissions that are needed are declared',
        'The files that declare permissions (AndroidManifest, Info.plist)',
        '1. Compare the declared permissions with the features that use them',
        'No unnecessary permission is declared; every iOS permission has an explanation string',
        seconds,
      );

  /// SCF-0106: The network configuration does not allow plain HTTP. P1 · Android, iOS · Expert
  List<BistAction> SCF_0106({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SCF-0106 · The network configuration does not allow plain HTTP',
        'The app\'s network security configuration',
        '1. Look at the configuration',
        'The option that allows plain HTTP is not turned on (apart from exceptions that have a reason)',
        seconds,
      );

  /// SCF-0107: The server defaults are secure. P1 · All · Expert
  List<BistAction> SCF_0107({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SCF-0107 · The server defaults are secure',
        'The server configuration',
        '1. Go through the default authentication policy, CORS, the security headers',
        'Blocked by default; only what is needed is open (as designed)',
        seconds,
      );

  // OS permissions (security/os_permission.md)

  /// SOP-0101: A permission is requested only when it is needed. P1 · Android, iOS · Real device
  List<BistAction> SOP_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SOP-0101 · A permission is requested only when it is needed',
        'A new install',
        '1. Use the app until a permission is needed',
        'Nothing is asked right after the app opens; the camera permission is asked for only after tapping the button for taking a photo, the location permission only after tapping the location button',
        seconds,
      );

  /// SOP-0102: An explanation comes before the permission request. P2 · Android, iOS · Real device
  List<BistAction> SOP_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SOP-0102 · An explanation comes before the permission request',
        'A feature that needs a permission',
        '1. Start the feature',
        'A screen / sentence explains why the permission is needed (as designed); the iOS permission description string is clear and in the correct language',
        seconds,
      );

  /// SOP-0103: Permissions that are not needed are not requested. P2 · Android, iOS · Real device
  List<BistAction> SOP_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SOP-0103 · Permissions that are not needed are not requested',
        'A list of the features',
        '1. Use all the main features',
        'No unrelated permission dialog appears',
        seconds,
      );

  /// SOP-0201: Allowing a permission. P1 · Android, iOS · Real device
  List<BistAction> SOP_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SOP-0201 · Allowing a permission',
        'The permission dialog is open',
        '1. Allow it',
        'The feature works at once, with no need to do the action again',
        seconds,
      );

  /// SOP-0202: Denying a permission. P0 · Android, iOS · Real device
  List<BistAction> SOP_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SOP-0202 · Denying a permission',
        'The permission dialog is open',
        '1. Deny it',
        'The feature clearly says that it needs the permission, with a button that opens Settings; the rest of the app can still be used',
        seconds,
      );

  /// SOP-0203: A permission is denied and not asked for again (Android). P1 · Android · Real device
  List<BistAction> SOP_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SOP-0203 · A permission is denied and not asked for again (Android)',
        'The permission has been denied twice',
        '1. Use the feature again',
        'The app does not keep repeating a useless permission dialog; it tells the user to open Settings',
        seconds,
      );

  /// SOP-0204: One-time permission, permission only while using the app. P2 · Android, iOS · Real device
  List<BistAction> SOP_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SOP-0204 · One-time permission, permission only while using the app',
        '"Only this time" / "While using the app" was chosen',
        '1. Use the feature 2. Exit the app, reopen it',
        '"Only this time": the permission is asked for again the next time the app is opened; "While using the app": it is not asked for again, but the location is not available while the app is in the background',
        seconds,
      );

  /// SOP-0205: Approximate location. P3 · Android, iOS · Real device
  List<BistAction> SOP_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SOP-0205 · Approximate location',
        'Approximate location is granted',
        '1. Use a location feature',
        'The feature works with the approximate location; the precise location is asked for only when the feature really needs it',
        seconds,
      );

  /// SOP-0301: Revoking a permission while the app is in the background. P1 · Android, iOS · Real device
  List<BistAction> SOP_0301({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SOP-0301 · Revoking a permission while the app is in the background',
        'The permission has been granted',
        '1. Go to Settings and revoke it 2. Come back to the app',
        'No crash (Android may restart the app); the feature says that it needs the permission',
        seconds,
      );

  /// SOP-0302: Granting a permission in Settings and coming back. P1 · Android, iOS · Real device
  List<BistAction> SOP_0302({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SOP-0302 · Granting a permission in Settings and coming back',
        'The permission has been denied',
        '1. Open Settings and grant it 2. Come back',
        'The app gets the new permission, and the feature works',
        seconds,
      );

  /// SOP-0303: The system revokes the permissions of an app that has not been used for a long time. P3 · Android · Real device
  List<BistAction> SOP_0303({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SOP-0303 · The system revokes the permissions of an app that has not been used for a long time',
        'Android automatically revokes the permissions of unused apps',
        '1. Reopen the app after a long time',
        'The permission is requested again when it is needed, with no error',
        seconds,
      );

  // Abuse protection, rate limits (security/abuse_rate_limit.md)

  /// SAB-0101: Sending SMS / email requires authentication. P0 · All · Expert
  List<BistAction> SAB_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAB-0101 · Sending SMS / email requires authentication',
        'An API that sends SMS or email (DEV)',
        '1. Call it without signing in 2. Call it with a number / content of your choice',
        'Rejected; it is not possible to send content of your choice to a number of your choice',
        seconds,
      );

  /// SAB-0102: Rate limit per user / device / IP. P1 · All · Expert
  List<BistAction> SAB_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAB-0102 · Rate limit per user / device / IP',
        'The features for sending a code and signing up',
        '1. Call them repeatedly, past the threshold',
        'Blocked temporarily, with a message saying when to try again; the limit is not lost when the server restarts',
        seconds,
      );

  /// SAB-0103: The limit cannot be bypassed with a forged header. P2 · All · Expert
  List<BistAction> SAB_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAB-0103 · The limit cannot be bypassed with a forged header',
        'A limit per IP',
        '1. Change the X-Forwarded-For header (DEV)',
        'The limit still applies correctly',
        seconds,
      );

  /// SAB-0104: Captcha when there are signs of automation. P2 · All · Manual
  List<BistAction> SAB_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAB-0104 · Captcha when there are signs of automation',
        'Sign-up, sign-in, sending a code',
        '1. Do the action quickly many times',
        'A captcha / verification step appears (as designed)',
        seconds,
      );

  /// SAB-0105: The feature can be used again when the temporary block is over. P2 · All · Manual
  List<BistAction> SAB_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAB-0105 · The feature can be used again when the temporary block is over',
        'The user has just been blocked temporarily because of too many actions',
        '1. Wait exactly as long as the message said 2. Do the action again',
        'It works, and the counter starts again from the beginning',
        seconds,
      );

  /// SAB-0201: Posting and messaging in bulk. P2 · All · Manual
  List<BistAction> SAB_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAB-0201 · Posting and messaging in bulk',
        'A test account',
        '1. Keep posting / sending messages',
        'The account is limited after the threshold',
        seconds,
      );

  /// SAB-0202: Creating many accounts. P3 · All · Manual
  List<BistAction> SAB_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAB-0202 · Creating many accounts',
        'Repeated sign-ups on the same device',
        '1. Sign up many times',
        'Limited / verification is required (as designed)',
        seconds,
      );

  /// SAB-0203: Reporting content. P2 · All · Manual
  List<BistAction> SAB_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAB-0203 · Reporting content',
        'The report feature',
        '1. Report a piece of content 2. Report it again',
        'The report is recorded once, and the user gets feedback; the same content cannot be reported repeatedly',
        seconds,
      );

  /// SAB-0204: Blocking a user takes effect at once. P1 · All · Manual
  List<BistAction> SAB_0204({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAB-0204 · Blocking a user takes effect at once',
        'The block feature',
        '1. Block a user 2. Have the blocked user try to make contact',
        'Contact is not possible (as in SAZ-0205); unblocking restores it correctly',
        seconds,
      );

  /// SAB-0205: Content that is filtered / pending approval. P2 · All · Manual
  List<BistAction> SAB_0205({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'SAB-0205 · Content that is filtered / pending approval',
        'Banned words, sensitive content (if there is a filter)',
        '1. Post content that contains a banned word',
        'Blocked / pending approval / a warning, as designed',
        seconds,
      );

  // Startup time (performance/startup.md)

  /// PST-0101: Cold start. P1 · Android, iOS · Real device, Tool
  List<BistAction> PST_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PST-0101 · Cold start',
        'The app has been force-quit (or the device was restarted)',
        '1. Open the app, measure until the first screen can be used',
        'Below the threshold (reference: under 5 seconds according to Android vitals)',
        seconds,
      );

  /// PST-0102: Warm start. P2 · Android, iOS · Real device, Tool
  List<BistAction> PST_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PST-0102 · Warm start',
        'The app was closed recently, and its process still exists',
        '1. Reopen it',
        'Below the threshold (reference: under 2 seconds)',
        seconds,
      );

  /// PST-0103: Hot start. P2 · Android, iOS · Real device
  List<BistAction> PST_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester('PST-0103 · Hot start', 'The app is in the background', '1. Come back to it', 'Almost instant (reference: under 1.5 seconds)', seconds);

  /// PST-0104: Content shows early during startup. P2 · Android, iOS · Real device
  List<BistAction> PST_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PST-0104 · Content shows early during startup',
        'Slow network',
        '1. Open the app',
        'Useful content (saved data, skeleton) shows before the new data arrives; the startup screen does not stay for long',
        seconds,
      );

  /// PST-0105: Startup on a low-end device. P2 · Android · Real device
  List<BistAction> PST_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PST-0105 · Startup on a low-end device',
        'A low-end device',
        '1. Do a cold start',
        'Not over the threshold for low-end devices (set by the project)',
        seconds,
      );

  /// PST-0201: First page load on a slow network. P1 · Web · Tool
  List<BistAction> PST_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PST-0201 · First page load on a slow network',
        'A clean browser, with the network limited to slow 4G speed',
        '1. Open the page, measure until it can be used',
        'Below the threshold; there is a loading screen that shows progress',
        seconds,
      );

  /// PST-0202: Page reload with a cache. P2 · Web · Tool
  List<BistAction> PST_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ?? _byTester('PST-0202 · Page reload with a cache', 'The page was opened before', '1. Reload it', 'Clearly faster than the first time', seconds);

  /// PST-0203: Page load after a new version is deployed. P3 · Web · Tool
  List<BistAction> PST_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PST-0203 · Page load after a new version is deployed',
        'A new version has just been deployed',
        '1. Open the page',
        'The new parts load, the time is close to that of the first load, and there is no error',
        seconds,
      );

  // Screen opening time (performance/screen_open.md)

  /// PSC-0101: Normal screens open quickly. P1 · All · Real device, Tool
  List<BistAction> PSC_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PSC-0101 · Normal screens open quickly',
        'A list / details screen',
        '1. Open it, measure until the content shows',
        'Below the project\'s threshold (reference: the screen layout shows at once, the content in under 1–2 seconds on a good network)',
        seconds,
      );

  /// PSC-0102: Heavy screens have a loading indicator. P2 · All · Real device
  List<BistAction> PSC_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PSC-0102 · Heavy screens have a loading indicator',
        'A map, 3D, video or editor screen',
        '1. Open it',
        'The app switches to the screen at once, with a loading indicator; the time until it can be used is below the project\'s threshold',
        seconds,
      );

  /// PSC-0103: Reopening a screen is faster than the first time. P3 · All · Real device
  List<BistAction> PSC_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PSC-0103 · Reopening a screen is faster than the first time',
        'The screen was opened before',
        '1. Reopen it',
        'Faster (the cache is used)',
        seconds,
      );

  /// PSC-0104: Switching tabs without waiting. P2 · All · Real device
  List<BistAction> PSC_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PSC-0104 · Switching tabs without waiting',
        'A tab bar',
        '1. Switch back and forth between the tabs',
        'The app responds at once, with no hitch',
        seconds,
      );

  /// PSC-0105: A screen with animations does not stutter the first time it opens. P3 · Android, iOS · Real device
  List<BistAction> PSC_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PSC-0105 · A screen with animations does not stutter the first time it opens',
        'The first run after installing',
        '1. Open a screen with animations',
        'No clear hitch the first time (stutter caused by shader compilation)',
        seconds,
      );

  /// PSC-0106: Web: opening a screen in a lazy-loaded bundle. P3 · Web · Tool
  List<BistAction> PSC_0106({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PSC-0106 · Web: opening a screen in a lazy-loaded bundle',
        'Web, the screen is in a lazy-loaded bundle',
        '1. Open the screen for the first time',
        'There is a loading indicator; below the project\'s threshold',
        seconds,
      );

  // Response to actions (performance/response.md)

  /// PRS-0101: Measuring the tap delay on a low-end device. P2 · Android · Real device, Tool
  List<BistAction> PRS_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PRS-0101 · Measuring the tap delay on a low-end device',
        'A low-end device',
        '1. Tap the main buttons and record slow-motion video to measure',
        'Visual feedback is within the threshold',
        seconds,
      );

  /// PRS-0102: Typing is not delayed in a field with long text, formatting or suggestions. P1 · All · Real device
  List<BistAction> PRS_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PRS-0102 · Typing is not delayed in a field with long text, formatting or suggestions',
        'A field with long content / formatting / instant suggestions',
        '1. Type fast',
        'The text keeps up with the typing and does not appear in chunks',
        seconds,
      );

  /// PRS-0103: Play / pause, on / off respond at once. P1 · All · Real device
  List<BistAction> PRS_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ?? _byTester('PRS-0103 · Play / pause, on / off respond at once', 'A player, a switch', '1. Tap it', 'The state changes at once', seconds);

  /// PRS-0104: Web: the INP metric. P2 · Web · Tool
  List<BistAction> PRS_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ?? _byTester('PRS-0104 · Web: the INP metric', 'Web', '1. Measure INP on the main flow', 'Under 200 ms', seconds);

  /// PRS-0201: Heavy processing runs in the background. P1 · All · Real device
  List<BistAction> PRS_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PRS-0201 · Heavy processing runs in the background',
        'Compressing images, decrypting messages or files, reading a large file',
        '1. Start it 2. Try to scroll and tap while waiting',
        'The UI is still smooth and can be tapped',
        seconds,
      );

  /// PRS-0202: No ANR / hang warnings. P2 · Android, iOS · Tool
  List<BistAction> PRS_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PRS-0202 · No ANR / hang warnings',
        'Android vitals / Xcode Organizer',
        '1. Look at the hang report of the previous version',
        'No new hangs on the screens of the main flow',
        seconds,
      );

  /// PRS-0203: The press effect is not delayed when the list is heavy. P3 · All · Real device
  List<BistAction> PRS_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PRS-0203 · The press effect is not delayed when the list is heavy',
        'A list with many images',
        '1. Tap an item',
        'The press effect appears at once',
        seconds,
      );

  // Data loading speed (performance/data_load.md)

  /// PLD-0101: First page of a list on a good network. P1 · All · Real device, Tool
  List<BistAction> PLD_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PLD-0101 · First page of a list on a good network',
        'Good Wi-Fi',
        '1. Open the list, measure the time until the data shows',
        'Below the project\'s threshold',
        seconds,
      );

  /// PLD-0102: First page of a list on a slow network. P2 · All · Tool
  List<BistAction> PLD_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PLD-0102 · First page of a list on a slow network',
        'The network is limited to 3G-like speed',
        '1. Open the list',
        'Below the threshold for slow networks; there is a loading indicator',
        seconds,
      );

  /// PLD-0103: Response time of the main API calls. P2 · All · Expert
  List<BistAction> PLD_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PLD-0103 · Response time of the main API calls',
        'A measuring tool (DEV)',
        '1. Measure the response time of each API in the main flow',
        'Below the project\'s threshold (e.g. p95)',
        seconds,
      );

  /// PLD-0104: No unnecessary API calls. P2 · All · Expert
  List<BistAction> PLD_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PLD-0104 · No unnecessary API calls',
        'A tool that shows requests',
        '1. Open a screen',
        'The same API is not called several times, and no unused API is called',
        seconds,
      );

  /// PLD-0201: Images are loaded in a suitable size. P2 · All · Expert
  List<BistAction> PLD_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PLD-0201 · Images are loaded in a suitable size',
        'A list with images',
        '1. Look at the size of the downloaded images',
        'Thumbnails for the list, large images only when viewing the details',
        seconds,
      );

  /// PLD-0202: Loading more does not cause a hitch. P2 · All · Real device
  List<BistAction> PLD_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PLD-0202 · Loading more does not cause a hitch',
        'A list with several pages',
        '1. Keep scrolling to the end',
        'The next page loads before the user reaches the end (as designed), and scrolling does not hitch',
        seconds,
      );

  /// PLD-0203: Parallel loads do not block each other. P3 · All · Manual
  List<BistAction> PLD_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PLD-0203 · Parallel loads do not block each other',
        'A screen with several blocks that load separately',
        '1. Open the screen',
        'Each block shows as soon as it is ready, without waiting for the slowest block',
        seconds,
      );

  // Processing speed (performance/processing.md)

  /// PPR-0101: Compressing / resizing many images before sending. P2 · All · Real device
  List<BistAction> PPR_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PPR-0101 · Compressing / resizing many images before sending',
        'The maximum number of images is selected, in high resolution',
        '1. Send them, measure the processing time',
        'Below the project\'s threshold; progress is shown',
        seconds,
      );

  /// PPR-0102: Processing a video before sending. P2 · Android, iOS · Real device
  List<BistAction> PPR_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PPR-0102 · Processing a video before sending',
        'A video whose length is close to the limit',
        '1. Send it',
        'Below the threshold; progress is shown; it can be canceled',
        seconds,
      );

  /// PPR-0103: Encrypting / decrypting messages and files. P2 · All · Real device
  List<BistAction> PPR_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PPR-0103 · Encrypting / decrypting messages and files',
        'End-to-end encrypted messages / files',
        '1. Open a long conversation, a large file',
        'Decrypting does not make the UI hitch, and the time is acceptable',
        seconds,
      );

  /// PPR-0104: Web: processing in the browser. P3 · Web · Manual
  List<BistAction> PPR_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester('PPR-0104 · Web: processing in the browser', 'Web, a low-end computer', '1. Run a heavy processing task', 'The tab does not hang', seconds);

  /// PPR-0201: Exporting a large report / file. P2 · All · Manual
  List<BistAction> PPR_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PPR-0201 · Exporting a large report / file',
        'A lot of data (DEV)',
        '1. Export it, measure the time',
        'Below the threshold; if it takes too long, it runs in the background and a message shows when it is done',
        seconds,
      );

  /// PPR-0202: Importing a large file. P2 · All · Manual
  List<BistAction> PPR_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PPR-0202 · Importing a large file',
        'A file with many rows',
        '1. Import it, measure the time',
        'Below the threshold; progress is shown',
        seconds,
      );

  /// PPR-0203: A long-running server task has the correct timeout. P2 · All · Manual
  List<BistAction> PPR_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PPR-0203 · A long-running server task has the correct timeout',
        'A task that takes a long time to process (generating music, converting formats)',
        '1. Send the request',
        'A processing state and an estimated time are shown; the app does not time out too early',
        seconds,
      );

  // Smooth scrolling and animations (performance/smoothness.md)

  /// PSM-0101: Scrolling a list with images and video. P1 · All · Real device, Tool
  List<BistAction> PSM_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PSM-0101 · Scrolling a list with images and video',
        'A feed / library list',
        '1. Scroll fast and measure the frames',
        'The share of slow frames is low, no visible stutter',
        seconds,
      );

  /// PSM-0102: Scrolling on a low-end device. P2 · Android · Real device
  List<BistAction> PSM_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ?? _byTester('PSM-0102 · Scrolling on a low-end device', 'A low-end device', '1. Scroll the main list', 'Usable, little stutter', seconds);

  /// PSM-0103: 120 Hz screen. P3 · Android, iOS · Real device, Tool
  List<BistAction> PSM_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PSM-0103 · 120 Hz screen',
        'A ProMotion / 120 Hz device',
        '1. Scroll',
        'It runs at the high refresh rate and is not locked at 60 Hz unexpectedly',
        seconds,
      );

  /// PSM-0104: Scrolling on the web. P2 · Web · Manual
  List<BistAction> PSM_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ?? _byTester('PSM-0104 · Scrolling on the web', 'Web, a mid-range computer', '1. Scroll a long page', 'Smooth, no hitch when images load', seconds);

  /// PSM-0201: Smooth screen transitions and dialog opening. P2 · All · Tool
  List<BistAction> PSM_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PSM-0201 · Smooth screen transitions and dialog opening',
        'A profile build',
        '1. Measure the frames during screen transitions and when a dialog opens',
        'No frozen frames (over 700 ms)',
        seconds,
      );

  /// PSM-0202: 3D scenes, maps, video. P2 · All · Real device, Tool
  List<BistAction> PSM_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PSM-0202 · 3D scenes, maps, video',
        'A screen with heavy graphics',
        '1. Use it for 2 minutes and measure the frames',
        'Reaches the target frame rate of the design (e.g. 30 / 60)',
        seconds,
      );

  /// PSM-0203: Animations do not stutter the first time. P3 · Android, iOS · Real device
  List<BistAction> PSM_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PSM-0203 · Animations do not stutter the first time',
        'The first run after installing',
        '1. Run the animations',
        'No hitch (stutter caused by shader compilation)',
        seconds,
      );

  // Memory (performance/memory.md)

  /// PME-0101: Baseline memory after startup. P2 · Android, iOS · Tool
  List<BistAction> PME_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PME-0101 · Baseline memory after startup',
        'The app has just been opened and is on the main screen',
        '1. Measure the memory',
        'Below the project\'s threshold',
        seconds,
      );

  /// PME-0102: Peak memory when viewing many large images. P1 · All · Tool
  List<BistAction> PME_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PME-0102 · Peak memory when viewing many large images',
        'A gallery / row of high-resolution images',
        '1. Browse through 50 images and measure',
        'The threshold is not exceeded; images are decoded at the size they are shown',
        seconds,
      );

  /// PME-0103: Peak memory during video playback and video calls. P2 · Android, iOS · Tool
  List<BistAction> PME_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PME-0103 · Peak memory during video playback and video calls',
        'A video / call screen',
        '1. Play a video for 5 minutes and measure 2. Make a video call for 5 minutes and measure',
        'Stable, does not increase gradually',
        seconds,
      );

  /// PME-0104: Memory is released when leaving a heavy screen. P2 · All · Tool
  List<BistAction> PME_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PME-0104 · Memory is released when leaving a heavy screen',
        'A heavy screen has been opened',
        '1. Leave the screen 2. Measure again',
        'Memory goes down to near the previous level',
        seconds,
      );

  /// PME-0201: Memory does not keep growing when a screen is opened / closed 20 times. P1 · All · Tool
  List<BistAction> PME_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PME-0201 · Memory does not keep growing when a screen is opened / closed 20 times',
        'Any screen',
        '1. Measure before 2. Open / close it 20 times 3. Measure after (after garbage collection)',
        'No significant accumulated growth',
        seconds,
      );

  /// PME-0202: Animations, timers and connections stop when you leave the screen. P2 · All · Tool
  List<BistAction> PME_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PME-0202 · Animations, timers and connections stop when you leave the screen',
        'A screen with a looping animation, a timer, a real-time connection',
        '1. Leave the screen 2. Check whether they are still running',
        'They have stopped, and no objects are kept in memory',
        seconds,
      );

  /// PME-0203: Web: a tab that stays open for a long time. P3 · Web · Tool
  List<BistAction> PME_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PME-0203 · Web: a tab that stays open for a long time',
        'The web app has been open for 1 hour, with normal use',
        '1. Measure the memory of the tab',
        'It does not keep growing',
        seconds,
      );

  // CPU and device heat (performance/cpu.md)

  /// PCP-0101: A static screen uses almost no CPU. P2 · All · Tool
  List<BistAction> PCP_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PCP-0101 · A static screen uses almost no CPU',
        'The app is left alone on a screen with no animation',
        '1. Measure CPU usage for 1 minute',
        'Close to 0; there is no loop that keeps rebuilding the UI',
        seconds,
      );

  /// PCP-0102: The app uses no CPU in the background. P1 · Android, iOS · Tool
  List<BistAction> PCP_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PCP-0102 · The app uses no CPU in the background',
        'The app is in the background and is not playing anything',
        '1. Measure CPU usage',
        'Close to 0 (except for background tasks that are part of the design)',
        seconds,
      );

  /// PCP-0103: Web: a hidden tab does no heavy work. P3 · Web · Tool
  List<BistAction> PCP_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PCP-0103 · Web: a hidden tab does no heavy work',
        'The web tab is in the background',
        '1. Measure CPU usage',
        'Animations and polling connections are reduced / stopped',
        seconds,
      );

  /// PCP-0201: A heavy feature for 15 minutes. P2 · Android, iOS · Real device
  List<BistAction> PCP_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PCP-0201 · A heavy feature for 15 minutes',
        'A 3D scene, a video call, recording / processing video',
        '1. Use it nonstop for 15 minutes',
        'The device does not get too hot; the operating system does not noticeably reduce its performance',
        seconds,
      );

  /// PCP-0202: Scrolling a list nonstop. P3 · All · Tool
  List<BistAction> PCP_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PCP-0202 · Scrolling a list nonstop',
        'A long list',
        '1. Scroll nonstop for 2 minutes and measure',
        'CPU usage is at a reasonable level and does not keep increasing',
        seconds,
      );

  /// PCP-0203: The app reduces its load when the device is hot (if designed). P3 · Android, iOS · Real device
  List<BistAction> PCP_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PCP-0203 · The app reduces its load when the device is hot (if designed)',
        'The device is hot',
        '1. Use a heavy feature',
        'The quality / frame rate goes down as designed instead of the app hanging',
        seconds,
      );

  // Battery (performance/battery.md)

  /// PBT-0101: The app in the background for 1 hour. P1 · Android, iOS · Real device
  List<BistAction> PBT_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PBT-0101 · The app in the background for 1 hour',
        'Signed in, the app is in the background',
        '1. Leave it for 1 hour 2. Look at the app\'s battery usage in the settings',
        'Very little drain; the app is not at the top of the battery usage list',
        seconds,
      );

  /// PBT-0102: Using the main features for 30 minutes. P2 · Android, iOS · Real device
  List<BistAction> PBT_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PBT-0102 · Using the main features for 30 minutes',
        'A full battery',
        '1. Use the main flow for 30 minutes',
        'The drain is acceptable, about the same as in similar apps',
        seconds,
      );

  /// PBT-0103: Heavy features (video call, 3D). P3 · Android, iOS · Real device
  List<BistAction> PBT_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PBT-0103 · Heavy features (video call, 3D)',
        'A full battery',
        '1. Use the feature for 15 minutes',
        'The drain is acceptable; the device does not get too hot (related: PCP-0201)',
        seconds,
      );

  /// PBT-0201: The screen is not kept on when it is not needed. P2 · Android, iOS · Real device
  List<BistAction> PBT_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PBT-0201 · The screen is not kept on when it is not needed',
        'You have left a screen that needs the display to stay on',
        '1. Leave the device alone',
        'The display turns off by itself according to the device settings',
        seconds,
      );

  /// PBT-0202: GPS, camera and microphone turn off when you leave. P1 · Android, iOS · Real device
  List<BistAction> PBT_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PBT-0202 · GPS, camera and microphone turn off when you leave',
        'The location / camera / microphone has been used',
        '1. Leave the feature 2. Look at the system icons',
        'The light / icon that shows they are in use is off',
        seconds,
      );

  /// PBT-0203: The device is not woken up all the time. P3 · Android · Tool
  List<BistAction> PBT_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PBT-0203 · The device is not woken up all the time',
        'An app with background sync',
        '1. Look at the number of wakeups / background tasks',
        'Within the limits of the operating system',
        seconds,
      );

  // Network and mobile data usage (performance/network_usage.md)

  /// PNW-0101: Data used in a normal session. P3 · Android, iOS · Real device
  List<BistAction> PNW_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PNW-0101 · Data used in a normal session',
        'The data statistics of the app have been reset',
        '1. Use the main flow for 15 minutes 2. Look at the data used',
        'Within the level set by the project',
        seconds,
      );

  /// PNW-0102: What the app already has is not downloaded again. P2 · All · Tool
  List<BistAction> PNW_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PNW-0102 · What the app already has is not downloaded again',
        'A screen and images have been viewed',
        '1. Go back to the screen 2. Look at the network requests',
        'The cache is used; not everything is downloaded again',
        seconds,
      );

  /// PNW-0103: Videos do not autoplay on a mobile network (if designed). P2 · Android, iOS · Real device
  List<BistAction> PNW_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PNW-0103 · Videos do not autoplay on a mobile network (if designed)',
        'A mobile network, an autoplay setting',
        '1. Scroll past a video',
        'As set in the settings (no autoplay / low-quality playback)',
        seconds,
      );

  /// PNW-0104: No repeated network calls in the background. P2 · All · Tool
  List<BistAction> PNW_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PNW-0104 · No repeated network calls in the background',
        'The app is in the background',
        '1. Watch the network requests for 10 minutes',
        'No continuous polling other than what is designed',
        seconds,
      );

  /// PNW-0105: Retries after an error back off. P2 · All · Tool
  List<BistAction> PNW_0105({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PNW-0105 · Retries after an error back off',
        'The server fails for a long time',
        '1. Watch how often it retries',
        'The gaps get longer and longer, up to a maximum; the server is not flooded',
        seconds,
      );

  /// PNW-0106: Downloaded and uploaded data is compressed. P3 · All · Expert
  List<BistAction> PNW_0106({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PNW-0106 · Downloaded and uploaded data is compressed',
        'A tool that shows requests',
        '1. Look at the compression headers and the size of uploaded images',
        'Text data is compressed; uploaded images are compressed as designed',
        seconds,
      );

  // Load and overload (performance/load.md)

  /// PLT-0101: Normal load with the expected number of users. P2 · All · Expert
  List<BistAction> PLT_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PLT-0101 · Normal load with the expected number of users',
        'A script of the main flow, the expected number of concurrent users',
        '1. Run it for 15 minutes',
        'The p95 response time is below the threshold, no errors',
        seconds,
      );

  /// PLT-0102: A sudden spike in load. P2 · All · Expert
  List<BistAction> PLT_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PLT-0102 · A sudden spike in load',
        'The load grows many times over within a few seconds (an event, a mass notification)',
        '1. Run it',
        'The server does not crash; it goes back to normal after the spike',
        seconds,
      );

  /// PLT-0103: Finding the limit (overload). P3 · All · Expert
  List<BistAction> PLT_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PLT-0103 · Finding the limit (overload)',
        'The load increases gradually',
        '1. Run until there are errors',
        'The threshold is known; when overloaded, the server rejects requests in a controlled way (429 / 503), and no data is damaged',
        seconds,
      );

  /// PLT-0104: Many users write to the same data at the same time. P2 · All · Expert
  List<BistAction> PLT_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PLT-0104 · Many users write to the same data at the same time',
        'Many users like / comment on / sign up for the same item',
        '1. Run them at the same time',
        'The counters and the data are correct, with no duplicates and nothing lost',
        seconds,
      );

  /// PLT-0201: The server returns 429 / 503. P2 · All · Manual
  List<BistAction> PLT_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PLT-0201 · The server returns 429 / 503',
        'The DEV server simulates overload',
        '1. Use the app',
        'A message says that the server is busy and to try again later (Retry-After is respected if it is present); the app does not retry in rapid succession',
        seconds,
      );

  /// PLT-0202: Real-time connection with many users. P3 · All · Expert
  List<BistAction> PLT_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PLT-0202 · Real-time connection with many users',
        'A crowded chat room / live stream (DEV)',
        '1. Join and send messages',
        'All messages arrive, and the delay is acceptable',
        seconds,
      );

  // Long running (soak) (performance/soak.md)

  /// PSK-0101: Using the app nonstop for 1 hour. P2 · Android, iOS · Real device
  List<BistAction> PSK_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PSK-0101 · Using the app nonstop for 1 hour',
        'A real device',
        '1. Use the main flows nonstop for 1 hour',
        'It does not get slower over time, no crash; memory is stable',
        seconds,
      );

  /// PSK-0102: Leaving the app open all day. P2 · All · Manual
  List<BistAction> PSK_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PSK-0102 · Leaving the app open all day',
        'A tablet / web page that is left open (a display screen, a device at a counter)',
        '1. Leave it open for 8 hours and use it now and then',
        'The real-time connection is still alive / reconnects by itself; the session is refreshed correctly; the UI does not freeze',
        seconds,
      );

  /// PSK-0103: Background playback for many hours. P3 · Android, iOS · Real device
  List<BistAction> PSK_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PSK-0103 · Background playback for many hours',
        'A long playlist is playing',
        '1. Play for 3 hours',
        'It does not stop abnormally, no memory leak',
        seconds,
      );

  /// PSK-0201: Normal load for many hours. P3 · All · Expert
  List<BistAction> PSK_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PSK-0201 · Normal load for many hours',
        'A DEV / staging server, a normal level of load',
        '1. Run for 4–8 hours',
        'The response time does not keep increasing; memory and database connections are stable',
        seconds,
      );

  /// PSK-0202: Periodic tasks running for many days. P2 · All · Expert
  List<BistAction> PSK_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PSK-0202 · Periodic tasks running for many days',
        'Scheduled tasks (paying out money, reminders, data cleanup)',
        '1. Watch many cycles',
        'Each cycle runs exactly once; none is skipped, none is repeated',
        seconds,
      );

  // Size of the app, the web build and the data on the device (performance/app_size.md)

  /// PSZ-0101: Download size on the store. P3 · Android, iOS · Tool
  List<BistAction> PSZ_0101({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PSZ-0101 · Download size on the store',
        'A release build',
        '1. Look at the download size (App Store Connect, Play Console)',
        'Within the project\'s target',
        seconds,
      );

  /// PSZ-0102: No unusual growth between two versions. P2 · All · Tool
  List<BistAction> PSZ_0102({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PSZ-0102 · No unusual growth between two versions',
        'The new version and the previous version',
        '1. Compare the sizes',
        'Any increase has a reason (a new feature); an unusually large increase is reviewed (unnecessary resources, unnecessary libraries)',
        seconds,
      );

  /// PSZ-0103: Size of the web build. P2 · Web · Tool
  List<BistAction> PSZ_0103({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PSZ-0103 · Size of the web build',
        'The web version',
        '1. Look at the total size of the first load (compressed)',
        'Within the target; parts that are rarely used are lazy-loaded',
        seconds,
      );

  /// PSZ-0104: Resources have the right size. P3 · All · Expert
  List<BistAction> PSZ_0104({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PSZ-0104 · Resources have the right size',
        'The app package',
        '1. Go through the images, fonts and sounds in the package',
        'No resource is too large / unused',
        seconds,
      );

  /// PSZ-0201: The size of the app is shown correctly. P3 · Android, iOS · Manual
  List<BistAction> PSZ_0201({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PSZ-0201 · The size of the app is shown correctly',
        'The storage management screen in the app',
        '1. Compare it with the size that the operating system reports',
        'Approximately the same',
        seconds,
      );

  /// PSZ-0202: Cache size after many days of use. P2 · Android, iOS · Manual
  List<BistAction> PSZ_0202({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PSZ-0202 · Cache size after many days of use',
        'The app has been used for many days, and many photos / videos have been viewed',
        '1. Watch the size over time',
        'It does not keep growing; it can be cleared',
        seconds,
      );

  /// PSZ-0203: Temporary files are cleaned up. P3 · Android, iOS · Expert
  List<BistAction> PSZ_0203({List<BistAction>? steps, int seconds = _testerTime}) =>
      steps ??
      _byTester(
        'PSZ-0203 · Temporary files are cleaned up',
        'Photos, videos, audio recordings have been sent',
        '1. Look at the temporary folder (test build)',
        'Temporary files are deleted after sending',
        seconds,
      );
}
