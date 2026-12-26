part of '../flutter_bist.dart';

/// The cases of [Bist.testcase] that fit a kind of widget (`docs/testcase/components`), as a suite with one test for each
/// code: one line for each widget of a page. Use [Bist.components].
///
/// ```dart
/// BistScript(id: 'post', name: 'Post', pre: [...], units: [
///   Bist.components.text(id: 'post-title', label: 'Hello'),
///   Bist.components.button(id: 'post-comment', shows: expect(BistFinder(id: 'comment-input'))),
/// ]);
/// ```
///
/// - The widget is found like in a command: `label`, `id`, `type`, `icon`, `route`, `inside`, `match`.
/// - A test is named after its code and has it as a tag: `BIST_RUN_TAGS=ITA-0301` runs that case on every widget.
/// - A case that needs a value (a design colour, a maximum length) is made only when the value is given.
/// - `skip`: the codes that do not fit this widget, each with the reason.
/// - `writes`: the widget creates or changes data, so its tests never run on a production server.
/// - Each kind has the checklist of `docs/testcase/components`. The cases BIST does and checks by itself are always made.
///   `steps`: your own steps for other cases of the checklist, by code. `tester: true` adds all the rest, done by a tester
///   ([Bist.skipTester] skips them): for a full pass by hand, not for unattended runs.
/// - The page must be open and unchanged before each test: give the steps that open it in `pre`.
class _BistComponent {
  const _BistComponent();

  /// See [_BistText.call]
  final text = const _BistText();

  /// See [_BistButton.call]
  final button = const _BistButton();

  /// See [_BistInput.call]
  final input = const _BistInput();

  /// See [_BistCheckbox.call]
  final checkbox = const _BistCheckbox();

  /// See [_BistRadio.call]
  final radio = const _BistRadio();

  /// A switch. See [_BistToggle.call]
  final toggle = const _BistToggle();

  /// See [_BistSlider.call]
  final slider = const _BistSlider();

  /// See [_BistImage.call]
  final image = const _BistImage();

  /// See [_BistScrollView.call]
  final scrollView = const _BistScrollView();

  /// An item of a list. See [_BistList.call]
  final list = const _BistList();

  /// The on-screen keyboard of an input. See [_BistKeyboard.call]
  final keyboard = const _BistKeyboard();

  /// See [_BistSelect.call]
  final select = const _BistSelect();

  /// See [_BistIcon.call]
  final icon = const _BistIcon();

  /// See [_BistDialog.call]
  final dialog = const _BistDialog();

  /// See [_BistProgress.call]
  final progress = const _BistProgress();
}

/// The cases of a component's checklist (`docs/testcase/components`): the function of a case a tester does, `null` for one
/// that BIST does by itself
typedef _Checklist = Map<String, List<BistAction> Function({List<BistAction>? steps, int seconds})?>;

/// [cases]: those BIST does by itself with the values given. [disabled]: the rest of the checklist does not fit.
BistSuite _componentSuite(
  String kind,
  _Finder finder,
  _Checklist Function(_TestCase) checklist,
  Map<String, List<BistAction>> cases, {
  required String? name,
  required Map<String, String> skip,
  required Map<String, List<BistAction>> steps,
  required bool tester,
  required bool writes,
  required List<BistAction>? pre,
  List<BistAction>? after,
  bool disabled = false,
}) {
  final shown = name ?? '$kind ${finder.id ?? finder.label ?? finder.icon ?? finder.type?.name ?? ''}'.trim();
  final all = checklist(_TestCase(finder, shown));
  for (final code in [...skip.keys, ...steps.keys]) {
    if (!all.containsKey(code) && !cases.containsKey(code)) throw ArgumentError('$code is not a case of $kind');
  }
  for (final e in skip.entries) {
    if (e.value.trim().isEmpty) throw ArgumentError('skip: ${e.key} needs a reason');
  }
  BistCase test(String code, List<BistAction> steps, {String? manual}) => BistCase(name: '$code · $shown', tags: [code], steps: steps, manual: manual);
  final units = [
    for (final MapEntry(key: code, value: own) in cases.entries)
      if (!skip.containsKey(code)) test(code, steps[code] ?? own),
    for (final MapEntry(key: code, value: byTester) in all.entries)
      if (!skip.containsKey(code) && !cases.containsKey(code))
        if (steps[code] case final own?)
          test(code, own)
        else if (tester && !disabled)
          byTester != null
              ? test(code, byTester())
              : test(code, const [], manual: 'BIST can do this case: give the value it needs, or its steps (Bist.testcase.${code.replaceFirst('-', '_')})'),
  ];
  if (units.isEmpty) throw ArgumentError('$kind: no case to run; give more values, steps, or tester: true');
  return BistSuite(name: shown, writes: writes, pre: pre, after: after, units: units);
}

/// Goes back to the page when a failed test left [shows] open
List<BistAction> _componentClose(BistAction shows, List<BistAction>? undo) => [
  loopWhile(_Finder.of(shows).expect(timeout: 300), undo ?? [back()], max: 3),
];

/// A text. [label]: what it must say; the other values come from the design.
class _BistText {
  const _BistText();

  BistSuite call({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    String? color,
    String? font,
    num? fontSize,
    int? fontWeight,
    num minContrast = 4.5,
    String? name,
    Map<String, String> skip = const {},
    Map<String, List<BistAction>> steps = const {},
    bool tester = false,
    List<BistAction>? pre,
  }) {
    final finder = _Finder(label: id == null ? label : null, id: id, type: type, icon: icon, route: route, inside: inside, match: match),
        cases = _TestCase(finder);
    return _componentSuite('Text', finder, _checklistText, name: name, skip: skip, steps: steps, tester: tester, writes: false, pre: pre, {
      if (label != null) 'UTX-0101': cases.UTX_0101(label: label),
      if (finder.label == null) 'UTX-0105': cases.UTX_0105(),
      'UTX-0201': cases.UTX_0201(),
      if (font != null || fontSize != null || fontWeight != null) 'UTY-0101': cases.UTY_0101(font: font, fontSize: fontSize, fontWeight: fontWeight),
      if (color != null) 'UCO-0101': cases.UCO_0101(color: color),
      'UAC-0401': cases.UAC_0401(min: minContrast),
    });
  }
}

/// A button. [shows]: what the user sees once its action ran; [undo]: the steps back to the page (default: [back]).
/// [disabled]: the button is disabled now, only the cases of a disabled button are made. [scrolls]: it is on a page that
/// scrolls.
class _BistButton {
  const _BistButton();

  BistSuite call({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required BistAction shows,
    List<BistAction>? undo,
    bool disabled = false,
    bool scrolls = false,
    num minSize = 44,
    String? color,
    String? background,
    String? name,
    Map<String, String> skip = const {},
    Map<String, List<BistAction>> steps = const {},
    bool tester = false,
    bool writes = false,
    List<BistAction>? pre,
  }) {
    final finder = _Finder(label: label, id: id, type: type, icon: icon, route: route, inside: inside, match: match), cases = _TestCase(finder);
    return _componentSuite(
      'Button',
      finder,
      _checklistButton,
      name: name,
      disabled: disabled,
      skip: skip,
      steps: steps,
      tester: tester,
      writes: writes,
      pre: pre,
      after: _componentClose(shows, undo),
      {
        if (disabled)
          'ITA-0501': cases.ITA_0501(unchanged: [_Finder.of(shows).notExpect()])
        else ...{
          'ITA-0101': cases.ITA_0101(shows: shows, undo: undo),
          'ITA-0301': cases.ITA_0301(shows: shows, undo: undo),
          'ITA-0302': cases.ITA_0302(shows: shows, undo: undo),
          if (scrolls) 'ITA-0303': cases.ITA_0303(unchanged: [_Finder.of(shows).notExpect()]),
          'IDB-0301': cases.IDB_0301(shows: shows, undo: undo),
        },
        'ITA-0201': cases.ITA_0201(min: minSize),
        'UTX-0203': cases.UTX_0203(),
        if (color != null || background != null) 'UCO-0101': cases.UCO_0101(color: color, background: background),
      },
    );
  }
}

/// An input. [value]: a text it accepts; [clear]: its clear button; [submit] and [error]: the button that checks the
/// form and the message then shown, needed by `required` and [invalid].
class _BistInput {
  const _BistInput();

  BistSuite call({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    String value = 'Test 123',
    int? maxLength,
    String maxLengthChar = 'a',
    String? placeholder,
    BistAction? clear,
    bool required = false,
    String? invalid,
    BistAction? submit,
    BistAction? error,
    bool disabled = false,
    String? name,
    Map<String, String> skip = const {},
    Map<String, List<BistAction>> steps = const {},
    bool tester = false,
    bool writes = false,
    List<BistAction>? pre,
  }) {
    if ((required || invalid != null) && (submit == null || error == null)) throw ArgumentError('input: required and invalid need submit and error');
    final finder = _Finder(label: label, id: id, type: type, icon: icon, route: route, inside: inside, match: match), cases = _TestCase(finder);
    return _componentSuite(
      'Input',
      finder,
      _checklistInput,
      name: name,
      disabled: disabled,
      skip: skip,
      steps: steps,
      tester: tester,
      writes: writes,
      pre: pre,
      {
        if (disabled)
          'IIP-0802': cases.IIP_0802()
        else ...{
          'IFC-0101': cases.IFC_0101(),
          'IIP-0101': cases.IIP_0101(value: value),
          if (clear != null) 'IIP-0103': cases.IIP_0103(clear: clear, value: value),
          if (maxLength != null) 'IIP-0201': cases.IIP_0201(maxLength: maxLength, char: maxLengthChar),
          if (placeholder != null) 'UTX-0302': cases.UTX_0302(placeholder: placeholder),
          if (required) ...{'DNL-0101': cases.DNL_0101(submit: submit!, error: error!), 'DNL-0102': cases.DNL_0102(submit: submit, error: error)},
          if (invalid != null) ...{
            'DVL-0202': cases.DVL_0202(invalid: invalid, submit: submit!, error: error!),
            'DVL-0303': cases.DVL_0303(invalid: invalid, valid: value, submit: submit, error: error),
            'DVL-0305': cases.DVL_0305(invalid: invalid, submit: submit, error: error),
          },
        },
      },
    );
  }
}

/// A checkbox or a switch. [checked]: its state now.
class _BistCheckbox {
  const _BistCheckbox();

  BistSuite call({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required bool checked,
    bool disabled = false,
    bool scrolls = false,
    String? name,
    Map<String, String> skip = const {},
    Map<String, List<BistAction>> steps = const {},
    bool tester = false,
    bool writes = false,
    List<BistAction>? pre,
  }) {
    final finder = _Finder(label: label, id: id, type: type, icon: icon, route: route, inside: inside, match: match), cases = _TestCase(finder);
    return _componentSuite(
      'Checkbox',
      finder,
      _checklistCheckbox,
      name: name,
      disabled: disabled,
      skip: skip,
      steps: steps,
      tester: tester,
      writes: writes,
      pre: pre,
      {
        if (disabled)
          'ITA-0501': cases.ITA_0501(unchanged: [finder.expect(checked: checked)])
        else ...{
          'IIP-0601': cases.IIP_0601(checked: checked),
          'IDB-0302': cases.IDB_0302(checked: checked),
          if (scrolls) 'ITA-0303': cases.ITA_0303(unchanged: [finder.expect(checked: checked)]),
        },
      },
    );
  }
}

/// A radio button. [other]: another one of the group, `expect(BistFinder(id: …))`.
class _BistRadio {
  const _BistRadio();

  BistSuite call({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required BistAction other,
    String? name,
    Map<String, String> skip = const {},
    Map<String, List<BistAction>> steps = const {},
    bool tester = false,
    bool writes = false,
    List<BistAction>? pre,
  }) {
    final finder = _Finder(label: label, id: id, type: type, icon: icon, route: route, inside: inside, match: match), cases = _TestCase(finder);
    return _componentSuite('Radio', finder, _checklistRadio, name: name, skip: skip, steps: steps, tester: tester, writes: writes, pre: pre, {
      'IIP-0602': cases.IIP_0602(other: other),
    });
  }
}

/// A dropdown. [value]: the text of one of its items.
class _BistSelect {
  const _BistSelect();

  BistSuite call({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required String value,
    String? name,
    Map<String, String> skip = const {},
    Map<String, List<BistAction>> steps = const {},
    bool tester = false,
    bool writes = false,
    List<BistAction>? pre,
  }) {
    final finder = _Finder(label: label, id: id, type: type, icon: icon, route: route, inside: inside, match: match), cases = _TestCase(finder);
    return _componentSuite('Select', finder, _checklistSelect, name: name, skip: skip, steps: steps, tester: tester, writes: writes, pre: pre, {
      'IIP-0501': cases.IIP_0501(value: value),
    });
  }
}

/// An icon. [size] and [color] come from the design.
class _BistIcon {
  const _BistIcon();

  BistSuite call({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    num? size,
    String? color,
    num minContrast = 3,
    String? name,
    Map<String, String> skip = const {},
    Map<String, List<BistAction>> steps = const {},
    bool tester = false,
    List<BistAction>? pre,
  }) {
    final finder = _Finder(label: label, id: id, type: type, icon: icon, route: route, inside: inside, match: match), cases = _TestCase(finder);
    return _componentSuite('Icon', finder, _checklistIcon, name: name, skip: skip, steps: steps, tester: tester, writes: false, pre: pre, {
      if (size != null || color != null) 'UIC-0401': cases.UIC_0401(size: size, color: color),
      'UIC-0504': cases.UIC_0504(min: minContrast),
    });
  }
}

/// A dialog that Back may close. [open]: the steps that open it; [close]: its close / cancel button.
class _BistDialog {
  const _BistDialog();

  BistSuite call({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required List<BistAction> open,
    BistAction? close,
    String? name,
    Map<String, String> skip = const {},
    Map<String, List<BistAction>> steps = const {},
    bool tester = false,
    bool writes = false,
    List<BistAction>? pre,
  }) {
    final finder = _Finder(label: label, id: id, type: type, icon: icon, route: route, inside: inside, match: match), cases = _TestCase(finder);
    return _componentSuite(
      'Dialog',
      finder,
      _checklistDialog,
      name: name,
      skip: skip,
      steps: steps,
      tester: tester,
      writes: writes,
      pre: pre,
      after: _componentClose(finder.expect(), null),
      {
        'UDG-0101': cases.UDG_0101(open: open),
        if (close != null) 'UDG-0201': cases.UDG_0201(open: open, close: close),
        'UDG-0203': cases.UDG_0203(open: open),
        'UDG-0205': cases.UDG_0205(open: open),
      },
    );
  }
}

/// A loading sign. [start]: the steps that make the app load; [timeout]: how long that may take, in ms.
class _BistProgress {
  const _BistProgress();

  BistSuite call({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required List<BistAction> start,
    int timeout = 15000,
    String? name,
    Map<String, String> skip = const {},
    Map<String, List<BistAction>> steps = const {},
    bool tester = false,
    bool writes = false,
    List<BistAction>? pre,
  }) {
    final finder = _Finder(label: label, id: id, type: type, icon: icon, route: route, inside: inside, match: match), cases = _TestCase(finder);
    return _componentSuite('Progress', finder, _checklistProgress, name: name, skip: skip, steps: steps, tester: tester, writes: writes, pre: pre, {
      'ULD-0101': cases.ULD_0101(start: start),
      'ULD-0501': cases.ULD_0501(start: start, timeout: timeout),
    });
  }
}

/// A switch. [checked]: its state now.
class _BistToggle {
  const _BistToggle();

  BistSuite call({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    required bool checked,
    bool disabled = false,
    bool scrolls = false,
    num minSize = 44,
    String? name,
    Map<String, String> skip = const {},
    Map<String, List<BistAction>> steps = const {},
    bool tester = false,
    bool writes = false,
    List<BistAction>? pre,
  }) {
    final finder = _Finder(label: label, id: id, type: type, icon: icon, route: route, inside: inside, match: match), cases = _TestCase(finder);
    return _componentSuite(
      'Toggle',
      finder,
      _checklistToggle,
      name: name,
      skip: skip,
      steps: steps,
      tester: tester,
      disabled: disabled,
      writes: writes,
      pre: pre,
      {
        if (disabled)
          'ITA-0501': cases.ITA_0501(unchanged: [finder.expect(checked: checked)])
        else ...{
          'IIP-0601': cases.IIP_0601(checked: checked),
          'IDB-0302': cases.IDB_0302(checked: checked),
          if (scrolls) 'ITA-0303': cases.ITA_0303(unchanged: [finder.expect(checked: checked)]),
        },
        'ITA-0201': cases.ITA_0201(min: minSize),
      },
    );
  }
}

/// A slider. [atMin], [atMax]: an `expect` of what shows the value at each end, such as `expect(BistFinder(label: '0 %'))`.
class _BistSlider {
  const _BistSlider();

  BistSuite call({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    BistAction? atMin,
    BistAction? atMax,
    num minSize = 44,
    String? name,
    Map<String, String> skip = const {},
    Map<String, List<BistAction>> steps = const {},
    bool tester = false,
    bool writes = false,
    List<BistAction>? pre,
  }) {
    final finder = _Finder(label: label, id: id, type: type, icon: icon, route: route, inside: inside, match: match), cases = _TestCase(finder);
    return _componentSuite('Slider', finder, _checklistSlider, name: name, skip: skip, steps: steps, tester: tester, writes: writes, pre: pre, {
      if (atMin != null && atMax != null) 'IIP-0605': cases.IIP_0605(atMin: atMin, atMax: atMax),
      'ITA-0201': cases.ITA_0201(min: minSize),
    });
  }
}

/// An image. [broken]: the steps that open the page with a broken address of the image; [fallback]: an `expect` of what is shown
/// then. BIST cannot see what is in an image: the other cases need `steps` or `tester`.
class _BistImage {
  const _BistImage();

  BistSuite call({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    List<BistAction>? broken,
    BistAction? fallback,
    String? name,
    Map<String, String> skip = const {},
    Map<String, List<BistAction>> steps = const {},
    bool tester = false,
    bool writes = false,
    List<BistAction>? pre,
  }) {
    if ((broken == null) != (fallback == null)) throw ArgumentError('image: broken and fallback go together');
    final finder = _Finder(label: label, id: id, type: type, icon: icon, route: route, inside: inside, match: match);
    return _componentSuite('Image', finder, _checklistImage, name: name, skip: skip, steps: steps, tester: tester, writes: writes, pre: pre, {
      if (broken != null) 'UIC-0202': _TestCase(_Finder.of(fallback!)).UIC_0202(open: broken),
    });
  }
}

/// A page or area that scrolls; the widget is an element in it. [short]: the content is shorter than the screen. [shows]: what
/// the user sees after a tap on the element, when it opens something; [undo]: the steps back.
class _BistScrollView {
  const _BistScrollView();

  BistSuite call({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    bool short = false,
    BistAction? shows,
    List<BistAction>? undo,
    String? name,
    Map<String, String> skip = const {},
    Map<String, List<BistAction>> steps = const {},
    bool tester = false,
    bool writes = false,
    List<BistAction>? pre,
  }) {
    final finder = _Finder(label: label, id: id, type: type, icon: icon, route: route, inside: inside, match: match), cases = _TestCase(finder);
    return _componentSuite(
      'ScrollView',
      finder,
      _checklistScrollView,
      name: name,
      skip: skip,
      steps: steps,
      tester: tester,
      writes: writes,
      pre: pre,
      after: shows == null ? null : _componentClose(shows, undo),
      {
        if (short) 'ISC-0102': cases.ISC_0102(),
        if (shows != null && !short) ...{
          'ITA-0303': cases.ITA_0303(unchanged: [_Finder.of(shows).notExpect()]),
          'ISC-0401': cases.ISC_0401(shows: shows, undo: undo),
        },
      },
    );
  }
}

/// A list; the widget is one of its items, at the top. [shows]: what the user sees after a tap on the item; [undo]: the steps
/// back. [refreshing], [refreshed]: the sign shown while the list refreshes, and the new data; make the
/// refresh take 3 seconds (`mockApi(…, delay: 3000)` in `pre`), or its sign is gone before BIST looks.
class _BistList {
  const _BistList();

  BistSuite call({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    BistAction? shows,
    List<BistAction>? undo,
    BistAction? refreshing,
    BistAction? refreshed,
    int timeout = 15000,
    String? name,
    Map<String, String> skip = const {},
    Map<String, List<BistAction>> steps = const {},
    bool tester = false,
    bool writes = false,
    List<BistAction>? pre,
  }) {
    final finder = _Finder(label: label, id: id, type: type, icon: icon, route: route, inside: inside, match: match), cases = _TestCase(finder);
    return _componentSuite(
      'List',
      finder,
      _checklistList,
      name: name,
      skip: skip,
      steps: steps,
      tester: tester,
      writes: writes,
      pre: pre,
      after: shows == null ? null : _componentClose(shows, undo),
      {
        if (shows != null) ...{
          'ITA-0101': cases.ITA_0101(shows: shows, undo: undo),
          'ITA-0303': cases.ITA_0303(unchanged: [_Finder.of(shows).notExpect()]),
          'ISC-0401': cases.ISC_0401(shows: shows, undo: undo),
        },
        if (refreshing != null && refreshed != null) 'ISC-0501': cases.ISC_0501(refreshing: refreshing, refreshed: refreshed, timeout: timeout),
        if (refreshing != null) 'DDU-0202': cases.DDU_0202(refreshing: refreshing, timeout: timeout),
      },
    );
  }
}

/// The on-screen keyboard; the widget is the input. [autofocus]: the page opens with the keyboard on this input. [leave]: the steps
/// that open another page from here; [undo]: the steps back. Needs a real on-screen keyboard: on a simulator, turn off "Connect
/// Hardware Keyboard".
class _BistKeyboard {
  const _BistKeyboard();

  BistSuite call({
    String? label,
    String? id,
    WidgetType? type,
    String? icon,
    String? route,
    String? inside,
    TextMatch? match,
    bool autofocus = false,
    String value = 'Test 123',
    List<BistAction>? leave,
    List<BistAction>? undo,
    String? name,
    Map<String, String> skip = const {},
    Map<String, List<BistAction>> steps = const {},
    bool tester = false,
    bool writes = false,
    List<BistAction>? pre,
  }) {
    final finder = _Finder(label: label, id: id, type: type, icon: icon, route: route, inside: inside, match: match), cases = _TestCase(finder);
    return _componentSuite('Keyboard', finder, _checklistKeyboard, name: name, skip: skip, steps: steps, tester: tester, writes: writes, pre: pre, {
      // First: they look at the page as it opens
      if (autofocus) 'IKB-0102': cases.IKB_0102() else ...{'IKB-0110': cases.IKB_0110(), 'IKB-0101': cases.IKB_0101()},
      'IKB-0401': cases.IKB_0401(),
      if (leave != null) 'IKB-0303': cases.IKB_0303(value: value, leave: leave, undo: undo),
    });
  }
}

// ==== From the catalog, written by tools/update_testcase.py: do not edit below ====

/// components/button.md
_Checklist _checklistButton(_TestCase c) => {
  'ITA-0101': null,
  'ITA-0102': c.ITA_0102,
  'ITA-0103': c.ITA_0103,
  'ITA-0104': c.ITA_0104,
  'ITA-0301': null,
  'ITA-0302': null,
  'UST-0405': c.UST_0405,
  'ITA-0201': null,
  'ITA-0202': c.ITA_0202,
  'ITA-0204': c.ITA_0204,
  'ITA-0401': c.ITA_0401,
  'ITA-0403': c.ITA_0403,
  'ISC-0701': c.ISC_0701,
  'IKB-0403': c.IKB_0403,
  'ISG-0203': c.ISG_0203,
  'UFB-0103': c.UFB_0103,
  'IDB-0301': null,
  'IRP-0101': c.IRP_0101,
  'IRP-0102': c.IRP_0102,
  'IRP-0103': c.IRP_0103,
  'IRP-0301': c.IRP_0301,
  'IRP-0107': c.IRP_0107,
  'UST-0106': c.UST_0106,
  'ITA-0502': c.ITA_0502,
  'UST-0201': c.UST_0201,
  'ITA-0501': null,
  'UST-0203': c.UST_0203,
  'DNL-0106': c.DNL_0106,
  'IFC-0403': c.IFC_0403,
  'UTX-0104': c.UTX_0104,
  'UTX-0203': null,
  'UIC-0502': c.UIC_0502,
  'UAC-0301': c.UAC_0301,
  'UST-0101': c.UST_0101,
  'UCO-0102': c.UCO_0102,
  'UAC-0401': null,
  'UAC-0402': c.UAC_0402,
  'UST-0501': c.UST_0501,
  'UST-0502': c.UST_0502,
  'UAC-0101': c.UAC_0101,
  'UAC-0102': c.UAC_0102,
  'UST-0204': c.UST_0204,
  'IFC-0102': c.IFC_0102,
  'IFC-0205': c.IFC_0205,
  'IHW-0302': c.IHW_0302,
  'UST-0103': c.UST_0103,
  'IPT-0302': c.IPT_0302,
  'IPT-0303': c.IPT_0303,
};

/// components/checkbox.md
_Checklist _checklistCheckbox(_TestCase c) => {
  'IIP-0601': null,
  'ITA-0102': c.ITA_0102,
  'ITA-0201': null,
  'ITA-0202': c.ITA_0202,
  'ITA-0303': null,
  'IRP-0401': c.IRP_0401,
  'UST-0405': c.UST_0405,
  'FIN-0201': c.FIN_0201,
  'FIN-0202': c.FIN_0202,
  'UST-0303': c.UST_0303,
  'UST-0403': c.UST_0403,
  'DCV-0203': c.DCV_0203,
  'DNL-0101': null,
  'UST-0101': c.UST_0101,
  'UST-0301': c.UST_0301,
  'UST-0201': c.UST_0201,
  'ITA-0501': null,
  'UST-0105': c.UST_0105,
  'UTX-0201': null,
  'UAC-0402': c.UAC_0402,
  'UST-0501': c.UST_0501,
  'UAC-0301': c.UAC_0301,
  'UAC-0101': c.UAC_0101,
  'UAC-0102': c.UAC_0102,
  'UAC-0103': c.UAC_0103,
  'UST-0204': c.UST_0204,
  'IFC-0102': c.IFC_0102,
  'IFC-0205': c.IFC_0205,
  'IHW-0302': c.IHW_0302,
  'UST-0103': c.UST_0103,
};

/// components/dialog.md
_Checklist _checklistDialog(_TestCase c) => {
  'UDG-0101': null,
  'UDG-0102': c.UDG_0102,
  'UDG-0104': c.UDG_0104,
  'IFC-0301': c.IFC_0301,
  'IKB-0501': c.IKB_0501,
  'PSM-0201': c.PSM_0201,
  'UDG-0201': null,
  'UDG-0202': c.UDG_0202,
  'UDG-0203': null,
  'UDG-0205': null,
  'UDG-0702': c.UDG_0702,
  'UDG-0706': c.UDG_0706,
  'UDG-0708': c.UDG_0708,
  'UDG-0709': c.UDG_0709,
  'IFC-0302': c.IFC_0302,
  'IFC-0303': c.IFC_0303,
  'RRP-0102': c.RRP_0102,
  'UDG-0302': c.UDG_0302,
  'UDG-0303': c.UDG_0303,
  'UDG-0301': c.UDG_0301,
  'UDG-0304': c.UDG_0304,
  'UDG-0204': c.UDG_0204,
  'IRP-0101': c.IRP_0101,
  'RER-0202': c.RER_0202,
  'UDG-0602': c.UDG_0602,
  'UDG-0601': c.UDG_0601,
  'UDG-0603': c.UDG_0603,
  'UDG-0604': c.UDG_0604,
  'UDG-0605': c.UDG_0605,
  'UCO-0201': c.UCO_0201,
  'UAC-0401': null,
  'UAC-0202': c.UAC_0202,
  'UAC-0205': c.UAC_0205,
  'IFC-0203': c.IFC_0203,
  'UAC-0601': c.UAC_0601,
};

/// components/icon.md
_Checklist _checklistIcon(_TestCase c) => {
  'UIC-0401': null,
  'UIC-0402': c.UIC_0402,
  'UIC-0403': c.UIC_0403,
  'ULY-0102': c.ULY_0102,
  'USZ-0204': c.USZ_0204,
  'UCO-0102': c.UCO_0102,
  'UIC-0501': c.UIC_0501,
  'UIC-0504': null,
  'UAC-0403': c.UAC_0403,
  'UIC-0503': c.UIC_0503,
  'UMN-0204': c.UMN_0204,
  'USZ-0302': c.USZ_0302,
  'CDP-0101': c.CDP_0101,
};

/// components/image.md
_Checklist _checklistImage(_TestCase c) => {
  'UIC-0101': c.UIC_0101,
  'UIC-0102': c.UIC_0102,
  'UIC-0103': c.UIC_0103,
  'UIC-0104': c.UIC_0104,
  'UIC-0105': c.UIC_0105,
  'USZ-0104': c.USZ_0104,
  'UIC-0201': c.UIC_0201,
  'ULD-0202': c.ULD_0202,
  'UIC-0205': c.UIC_0205,
  'UIC-0202': null,
  'UIC-0204': c.UIC_0204,
  'DCH-0104': c.DCH_0104,
  'DCH-0105': c.DCH_0105,
  'UIC-0301': c.UIC_0301,
  'UIC-0302': c.UIC_0302,
  'UIC-0303': c.UIC_0303,
  'UIC-0501': c.UIC_0501,
  'USZ-0304': c.USZ_0304,
  'UIC-0503': c.UIC_0503,
  'PLD-0201': c.PLD_0201,
  'PME-0102': c.PME_0102,
};

/// components/input.md
_Checklist _checklistInput(_TestCase c) => {
  'IFC-0101': null,
  'IIP-0101': null,
  'IIP-0102': c.IIP_0102,
  'IIP-0103': null,
  'IKB-1001': c.IKB_1001,
  'DUC-0201': c.DUC_0201,
  'PRS-0102': c.PRS_0102,
  'IIP-0201': null,
  'IIP-0202': c.IIP_0202,
  'IIP-0203': c.IIP_0203,
  'IIP-0204': c.IIP_0204,
  'DBV-0101': c.DBV_0101,
  'DBV-0103': c.DBV_0103,
  'DBV-0104': c.DBV_0104,
  'DBV-0105': c.DBV_0105,
  'DNL-0101': null,
  'DNL-0102': null,
  'DNL-0104': c.DNL_0104,
  'DVL-0101': c.DVL_0101,
  'DVL-0104': c.DVL_0104,
  'DVL-0202': null,
  'DVL-0204': c.DVL_0204,
  'DVL-0301': c.DVL_0301,
  'DVL-0302': c.DVL_0302,
  'DVL-0303': null,
  'DVL-0305': null,
  'UER-0102': c.UER_0102,
  'UER-0103': c.UER_0103,
  'ICP-0101': c.ICP_0101,
  'ICP-0104': c.ICP_0104,
  'ICP-0201': c.ICP_0201,
  'ICP-0203': c.ICP_0203,
  'ICP-0303': c.ICP_0303,
  'ICP-0306': c.ICP_0306,
  'IIP-0106': c.IIP_0106,
  'IFC-0503': c.IFC_0503,
  'RRS-0201': c.RRS_0201,
  'UST-0101': c.UST_0101,
  'UST-0105': c.UST_0105,
  'IIP-0802': null,
  'IIP-0804': c.IIP_0804,
  'UTX-0302': null,
  'IIP-0805': c.IIP_0805,
  'UAC-0402': c.UAC_0402,
  'UST-0501': c.UST_0501,
  'UAC-0301': c.UAC_0301,
  'UAC-0104': c.UAC_0104,
  'IFC-0102': c.IFC_0102,
  'IFC-0201': c.IFC_0201,
  'IFC-0202': c.IFC_0202,
  'IFC-0203': c.IFC_0203,
};

/// components/keyboard.md
_Checklist _checklistKeyboard(_TestCase c) => {
  'IKB-0101': null,
  'IKB-0102': null,
  'IKB-0103': c.IKB_0103,
  'IKB-0104': c.IKB_0104,
  'IKB-0107': c.IKB_0107,
  'IKB-0109': c.IKB_0109,
  'IKB-0110': null,
  'IKB-0201': c.IKB_0201,
  'IKB-0202': c.IKB_0202,
  'IKB-0203': c.IKB_0203,
  'IKB-0204': c.IKB_0204,
  'IKB-0205': c.IKB_0205,
  'IKB-0206': c.IKB_0206,
  'IKB-0208': c.IKB_0208,
  'IKB-0807': c.IKB_0807,
  'IKB-0808': c.IKB_0808,
  'IKB-0909': c.IKB_0909,
  'IKB-1201': c.IKB_1201,
  'IKB-1202': c.IKB_1202,
  'IKB-1203': c.IKB_1203,
  'IKB-1204': c.IKB_1204,
  'IKB-1205': c.IKB_1205,
  'IKB-1206': c.IKB_1206,
  'IKB-1207': c.IKB_1207,
  'IKB-1208': c.IKB_1208,
  'IKB-1209': c.IKB_1209,
  'IKB-0401': null,
  'IKB-0402': c.IKB_0402,
  'IKB-0403': c.IKB_0403,
  'IKB-0406': c.IKB_0406,
  'IKB-0407': c.IKB_0407,
  'IKB-0408': c.IKB_0408,
  'UER-0102': c.UER_0102,
  'UFB-0102': c.UFB_0102,
  'IKB-0601': c.IKB_0601,
  'IKB-0602': c.IKB_0602,
  'IKB-0610': c.IKB_0610,
  'IKB-0603': c.IKB_0603,
  'IKB-0604': c.IKB_0604,
  'IKB-0605': c.IKB_0605,
  'IKB-0606': c.IKB_0606,
  'IKB-0608': c.IKB_0608,
  'IKB-0609': c.IKB_0609,
  'IKB-0301': c.IKB_0301,
  'IKB-0302': c.IKB_0302,
  'IKB-0303': null,
  'IKB-0305': c.IKB_0305,
  'IKB-0307': c.IKB_0307,
  'IKB-0501': c.IKB_0501,
  'IKB-0508': c.IKB_0508,
  'IKB-0505': c.IKB_0505,
  'IKB-0910': c.IKB_0910,
  'IKB-0701': c.IKB_0701,
  'IKB-0702': c.IKB_0702,
  'IKB-0703': c.IKB_0703,
  'IKB-0704': c.IKB_0704,
  'IKB-0705': c.IKB_0705,
  'IKB-0706': c.IKB_0706,
  'IKB-0911': c.IKB_0911,
  'IKB-1101': c.IKB_1101,
  'IKB-1102': c.IKB_1102,
  'IKB-1103': c.IKB_1103,
  'IKB-1104': c.IKB_1104,
  'IKB-1105': c.IKB_1105,
  'IKB-1106': c.IKB_1106,
  'IKB-1107': c.IKB_1107,
  'IKB-1108': c.IKB_1108,
  'IKB-1109': c.IKB_1109,
  'IKB-1110': c.IKB_1110,
  'IKB-0801': c.IKB_0801,
  'IKB-0802': c.IKB_0802,
  'IKB-0803': c.IKB_0803,
  'IKB-0804': c.IKB_0804,
  'IKB-0805': c.IKB_0805,
  'IKB-0806': c.IKB_0806,
  'IKB-0809': c.IKB_0809,
  'IKB-1001': c.IKB_1001,
  'IKB-1002': c.IKB_1002,
  'IKB-1003': c.IKB_1003,
  'CSY-0205': c.CSY_0205,
  'IKB-1005': c.IKB_1005,
  'IKB-1006': c.IKB_1006,
  'IKB-0913': c.IKB_0913,
  'IKB-1007': c.IKB_1007,
  'CBR-0303': c.CBR_0303,
};

/// components/list.md
_Checklist _checklistList(_TestCase c) => {
  'FLS-0101': c.FLS_0101,
  'UEM-0101': c.UEM_0101,
  'UEM-0103': c.UEM_0103,
  'UEM-0301': c.UEM_0301,
  'FPG-0101': c.FPG_0101,
  'FPG-0102': c.FPG_0102,
  'FPG-0103': c.FPG_0103,
  'FPG-0104': c.FPG_0104,
  'DLG-0101': c.DLG_0101,
  'FLS-0102': c.FLS_0102,
  'FLS-0103': c.FLS_0103,
  'DDU-0204': c.DDU_0204,
  'DNL-0201': c.DNL_0201,
  'UTX-0201': null,
  'ULY-0102': c.ULY_0102,
  'ULD-0101': null,
  'UEM-0104': c.UEM_0104,
  'UER-0201': c.UER_0201,
  'RNW-0101': c.RNW_0101,
  'ULD-0501': null,
  'ISC-0503': c.ISC_0503,
  'ISC-0504': c.ISC_0504,
  'ULD-0204': c.ULD_0204,
  'DDU-0201': c.DDU_0201,
  'FPG-0105': c.FPG_0105,
  'FPG-0302': c.FPG_0302,
  'ISC-0501': null,
  'ISC-0502': c.ISC_0502,
  'DDU-0202': null,
  'ISC-0404': c.ISC_0404,
  'UST-0404': c.UST_0404,
  'ITA-0101': null,
  'ITA-0102': c.ITA_0102,
  'ITA-0303': null,
  'ITA-0403': c.ITA_0403,
  'ITA-0503': c.ITA_0503,
  'IRP-0102': c.IRP_0102,
  'ISC-0401': null,
  'UST-0402': c.UST_0402,
  'PSM-0101': c.PSM_0101,
  'PLD-0101': c.PLD_0101,
  'PLD-0202': c.PLD_0202,
  'PRS-0203': c.PRS_0203,
  'UIC-0304': c.UIC_0304,
  'ISC-0101': c.ISC_0101,
  'URE-0104': c.URE_0104,
  'UAC-0301': c.UAC_0301,
  'UST-0501': c.UST_0501,
  'UAC-0101': c.UAC_0101,
  'UAC-0201': c.UAC_0201,
};

/// components/progress.md
_Checklist _checklistProgress(_TestCase c) => {
  'ULD-0101': null,
  'ULD-0102': c.ULD_0102,
  'ULD-0103': c.ULD_0103,
  'ULY-0104': c.ULY_0104,
  'ULD-0501': null,
  'ULD-0402': c.ULD_0402,
  'ULD-0503': c.ULD_0503,
  'RER-0201': c.RER_0201,
  'RER-0202': c.RER_0202,
  'ULD-0401': c.ULD_0401,
  'ULD-0403': c.ULD_0403,
  'ITA-0502': c.ITA_0502,
  'RNW-0302': c.RNW_0302,
  'RNW-0402': c.RNW_0402,
  'UCO-0101': null,
  'UAC-0402': c.UAC_0402,
  'UCO-0201': c.UCO_0201,
  'UAN-0202': c.UAN_0202,
  'UAC-0601': c.UAC_0601,
  'ULD-0104': c.ULD_0104,
};

/// components/radio.md
_Checklist _checklistRadio(_TestCase c) => {
  'IIP-0602': null,
  'UST-0302': c.UST_0302,
  'ITA-0102': c.ITA_0102,
  'ITA-0201': null,
  'ITA-0202': c.ITA_0202,
  'ITA-0303': null,
  'UST-0405': c.UST_0405,
  'FIN-0201': c.FIN_0201,
  'UST-0303': c.UST_0303,
  'UST-0403': c.UST_0403,
  'DNL-0101': null,
  'DVL-0404': c.DVL_0404,
  'UST-0101': c.UST_0101,
  'UST-0301': c.UST_0301,
  'UST-0201': c.UST_0201,
  'ITA-0501': null,
  'UST-0105': c.UST_0105,
  'UTX-0201': null,
  'UAC-0402': c.UAC_0402,
  'UST-0501': c.UST_0501,
  'UAC-0301': c.UAC_0301,
  'UAC-0101': c.UAC_0101,
  'UAC-0102': c.UAC_0102,
  'UAC-0103': c.UAC_0103,
  'UAC-0201': c.UAC_0201,
  'UST-0204': c.UST_0204,
  'IFC-0102': c.IFC_0102,
  'IFC-0205': c.IFC_0205,
  'IHW-0302': c.IHW_0302,
  'IHW-0304': c.IHW_0304,
  'UST-0103': c.UST_0103,
};

/// components/scroll_view.md
_Checklist _checklistScrollView(_TestCase c) => {
  'ISC-0101': c.ISC_0101,
  'ISC-0102': null,
  'ISC-0701': c.ISC_0701,
  'ISC-0702': c.ISC_0702,
  'ISC-0703': c.ISC_0703,
  'ULY-0202': c.ULY_0202,
  'ULY-0302': c.ULY_0302,
  'ISC-0201': c.ISC_0201,
  'ISC-0202': c.ISC_0202,
  'ISC-0203': c.ISC_0203,
  'ISC-0204': c.ISC_0204,
  'ITA-0303': null,
  'PSM-0102': c.PSM_0102,
  'ISC-0301': c.ISC_0301,
  'ISC-0302': c.ISC_0302,
  'ISC-0304': c.ISC_0304,
  'ISC-0603': c.ISC_0603,
  'ISC-0401': null,
  'ISC-0405': c.ISC_0405,
  'ULY-0104': c.ULY_0104,
  'IKB-0401': null,
  'IKB-0402': c.IKB_0402,
  'IKB-0403': c.IKB_0403,
  'IPT-0101': c.IPT_0101,
  'IPT-0102': c.IPT_0102,
  'IPT-0105': c.IPT_0105,
  'ISC-0601': c.ISC_0601,
  'ISC-0602': c.ISC_0602,
  'UAC-0201': c.UAC_0201,
};

/// components/select.md
_Checklist _checklistSelect(_TestCase c) => {
  'ITA-0101': null,
  'IIP-0502': c.IIP_0502,
  'IRP-0403': c.IRP_0403,
  'UMN-0105': c.UMN_0105,
  'IKB-0205': c.IKB_0205,
  'IFC-0303': c.IFC_0303,
  'IIP-0501': null,
  'IIP-0506': c.IIP_0506,
  'IPT-0104': c.IPT_0104,
  'IIP-0503': c.IIP_0503,
  'DLG-0103': c.DLG_0103,
  'IIP-0505': c.IIP_0505,
  'UST-0302': c.UST_0302,
  'FIN-0201': c.FIN_0201,
  'DNL-0101': null,
  'DNL-0301': c.DNL_0301,
  'UST-0303': c.UST_0303,
  'UST-0101': c.UST_0101,
  'UTX-0201': null,
  'UST-0301': c.UST_0301,
  'IIP-0802': null,
  'UST-0105': c.UST_0105,
  'UMN-0103': c.UMN_0103,
  'UAC-0402': c.UAC_0402,
  'UST-0501': c.UST_0501,
  'UAC-0301': c.UAC_0301,
  'UAC-0101': c.UAC_0101,
  'UAC-0102': c.UAC_0102,
  'UAC-0103': c.UAC_0103,
  'UAC-0202': c.UAC_0202,
  'IFC-0102': c.IFC_0102,
  'IFC-0205': c.IFC_0205,
  'IHW-0302': c.IHW_0302,
  'IHW-0304': c.IHW_0304,
  'UST-0103': c.UST_0103,
};

/// components/slider.md
_Checklist _checklistSlider(_TestCase c) => {
  'IIP-0604': c.IIP_0604,
  'IIP-0605': null,
  'ITA-0201': null,
  'ISC-0304': c.ISC_0304,
  'ISW-0303': c.ISW_0303,
  'PRS-0103': c.PRS_0103,
  'FIN-0201': c.FIN_0201,
  'DBV-0201': c.DBV_0201,
  'DCV-0103': c.DCV_0103,
  'UST-0403': c.UST_0403,
  'UST-0101': c.UST_0101,
  'UST-0201': c.UST_0201,
  'ITA-0501': null,
  'UAC-0402': c.UAC_0402,
  'UST-0501': c.UST_0501,
  'UAC-0301': c.UAC_0301,
  'UAC-0502': c.UAC_0502,
  'UAC-0101': c.UAC_0101,
  'IIP-0606': c.IIP_0606,
  'IFC-0102': c.IFC_0102,
  'IHW-0304': c.IHW_0304,
  'UST-0103': c.UST_0103,
};

/// components/switch.md
_Checklist _checklistToggle(_TestCase c) => {
  'IIP-0601': null,
  'IIP-0603': c.IIP_0603,
  'ITA-0201': null,
  'ITA-0303': null,
  'IDB-0302': null,
  'IRP-0401': c.IRP_0401,
  'PRS-0103': c.PRS_0103,
  'FIN-0201': c.FIN_0201,
  'FIN-0202': c.FIN_0202,
  'UST-0401': c.UST_0401,
  'UST-0303': c.UST_0303,
  'UST-0404': c.UST_0404,
  'FST-0101': c.FST_0101,
  'FST-0105': c.FST_0105,
  'FST-0104': c.FST_0104,
  'FST-0201': c.FST_0201,
  'UST-0101': c.UST_0101,
  'UST-0301': c.UST_0301,
  'UST-0201': c.UST_0201,
  'ITA-0501': null,
  'UTX-0201': null,
  'UAC-0402': c.UAC_0402,
  'UST-0501': c.UST_0501,
  'UAC-0301': c.UAC_0301,
  'UAC-0101': c.UAC_0101,
  'UAC-0102': c.UAC_0102,
  'UAC-0103': c.UAC_0103,
  'IIP-0606': c.IIP_0606,
  'UST-0204': c.UST_0204,
  'IFC-0102': c.IFC_0102,
  'IFC-0205': c.IFC_0205,
  'IHW-0302': c.IHW_0302,
  'UST-0103': c.UST_0103,
};

/// components/text.md
_Checklist _checklistText(_TestCase c) => {
  'UTX-0101': null,
  'UTX-0102': c.UTX_0102,
  'UTX-0103': c.UTX_0103,
  'UTX-0105': null,
  'UTX-0201': null,
  'UTX-0202': c.UTX_0202,
  'UTX-0204': c.UTX_0204,
  'UTX-0205': c.UTX_0205,
  'USZ-0301': c.USZ_0301,
  'UTX-0301': c.UTX_0301,
  'UTY-0101': null,
  'UTY-0102': c.UTY_0102,
  'UTY-0103': c.UTY_0103,
  'UTY-0201': c.UTY_0201,
  'UTY-0202': c.UTY_0202,
  'UTY-0203': c.UTY_0203,
  'DUC-0101': c.DUC_0101,
  'DUC-0201': c.DUC_0201,
  'DUC-0202': c.DUC_0202,
  'SIV-0101': c.SIV_0101,
  'UTX-0401': c.UTX_0401,
  'UTX-0403': c.UTX_0403,
  'UTX-0501': c.UTX_0501,
  'UTX-0503': c.UTX_0503,
  'UCO-0101': null,
  'UCO-0201': c.UCO_0201,
  'UAC-0401': null,
  'UTY-0104': c.UTY_0104,
  'UAC-0301': c.UAC_0301,
  'UAC-0302': c.UAC_0302,
  'UAC-0304': c.UAC_0304,
  'UAC-0102': c.UAC_0102,
  'UAC-0201': c.UAC_0201,
  'UTY-0301': c.UTY_0301,
  'UTY-0302': c.UTY_0302,
  'UTY-0303': c.UTY_0303,
};
