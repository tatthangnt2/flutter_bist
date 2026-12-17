/// BIST script model – pure Dart (no Flutter import inside), exported by `package:flutter_bist/flutter_bist.dart`.
///
/// One script file = one [BistScript]: who / which app it is for (`appIds`, `publish`, dates), its `data` and `settings`,
/// units run once before / after the whole script (`pre` / `after`) and its tree of [units]: [BistSuite] (children are
/// independent) / [BistSequence] (children run in order) containing [BistCase]s (one test with a list of [BistAction]s)
/// or sub-groups. Every node is a [BistUnit] with an optional `id`, `data`, `pre` / `after` actions (preconditions /
/// cleanup), `writes`, `manual`, `locale`, `tags`. The in-app runner (`package:flutter_bist/flutter_bist.dart`) reads the
/// same JSON back with these classes ([BistScript.fromJson]; the old format – a root `BistSuite`, schema 4 – too).
///
/// **Finding widgets:** every command that finds a widget accepts the properties below; the widget must match **all** of
/// the properties given:
/// - `text`: text shown on screen (also input labels / hints, tooltips, Semantics labels) – exact match unless `match` says otherwise
/// - `id`: the widget `Key` (`ValueKey('login.submit')`); without `text`, `match: contains` / `regex` compares the Key
///   too (`lab-job-` / `^lab-job-\\d+$` for Keys that carry a data id)
/// - `type`: kind of widget [WidgetType] – `button`, `input`, `text`, `image`, `checkbox`, `radio`, `dropdown`
/// - `icon`: name of a Material icon, for icon-only buttons (`add`, `logout`, …)
/// - `route`: only look inside the screen with this route
/// - `inside`: only look inside the element with this Key, or the closest block (card, list row, dialog) around this text
///
/// ```dart
/// import 'package:flutter_bist/flutter_bist.dart';
///
/// List<BistAction> login(String user, String pass) => [
///   input(user, text: 'Username'),
///   input(pass, text: 'Password'),
///   tap(text: 'SIGN IN', type: WidgetType.button),
/// ];
///
/// final script = BistScript(id: 'login', name: 'Login', appIds: {'android:com.example.app': '1.2.0'}, units: [
///   BistCase(name: 'Missing fields', steps: [...login('', ''), expect(text: 'Please enter username and password.')]),
///   BistCase(id: 'login.admin', name: 'Admin', steps: [
///     ...login(tc('Admin', 'userName'), tc('Admin', 'password')),
///     notExpect(text: 'SIGN IN', timeout: 15000),
///   ]),
/// ]);
///
/// void main() => script.printJson();
/// ```
library;

import 'dart:convert';
import 'dart:math' as math;

part 'action.dart';
part 'script.dart';

/// Version of the BIST JSON format, written at the root of a script file: `"bist": "1.0"`. Not the version of this
/// library ([kBistVersion]), nor the one of BIST Editor. `<major>.<minor>`: a new minor only adds things, a new major
/// changes what is there. Read: every `1.x` (a newer minor with a warning); another major → "needs a newer flutter_bist".
/// Files from before this field are read too: `"schema": 5` ([kTestScriptSchema]) is the same format,
/// `"schema": 4` the old one ([kOldScriptSchema]).
const kBistFormat = '1.0';

/// `schema` of files written before [kBistFormat] (the same format as 1.0) – still read, never written
const kTestScriptSchema = 5;

/// Schema of the old format (root `BistSuite`), still read and converted ([BistScript.fromJson], `flutter_bist:migrate`)
const kOldScriptSchema = 4;

final _formatPattern = RegExp(r'^(\d+)\.(\d+)$');

/// (major, minor) of a format version like `1.0`; null when [v] is not one
(int, int)? _formatOf(Object? v) {
  final m = v is String ? _formatPattern.firstMatch(v) : null;
  return m == null ? null : (int.parse(m[1]!), int.parse(m[2]!));
}

final _ownFormat = _formatOf(kBistFormat)!;

/// The version of a script file made for a newer flutter_bist (`format 2.0`, `schema 6`), else null
String? _newerFormat(Map json) {
  if (json['bist'] != null) {
    final v = _formatOf(json['bist']);
    return v != null && v.$1 > _ownFormat.$1 ? 'format ${json['bist']}' : null;
  }
  final schema = json['schema'];
  return schema is int && schema > kTestScriptSchema ? 'schema $schema' : null;
}

/// What is wrong with the format version of a script file (root [BistScript]), null when this library reads it
String? _formatError(Map json) {
  final newer = _newerFormat(json);
  if (newer != null) return 'needs a newer flutter_bist: BIST $newer, this one reads ${_ownFormat.$1}.x';
  if (json['bist'] == null) return json['schema'] == kTestScriptSchema ? null : '"bist": "$kBistFormat" (the format version) is missing';
  return _formatOf(json['bist'])?.$1 == _ownFormat.$1 ? null : '"bist" must be the format version, e.g. "$kBistFormat"';
}

/// Kind of widget for the `type` property
/// Kind of widget for `type:` ([BistProvider.widgetOf] decides which widgets are which).
/// `checkbox` also covers switches.
enum WidgetType { button, input, text, image, checkbox, radio, dropdown }

/// How `text` (finding widgets; `id` when the step has no `text`) and `value` (checking inputs) are compared: exact
/// (default), contains, regular expression
enum TextMatch { exact, contains, regex }

/// HTTP methods for [mockApi]
const kHttpMethods = ['GET', 'POST', 'PUT', 'PATCH', 'DELETE'];

/// Log level for [expectLog] / [getLog]
enum LogLevel { debug, info, warn, error, damage, success }

/// Default maximum iterations of [loopWhile] (avoids endless loops)
const kLoopWhileMax = 20;

/// Finger direction of [swipe]
enum SwipeDirection { up, down, left, right }

/// Properties for finding a widget (shared by all finding commands)
const kFindKeys = ['text', 'id', 'type', 'icon', 'route', 'inside', 'match'];

const _opt = ['timeout', 'note', 'shot', 'onError'];

/// Extra conditions of `expect` / `notExpect` on the widget / input state.
/// `count`: number of matching widgets on screen; `checked`: checkbox / switch / radio; `selected`: tab / chip / selected item
const _fieldState = ['enabled', 'value', 'focused', 'obscured', 'maxLength', 'count', 'checked', 'selected'];

/// Reserved variable names (not allowed for `randInt` / `randText` / …)
const _reservedVars = ['now', 'date', 'tc', 'i', 'data', 'env'];

/// Required / optional fields of each command (besides [_opt]); `find`: the command finds a widget
const _fields = <String, ({List<String> main, List<String> extra, bool find})>{
  // tap, input
  'tap': (main: [], extra: [], find: true),
  'tapLong': (main: [], extra: [], find: true),
  'tapDouble': (main: [], extra: [], find: true),
  'hover': (main: [], extra: [], find: true),
  'input': (main: ['value'], extra: [], find: true),
  'inputDate': (main: ['value'], extra: [], find: true),
  'inputDateRange': (main: ['start', 'end'], extra: [], find: true),
  'pickFile': (main: ['url'], extra: ['name'], find: false),
  // checks
  'expect': (main: [], extra: _fieldState, find: true),
  'notExpect': (main: [], extra: _fieldState, find: true),
  // navigation, scrolling, waiting
  'back': (main: [], extra: [], find: false),
  'swipe': (main: ['direction'], extra: [], find: true),
  'wait': (main: ['ms'], extra: [], find: false),
  'perf': (main: ['mode'], extra: ['budgetMs', 'maxSlowPercent', 'maxP90Ms'], find: false),
  'runTest': (main: ['script'], extra: [], find: false),
  // loops, generated data
  'loop': (main: ['from', 'to', 'steps'], extra: [], find: false),
  'loopWhile': (main: ['condition', 'steps'], extra: ['max'], find: false),
  'randInt': (main: ['name', 'min', 'max'], extra: ['format'], find: false),
  'randText': (main: ['name', 'minLength', 'maxLength'], extra: ['chars', 'format'], find: false),
  // read values (screen, logs, environment) into variables
  'getText': (main: ['name'], extra: [], find: true),
  'getLog': (main: ['name', 'tag'], extra: ['path', 'level'], find: false),
  'getEnv': (main: ['name', 'key'], extra: ['value'], find: false),
  // print, notify, ask the tester
  'log': (main: ['message'], extra: [], find: false),
  'toast': (main: ['message'], extra: [], find: false),
  'confirm': (main: ['message'], extra: ['yes', 'no'], find: false),
  'ask': (main: ['name', 'message'], extra: ['initial', 'hint'], find: false),
  // for developers
  'nav': (main: ['path'], extra: [], find: false),
  'server': (main: ['name'], extra: [], find: false),
  'locale': (main: ['value'], extra: [], find: false),
  'toggle': (main: ['id', 'on'], extra: [], find: false),
  // save what is on screen (snapshot lines) next to the screenshots, for bug reports
  'snapshot': (main: [], extra: [], find: false),
  'expectLog': (main: ['tag'], extra: ['level', 'since'], find: false),
  // fake server (removed automatically when the run ends)
  'mockApi': (main: ['api'], extra: ['status', 'body', 'delay', 'times', 'method', 'keep'], find: false),
  'offline': (main: [], extra: ['on', 'keep'], find: false),
  'resetApi': (main: [], extra: [], find: false),
};

/// Commands of the current format
final List<String> kTestCommands = List.unmodifiable(_fields.keys);

/// Commands that find a widget (`text`, `id`, `type`…)
final List<String> kFindCommands = List.unmodifiable([
  for (final e in _fields.entries)
    if (e.value.find) e.key,
]);

/// Placeholders replaced at run time (in every string parameter):
/// - `{{tc:<group>.<field>}}` – test data provided by the app (test accounts), see [tc]
/// - `{{now}}` – start time of the run `HHmmss`, constant for the whole run (unique text to find data created by the run)
/// - `{{date}}`, `{{date:+1}}`, `{{date:-2}}` – today ± n days, `dd/MM/yyyy`
/// - `{{i}}` – current iteration of [loop]
/// - `{{env:<key>}}` – user / app / server info (see [getEnv]), used directly without a variable
/// - `{{data.<key>}}` – a value of `data` (script → suite → case, the nearest wins; the chosen `settings` win over all),
///   `{{data.user.name}}` reads inside an object, see [dataValue]
/// - `{{<name>}}` – variables created by [randInt] / [randText] / [getText] / [getLog] / [getEnv] / [ask]
final kTestValuePattern = RegExp(
  r'\{\{(tc:[^{}]+|env:[^{}]+|data\.[A-Za-z0-9_.\-]+|date(?::[+-](?:\d+|[A-Za-z_][A-Za-z0-9_]*))?(?:\|[dMy/.\- ]+)?|[A-Za-z_][A-Za-z0-9_]*)\}\}',
);

/// Secret-looking keys / paths – [getEnv], [getLog] and `{{env:...}}` refuse them (no tokens, passwords in results)
final kSecretPattern = RegExp(
  r'token|password|passwd|secret|crypto|apikey|api_key|private|cookie|authorization|header|credential|mat_?khau',
  caseSensitive: false,
);

/// Test data provided by the app (`BistProvider.testData`) – keeps passwords out of scripts.
/// E.g. `input(tc('Admin', 'password'), text: 'Password')`.
String tc(String group, String field) => '{{tc:$group.$field}}';

/// Environment info used directly in text, e.g. `expect(text: env('user.name'))` (see [getEnv])
String env(String key) => '{{env:$key}}';

/// A value of `data` used in text: `input(dataValue('customer'), id: 'name')` → `{{data.customer}}`. Never put
/// passwords or codes in `data` (the script is plain text): use [tc].
String dataValue(String key) => '{{data.$key}}';

/// Keys of `data` / ids of `settings`: letters, digits, `_`, `-` (a dot reads inside an object: `{{data.user.name}}`)
final kDataKeyPattern = RegExp(r'^[A-Za-z_][A-Za-z0-9_-]*$');

/// Language code of `locale`: `vi`, `en`, `en-US`, `zh-Hant-TW` (`_` is accepted for `-`)
final kLocalePattern = RegExp(r'^[A-Za-z]{2,3}([-_][A-Za-z0-9]{2,8})*$');

/// [a] and [b] name the same language: same language part, and the same region when both give one (`vi` = `vi-VN`,
/// `en-US` ≠ `en-GB`), case and `_` / `-` ignored
bool sameLocale(String a, String b) {
  List<String> parts(String s) => s.toLowerCase().replaceAll('_', '-').split('-');
  final x = parts(a), y = parts(b);
  if (x.first != y.first) return false;
  final n = math.min(x.length, y.length);
  for (var i = 1; i < n; i++) {
    if (x[i] != y[i]) return false;
  }
  return true;
}

/// Commands that find a widget by its text only (`text` / `inside` without `id`): their texts change with the language
/// (a text made only of placeholders / digits, e.g. `{{orderNo}}`, is data, not a translated label)
bool _findsByText(Map step) {
  final t = step['text'];
  return _fields[step['cmd']]?.find == true &&
      step['id'] == null &&
      t is String &&
      t.replaceAll(kTestValuePattern, '').contains(RegExp(r'[^\d\s\p{P}\p{S}]', unicode: true));
}

/// Warnings of a script file's JSON (not errors – the script still runs): steps that find a widget by text only in a
/// suite / case without `locale` – they fail on a device in another language. One line each:
/// `1 "Wrong code" step 2: finds by text but no locale is set – add id or locale` (number of the node, as in `validate`).
List<String> localeWarnings(Map json) {
  final w = <String>[];
  void actions(Object? list, String where, String label) {
    if (list is! List) return;
    for (var i = 0; i < list.length; i++) {
      final s = list[i];
      if (s is! Map) continue;
      final n = '$label${i + 1}';
      if (_findsByText(s)) w.add('$where step $n: finds by text but no locale is set – add id or locale');
      actions(s['onError'], where, '$n.e');
      actions(s['steps'], where, '$n.');
      if (s['condition'] is Map) actions([s['condition']], where, '$n.c');
    }
  }

  void visit(Map u, String p, bool hasLocale) {
    final has = hasLocale || u['locale'] is String;
    final where = [if (p.isNotEmpty) p, if (u['name'] is String) '"${u['name']}"'].join(' ');
    final script = u['type'] == 'script';
    if (!has && !script) {
      actions(u['pre'], where, 'pre');
      actions(u['after'], where, 'after');
      actions(u['steps'], where, '');
    }
    void children(String key, String Function(int i) number) {
      final list = u[key];
      if (list is! List) return;
      for (var i = 0; i < list.length; i++) {
        if (list[i] is Map) visit(list[i] as Map, number(i), has);
      }
    }

    if (script) {
      children('pre', (i) => 'pre${i + 1}');
      children('after', (i) => 'after${i + 1}');
    }
    children('units', (i) => p.isEmpty ? '${i + 1}' : '$p.${i + 1}');
  }

  visit(json, '', false);
  return w;
}

/// A node of the script tree: [BistCase], [BistSuite], [BistSequence] (and the root [BistScript])
abstract class BistUnit {
  final String name;

  /// For calling it again (`runTest(id)`) and running it alone (`--dart-define=BIST_RUN_IDS=<id>`); unique in the whole tree
  String? get id => _id;
  String? _id;

  /// A case that can't be automated (the reason): still shown in the tree, reported as "Needs a tester", not a failure
  final String? manual;

  /// Creates / changes data: only runs on non-production servers. Set on a suite, every child counts as writing.
  final bool writes;

  /// Language the steps are written for (`vi`, `en-US`): the app is switched to it before the first step (before the
  /// suite's `pre`) and back after the unit ([BistProvider.switchLocale]). Set on a suite, every child uses it. Steps that
  /// find by `text` only should have one: texts change with the language of the device.
  final String? locale;

  /// Labels: ids of the test cases this node covers in a case store (`DN-001`), or groups such as `smoke`. Run every
  /// test with a tag by `--dart-define=BIST_RUN_TAGS=smoke` ([Bist.findTagged]); written to `junit.xml`.
  final List<String> tags;

  /// Values the steps use as `{{data.<key>}}` (customer name, product, amount…): merged from the script down to this
  /// node, the nearest wins ([effectiveData]). Plain text in the script file – passwords and codes go through `tc()`.
  final Map<String, Object?> data;

  /// Preconditions (best written as "check first, act only if missing") and cleanup (runs even after a failure).
  /// On a [BistSuite]: before / after **each** child; on a [BistSequence]: once before / after the whole sequence.
  /// (On the root [BistScript] these are empty: its `pre` / `after` are units, [BistScript.preUnits].)
  final List<BistAction> pre, after;

  BistSuite? _parent;

  BistUnit._(
    this.name,
    this._id,
    this.manual,
    this.writes,
    List<BistAction>? pre,
    List<BistAction>? after,
    List<String>? tags,
    this.locale,
    Map<String, Object?>? data,
  ) : pre = List.unmodifiable(pre ?? const []),
      after = List.unmodifiable(after ?? const []),
      tags = List.unmodifiable(tags ?? const []),
      data = Map.unmodifiable(data ?? const {});

  BistSuite? get parent => _parent;

  /// From the root to this node
  List<BistUnit> get path => [...?_parent?.path, this];

  /// The script file this node belongs to (`null` for a tree not added as a [BistScript])
  BistScript? get script {
    final root = path.first;
    return root is BistScript ? root : null;
  }

  /// Number by position, e.g. `2.1.3` (the root has no number); units of the script's `pre` / `after`: `pre1`, `after2.1`
  String get number {
    final p = _parent;
    if (p == null) return '';
    final n = p is BistScript ? p._childNumber(this) : '${p.units.indexWhere((u) => identical(u, this)) + 1}';
    return p.number.isEmpty ? n : '${p.number}.$n';
  }

  /// [writes] of this node or a parent suite
  bool get isWrites => writes || (_parent?.isWrites ?? false);

  /// [locale] of this node or the nearest parent that has one
  String? get effectiveLocale => locale ?? _parent?.effectiveLocale;

  /// [tags] of this node and every parent
  Set<String> get allTags => {...?_parent?.allTags, ...tags};

  /// [data] of the script, its suites and this node merged (`{...parent, ...child}`: the nearest wins). The runner adds
  /// the chosen `settings` of the script on top.
  Map<String, Object?> get effectiveData => {...?_parent?.effectiveData, ...data};

  /// Node with [id] in this subtree (including itself)
  BistUnit? findId(String id);

  /// Node with number [number] in this subtree (including itself)
  BistUnit? findNumber(String number);

  String get _type;

  Map<String, Object?> toJson() => {
    'type': _type,
    if (id != null) 'id': id,
    'name': name,
    if (manual != null) 'manual': manual,
    if (writes) 'writes': true,
    if (locale != null) 'locale': locale,
    if (tags.isNotEmpty) 'tags': tags,
    if (data.isNotEmpty) 'data': data,
    if (pre.isNotEmpty) 'pre': pre.map((e) => e.toJson()).toList(),
    if (after.isNotEmpty) 'after': after.map((e) => e.toJson()).toList(),
  };

  /// Reads a node (already checked by [BistScript.validate]); `minVersion` / `maxVersion` of the old format are ignored
  static BistUnit _fromValidJson(Map json) {
    List<BistAction>? actions(String k) => json[k] == null ? null : BistAction._actions(json[k]);
    final type = json['type'];
    final name = json['name'] as String, id = json['id'] as String?;
    final manual = json['manual'] as String?, writes = json['writes'] == true;
    final tags = (json['tags'] as List?)?.cast<String>();
    final locale = json['locale'] as String?;
    final data = json['data'] == null ? null : Map<String, Object?>.from(json['data'] as Map);
    if (type == 'case') {
      return BistCase(
        name: name,
        id: id,
        manual: manual,
        writes: writes,
        tags: tags,
        locale: locale,
        data: data,
        pre: actions('pre'),
        after: actions('after'),
        steps: actions('steps') ?? const [],
      );
    }
    final units = (json['units'] as List).map((e) => _fromValidJson(e as Map)).toList();
    return type == 'sequence'
        ? BistSequence(
            name: name,
            id: id,
            manual: manual,
            writes: writes,
            tags: tags,
            locale: locale,
            data: data,
            pre: actions('pre'),
            after: actions('after'),
            units: units,
          )
        : BistSuite(
            name: name,
            id: id,
            manual: manual,
            writes: writes,
            tags: tags,
            locale: locale,
            data: data,
            pre: actions('pre'),
            after: actions('after'),
            units: units,
          );
  }

  @override
  String toString() => '$runtimeType(${number.isEmpty ? '' : '$number '}$name)';
}

/// One test: the actions [steps]
class BistCase extends BistUnit {
  final List<BistAction> steps;

  /// A tester has to do something: the test is [manual], or one of its actions (or the `pre` / `after` of its groups)
  /// is `confirm` / `ask`
  bool get needsTester {
    if (manual != null || path.any((c) => c.manual != null)) return true;
    bool has(List<BistAction> list) => list.any((a) => a.cmd == 'confirm' || a.cmd == 'ask' || has(a.steps));
    return has(steps) || path.any((c) => has(c.pre) || has(c.after));
  }

  BistCase({
    required String name,
    String? id,
    String? manual,
    bool writes = false,
    List<String>? tags,
    String? locale,
    Map<String, Object?>? data,
    List<BistAction>? pre,
    List<BistAction>? after,
    List<BistAction> steps = const [],
  }) : steps = List.unmodifiable(steps),
       super._(name, id, manual, writes, pre, after, tags, locale, data);

  @override
  String get _type => 'case';

  @override
  BistUnit? findId(String id) => this.id == id ? this : null;

  @override
  BistUnit? findNumber(String number) => this.number == number ? this : null;

  @override
  Map<String, Object?> toJson() => {...super.toJson(), 'steps': steps.map((e) => e.toJson()).toList()};
}

/// Suite: children [units] are independent – a failing child doesn't block the others; the suite's [pre] / [after] run
/// before / after **each** child. The root of a script file is a [BistScript] (a plain `BistSuite` root is the old
/// format: [Bist.add] and [BistScript.fromJson] turn it into a script).
class BistSuite extends BistUnit {
  final List<BistUnit> units;

  BistSuite({
    required String name,
    String? id,
    String? manual,
    bool writes = false,
    List<String>? tags,
    String? locale,
    Map<String, Object?>? data,
    List<BistAction>? pre,
    List<BistAction>? after,
    required List<BistUnit> units,
  }) : units = List.unmodifiable(units),
       super._(name, id, manual, writes, pre, after, tags, locale, data) {
    for (final c in units) {
      c._parent = this;
    }
  }

  @override
  String get _type => 'suite';

  /// Every child: [units] (a [BistScript] also has its `pre` units first and `after` units last)
  List<BistUnit> get allUnits => units;

  /// Every [BistCase] in [units], in order (not those of a script's `pre` / `after`)
  List<BistCase> get cases => [
    for (final c in units) ...(c is BistSuite ? c.cases : [c as BistCase]),
  ];

  @override
  BistUnit? findId(String id) {
    if (this.id == id) return this;
    for (final c in allUnits) {
      final rs = c.findId(id);
      if (rs != null) return rs;
    }
    return null;
  }

  @override
  BistUnit? findNumber(String number) {
    if (this.number == number) return this;
    for (final c in allUnits) {
      final rs = c.findNumber(number);
      if (rs != null) return rs;
    }
    return null;
  }

  @override
  Map<String, Object?> toJson() => {...super.toJson(), 'units': units.map((e) => e.toJson()).toList()};

  /// JSON of the script file (root, with `bist`): this suite as the root of a script ([migrateScriptJson])
  Map<String, Object?> toRootJson() => migrateScriptJson({'schema': kOldScriptSchema, ...toJson()});

  String encode() => const JsonEncoder.withIndent('  ').convert(toRootJson());

  /// Prints the JSON – `void main() => script.printJson();`. Throws instead of printing when the script is invalid.
  void printJson() {
    final json = toRootJson();
    final errors = BistScript.validate(json);
    if (errors.isNotEmpty) throw ArgumentError('$name:\n${errors.join('\n')}');
    // ignore: avoid_print
    print(const JsonEncoder.withIndent('  ').convert(json));
  }

  /// Reads a script file's JSON (new or old format) – same as [BistScript.fromJson]
  factory BistSuite.fromJson(Map<String, Object?> json) = BistScript.fromJson;

  factory BistSuite.decode(String source) = BistScript.decode;

  /// Ids called with `runTest` in the whole tree
  Set<String> get runTests {
    final rs = <String>{};
    void actions(List<BistAction> list) {
      for (final a in list) {
        if (a.cmd == 'runTest') rs.add(a.script!);
        actions([...a.onError, ...a.steps]);
      }
    }

    void visit(BistUnit c) {
      actions(c.pre);
      actions(c.after);
      if (c is BistCase) actions(c.steps);
      if (c is BistSuite) c.allUnits.forEach(visit);
    }

    visit(this);
    return rs;
  }

  /// Every id in the tree
  Set<String> get ids {
    final rs = <String>{};
    void visit(BistUnit c) {
      if (c.id != null) rs.add(c.id!);
      if (c is BistSuite) c.allUnits.forEach(visit);
    }

    visit(this);
    return rs;
  }

  /// Checks a script file's JSON – same as [BistScript.validate]
  static List<String> validate(Map<String, Object?> json, {String? fileName}) => BistScript.validate(json, fileName: fileName);
}

/// Group that runs **in order**: a child relies on the previous ones (same `{{now}}`); after a failure the remaining
/// children are skipped. Running one child alone runs the children before it first. [pre] / [after] run once.
class BistSequence extends BistSuite {
  BistSequence({required super.name, super.id, super.manual, super.writes, super.tags, super.locale, super.data, super.pre, super.after, required super.units});

  @override
  String get _type => 'sequence';
}

void _validateData(Object? data, String where, List<String> e) {
  if (data == null) return;
  if (data is! Map) {
    e.add('$where: data must be an object, e.g. {"customer": "BIST shop"}');
    return;
  }
  for (final k in data.keys) {
    if (k is! String || !kDataKeyPattern.hasMatch(k)) e.add('$where: data key "$k" may only contain letters, digits, _ and -');
  }
}

/// [old]: the old format (schema 4) – `minVersion` / `maxVersion` are allowed there (ignored, a warning)
void _validateCase(Object? raw, String p, Set<String> ids, List<String> e, {bool root = false, bool old = false}) {
  if (raw is! Map) {
    e.add('$p: must be a BistCase / BistSuite / BistSequence');
    return;
  }
  final type = raw['type'];
  final name = raw['name'];
  final where = name is String ? '$p "$name"' : p;
  if (!const ['case', 'suite', 'sequence'].contains(type)) e.add('$where: type must be case | suite | sequence');
  if (name is! String || name.trim().isEmpty) e.add('$where: name is required');
  final id = raw['id'];
  if (id != null) {
    if (id is! String || !RegExp(r'^[A-Za-z0-9._-]+$').hasMatch(id)) e.add('$where: id may only contain letters, digits, . _ -');
    if (!ids.add('$id')) e.add('$where: id "$id" is duplicated');
  } else if (root) {
    e.add('$where: the root needs an id (same as the file name)');
  }
  _validateCommon(raw, where, e);
  if (!old) {
    for (final k in const ['minVersion', 'maxVersion']) {
      if (raw[k] != null) e.add('$where: $k was removed – put the app version in the script appIds, a condition in a pre unit');
    }
  }
  final allowed = {
    'type',
    'id',
    'name',
    if (old) ...['minVersion', 'maxVersion'],
    'manual',
    'writes',
    'locale',
    'tags',
    'data',
    'pre',
    'after',
    if (root) 'schema',
    if (type == 'case') 'steps' else 'units',
  };
  for (final k in raw.keys) {
    if (!allowed.contains(k) && !(k == 'minVersion' || k == 'maxVersion')) e.add('$where: unknown field "$k"');
  }
  void actions(String k, {bool required = false}) {
    final list = raw[k];
    if (list == null) {
      if (required && raw['manual'] == null) e.add('$where: $k needs at least 1 action');
      return;
    }
    if (list is! List) {
      e.add('$where: $k must be a list of actions');
      return;
    }
    if (required && list.isEmpty && raw['manual'] == null) e.add('$where: $k needs at least 1 action');
    for (var i = 0; i < list.length; i++) {
      _validateStep(list[i], '$where $k[${i + 1}]', false, null, e);
    }
  }

  actions('pre');
  actions('after');
  if (type == 'case') {
    actions('steps', required: true);
  } else if (type == 'suite' || type == 'sequence') {
    final units = raw['units'];
    if (units is! List || units.isEmpty) {
      e.add('$where: units needs at least 1 item');
    } else {
      for (var i = 0; i < units.length; i++) {
        _validateCase(units[i], '$p.${i + 1}'.replaceFirst('Root.', ''), ids, e, old: old);
      }
    }
  }
}

/// Fields every node has (the root script too): manual, writes, locale, tags, data
void _validateCommon(Map raw, String where, List<String> e) {
  if (raw['manual'] != null && raw['manual'] is! String) e.add('$where: manual must be a string (the reason)');
  if (raw['writes'] != null && raw['writes'] is! bool) e.add('$where: writes must be true | false');
  final locale = raw['locale'];
  if (locale != null && (locale is! String || !kLocalePattern.hasMatch(locale))) e.add('$where: locale must be a language code like vi, en or en-US');
  final tags = raw['tags'];
  if (tags != null && (tags is! List || tags.any((t) => t is! String || !RegExp(r'^[^\s,]+$').hasMatch(t)))) {
    e.add('$where: tags must be a list of words without spaces or commas');
  }
  _validateData(raw['data'], where, e);
}

void _validateStep(Object? raw, String p, bool nested, String? scriptId, List<String> e) {
  if (raw is! Map || !_fields.containsKey(raw['cmd'])) {
    final c = raw is Map ? raw['cmd'] : null;
    if (raw is Map && c == null) {
      e.add('$p: no "cmd" (the command, e.g. {"cmd":"tap","text":"Save"}); keys given: ${raw.keys.join(', ')}');
    } else {
      final hint = c is String ? (_cmdAliases[c.toLowerCase()] ?? _suggest(c, kTestCommands)) : null;
      e.add('$p: unknown command${c is String ? ' "$c"' : ''}${hint == null ? '' : ' – did you mean "$hint"?'} – available: ${kTestCommands.join(', ')}');
    }
    return;
  }
  final st = Map<String, Object?>.from(raw);
  final cmd = st['cmd'] as String;
  final f = _fields[cmd]!;
  final allowed = [...f.main, ...f.extra, if (f.find) ...kFindKeys, ..._opt];
  for (final k in st.keys) {
    if (k == 'cmd' || allowed.contains(k)) continue;
    final hint = _paramAliases[cmd]?[k] ?? _paramAliases['*']![k] ?? _suggest(k, allowed);
    e.add('$p: $cmd has no parameter "$k"${hint != null && allowed.contains(hint) ? ' – did you mean "$hint"?' : ''} (allowed: ${allowed.join(', ')})');
  }
  for (final k in f.main) {
    if (st[k] == null) e.add('$p: $cmd is missing "$k"${_missingHints['$cmd.$k'] ?? ''}');
  }
  for (final k in const [
    'text',
    'id',
    'icon',
    'route',
    'inside',
    'note',
    'value',
    'script',
    'path',
    'name',
    'tag',
    'start',
    'end',
    'chars',
    'format',
    'url',
    'key',
    'message',
    'yes',
    'no',
    'initial',
    'hint',
    'api',
  ]) {
    final v = st[k];
    if (v != null && v is! String) e.add('$p: $k must be a string');
    if (v is String && v.isEmpty && k != 'value') e.add('$p: $k must not be empty');
  }
  final hasTarget = ['text', 'id', 'icon', 'type'].any((k) => st[k] != null);
  if (const ['tap', 'tapLong', 'tapDouble', 'hover'].contains(cmd) && !hasTarget) e.add('$p: $cmd needs at least one of text, id, icon, type');
  if ((cmd == 'expect' || cmd == 'notExpect') && !hasTarget && st['route'] == null) e.add('$p: $cmd needs at least one of ${kFindKeys.join(', ')}');
  for (final k in _fieldState) {
    if (cmd.endsWith('xpect') && st[k] != null && !hasTarget) e.add('$p: $k needs a widget to check (text, id, icon, type)');
  }
  for (final k in const ['focused', 'obscured', 'enabled', 'shot', 'checked', 'selected', 'on']) {
    if (st[k] != null && st[k] is! bool) e.add('$p: $k must be true | false');
  }
  if (st['match'] != null) {
    if (!TextMatch.values.any((m) => m.name == st['match'])) e.add('$p: match must be ${TextMatch.values.map((m) => m.name).join(' | ')}');
    if (st['text'] == null && st['value'] == null && st['route'] == null && st['id'] == null) e.add('$p: match needs text, id, value or route');
    if (st['match'] == 'regex') {
      for (final k in ['text', 'value', 'route', if (st['text'] == null) 'id']) {
        final v = st[k];
        if (v is String && !v.contains('{{')) {
          try {
            RegExp(v);
          } on FormatException {
            e.add('$p: $k is not a valid regex');
          }
        }
      }
    }
  }
  if (st['count'] != null && (st['count'] is! int || (st['count'] as int) < 0)) e.add('$p: count must be an integer ≥ 0');
  if (cmd == 'mockApi') {
    if (st['status'] != null && (st['status'] is! int || (st['status'] as int) < 100 || (st['status'] as int) > 599)) e.add('$p: status must be 100..599');
    if (st['delay'] != null && (st['delay'] is! int || (st['delay'] as int) < 0)) e.add('$p: delay must be a number of ms ≥ 0');
    if (st['times'] != null && (st['times'] is! int || (st['times'] as int) < 1)) e.add('$p: times must be ≥ 1');
    if (st['method'] != null && !kHttpMethods.contains(st['method'])) e.add('$p: method must be ${kHttpMethods.join(' | ')}');
    final body = st['body'];
    if (body != null && body is! String && body is! Map && body is! List)
      e.add('$p: body must be JSON text, a JSON object or a list (got ${body.runtimeType})');
  }
  if (st['keep'] != null && st['keep'] is! bool) e.add('$p: keep must be true | false');
  final since = st['since'];
  if (since != null && !(since == 'case' || since == 'run' || (since is int && since >= 1))) {
    e.add('$p: since must be "case", "run" or a step number ≥ 1');
  }
  for (final k in const ['from', 'to', 'min', 'max', 'minLength', 'maxLength']) {
    if (st[k] != null && st[k] is! int) e.add('$p: $k must be an integer');
  }
  final mx = st['maxLength'], mn = st['minLength'];
  if (mx is int && mx < 0 || mn is int && (mn < 0 || (mx is int && mn > mx))) e.add('$p: minLength ≤ maxLength, ≥ 0');
  if (cmd == 'randInt' && st['min'] is int && st['max'] is int && (st['min'] as int) > (st['max'] as int)) e.add('$p: min ≤ max');
  if (cmd == 'loopWhile' && st['max'] is int && (st['max'] as int) < 1) e.add('$p: max ≥ 1');
  if (cmd == 'loop' && st['from'] is int && st['to'] is int && ((st['to'] as int) - (st['from'] as int)).abs() > 200)
    e.add('$p: loop allows at most 200 iterations');
  for (final k in const ['key', 'path']) {
    if ((cmd == 'getEnv' || cmd == 'getLog') && st[k] is String && kSecretPattern.hasMatch(st[k] as String))
      e.add('$p: secret values are not allowed ($k "${st[k]}")');
  }
  if (const ['randInt', 'randText', 'getText', 'getLog', 'getEnv', 'ask'].contains(cmd)) {
    final n = st['name'];
    if (n is String && (!RegExp(r'^[A-Za-z_][A-Za-z0-9_]*$').hasMatch(n) || _reservedVars.contains(n))) {
      e.add('$p: variable name "$n" may only contain letters, digits, _ and must not be ${_reservedVars.join(', ')}');
    }
  }
  if (cmd == 'locale' && st['value'] is String && !kLocalePattern.hasMatch(st['value'] as String) && !(st['value'] as String).contains('{{')) {
    e.add('$p: locale value must be a language code like vi, en or en-US');
  }
  if (cmd == 'pickFile' && st['url'] is String && !RegExp(r'^(https://|\{\{)').hasMatch(st['url'] as String)) e.add('$p: url must start with https://');
  if (st['type'] != null && !WidgetType.values.any((t) => t.name == st['type'])) e.add('$p: type must be ${WidgetType.values.map((t) => t.name).join(' | ')}');
  if (st['direction'] != null && !SwipeDirection.values.any((t) => t.name == st['direction'])) {
    e.add('$p: swipe direction must be ${SwipeDirection.values.map((t) => t.name).join(' | ')}');
  }
  if (st['level'] != null && !LogLevel.values.any((t) => t.name == st['level'])) e.add('$p: level must be ${LogLevel.values.map((t) => t.name).join(' | ')}');
  final timeout = st['timeout'];
  if (timeout != null && !(timeout is int && timeout > 0)) e.add('$p: timeout must be a number of ms > 0');
  if (cmd == 'wait' && !(st['ms'] is int && (st['ms'] as int) >= 0)) e.add('$p: wait needs a number of ms ≥ 0');
  if (cmd == 'loop' || cmd == 'loopWhile') {
    final steps = st['steps'];
    if (steps is! List || steps.isEmpty) {
      e.add('$p: $cmd needs steps (at least 1 action)');
    } else {
      for (var j = 0; j < steps.length; j++) {
        _validateStep(steps[j], '$p steps[${j + 1}]', false, scriptId, e);
      }
    }
  }
  if (cmd == 'loopWhile') {
    final c = st['condition'];
    if (c is! Map || (c['cmd'] != 'expect' && c['cmd'] != 'notExpect')) {
      e.add('$p: loopWhile needs a condition: expect(...) or notExpect(...)');
    } else {
      _validateStep(c, '$p condition', true, scriptId, e);
    }
  }
  if (cmd == 'runTest' && scriptId != null && st['script'] == scriptId) e.add('$p: a script must not call itself');
  final list = st['onError'];
  // `onError: []` = no onError
  if (list != null && !(list is List && list.isEmpty)) {
    if (nested) {
      e.add('$p: commands inside onError cannot have their own onError (one level only)');
    } else if (list is! List) {
      e.add("$p: onError must be a list of commands, e.g. [nav('login')]");
    } else {
      for (var j = 0; j < list.length; j++) {
        _validateStep(list[j], '$p onError[${j + 1}]', true, scriptId, e);
      }
    }
  }
}

/// Names agents often write for a parameter (`*`: any command) → the real one, for "did you mean" in errors and the
/// renames of MCP `run_steps`
const _paramAliases = <String, Map<String, String>>{
  '*': {'key': 'id', 'label': 'text', 'selector': 'text', 'command': 'cmd', 'action': 'cmd', 'timeoutMs': 'timeout'},
  'runTest': {'id': 'script', 'node': 'script', 'test': 'script', 'name': 'script'},
  'nav': {'route': 'path', 'to': 'path', 'url': 'path'},
  'wait': {'duration': 'ms', 'time': 'ms', 'timeout': 'ms'},
  'mockApi': {'url': 'api', 'path': 'api', 'response': 'body', 'statusCode': 'status', 'code': 'status'},
  'expectLog': {'text': 'tag', 'log': 'tag'},
  'getLog': {'log': 'tag'},
  'log': {'text': 'message'},
  'toast': {'text': 'message'},
};

/// Command names agents often write → the real one
const _cmdAliases = {
  'click': 'tap',
  'press': 'tap',
  'longpress': 'tapLong',
  'doubletap': 'tapDouble',
  'mouseover': 'hover',
  'type': 'input',
  'fill': 'input',
  'enter': 'input',
  'goto': 'nav',
  'go': 'nav',
  'navigate': 'nav',
  'open': 'nav',
  'sleep': 'wait',
  'assert': 'expect',
  'see': 'expect',
  'scroll': 'swipe',
  'run': 'runTest',
};

/// Extra words for a missing parameter, `<cmd>.<parameter>`
const _missingHints = {
  'input.value': ' (value = text to type; text / id = the input to type into)',
  'runTest.script': ' (id of the node to run)',
  'nav.path': ' (route to open, e.g. "/settings")',
};

/// Closest of [names] to [s] (alias table, case, at most 2 letters different), `null` if none
String? _suggest(String s, Iterable<String> names) {
  final lower = s.toLowerCase();
  String? best;
  var bestD = 3;
  for (final n in names) {
    if (n.toLowerCase() == lower) return n;
    final d = _distance(lower, n.toLowerCase());
    if (d < bestD) {
      bestD = d;
      best = n;
    }
  }
  return best;
}

/// Edit distance (Levenshtein)
int _distance(String a, String b) {
  var prev = List<int>.generate(b.length + 1, (j) => j);
  for (var i = 1; i <= a.length; i++) {
    final cur = List<int>.filled(b.length + 1, 0)..[0] = i;
    for (var j = 1; j <= b.length; j++) {
      cur[j] = [prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1)].reduce(math.min);
    }
    prev = cur;
  }
  return prev[b.length];
}

/// [step] (JSON written by an agent) with the parameter names of [_paramAliases] renamed to the real ones (only when the
/// real one is not given and the alias is not a parameter of the command). Returns the renames made, e.g. `id → script`.
List<String> renameStepAliases(Map<String, Object?> step) {
  final done = <String>[];
  for (final a in const ['command', 'action']) {
    if (step['cmd'] == null && step[a] is String) {
      step['cmd'] = step.remove(a);
      done.add('$a → cmd');
    }
  }
  final cmd = step['cmd'];
  final f = _fields[cmd];
  if (cmd is! String || f == null) return done;
  final allowed = {...f.main, ...f.extra, if (f.find) ...kFindKeys, ..._opt};
  for (final e in {..._paramAliases['*']!, ...?_paramAliases[cmd]}.entries) {
    if (!step.containsKey(e.key) || allowed.contains(e.key) || !allowed.contains(e.value) || step.containsKey(e.value)) continue;
    step[e.value] = step.remove(e.key);
    done.add('${e.key} → ${e.value}');
  }
  for (final k in const ['onError', 'steps']) {
    if (step[k] is List) {
      for (final s in step[k]! as List) {
        if (s is Map<String, Object?>) done.addAll(renameStepAliases(s));
      }
    }
  }
  if (step['condition'] is Map<String, Object?>) done.addAll(renameStepAliases(step['condition']! as Map<String, Object?>));
  return done;
}

Map<String, Object?> _find(String? text, String? id, WidgetType? type, String? icon, String? route, String? inside, TextMatch? match) => {
  'text': text,
  'id': id,
  'type': type,
  'icon': icon,
  'route': route,
  'inside': inside,
  'match': match == TextMatch.exact ? null : match,
};

Map<String, Object?> _o(int? timeout, String? note, bool shot, List<BistAction>? onError) => {
  'timeout': timeout,
  'note': note,
  'shot': shot,
  'onError': onError,
};

Map<String, Object?> _state(bool? enabled, String? value, bool? focused, bool? obscured, int? maxLength, int? count, bool? checked, bool? selected) => {
  'enabled': enabled,
  'value': value,
  'focused': focused,
  'obscured': obscured,
  'maxLength': maxLength,
  'count': count,
  'checked': checked,
  'selected': selected,
};
