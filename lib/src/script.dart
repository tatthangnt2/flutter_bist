part of 'unit.dart';

/// Kind of a [BistSetting]: free text, on / off, one of a list
enum BistSettingType {
  text('text'),
  boolean('bool'),
  choice('choice');

  /// Name in the JSON (`"type": "bool"`)
  final String json;

  const BistSettingType(this.json);
}

/// A run setting of a [BistScript]: the tester can change it in a popup before running from the BIST box; MCP `run`
/// (`settings: {...}`) and CI (`--dart-define=BIST_SETTINGS={"server":"dev"}`) give values, else [defaultValue]. The
/// value chosen is put into `data` under the same key ([id]), so steps use it as `{{data.<id>}}`.
///
/// ```dart
/// settings: [
///   BistSetting.choice('account', 'Account', ['test', 'review'], 'test'),
///   BistSetting.toggle('slow', 'Wait for animations', false),
///   BistSetting.text('customer', 'Customer name', 'BIST shop'),
/// ]
/// ```
class BistSetting {
  /// Key in `data` (`{{data.<id>}}`): letters, digits, `_`, not starting with a digit
  final String id;

  /// Shown in the popup
  final String label;
  final BistSettingType type;

  /// Value when nobody chose one: a `String` ([BistSettingType.text], [BistSettingType.choice]) or a `bool`
  final Object defaultValue;

  /// Values of [BistSettingType.choice]
  final List<String> options;

  /// Help line under the field (optional)
  final String? hint;

  BistSetting({required this.id, required this.label, required this.type, required this.defaultValue, List<String>? options, this.hint})
    : options = List.unmodifiable(options ?? const []);

  /// Free text
  factory BistSetting.text(String id, String label, String value, {String? hint}) =>
      BistSetting(id: id, label: label, type: BistSettingType.text, defaultValue: value, hint: hint);

  /// On / off
  factory BistSetting.toggle(String id, String label, bool value, {String? hint}) =>
      BistSetting(id: id, label: label, type: BistSettingType.boolean, defaultValue: value, hint: hint);

  /// One of [options]
  factory BistSetting.choice(String id, String label, List<String> options, String value, {String? hint}) =>
      BistSetting(id: id, label: label, type: BistSettingType.choice, defaultValue: value, options: options, hint: hint);

  /// Reads a value given from outside (MCP, `BIST_SETTINGS`, the popup): `"true"` / `"false"` for a bool, any scalar
  /// as text, one of [options] for a choice. Returns (value, error).
  (Object?, String?) parse(Object? v) {
    switch (type) {
      case BistSettingType.boolean:
        if (v is bool) return (v, null);
        if (v == 'true' || v == 'false') return (v == 'true', null);
        return (null, 'setting "$id" must be true | false');
      case BistSettingType.text:
        if (v is String || v is num || v is bool) return ('$v', null);
        return (null, 'setting "$id" must be text');
      case BistSettingType.choice:
        if (v != null && options.contains('$v')) return ('$v', null);
        return (null, 'setting "$id" must be one of ${options.join(', ')}');
    }
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'label': label,
    'type': type.json,
    'default': defaultValue,
    if (type == BistSettingType.choice) 'options': options,
    if (hint != null) 'hint': hint,
  };

  /// Reads a setting already checked by [BistScript.validate]
  factory BistSetting.fromJson(Map json) => BistSetting(
    id: json['id'] as String,
    label: json['label'] as String,
    type: BistSettingType.values.firstWhere((t) => t.json == json['type']),
    defaultValue: json['default'] as Object,
    options: (json['options'] as List?)?.cast<String>(),
    hint: json['hint'] as String?,
  );
}

/// Platforms of the `appIds` keys (`<platform>:<package>`)
const kBistPlatforms = ['android', 'ios', 'web', 'macos', 'windows', 'linux'];

/// Root of every script file:
/// - [name], [id] (same as the file name; `runTest` / `BIST_RUN_IDS` use it)
/// - [appIds]: the apps it is written for, `{"android:com.example.app": "1.107.0", "ios:com.example.app": "1.107.0"}` – key
///   `<platform>:<package or bundle id>` (web: any name the app gives, `web:example`), value the version name the script
///   was written for. An app not in the list: the whole script is "Not applicable"; another version: only a warning.
///   Empty: every app.
/// - [publish], [publishDate], [createDate], [lastModify]: who published it and when, when it was made / last saved
///   (filled by BIST Editor; shown in the BIST box so testers know which copy they run)
/// - [data]: values for `{{data.<key>}}`, the start of the merge script → suite → case
/// - [settings]: asked before a run from the BIST box, see [BistSetting]
/// - `pre` / `after` ([preUnits], [afterUnits]): units (a login case…) run **once** before / after the whole script;
///   `after` always runs. A `pre` unit fails → the units are not run ("Blocked").
/// - [units]: the tests, independent like a [BistSuite]
///
/// The old format (root `BistSuite` / `BistSequence`, schema 4) is still read: [BistScript.fromJson], [Bist.add] turn it
/// into a script (a root with `pre` / `after` actions or a sequence becomes the one unit of the script); convert files
/// with `dart run flutter_bist:migrate <file>`.
class BistScript extends BistSuite {
  final Map<String, String> appIds;
  final String? publish, publishDate, createDate, lastModify;
  final List<BistSetting> settings;

  /// Languages a full run covers ([Bist.runVariants]), [locale] among them
  final List<String> locales;

  /// Texts of the app the steps read as `{{arb.<key>}}`, in each language: `{"close": {"vi": "Đóng", "en": "Close"}}` – filled from
  /// the .arb files of the app when the .json is made
  final Map<String, Map<String, String>> texts;

  /// `pre` / `after` of the script: units run once before / after the whole script
  final List<BistUnit> preUnits, afterUnits;

  /// Read from a file in the old format (schema 4, root `BistSuite`) – not set by [wrap]
  final bool oldFormat;

  /// Problems found when reading that do not stop the script: old format, `minVersion` / `maxVersion` ignored
  final List<String> warnings;

  /// The plain [BistSuite] this script was made from by [wrap] (its units are now the script's)
  final BistSuite? wrapped;

  BistScript({
    required super.name,
    super.id,
    Map<String, String>? appIds,
    this.publish,
    this.publishDate,
    this.createDate,
    this.lastModify,
    super.data,
    List<BistSetting>? settings,
    super.locale,
    List<String>? locales,
    super.sizes,
    Map<String, Map<String, String>>? texts,
    super.writes,
    super.tags,
    List<BistUnit>? pre,
    List<BistUnit>? after,
    required super.units,
    this.oldFormat = false,
    List<String>? warnings,
    this.wrapped,
  }) : appIds = Map.unmodifiable(appIds ?? const {}),
       settings = List.unmodifiable(settings ?? const []),
       locales = List.unmodifiable(locales ?? const []),
       texts = Map.unmodifiable(texts ?? const {}),
       preUnits = List.unmodifiable(pre ?? const []),
       afterUnits = List.unmodifiable(after ?? const []),
       warnings = List.unmodifiable(warnings ?? const []) {
    for (final u in [...preUnits, ...afterUnits]) {
      u._parent = this;
    }
  }

  @override
  String get _type => 'script';

  @override
  List<BistUnit> get allUnits => [...preUnits, ...units, ...afterUnits];

  String _childNumber(BistUnit u) {
    int at(List<BistUnit> l) => l.indexWhere((x) => identical(x, u));
    final i = at(units);
    if (i >= 0) return '${i + 1}';
    final p = at(preUnits);
    return p >= 0 ? 'pre${p + 1}' : 'after${at(afterUnits) + 1}';
  }

  /// Whether [u] is one of the script's `pre` / `after` units or inside one
  bool isSetup(BistUnit u) {
    final top = u.path.length > 1 ? u.path[1] : null;
    return top != null && !units.any((x) => identical(x, top));
  }

  /// Values of the settings when nobody chose one
  Map<String, Object?> get settingDefaults => {for (final s in settings) s.id: s.defaultValue};

  /// Whether the script is for [appId] (`android:com.example.app`): no [appIds] = every app; `null` (the app does not
  /// tell, [BistProvider.appPackage]) = yes
  bool isFor(String? appId) => appIds.isEmpty || appId == null || appIds.containsKey(appId);

  /// Version name the script was written for on [appId] (`null`: not given)
  String? versionFor(String? appId) {
    final v = appIds[appId];
    return v == null || v.isEmpty ? null : v;
  }

  @override
  Map<String, Object?> toJson() => {
    'type': _type,
    if (id != null) 'id': id,
    'name': name,
    if (appIds.isNotEmpty) 'appIds': appIds,
    if (publish != null) 'publish': publish,
    if (publishDate != null) 'publishDate': publishDate,
    if (createDate != null) 'createDate': createDate,
    if (lastModify != null) 'lastModify': lastModify,
    if (writes) 'writes': true,
    if (this.locale != null) 'locale': this.locale,
    if (locales.isNotEmpty) 'locales': locales,
    if (sizes.isNotEmpty) 'sizes': sizes,
    if (texts.isNotEmpty) 'texts': texts,
    if (tags.isNotEmpty) 'tags': tags,
    if (data.isNotEmpty) 'data': data,
    if (settings.isNotEmpty) 'settings': settings.map((s) => s.toJson()).toList(),
    if (preUnits.isNotEmpty) 'pre': preUnits.map((u) => u.toJson()).toList(),
    if (afterUnits.isNotEmpty) 'after': afterUnits.map((u) => u.toJson()).toList(),
    'units': units.map((e) => e.toJson()).toList(),
  };

  @override
  Map<String, Object?> toRootJson() {
    final json = toJson();
    return {'bist': _formatFor(json), ...json};
  }

  /// [root] as a script: itself when it is one; a plain suite (the old format) becomes the root of a new script with
  /// the same name and id – its units move into the script, or (a root with `pre` / `after` actions, `manual`, or a
  /// [BistSequence]) the suite itself becomes the one unit of the script. [root] is changed: use the script from now on.
  static BistScript wrap(BistSuite root) {
    if (root is BistScript) return root;
    if (root.parent != null) throw ArgumentError('${root.name} is not a root');
    if (_needsWrap(root is BistSequence, root.pre.isNotEmpty || root.after.isNotEmpty, root.manual != null)) {
      final id = root.id;
      root._id = null;
      return BistScript(name: root.name, id: id, units: [root], wrapped: root);
    }
    return BistScript(
      name: root.name,
      id: root.id,
      writes: root.writes,
      locale: root.locale,
      sizes: root.sizes,
      tags: root.tags,
      data: root.data,
      units: root.units,
      wrapped: root,
    );
  }

  static bool _needsWrap(bool sequence, bool actions, bool manual) => sequence || actions || manual;

  /// Reads a script file's JSON: the new format (`"type": "script"`, [kBistFormat] or schema 5) or the old one (root `BistSuite` /
  /// `BistSequence`, schema 4 – converted like [migrateScriptJson], [oldFormat], [warnings]). Invalid → [FormatException];
  /// made for a newer major format → [UnsupportedError].
  factory BistScript.fromJson(Map<String, Object?> json) {
    if (_newerFormat(json) != null) throw UnsupportedError('${json['id'] ?? json['name']}: ${_formatError(json)}');
    final errors = validate(json);
    if (errors.isNotEmpty) throw FormatException('${json['id'] ?? json['name']}:\n${errors.join('\n')}');
    final warnings = formatWarnings(json);
    final old = json['type'] != 'script';
    final j = old ? migrateScriptJson(json) : json;
    List<BistUnit>? units(String k) => j[k] == null ? null : [for (final u in j[k]! as List) BistUnit._fromValidJson(u as Map)];
    return BistScript(
      name: j['name'] as String,
      id: j['id'] as String?,
      appIds: j['appIds'] == null ? null : Map<String, String>.from(j['appIds']! as Map),
      publish: j['publish'] as String?,
      publishDate: j['publishDate'] as String?,
      createDate: j['createDate'] as String?,
      lastModify: j['lastModify'] as String?,
      data: j['data'] == null ? null : Map<String, Object?>.from(j['data']! as Map),
      settings: [for (final s in (j['settings'] as List?) ?? const []) BistSetting.fromJson(s as Map)],
      writes: j['writes'] == true,
      locale: j['locale'] as String?,
      locales: (j['locales'] as List?)?.cast<String>(),
      sizes: (j['sizes'] as List?)?.cast<String>(),
      texts: j['texts'] == null ? null : {for (final t in (j['texts']! as Map).entries) '${t.key}': Map<String, String>.from(t.value as Map)},
      tags: (j['tags'] as List?)?.cast<String>(),
      pre: units('pre'),
      after: units('after'),
      units: units('units')!,
      oldFormat: old,
      warnings: warnings,
    );
  }

  factory BistScript.decode(String source) => BistScript.fromJson(Map<String, Object?>.from(jsonDecode(source) as Map));

  /// Checks a script file's JSON (new or old format), returns the errors (empty = valid). [fileName]: also checks the
  /// root `id` equals the file name. Not errors: [formatWarnings], [localeWarnings].
  static List<String> validate(Map<String, Object?> json, {String? fileName}) {
    final e = <String>[];
    final type = json['type'];
    final old = type == 'suite' || type == 'sequence';
    if (old) {
      if (json['schema'] != kOldScriptSchema && json['schema'] != kTestScriptSchema) e.add('schema must be $kOldScriptSchema (the old format)');
    } else if (type == 'script') {
      final error = _formatError(json);
      if (error != null) e.add(error);
    } else {
      e.add('the root must be a BistScript ("type": "script")');
    }
    if (type == 'case') _validateCase(json, 'Root', <String>{}, e, old: true);
    if (fileName != null) {
      final base = fileName.replaceAll(RegExp(r'^.*[\\/]'), '').replaceAll(RegExp(r'\.(dart|m?js|ts|json|bist)$'), '');
      if (base != json['id']) e.add('root id "${json['id']}" differs from the file name "$base"');
    }
    final ids = <String>{};
    if (old) {
      _validateCase(json, 'Root', ids, e, root: true, old: true);
    } else if (type == 'script') {
      _validateScript(json, ids, e);
      _validateNeeds(json, ids, e);
      _validateVariants(json, json['name'] is String ? 'Script "${json['name']}"' : 'Script', e);
    }
    return e;
  }

  static void _validateScript(Map json, Set<String> ids, List<String> e) {
    final name = json['name'];
    final where = name is String ? 'Script "$name"' : 'Script';
    if (name is! String || name.trim().isEmpty) e.add('$where: name is required');
    final id = json['id'];
    if (id == null) {
      e.add('$where: the script needs an id (same as the file name)');
    } else if (id is! String || !RegExp(r'^[A-Za-z0-9._-]+$').hasMatch(id)) {
      e.add('$where: id may only contain letters, digits, . _ -');
    } else {
      ids.add(id);
    }
    const allowed = {
      'bist',
      'schema',
      'type',
      'id',
      'name',
      'appIds',
      'publish',
      'publishDate',
      'createDate',
      'lastModify',
      'writes',
      'locale',
      'locales',
      'sizes',
      'texts',
      'tags',
      'data',
      'settings',
      'pre',
      'after',
      'units',
    };
    for (final k in json.keys) {
      if (k == 'minVersion' || k == 'maxVersion') {
        e.add('$where: $k was removed – put the app version in appIds, a condition in a pre unit');
      } else if (!allowed.contains(k)) {
        e.add('$where: unknown field "$k"');
      }
    }
    _validateCommon(json, where, e);
    final appIds = json['appIds'];
    if (appIds != null) {
      if (appIds is! Map) {
        e.add('$where: appIds must be an object {"android:com.example.app": "1.2.0"}');
      } else {
        for (final MapEntry(:key, :value) in appIds.entries) {
          if (key is! String || !RegExp('^(${kBistPlatforms.join('|')}):[^\\s:]+\$').hasMatch(key)) {
            e.add('$where: appIds key "$key" must be <platform>:<package> – platform ${kBistPlatforms.join(' | ')}');
          }
          if (value is! String) e.add('$where: appIds "$key" must be the version name the script is for (text, "" = any)');
        }
      }
    }
    if (json['publish'] != null && json['publish'] is! String) e.add('$where: publish must be text (who published it)');
    for (final k in const ['publishDate', 'createDate', 'lastModify']) {
      final v = json[k];
      if (v != null && (v is! String || DateTime.tryParse(v) == null)) e.add('$where: $k must be a date like 2026-12-14 or 2026-12-14T09:30:00');
    }
    final settings = json['settings'];
    if (settings != null) {
      if (settings is! List) {
        e.add('$where: settings must be a list');
      } else {
        final seen = <String>{};
        for (var i = 0; i < settings.length; i++) {
          _validateSetting(settings[i], '$where settings[${i + 1}]', seen, e);
        }
      }
    }
    void units(String key, String Function(int i) number, {bool required = false}) {
      final list = json[key];
      if (list == null) {
        if (required) e.add('$where: units needs at least 1 item');
        return;
      }
      if (list is! List || (required && list.isEmpty)) {
        e.add(required ? '$where: units needs at least 1 item' : '$where: $key must be a list of units (BistCase / BistSuite / BistSequence)');
        return;
      }
      for (var i = 0; i < list.length; i++) {
        final u = list[i];
        if (u is Map && u['cmd'] != null) {
          e.add('$where: $key[${i + 1}] is an action – the pre / after of a script are units, e.g. a BistCase with steps');
          continue;
        }
        _validateCase(u, number(i), ids, e);
      }
    }

    units('pre', (i) => 'pre${i + 1}');
    units('units', (i) => '${i + 1}', required: true);
    units('after', (i) => 'after${i + 1}');
  }

  static void _validateSetting(Object? raw, String p, Set<String> seen, List<String> e) {
    if (raw is! Map) {
      e.add('$p: must be an object {"id", "label", "type", "default"}');
      return;
    }
    for (final k in raw.keys) {
      if (!const {'id', 'label', 'type', 'default', 'options', 'hint'}.contains(k)) e.add('$p: unknown field "$k"');
    }
    final id = raw['id'];
    if (id is! String || !kDataKeyPattern.hasMatch(id)) {
      e.add('$p: id may only contain letters, digits and _, and not start with a digit');
    } else if (!seen.add(id)) {
      e.add('$p: id "$id" is duplicated');
    }
    if (raw['label'] is! String || (raw['label'] as String).trim().isEmpty) e.add('$p: label is required');
    if (raw['hint'] != null && raw['hint'] is! String) e.add('$p: hint must be text');
    final type = BistSettingType.values.where((t) => t.json == raw['type']).firstOrNull;
    final d = raw['default'];
    switch (type) {
      case null:
        e.add('$p: type must be ${BistSettingType.values.map((t) => t.json).join(' | ')}');
      case BistSettingType.text:
        if (d is! String) e.add('$p: default must be text');
      case BistSettingType.boolean:
        if (d is! bool) e.add('$p: default must be true | false');
      case BistSettingType.choice:
        final o = raw['options'];
        if (o is! List || o.isEmpty || o.any((x) => x is! String)) {
          e.add('$p: options must be a list of texts');
        } else if (!o.contains(d)) {
          e.add('$p: default must be one of the options');
        }
    }
    if (type != BistSettingType.choice && raw['options'] != null) e.add('$p: options are only for type choice');
  }
}

/// Warnings of a script file's JSON that do not stop it (besides [localeWarnings]): the old format, `minVersion` /
/// `maxVersion` ignored, `data` keys that look secret
List<String> formatWarnings(Map json) {
  final w = <String>[];
  if (json['type'] != 'script') {
    w.add(
      'old format (root ${json['type'] == 'sequence' ? 'BistSequence' : 'BistSuite'}, schema ${json['schema']}): convert it with `dart run flutter_bist:migrate <file>` or open it in BIST Editor and save',
    );
  }
  final format = _formatOf(json['bist']);
  if (format != null && format.$1 == _ownFormat.$1 && format.$2 > _ownFormat.$2) {
    w.add('BIST format ${json['bist']} is newer than $kBistFormat, the one this version knows: what it does not know is reported as an error');
  }
  void visit(Object? u, String p) {
    if (u is! Map) return;
    final where = [if (p.isNotEmpty) p, if (u['name'] is String) '"${u['name']}"'].join(' ');
    for (final k in const ['minVersion', 'maxVersion']) {
      if (u[k] != null) w.add('$where: $k ignored (removed) – put the app version in appIds, a condition in a pre unit');
    }
    final data = u['data'];
    if (data is Map) {
      for (final k in data.keys) {
        if (k is String && kSecretPattern.hasMatch(k)) w.add('$where: data "$k" looks secret – data is plain text, give passwords / codes with tc()');
      }
    }
    for (final (key, label) in const [('pre', 'pre'), ('after', 'after'), ('units', '')]) {
      final list = u[key];
      if (list is! List || (key != 'units' && u['type'] != 'script')) continue;
      for (var i = 0; i < list.length; i++) {
        final n = label.isNotEmpty ? '$label${i + 1}' : (p.isEmpty ? '${i + 1}' : '$p.${i + 1}');
        visit(list[i], n);
      }
    }
  }

  visit(json, '');
  return w;
}

/// [json] of a script file in the new format, with `"bist": "1.0"` instead of `schema` at the root; the old one (root `BistSuite` / `BistSequence`,
/// schema 4) as a `"type": "script"` root with the same id and name, `minVersion` / `maxVersion` removed. A root
/// suite with `pre` / `after` actions (run around **each** child), `manual`, or a sequence becomes the one unit of the
/// script (its tests are then numbered `1.x` – ids stay); else its units are the script's.
Map<String, Object?> migrateScriptJson(Map json) {
  if (json['type'] == 'script') {
    if (_formatError(json) != null) return Map<String, Object?>.from(json);
    return {
      'bist': _formatFor(json),
      for (final e in json.entries)
        if (e.key != 'bist' && e.key != 'schema') e.key as String: e.value,
    };
  }
  Object? strip(Object? v) {
    if (v is List) return [for (final x in v) strip(x)];
    if (v is! Map) return v;
    final isUnit = v['cmd'] == null;
    return {
      for (final e in v.entries)
        if (!(isUnit && (e.key == 'minVersion' || e.key == 'maxVersion')))
          e.key as String: (e.key == 'units' || e.key == 'pre' || e.key == 'after' || e.key == 'steps') ? strip(e.value) : e.value,
    };
  }

  final root = strip(json)! as Map<String, Object?>;
  final pre = root['pre'], after = root['after'];
  final wrap = BistScript._needsWrap(
    root['type'] == 'sequence',
    (pre is List && pre.isNotEmpty) || (after is List && after.isNotEmpty),
    root['manual'] != null,
  );
  final inner = {
    for (final e in root.entries)
      if (e.key != 'schema' && e.key != 'id') e.key: e.value,
  };
  return {
    'bist': _formatFor(root),
    'type': 'script',
    'id': ?root['id'],
    'name': root['name'],
    if (!wrap) ...{
      if (root['writes'] == true) 'writes': true,
      'locale': ?root['locale'],
      if (root['tags'] is List && (root['tags']! as List).isNotEmpty) 'tags': root['tags'],
      if (root['data'] is Map && (root['data']! as Map).isNotEmpty) 'data': root['data'],
    },
    'units': wrap ? [inner] : root['units'],
  };
}
