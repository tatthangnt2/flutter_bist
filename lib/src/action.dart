part of 'unit.dart';

// Script actions: [BistAction] (one step of a script – its JSON and parameters), then the built-in commands. Each command
// is a subclass of [BistAction] (`<Command>BistAction`; Dart 3 super parameters forward the shared parameters to the
// `BistAction` constructor) and the command name is its constructor tear-off (`final tap = TapBistAction.new;`).

/// Which widget a command works on: it must match every property given.
///
/// ```dart
/// tap(BistFinder(label: 'SIGN IN', type: WidgetType.button));
/// input('demo', finder: BistFinder(id: 'login-user')); // without it: the focused input
/// ```
///
/// A `.bist` file writes the same steps shorter: `tap('SIGN IN', type: WidgetType.button)`, `input('demo', id: 'login-user')`.
class BistFinder {
  /// Visible text, input label / hint, tooltip or Semantics label (compared by [match])
  final String? label;

  /// See [BistAction.id]
  final String? id;

  /// See [BistAction.type]
  final WidgetType? type;

  /// See [BistAction.icon]
  final String? icon;

  /// See [BistAction.route]
  final String? route;

  /// See [BistAction.inside]
  final String? inside;

  /// See [BistAction.match]
  final TextMatch? match;

  const BistFinder({this.label, this.id, this.type, this.icon, this.route, this.inside, this.match});

  Map<String, Object?> get _json => _find(label, id, type, icon, route, inside, match);
}

/// One action (step) of a script: command [cmd] and its parameters, as in the JSON.
///
/// The built-in commands are the subclasses below (`<Command>BistAction`), created through [tap], [input], …
/// [BistAction.custom] builds an action from raw JSON without validation – for custom actions (the validator and the runner
/// only know the built-in commands for now).
class BistAction {
  /// Command name, e.g. `tap`, `input`, `expect`
  final String cmd;
  final Map<String, Object?> _json;

  /// Custom action [cmd] with parameters [json] (raw JSON of the step; a `cmd` key in it is ignored). Not validated.
  BistAction.custom(this.cmd, [Map<String, Object?> json = const {}])
    : _json = Map.unmodifiable({
        'cmd': cmd,
        for (final e in json.entries)
          if (e.key != 'cmd') e.key: e.value,
      });

  /// Action [cmd] of the built-in commands, used by the command classes ([TapBistAction], [InputBistAction], …) through
  /// Dart 3 super parameters (`TapBistAction(BistFinder finder, {super.timeout, …}) : super('tap', finder: finder)`). Command-specific parameters go in [args]
  /// (first in the JSON). Drops `null` and default `false`, validates and throws [ArgumentError] when invalid.
  BistAction(
    String cmd, {
    Map<String, Object?> args = const {},
    BistFinder? finder,
    bool? enabled,
    String? value,
    bool? focused,
    bool? obscured,
    int? maxLength,
    int? count,
    bool? checked,
    bool? selected,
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
    num? minGap,
    String? gapTo,
    bool? clipped,
    bool? ellipsis,
    bool? keyboard,
    bool? aboveKeyboard,
    int? timeout,
    String? note,
    bool shot = false,
    List<BistAction>? onError,
  }) : this.custom(
         cmd,
         _prepare(cmd, {
           ...args,
           for (final e in {
             ...?finder?._json,
             ..._state(enabled, value, focused, obscured, maxLength, count, checked, selected),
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
             'minGap': minGap,
             'gapTo': gapTo,
             'clipped': clipped,
             'ellipsis': ellipsis,
             'keyboard': keyboard,
             'aboveKeyboard': aboveKeyboard,
             ..._o(timeout, note, shot, onError),
           }.entries)
             if (e.value != null && !args.containsKey(e.key)) e.key: e.value,
         }),
       );

  static Map<String, Object?> _prepare(String cmd, Map<String, Object?> args) {
    final json = <String, Object?>{'cmd': cmd};
    args.forEach((k, v) {
      if (v == null || (v == false && k == 'shot') || (k == 'onError' && v is List && v.isEmpty)) return;
      json[k] = switch (v) {
        Enum() => v.name,
        List<BistAction>() => v.map((e) => e.toJson()).toList(),
        BistAction() => v.toJson(),
        _ => v,
      };
    });
    final errors = <String>[];
    _validateStep(json, cmd, false, null, errors);
    if (errors.isNotEmpty) throw ArgumentError(errors.join('\n'));
    return json;
  }

  /// Reads a step from JSON. Throws [FormatException] when it is invalid.
  factory BistAction.fromJson(Map<String, Object?> json) {
    final errors = <String>[];
    _validateStep(json, 'Step', false, null, errors);
    if (errors.isNotEmpty) throw FormatException(errors.join('\n'));
    return BistAction.custom(json['cmd'] as String, json);
  }

  /// Raw JSON value of parameter [key]
  Object? operator [](String key) => _json[key];

  // ==== Finding widgets (every finding command; the widget must match all of them) ====

  /// Visible text, input label / hint, tooltip or Semantics label (compared by [match])
  String? get label => _json['label'] as String?;

  /// `Key` of the widget (`ValueKey('login.submit')`)
  String? get id => _json['id'] as String?;

  /// Kind of widget (button, input, checkbox, …)
  WidgetType? get type => WidgetType.values.where((e) => e.name == _json['type']).firstOrNull;

  /// Icon of an icon-only button: Material icon name (`add`, `logout`, …) or image / SVG icon file name (`ic_save.svg` → `save`)
  String? get icon => _json['icon'] as String?;

  /// Only search in the screen with this route; alone in `expect` / `notExpect`: wait until that screen is (not) open
  String? get route => _json['route'] as String?;

  /// Only search inside the element with this Key (its subtree), or the closest block (card, list row, dialog) around this text
  String? get inside => _json['inside'] as String?;

  /// How [label] / [value] are compared (without [label]: how [id] is): exact (default), contains, regex
  TextMatch get match => TextMatch.values.where((e) => e.name == _json['match']).firstOrNull ?? TextMatch.exact;

  /// Has any widget-finding property (besides [route])
  bool get hasTarget => label != null || id != null || icon != null || type != null;

  // ==== Conditions of expect / notExpect ====

  /// The button / input is enabled (`enabled: true` given); see [enabledState] for `enabled: false`
  bool get enabled => _json['enabled'] == true;

  /// `true`: the button / input must be enabled, `false`: disabled, `null`: not checked
  bool? get enabledState => _json['enabled'] as bool?;

  /// `expect` / `notExpect`: current text of the input (after the app's formatters); `null` = not checked.
  /// For `input` / `inputDate` the value to type is [value].
  String? get fieldValue => cmd == 'expect' || cmd == 'notExpect' ? _json['value'] as String? : null;

  /// The input has focus
  bool? get focused => _json['focused'] as bool?;

  /// The input hides its characters (password)
  bool? get obscured => _json['obscured'] as bool?;

  /// Maximum length of the input
  int? get maxLength => (_json['maxLength'] as num?)?.toInt();

  /// Number of matching widgets
  int? get count => (_json['count'] as num?)?.toInt();

  /// Checkbox / switch / radio is checked
  bool? get checked => _json['checked'] as bool?;

  /// Tab / chip / list item is selected
  bool? get selected => _json['selected'] as bool?;

  // ==== Command parameters ====

  /// `input` / `inputDate`: text or date to enter (`expect`: see [fieldValue])
  String? get value => _json['value'] as String?;

  /// `inputDateRange`: first day (`dd/MM/yyyy`)
  String? get start => _json['start'] as String?;

  /// `inputDateRange`: last day (`dd/MM/yyyy`)
  String? get end => _json['end'] as String?;

  /// `pickFile`: https URL of the sample file
  String? get url => _json['url'] as String?;

  /// `swipe`: finger direction
  SwipeDirection? get direction => SwipeDirection.values.where((e) => e.name == _json['direction']).firstOrNull;

  /// `wait`: milliseconds to wait
  int? get ms => (_json['ms'] as num?)?.toInt();

  /// `perf`: `start` or `stop`
  String? get mode => _json['mode'] as String?;

  /// `perf` stop: frame budget in ms (default 16)
  num? get budgetMs => _json['budgetMs'] as num?;

  /// `perf` stop: fail when more than this % of the frames are slow
  num? get maxSlowPercent => _json['maxSlowPercent'] as num?;

  /// `perf` stop: fail when the 90th percentile of build or raster time is over this many ms
  num? get maxP90Ms => _json['maxP90Ms'] as num?;

  /// `runTest`: id of the node to run
  String? get script => _json['script'] as String?;

  /// `nav`: route to open; `getLog`: path in the log data (see [dataPath])
  String? get path => _json['path'] as String?;

  /// `getLog`: dotted path in the log data, e.g. `responseBody.data.userId`
  String? get dataPath => _json['path'] as String?;

  /// Variable name (`randInt`, `randText`, `getText`, `getLog`, `getEnv`, `ask`); `server`: server name; `pickFile`: file name
  String? get name => _json['name'] as String?;

  /// `getEnv`: environment key, e.g. `user.name`, `app.version`
  String? get key => _json['key'] as String?;

  /// `getLog` / `expectLog`: text contained in the log tag
  String? get tag => _json['tag'] as String?;

  /// `getLog` / `expectLog`: log level
  LogLevel? get level => LogLevel.values.where((e) => e.name == _json['level']).firstOrNull;

  /// `mockApi`: text contained in the request URL
  String? get api => _json['api'] as String?;

  /// `mockApi`: HTTP status of the fake response (default 200)
  int? get status => (_json['status'] as num?)?.toInt();

  /// `mockApi`: body of the fake response as JSON text (a JSON object / list in the step is encoded)
  String? get body => switch (_json['body']) {
    null => null,
    final String s => s,
    final Object o => jsonEncode(o),
  };

  /// `mockApi` / `offline`: stays after the run ends (next runs, next MCP `run_steps`) until `resetApi` or `offline` off
  bool get keep => _json['keep'] == true;

  /// `mockApi`: false = no fake response, the requests go to the real API
  bool get enable => _json['enable'] != false;

  /// `expectLog`: logs since `"case"` (start of the test), `"run"` (start of the run) or step number n of the test;
  /// `null` = since the previous step started
  Object? get since => _json['since'];

  /// `mockApi`: delay before the fake response (ms)
  int? get delay => (_json['delay'] as num?)?.toInt();

  /// `mockApi`: number of uses before the mock is removed (default: until the run ends)
  int? get times => (_json['times'] as num?)?.toInt();

  /// `mockApi`: only requests with this HTTP method
  String? get method => _json['method'] as String?;

  /// `offline`: true = no network, false = network back
  bool get on => _json['on'] != false;

  /// `loop`: first value of `{{i}}`
  int? get from => (_json['from'] as num?)?.toInt();

  /// `loop`: last value of `{{i}}`
  int? get to => (_json['to'] as num?)?.toInt();

  /// `randInt`: smallest number
  int? get min => (_json['min'] as num?)?.toInt();

  /// `randInt`: largest number; `loopWhile`: maximum iterations
  int? get max => (_json['max'] as num?)?.toInt();

  /// `randText`: shortest length (longest: [maxLength])
  int? get minLength => (_json['minLength'] as num?)?.toInt();

  /// `randText`: characters to pick from
  String? get chars => _json['chars'] as String?;

  /// `randInt` / `randText`: text containing `{value}`, e.g. `'Order {value}'`
  String? get format => _json['format'] as String?;

  /// `loop` / `loopWhile`: actions of one iteration; `if`: actions to run when the condition holds
  List<BistAction> get steps => _actions(_json['steps']);

  /// `if`: actions to run when the condition does not hold
  List<BistAction> get orElse => _actions(_json['else']);

  /// `loopWhile` (checked before each iteration), `if`: condition (`expect` / `notExpect` / `compare` / `and` / `or` / `not`); `not`: the condition it turns around
  BistAction? get condition => _json['condition'] is Map ? BistAction._fromMap(_json['condition'] as Map) : null;

  /// `compare`: left side of the comparison (text, number or bool)
  Object? get left => _json['left'];

  /// `compare`: operator, one of [kCompareOps]
  String? get op => _json['op'] as String?;

  /// `compare`: right side of the comparison (text, number or bool)
  Object? get right => _json['right'];

  /// `log` / `toast` / `confirm` / `ask`: message
  String? get message => _json['message'] as String?;

  /// `confirm`: text of the passing button (default "Yes")
  String? get yes => _json['yes'] as String?;

  /// `confirm`: text of the failing button (default "No")
  String? get no => _json['no'] as String?;

  /// `ask`: prefilled text
  String? get initial => _json['initial'] as String?;

  /// `ask`: hint text
  String? get hint => _json['hint'] as String?;

  // ==== Shared parameters ====

  /// `and` / `or`: the conditions it joins
  List<BistAction> get conditions => _actions(_json['conditions']);

  /// How long to wait for a widget / condition (ms, default 5000)
  int? get timeout => (_json['timeout'] as num?)?.toInt();

  /// Note shown in the results
  String? get note => _json['note'] as String?;

  /// Take a screenshot at this step (a failing step always does)
  bool get shot => _json['shot'] == true;

  /// Actions run when this step fails; if they all pass the script goes on (one level only)
  List<BistAction> get onError => _actions(_json['onError']);

  static BistAction _fromMap(Map m) => BistAction.custom(m['cmd'] as String, Map<String, Object?>.from(m));

  static List<BistAction> _actions(Object? list) => ((list as List?) ?? const []).map((e) => _fromMap(e as Map)).toList();

  /// JSON of the step (sent to the app)
  Map<String, Object?> toJson() => Map.of(_json);

  /// One readable line, e.g. `tap label "Send" type button`, `input = "abc" label "Username"`
  String describe() {
    final f = _fields[cmd]!;
    if (cmd == 'loop') return 'loop {{i}} = $from..$to (${steps.length} actions)';
    if (cmd == 'loopWhile') return 'loopWhile ${condition?.describe()} (${steps.length} actions, at most ${max ?? kLoopWhileMax} iterations)';
    if (cmd == 'if') return 'if ${condition?.describe()} (${steps.length} actions${orElse.isEmpty ? '' : ', else ${orElse.length}'})';
    if (cmd == 'compare') return '${jsonEncode(left)} $op ${jsonEncode(right)}';
    if (cmd == 'not') return '!(${condition?.describe()})';
    if (cmd == 'and' || cmd == 'or') {
      return conditions.map((c) => const ['and', 'or'].contains(c.cmd) ? '(${c.describe()})' : c.describe()).join(cmd == 'and' ? ' && ' : ' || ');
    }
    if (cmd == 'log' || cmd == 'toast' || cmd == 'confirm') return '$cmd "$message"';
    if (cmd == 'ask') return 'ask {{$name}} ← "$message"';
    if (cmd == 'getText')
      return 'getText {{$name}} ← ${[for (final k in kFindKeys)
        if (_json[k] != null) '$k "${_json[k]}"'].join(' ')}';
    if (cmd == 'getLog') return 'getLog {{$name}} ← log "$tag"${dataPath == null ? '' : ' $dataPath'}${level == null ? '' : ' (${level!.name})'}';
    if (cmd == 'getEnv') return 'getEnv {{$name}} ← $key${value == null ? '' : ' = "$value"'}';
    if (cmd == 'mockApi')
      return 'mockApi ${method ?? ''}${method == null ? '' : ' '}"$api" → ${status ?? 200}${delay == null ? '' : ' after ${delay}ms'}${times == null ? '' : ' ($times times)'}${keep ? ' (kept)' : ''}${enable ? '' : ' (off: real API)'}';
    if (cmd == 'offline') return '${on ? 'offline (no network)' : 'offline off (network back)'}${keep ? ' (kept)' : ''}';
    if (cmd == 'pickFile') return 'pickFile $url${name == null ? '' : ' → "$name"'}';
    if (cmd == 'randInt') return 'randInt {{$name}} = $min..$max${format == null ? '' : ' "$format"'}';
    if (cmd == 'randText') return 'randText {{$name}} length $minLength..${_json['maxLength']}${format == null ? '' : ' "$format"'}';
    return [
      cmd,
      for (final k in f.main) k == 'value' && cmd != 'expect' ? '= "${_json[k]}"' : '${_json[k]}',
      for (final k in [...kFindKeys, ...f.extra])
        if (_json[k] != null) _json[k] is String ? '$k "${_json[k]}"' : '$k ${_json[k]}',
    ].join(' ');
  }

  @override
  String toString() => jsonEncode(_json);
}

// ==== Tap, input ====

/// Taps the widget matching every property given
class TapBistAction extends BistAction {
  TapBistAction(BistFinder finder, {super.timeout, super.note, super.shot, super.onError}) : super('tap', finder: finder);
}

/// Command `tap` – see [TapBistAction].
final tap = TapBistAction.new;

/// Long press (700 ms)
class TapLongBistAction extends BistAction {
  TapLongBistAction(BistFinder finder, {super.timeout, super.note, super.shot, super.onError}) : super('tapLong', finder: finder);
}

/// Command `tapLong` – see [TapLongBistAction].
final tapLong = TapLongBistAction.new;

/// Double tap
class TapDoubleBistAction extends BistAction {
  TapDoubleBistAction(BistFinder finder, {super.timeout, super.note, super.shot, super.onError}) : super('tapDouble', finder: finder);
}

/// Command `tapDouble` – see [TapDoubleBistAction].
final tapDouble = TapDoubleBistAction.new;

/// Moves the mouse over the widget (web, desktop: tooltips, hover menus, hover colours)
class HoverBistAction extends BistAction {
  HoverBistAction(BistFinder finder, {super.timeout, super.note, super.shot, super.onError}) : super('hover', finder: finder);
}

/// Command `hover` – see [HoverBistAction].
final hover = HoverBistAction.new;

/// Puts a finger on the widget and keeps it there, until [touchUp]. With [touchMove] and [touchUp] a script does by hand
/// what [tap] does at once: press and slide away, press and hold. A finger still down when the test ends is taken away.
class TouchDownBistAction extends BistAction {
  TouchDownBistAction(BistFinder finder, {super.timeout, super.note, super.shot, super.onError}) : super('touchDown', finder: finder);
}

/// Command `touchDown` – see [TouchDownBistAction].
final touchDown = TouchDownBistAction.new;

/// Moves the finger of [touchDown]: with a finding property, off that widget (just outside it); with [dx] / [dy], by that
/// many logical pixels (negative: left / up).
class TouchMoveBistAction extends BistAction {
  TouchMoveBistAction({num? dx, num? dy, super.finder, super.timeout, super.note, super.shot, super.onError}) : super('touchMove', args: {'dx': dx, 'dy': dy});
}

/// Command `touchMove` – see [TouchMoveBistAction].
final touchMove = TouchMoveBistAction.new;

/// Lifts the finger of [touchDown]
class TouchUpBistAction extends BistAction {
  TouchUpBistAction({super.note, super.shot, super.onError}) : super('touchUp');
}

/// Command `touchUp` – see [TouchUpBistAction].
final touchUp = TouchUpBistAction.new;

/// Types [value] into an input (replaces the old text; `''` clears it). `label` is the input's label / hint, or the text right
/// above / before the input. Without any finding property it types into the focused input. Dropdowns: picks the item [value].
class InputBistAction extends BistAction {
  InputBistAction(String value, {super.finder, super.timeout, super.note, super.shot, super.onError}) : super('input', args: {'value': value});
}

/// Command `input` – see [InputBistAction].
final input = InputBistAction.new;

/// Picks a date in a date field ([value] as `dd/MM/yyyy`, or `{{date:+1}}`)
class InputDateBistAction extends BistAction {
  InputDateBistAction(String value, {super.finder, super.timeout, super.note, super.shot, super.onError}) : super('inputDate', args: {'value': value});
}

/// Command `inputDate` – see [InputDateBistAction].
final inputDate = InputDateBistAction.new;

/// Picks a date range ([start] to [end], `dd/MM/yyyy`) in a date range field
class InputDateRangeBistAction extends BistAction {
  InputDateRangeBistAction(String start, String end, {super.finder, super.timeout, super.note, super.shot, super.onError})
    : super('inputDateRange', args: {'start': start, 'end': end});
}

/// Command `inputDateRange` – see [InputDateRangeBistAction].
final inputDateRange = InputDateRangeBistAction.new;

/// Sample file for file / image pickers: downloads [url] (https, cached) when the step runs; the app's next file / image /
/// video picker returns this file instead of the OS picker (call several times → pick several files). [name]: file name the
/// app sees (default: last path segment). Put it before the step that taps the "choose file" button.
class PickFileBistAction extends BistAction {
  PickFileBistAction(String url, {String? name, super.note}) : super('pickFile', args: {'url': url, 'name': name});
}

/// Command `pickFile` – see [PickFileBistAction].
final pickFile = PickFileBistAction.new;

// ==== Checks ====

/// Waits until a widget matching every property is shown (scrolls to find it). Only `route` = waits until that screen is open.
/// Extra conditions: [enabled] button / input is enabled; for inputs: [value] current text (after the app's formatters),
/// [focused], [obscured] (password), [maxLength]; [count] number of matching widgets; [checked] checkbox / switch / radio;
/// [selected] tab / chip / list item. Error under an input: `expect(BistFinder(label: '<error text>'))`.
///
/// How it looks, to compare with the design (take the numbers from the design, not from the code): [color] of its text or
/// icon and [background] behind it, `#RRGGBB`; [contrast] at least this WCAG ratio (4.5 for text); [font] family,
/// [fontSize], [fontWeight] (100..900); [width], [height], [minWidth], [minHeight] in logical pixels (a button with the
/// margin that makes it easier to tap: `minHeight: 48`); [minGap] at least this far from the widget with the id [gapTo]
/// (one inside the other: the padding).
///
/// Long text and the keyboard: [clipped] `false`: no text in it is cut in the middle; [ellipsis] `false`: none is shortened
/// with "…"; [keyboard] the on-screen keyboard is open / closed; [aboveKeyboard] `true`: with the keyboard open, the whole
/// widget is above it. With [keyboard] or [aboveKeyboard] the page is checked as it is: no scrolling, no closing the keyboard.
class ExpectBistAction extends BistAction {
  ExpectBistAction(
    BistFinder finder, {
    super.enabled,
    super.value,
    super.focused,
    super.obscured,
    super.maxLength,
    super.count,
    super.checked,
    super.selected,
    super.color,
    super.background,
    super.contrast,
    super.font,
    super.fontSize,
    super.fontWeight,
    super.width,
    super.height,
    super.minWidth,
    super.minHeight,
    super.minGap,
    super.gapTo,
    super.clipped,
    super.ellipsis,
    super.keyboard,
    super.aboveKeyboard,
    super.timeout,
    super.note,
    super.shot,
    super.onError,
  }) : super('expect', finder: finder);
}

/// Command `expect` – see [ExpectBistAction].
final expect = ExpectBistAction.new;

/// Waits until the widget is gone (e.g. "Loading" disappears). Only `route` = waits until that screen is left.
/// With extra conditions ([value], [focused], …) it passes when the widget does **not** meet them.
class NotExpectBistAction extends BistAction {
  NotExpectBistAction(
    BistFinder finder, {
    super.enabled,
    super.value,
    super.focused,
    super.obscured,
    super.maxLength,
    super.count,
    super.checked,
    super.selected,
    super.color,
    super.background,
    super.contrast,
    super.font,
    super.fontSize,
    super.fontWeight,
    super.width,
    super.height,
    super.minWidth,
    super.minHeight,
    super.minGap,
    super.gapTo,
    super.clipped,
    super.ellipsis,
    super.keyboard,
    super.aboveKeyboard,
    super.timeout,
    super.note,
    super.shot,
    super.onError,
  }) : super('notExpect', finder: finder);
}

/// Command `notExpect` – see [NotExpectBistAction].
final notExpect = NotExpectBistAction.new;

// ==== Navigation, scrolling, waiting ====

/// Goes back (closes the top dialog / screen), like Android's Back button
class BackBistAction extends BistAction {
  BackBistAction({super.note, super.shot, super.onError}) : super('back');
}

/// Command `back` – see [BackBistAction].
final back = BackBistAction.new;

/// Swipes a finger in [direction]: `up` = see what's below, `down` = pull down (pull-to-refresh at the top of a list).
/// With finding properties it swipes inside the scrollable containing that widget, otherwise the largest scrollable.
class SwipeBistAction extends BistAction {
  SwipeBistAction(SwipeDirection direction, {super.finder, super.note, super.shot, super.onError}) : super('swipe', args: {'direction': direction});
}

/// Command `swipe` – see [SwipeBistAction].
final swipe = SwipeBistAction.new;

/// Waits exactly [ms] milliseconds – only when there is nothing to `expect` / `notExpect`
class WaitBistAction extends BistAction {
  WaitBistAction(int ms, {super.note, super.shot}) : super('wait', args: {'ms': ms});
}

/// Command `wait` – see [WaitBistAction].
final wait = WaitBistAction.new;

/// Sends the app to the background for [ms], then brings it back, as when the user presses Home and returns: the app gets the
/// same lifecycle states (`inactive`, `hidden`, `paused`, then back to `resumed`) and draws no frames in between. The system
/// does not suspend the app, so timers and sockets keep running: it does not replace a check on a device for those.
class BackgroundBistAction extends BistAction {
  BackgroundBistAction(int ms, {super.note, super.shot}) : super('toBackground', args: {'ms': ms});
}

/// Command `toBackground` – see [BackgroundBistAction].
final toBackground = BackgroundBistAction.new;

/// Frame timing of the steps in between: `perf('start')`, the steps (scroll, open a 3D scene…), then
/// `perf('stop', maxSlowPercent: 5, maxP90Ms: 16)`. Works in release builds (Flutter `FrameTiming`); the summary goes to the
/// step log, the `BIST|` line and `{{perf}}` (JSON). Numbers from a debug build or a simulator only compare before / after.
class PerfBistAction extends BistAction {
  PerfBistAction(String mode, {num? budgetMs, num? maxSlowPercent, num? maxP90Ms, super.note})
    : super('perf', args: {'mode': mode, 'budgetMs': ?budgetMs, 'maxSlowPercent': ?maxSlowPercent, 'maxP90Ms': ?maxP90Ms});
}

/// Command `perf` – see [PerfBistAction].
final perf = PerfBistAction.new;

/// Runs the script / node [script] (an id, e.g. login) then continues
class RunTestBistAction extends BistAction {
  RunTestBistAction(String script, {super.note, super.onError}) : super('runTest', args: {'script': script});
}

/// Command `runTest` – see [RunTestBistAction].
final runTest = RunTestBistAction.new;

// ==== For developers ====

/// Opens the screen with route [path] directly, like a deep link (good for preconditions)
class NavBistAction extends BistAction {
  NavBistAction(String path, {super.timeout, super.note, super.shot, super.onError}) : super('nav', args: {'path': path});
}

/// Command `nav` – see [NavBistAction].
final nav = NavBistAction.new;

/// Switches the app to server [name] (needs a `BistProvider` that supports servers)
class ServerBistAction extends BistAction {
  ServerBistAction(String name, {super.timeout, super.note, super.onError}) : super('server', args: {'name': name});
}

/// Command `server` – see [ServerBistAction].
final server = ServerBistAction.new;

/// Switches the app's language to [code] (`vi`, `en-US`) and waits until the screen is rebuilt in it (needs a
/// `BistProvider` with `switchLocale`). Not switched back by itself – a suite / case `locale` is.
class LocaleBistAction extends BistAction {
  LocaleBistAction(String code, {super.timeout, super.note, super.onError}) : super('locale', args: {'value': code});
}

/// Command `locale` – see [LocaleBistAction].
final locale = LocaleBistAction.new;

/// Turns the app's test toggle [id] on / off (`BistProvider.toggles`, declared by the app's developers). Not turned back
/// by itself.
class ToggleBistAction extends BistAction {
  ToggleBistAction(String id, bool on, {super.timeout, super.note, super.onError}) : super('toggle', args: {'id': id, 'on': on});
}

/// Command `toggle` – see [ToggleBistAction].
final toggle = ToggleBistAction.new;

/// Saves every element on screen (the lines of MCP `snapshot`: type, label, Key, state) as `snapshot_<phase>_<step>.txt`
/// in the test's result folder, next to its screenshots – for the tester to send with a bug report.
class SnapshotBistAction extends BistAction {
  SnapshotBistAction({super.note}) : super('snapshot');
}

/// Command `snapshot` – see [SnapshotBistAction].
final snapshot = SnapshotBistAction.new;

/// Waits for a new app log whose `tag` contains [tag], with [level] if given. New = since the previous step started, or
/// [since]: `'case'` (since the test started), `'run'` (since the run started) or a step number of the test (`3`: since
/// step 3 started) – when optional steps (a dialog that may show) sit between the action and the check.
class ExpectLogBistAction extends BistAction {
  ExpectLogBistAction(String tag, {LogLevel? level, Object? since, super.timeout, super.note, super.onError})
    : super('expectLog', args: {'tag': tag, 'level': level, 'since': since});
}

/// Command `expectLog` – see [ExpectLogBistAction].
final expectLog = ExpectLogBistAction.new;

// ==== Fake server (removed automatically when the run ends, unless keep) ====

/// Requests whose URL contains [api] (and [method], if given) get a fake response: status [status] (default 200), body
/// [body] (JSON text, or a Map / List encoded as JSON), after [delay] ms; removed after [times] uses (default: until the
/// run ends; [keep]: until `resetApi`, across runs). For error screens, empty data, slow network. Needs a `BistProvider`
/// that supports network mocking.
///
/// [enable] = false: does nothing, the requests go to the real API. For an API the server does not have yet: every test uses
/// the same function that returns the mock, and one value there turns it off when the API is ready.
class MockApiBistAction extends BistAction {
  MockApiBistAction(String api, {int? status, Object? body, int? delay, int? times, String? method, bool? keep, bool enable = true, super.note})
    : super(
        'mockApi',
        args: {
          'api': api,
          'status': status,
          'body': body,
          'delay': delay,
          'times': times,
          'method': method,
          'keep': keep == true ? true : null,
          'enable': enable ? null : false,
        },
      );
}

/// Command `mockApi` – see [MockApiBistAction].
final mockApi = MockApiBistAction.new;

/// Simulates no network ([on] = true) or network back (false): every request fails like when offline. Off again when the
/// run ends, unless [keep] (then until `offline(on: false)` or `resetApi`, across runs – e.g. several MCP `run_steps`).
class OfflineBistAction extends BistAction {
  OfflineBistAction({bool on = true, bool? keep, super.note}) : super('offline', args: {'on': on, 'keep': keep == true ? true : null});
}

/// Command `offline` – see [OfflineBistAction].
final offline = OfflineBistAction.new;

/// Removes every [mockApi] / [offline]
class ResetApiBistAction extends BistAction {
  ResetApiBistAction({super.note}) : super('resetApi');
}

/// Command `resetApi` – see [ResetApiBistAction].
final resetApi = ResetApiBistAction.new;

// ==== Loops, generated data ====

/// Runs [steps] with `{{i}}` = [from], [from]+1, … [to] (counts down if [from] > [to]); stops at a failing action.
/// Named `loop` because `for` is a Dart keyword.
class LoopBistAction extends BistAction {
  LoopBistAction(int from, int to, List<BistAction> steps, {super.note, super.onError}) : super('loop', args: {'from': from, 'to': to, 'steps': steps});
}

/// Command `loop` – see [LoopBistAction].
final loop = LoopBistAction.new;

/// Loop: checks [condition] (an `expect(...)` / `notExpect(...)` with a short `timeout`, a `compare(...)`, `and([...])`, `or([...])`, `not(...)`); true → runs [steps]; false → stops
/// (passed). Still true after [max] iterations → fails. Named `loopWhile` because `while` is a Dart keyword.
class LoopWhileBistAction extends BistAction {
  LoopWhileBistAction(BistAction condition, List<BistAction> steps, {int? max, super.note, super.onError})
    : super('loopWhile', args: {'condition': condition, 'steps': steps, 'max': max});
}

/// Command `loopWhile` – see [LoopWhileBistAction].
final loopWhile = LoopWhileBistAction.new;

/// Compares two values: [left], [right] are a text (with placeholders), a number or a bool; [op] is one of [kCompareOps].
/// `==` and `!=` compare two texts as they are, and as numbers when a side is a number (`3`, not `'3'`); the other operators
/// compare numbers. Used as the condition of [ifThen] and [loopWhile], or as a step of its own that fails when it is not true.
/// An [env] without a value counts as an empty text; any other placeholder without a value is an error.
class CompareBistAction extends BistAction {
  CompareBistAction(Object left, String op, Object right, {super.note, super.onError}) : super('compare', args: {'left': left, 'op': op, 'right': right});
}

/// Command `compare` – see [CompareBistAction].
final compare = CompareBistAction.new;

/// Holds when all of [conditions] do (`.bist`: `a && b`). They are checked in order and it stops at the first that does not.
/// Each is a `compare(...)`, `expect(...)`, `notExpect(...)`, `and([...])`, `or([...])` or `not(...)`.
class AndBistAction extends BistAction {
  AndBistAction(List<BistAction> conditions, {super.note, super.onError}) : super('and', args: {'conditions': conditions});
}

/// Command `and` – see [AndBistAction].
final and = AndBistAction.new;

/// Holds when one of [conditions] does (`.bist`: `a || b`). They are checked in order and it stops at the first that does.
class OrBistAction extends BistAction {
  OrBistAction(List<BistAction> conditions, {super.note, super.onError}) : super('or', args: {'conditions': conditions});
}

/// Command `or` – see [OrBistAction].
final or = OrBistAction.new;

/// Holds when [condition] does not (`.bist`: `!a`): `not(compare(env('isLogged'), '==', true))`.
class NotBistAction extends BistAction {
  NotBistAction(BistAction condition, {super.note, super.onError}) : super('not', args: {'condition': condition});
}

/// Command `not` – see [NotBistAction].
final not = NotBistAction.new;

/// Runs [steps] when [condition] (`compare(...)`, `expect(...)` / `notExpect(...)` with a short `timeout`, `and([...])`, `or([...])`, `not(...)`) holds, [orElse]
/// when it does not: `ifThen(compare(env('user.name'), '==', ''), [runTest('login')])`. Named `ifThen` because `if` is a
/// Dart keyword (`.bist`: `if (env('user.name') == '') { … } else { … }`, `switch`).
class IfBistAction extends BistAction {
  IfBistAction(BistAction condition, List<BistAction> steps, {List<BistAction>? orElse, super.note, super.onError})
    : super('if', args: {'condition': condition, 'steps': steps, 'else': orElse});
}

/// Command `if` – see [IfBistAction].
final ifThen = IfBistAction.new;

/// Random number in [min]..[max] saved to `{{name}}`. [format]: text with `{value}`, e.g. `'Order {value}'`
/// (don't write `$value` – Dart would replace it while writing).
class RandIntBistAction extends BistAction {
  RandIntBistAction(String name, int min, int max, {String? format, super.note})
    : super('randInt', args: {'name': name, 'min': min, 'max': max, 'format': format});
}

/// Command `randInt` – see [RandIntBistAction].
final randInt = RandIntBistAction.new;

/// Random text of [minLength]..[maxLength] characters from [chars] (default lowercase + digits) saved to `{{name}}`.
/// [format]: text with `{value}`, e.g. `'BIST-{value}'`.
class RandTextBistAction extends BistAction {
  RandTextBistAction(String name, int minLength, int maxLength, {String? chars, String? format, super.note})
    : super('randText', args: {'name': name, 'minLength': minLength, 'maxLength': maxLength, 'chars': chars, 'format': format});
}

/// Command `randText` – see [RandTextBistAction].
final randText = RandTextBistAction.new;

// ==== Read values into variables ====

/// Saves the text of the found widget to `{{name}}`: text on screen (`Text`), or the current text of an input.
/// E.g. `getText('fullName', BistFinder(label: 'Full name', type: WidgetType.input))`.
class GetTextBistAction extends BistAction {
  GetTextBistAction(String name, BistFinder finder, {super.timeout, super.note, super.onError}) : super('getText', finder: finder, args: {'name': name});
}

/// Command `getText` – see [GetTextBistAction].
final getText = GetTextBistAction.new;

/// Saves a value from the newest app log whose tag contains [tag] (with [level], if given) to `{{name}}`. [path]: dotted path
/// in the log data, numbers are list positions – e.g. for an API log `POST /api/login`:
/// `getLog('userId', 'login', path: 'responseBody.data.userId')`. Waits up to [timeout] if there is no log yet.
class GetLogBistAction extends BistAction {
  GetLogBistAction(String name, String tag, {String? path, LogLevel? level, super.timeout, super.note, super.onError})
    : super('getLog', args: {'name': name, 'tag': tag, 'path': path, 'level': level});
}

/// Command `getLog` – see [GetLogBistAction].
final getLog = GetLogBistAction.new;

/// Saves environment value [key] to `{{name}}` (or use `{{env:<key>}}` directly, see [env]). Built-in keys: `route`,
/// `locale`, `size` (`phone`, `tablet`, `desktop`, or that of the run), `app.version`, `server.name`; others come from the app (`Bist.values['<key>']`, `BistProvider.env`), e.g. `user.name`.
/// Secret-looking keys (token, password…) are refused.
class GetEnvBistAction extends BistAction {
  /// [value]: the step fails (→ [onError]) when the value differs, case-insensitive – e.g. log in only when not already
  /// logged in as that user: `getEnv('u', 'user.userName', value: tc('Admin', 'userName'), onError: [...])`
  GetEnvBistAction(String name, String key, {String? value, super.note, super.onError}) : super('getEnv', args: {'name': name, 'key': key, 'value': ?value});
}

/// Command `getEnv` – see [GetEnvBistAction].
final getEnv = GetEnvBistAction.new;

// ==== Print, notify, ask the tester ====

/// Writes [message] to the step log and the `BIST|` log (variables allowed, e.g. `log('userId = {{uid}}')`).
/// Named `log` because `print` is a built-in Dart function.
class LogBistAction extends BistAction {
  LogBistAction(String message, {super.note}) : super('log', args: {'message': message});
}

/// Command `log` – see [LogBistAction].
final log = LogBistAction.new;

/// Shows a short message on screen, doesn't wait
class ToastBistAction extends BistAction {
  ToastBistAction(String message, {super.note}) : super('toast', args: {'message': message});
}

/// Command `toast` – see [ToastBistAction].
final toast = ToastBistAction.new;

/// Dialog asking the tester [message] (e.g. "Is the button color right?"): [yes] (default "Yes") passes, [no] (default
/// "No") fails. No answer after [timeout] (default 5 minutes) fails – don't use it in unattended runs.
class ConfirmBistAction extends BistAction {
  ConfirmBistAction(String message, {String? yes, String? no, super.timeout, super.note, super.onError})
    : super('confirm', args: {'message': message, 'yes': yes, 'no': no});
}

/// Command `confirm` – see [ConfirmBistAction].
final confirm = ConfirmBistAction.new;

/// Dialog for the tester to type a value (e.g. an OTP sent to their phone), saved to `{{name}}`. [initial]: prefilled text,
/// [hint]: hint text. Cancel or no answer after [timeout] (default 5 minutes) fails.
class AskBistAction extends BistAction {
  AskBistAction(String name, String message, {String? initial, String? hint, super.timeout, super.note, super.onError})
    : super('ask', args: {'name': name, 'message': message, 'initial': initial, 'hint': hint});
}

/// Command `ask` – see [AskBistAction].
final ask = AskBistAction.new;
