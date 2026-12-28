part of '../flutter_bist.dart';

/// What is different in a generated test, compared with the test it comes from
enum BistDeepKind {
  /// Something the app is expected to refuse, or to handle on purpose: nothing, only spaces, far too long, wrong format
  suspicious,

  /// Accents, emoji, quotes, HTML: the app may accept it, it must not break
  special,

  /// Choices and optional inputs of the screen in another combination
  choices,

  /// The button tapped twice in a row
  doubleTap,
}

/// A form in a test: inputs, then the taps that send it
class _Form {
  final BistCase source;

  /// Step index of each input
  final List<int> inputs;

  /// Step indexes of the taps after the last input (the first one sends, others confirm)
  final List<int> taps;

  _Form(this.source, this.inputs, this.taps);

  BistAction step(int i) => source.steps[i];

  static String _target(BistAction a) => jsonEncode({
    for (final k in ['label', 'id', 'type', 'icon', 'inside'])
      if (a[k] != null) k: a[k],
  });

  late final String submit = _target(step(taps.first));
  late final Map<String, int> fields = {for (final i in inputs) _target(step(i)): i};

  /// The step right after the form when it checks something: how the script knows that the form was accepted
  BistAction? get check {
    final i = taps.last + 1;
    return i < source.steps.length && source.steps[i].cmd == 'expect' ? source.steps[i] : null;
  }

  static const _pass = {
    'tap',
    'tapDouble',
    'tapLong',
    'swipe',
    'wait',
    'log',
    'toast',
    'getText',
    'randInt',
    'randText',
    'snapshot',
    'perf',
    'hover',
    'touchDown',
    'touchMove',
    'touchUp',
    'inputDate',
    'inputDateRange',
    'pickFile',
  };

  /// The forms of [c], in order
  static List<_Form> of(BistCase c) {
    final out = <_Form>[];
    var inputs = <int>[], taps = <int>[];
    void close() {
      if (inputs.isNotEmpty && taps.isNotEmpty) out.add(_Form(c, inputs, taps));
      inputs = [];
      taps = [];
    }

    for (final (i, s) in c.steps.indexed) {
      if (s.cmd == 'input') {
        // a tap between two inputs opens or picks something: not the one that sends
        taps = [];
        inputs.add(i);
      } else if (s.cmd == 'tap') {
        if (inputs.isNotEmpty) taps.add(i);
      } else if (taps.isEmpty && const {'expect', 'notExpect'}.contains(s.cmd)) {
        continue; // checks between the inputs and the button
      } else if (!_pass.contains(s.cmd)) {
        close();
      }
    }
    close();
    return out;
  }
}

/// What a deep run found on the screen of a form, just before it is sent
class _FormScreen {
  /// Checkboxes, switches (tapped: the other state) and radio buttons not chosen
  final List<_SnapLine> toggles, radios;

  /// Inputs the script does not fill in
  final List<_SnapLine> inputs;

  /// Labels and Keys of the dropdowns: a value that is not in the list can not be typed
  final Set<String> dropdowns;

  _FormScreen(this.toggles, this.radios, this.inputs, this.dropdowns);

  static _FormScreen of(List<_SnapLine> lines, _Form form) {
    bool usable(_SnapLine l) =>
        !l.state.contains('disabled') &&
        (l.key != null || (l.label.isNotEmpty && !l.label.startsWith('icon:') && !l.label.endsWith('…') && lines.where((o) => o.label == l.label).length == 1));
    final used = [
      for (final s in form.source.steps) ...[s['id'], s['label']],
    ].whereType<String>().toSet();
    bool isNew(_SnapLine l) => usable(l) && !used.contains(l.key) && !used.contains(l.label);
    return _FormScreen(
      [
        for (final l in lines)
          if (l.type == 'checkbox' && isNew(l)) l,
      ],
      [
        for (final l in lines)
          if (l.type == 'radio' && isNew(l) && !RegExp('checked|selected').hasMatch(l.state.replaceAll('unchecked', ''))) l,
      ],
      [
        for (final l in lines)
          if (l.type == 'input' && isNew(l) && !l.state.contains('value "')) l,
      ],
      {
        for (final l in lines)
          if (l.type == 'dropdown') ...[l.label, ?l.key],
      },
    );
  }
}

/// The tests a deep run makes itself: for each form of the tests in the scripts (inputs, then a tap that sends them), the
/// same steps with something changed –
///
/// - one input at a time: nothing, only spaces, 1,000 characters, special characters, a wrong number or email (one at a
///   time, because a second wrong value would hide what the app does with the first);
/// - every input left blank; the button tapped twice;
/// - checkboxes, switches, radio buttons and optional inputs on that screen, combined so that every **pair** of choices
///   is tried (known once the form was on screen).
///
/// A value already tried by a test of the script on the same form is left out. BIST does not know the rules of the app: a
/// generated test fails only for what is wrong everywhere (an error of Flutter, a screen that keeps loading), and is
/// "Needs review" when a person has to say whether the app did right.
class BistDeepPlan {
  final List<BistGeneratedCase> cases;

  /// Tests left out because of the limit
  final int dropped;

  const BistDeepPlan(this.cases, this.dropped);

  /// Most generated tests in one run, by default (`--dart-define=BIST_DEEP_MAX=100`)
  static const defaultMax = int.fromEnvironment('BIST_DEEP_MAX', defaultValue: 40);

  /// The plan for [sources] (tests of one script, the more important ones first), at most [max] tests, shared evenly by the
  /// forms. [known]: every test of the script, for the values already tried.
  factory BistDeepPlan.of(List<BistCase> sources, {Iterable<BistCase>? known, int max = defaultMax}) => BistDeepPlan._of(sources, known: known, max: max);

  factory BistDeepPlan._of(List<BistCase> sources, {Iterable<BistCase>? known, int max = defaultMax, Map<BistCase, Map<int, _FormScreen>> screens = const {}}) {
    final written = [for (final c in known ?? sources) ..._Form.of(c)];
    final forms = <_Form>[];
    for (final c in sources) {
      if (c.needsTester) continue;
      for (final f in _Form.of(c)) {
        // a test that leaves an input blank is about a refusal: not a form to start from
        if (f.inputs.any((i) => '${f.step(i).value}'.trim().isEmpty)) continue;
        if (forms.any((o) => o.submit == f.submit && f.fields.keys.every(o.fields.containsKey))) continue;
        forms.add(f);
      }
    }
    final lists = [for (final f in forms) _variants(f, written, screens[f.source]?[f.taps.first])];
    // One of each form in turn, so that the limit does not leave a form out
    final all = <(_Form, _Variant)>[];
    for (var i = 0; lists.any((l) => i < l.length); i++) {
      for (final (n, l) in lists.indexed) {
        if (i < l.length) all.add((forms[n], l[i]));
      }
    }
    final kept = all.take(max).toList();
    final counts = <BistCase, int>{};
    final cases = <BistGeneratedCase>[
      for (final f in forms)
        for (final (g, v) in kept)
          if (identical(g, f)) v.toCase(f, counts[f.source] = (counts[f.source] ?? 0) + 1),
    ];
    return BistDeepPlan(cases, all.length - kept.length);
  }

  static const _special = '''Đặng "O'Neil" <b>&amp;</b> 😀''';

  static List<_Variant> _variants(_Form f, List<_Form> written, _FormScreen? screen) {
    // Blank values other tests of the script already try on this form
    final blank = <Set<String>>[
      for (final w in written)
        if (w.submit == f.submit && w.fields.keys.every(f.fields.containsKey))
          {
            for (final e in f.fields.entries)
              if (w.fields[e.key] == null || '${w.step(w.fields[e.key]!).value}'.trim().isEmpty) e.key,
          },
    ];
    bool tried(Set<String> keys) => blank.any((b) => b.length == keys.length && b.containsAll(keys));

    final first = <_Variant>[], second = <_Variant>[], third = <_Variant>[];
    for (final MapEntry(:key, value: i) in f.fields.entries) {
      final step = f.step(i);
      if (step.type == WidgetType.dropdown || (screen != null && screen.dropdowns.any((d) => d == step.id || d == step.label))) continue;
      final name = _name(step);
      final base = '${step.value}'.replaceAllMapped(
        kTestValuePattern,
        (m) => '${f.source.effectiveData[m[0]!.replaceAll(RegExp(r'[{}]|data\.'), '')] ?? m[0]}',
      );
      void add(List<_Variant> to, String what, String value, [BistDeepKind kind = BistDeepKind.suspicious]) =>
          to.add(_Variant('$name: $what', kind, inputs: {i: value}));

      if (!tried({key})) add(first, 'left blank', '');
      add(second, 'only spaces', '   ');
      if (RegExp(r'^-?\d+([.,]\d+)?$').hasMatch(base)) {
        add(second, '0', '0');
        add(second, 'a negative number', '-1');
        add(second, 'letters instead of a number', 'abc');
        add(third, '30 digits', '9' * 30);
      } else {
        if (base.contains('@') && !base.contains('{{')) add(second, 'an email without @', base.replaceAll('@', '.'));
        add(third, '1,000 characters', 'a' * 1000);
        add(third, 'special characters', _special, BistDeepKind.special);
      }
    }
    if (f.fields.length > 1 && !tried(f.fields.keys.toSet())) {
      first.add(_Variant('everything left blank', BistDeepKind.suspicious, inputs: {for (final i in f.inputs) i: ''}));
    }
    // With a second tap (a dialog that asks again) the double tap would close the dialog
    if (f.taps.length == 1) first.add(_Variant('${_name(f.step(f.taps.first))}: tapped twice', BistDeepKind.doubleTap, twice: true));
    return [...first, ...second, if (screen != null) ..._choices(screen), ...third];
  }

  static List<_Variant> _choices(_FormScreen s) {
    BistAction act(String cmd, _SnapLine l, [Map<String, Object?> more = const {}]) =>
        BistAction.custom(cmd, {if (l.key != null) 'id': l.key else 'label': l.label, 'type': l.type, ...more});
    String name(_SnapLine l) => '"${l.label.isEmpty ? l.key : l.label}"';
    // Level 0 of each: as in the script
    final factors = <List<(String, BistAction)?>>[
      for (final l in s.toggles.take(6)) [null, ('${l.state.contains(' checked') ? 'turn off' : 'turn on'} ${name(l)}', act('tap', l))],
      for (final l in s.inputs.take(6))
        [
          null,
          ('fill in ${name(l)}', act('input', l, {'value': 'BIST 1'})),
        ],
      if (s.radios.isNotEmpty) [null, for (final l in s.radios.take(5)) ('choose ${name(l)}', act('tap', l))],
    ];
    return [
      for (final row in pairs([for (final f in factors) f.length]))
        _Variant(
          [for (final (i, v) in row.indexed) ?factors[i][v]?.$1].join(', '),
          BistDeepKind.choices,
          extra: [for (final (i, v) in row.indexed) ?factors[i][v]?.$2],
        ),
    ];
  }

  /// Rows that together have every pair of values of every two factors ([levels]: number of values of each), besides the
  /// row of zeros, which is not returned: the script itself runs it. Greedy, always the same result.
  @visibleForTesting
  static List<List<int>> pairs(List<int> levels) {
    final n = levels.length;
    if (n == 0) return const [];
    if (n == 1) {
      return [
        for (var v = 1; v < levels[0]; v++) [v],
      ];
    }
    final left = <(int, int, int, int)>{
      for (var a = 0; a < n; a++)
        for (var b = a + 1; b < n; b++)
          for (var x = 0; x < levels[a]; x++)
            for (var y = 0; y < levels[b]; y++)
              if (x != 0 || y != 0) (a, x, b, y),
    };
    int gain(List<int> row, int i, int v) => [
      for (var j = 0; j < n; j++)
        if (j != i && row[j] >= 0 && left.contains(j < i ? (j, row[j], i, v) : (i, v, j, row[j]))) j,
    ].length;
    final rows = <List<int>>[];
    while (left.isNotEmpty) {
      final (a, x, b, y) = left.first;
      final row = List.filled(n, -1);
      row[a] = x;
      row[b] = y;
      for (var i = 0; i < n; i++) {
        if (row[i] >= 0) continue;
        var best = 0;
        for (var v = 1; v < levels[i]; v++) {
          if (gain(row, i, v) > gain(row, i, best)) best = v;
        }
        row[i] = best;
      }
      left.removeWhere((p) => row[p.$1] == p.$2 && row[p.$3] == p.$4);
      rows.add(row);
    }
    return rows;
  }

  static String _name(BistAction a) => '${a['label'] ?? a['id'] ?? a['icon'] ?? a['type'] ?? a.cmd}';
}

class _Variant {
  final String name;
  final BistDeepKind kind;
  final Map<int, String> inputs;
  final List<BistAction> extra;
  final bool twice;

  _Variant(this.name, this.kind, {this.inputs = const {}, this.extra = const [], this.twice = false});

  BistGeneratedCase toCase(_Form f, int index) {
    BistAction with_(BistAction a, String cmd, [Map<String, Object?> more = const {}]) => BistAction.custom(cmd, {
      ...a.toJson()
        ..remove('onError')
        ..remove('shot'),
      ...more,
    });
    final steps = f.source.steps;
    final fill = [
      for (var i = 0; i < f.taps.first; i++)
        if (inputs.containsKey(i))
          with_(steps[i], 'input', {'value': inputs[i]})
        else if (i < f.inputs.first || !const {'expect', 'notExpect'}.contains(steps[i].cmd)) // checks written for the values of the script
          steps[i],
      ...extra,
    ];
    return BistGeneratedCase(
        source: f.source,
        index: index,
        name: '${f.source.name} – $name',
        steps: [
          ...fill,
          for (var i = f.taps.first; i <= f.taps.last; i++) twice ? with_(steps[i], 'tapDouble') : steps[i],
          // Tapped twice: the rest of the test must still work
          if (twice) ...steps.skip(f.taps.last + 1),
        ],
      )
      .._deep = (
        kind: kind,
        values: {for (final e in inputs.entries) _Form._target(f.step(e.key)): e.value},
        first: f.inputs.first,
        send: fill.length,
        sent: fill.length + f.taps.last - f.taps.first + 1,
        form: f,
      );
  }
}

/// How the runner reads a generated test: from step `first` it fills in the form (`values`: what differs from the script),
/// from `send` up to `sent` it sends it
typedef _DeepInfo = ({BistDeepKind kind, Map<String, String> values, int first, int send, int sent, _Form form});

final _deepInfo = Expando<_DeepInfo>('bistDeep');

extension on BistGeneratedCase {
  _DeepInfo get _deep => _deepInfo[this]!;
  set _deep(_DeepInfo v) => _deepInfo[this] = v;
}

/// Errors of the app that no step sees: exceptions while building / laying out a screen (overflow…) and not caught
class _AppErrors {
  final found = <String>[];
  FlutterExceptionHandler? _flutter, _ownFlutter;
  bool Function(Object, StackTrace)? _platform, _ownPlatform;

  void start() {
    _flutter = FlutterError.onError;
    _platform = ui.PlatformDispatcher.instance.onError;
    FlutterError.onError = _ownFlutter = (d) {
      // A picture that does not load is the network's fault, not an error of the screen
      if (!d.silent && d.library != 'image resource service') _add(d.exceptionAsString());
      _flutter?.call(d);
    };
    ui.PlatformDispatcher.instance.onError = _ownPlatform = (e, s) {
      _add('$e');
      return _platform?.call(e, s) ?? false;
    };
  }

  void _add(String e) {
    final line = e.split('\n').first.trim();
    if (!found.contains(line)) found.add(line);
  }

  /// What was found since the last call
  List<String> take() {
    final list = found.toList();
    found.clear();
    return list;
  }

  /// A handler the app has set meanwhile (it restarted itself during the run) is left as it is
  void stop() {
    if (identical(FlutterError.onError, _ownFlutter)) FlutterError.onError = _flutter;
    final platform = ui.PlatformDispatcher.instance;
    if (identical(platform.onError, _ownPlatform)) platform.onError = _platform;
  }
}

extension _BistDeepRun on _BistExecutor {
  /// Before step [i] of [c] in a deep run: what is on the screen of a form about to be sent
  void _scanForm(BistCase c, int i) {
    for (final f in _Form.of(c)) {
      if (f.taps.first != i) continue;
      try {
        (_formScreens[c] ??= {})[i] = _FormScreen.of(_BistExecutor._snapLines(), f);
      } catch (e) {
        debugPrint('[BIST] deep: cannot read the screen: $e');
      }
    }
  }

  /// Runs the generated tests of [s] (of the nodes [part] of it); its written tests have just run
  Future<bool> _deep(BistScript s, List<BistUnit>? part) async {
    if (_p.isProduction) {
      result.warnings.add('Deep test: no generated test run, ${_p.serverName ?? 'this server'} is a production server');
      return true;
    }
    bool asked(BistCase c) => part == null || c.path.any((x) => part.any((p) => identical(p, x)));
    // Getting back to the form runs what the test needs again: nothing a tester has to do there
    bool alone(BistCase c) => !_scopeOf([c]).expand((u) => u is BistSuite ? u.cases : [u as BistCase]).any((x) => x.needsTester);
    final passed = s.cases.where((c) => asked(c) && result.find(c)?.status == BistStatus.passed && alone(c)).toList();
    final main = passed.where(bist.isMain).toList();
    final plan = BistDeepPlan._of([...main, ...passed.where((c) => !main.contains(c))], known: s.cases, screens: _formScreens, max: bist.deepMax);
    if (plan.cases.isEmpty) result.warnings.add('Deep test: no generated test, no form (input, then tap) in the tests that passed');
    if (plan.dropped > 0) {
      result.warnings.add('Deep test: ${plan.cases.length} generated tests run, ${plan.dropped} more left out (limit ${bist.deepMax}, BIST_DEEP_MAX)');
    }
    for (final c in plan.cases) {
      result.node(c, bist.numberOf);
    }
    result.changed();
    var ok = true;
    for (final c in plan.cases) {
      if (_halted) break;
      ok = await _execGenerated(c) && ok;
    }
    return ok;
  }

  /// Runs [body] where [u] runs in its script: after what it needs, the `pre` of its groups, the items before it in a
  /// sequence. Returns false when one of these failed ([lastError]); the `after` of the groups always run.
  Future<bool> _inPlace(BistUnit u, Future<bool> Function() body, Set<BistUnit> seen) async {
    final chain = u.path.skip(1).toList();
    var n = 0;
    Future<bool> inline(BistUnit x) => _execInline(x, 'pre${++n}.', 1);
    Future<bool> actions(BistSuite g, List<BistAction> list, String phase, {bool always = false}) async {
      var ok = true;
      for (final (i, a) in list.indexed) {
        final rs = await (always ? _clean(() => _runStep(g, a, '$phase${i + 1}', 1)) : _runStep(g, a, '$phase${i + 1}', 1));
        ok = ok && rs;
        if (!rs && !always) break;
      }
      return ok;
    }

    Future<bool> level(int i) async {
      if (i == chain.length) return body();
      final x = chain[i], p = x.parent!;
      for (final need in _neededBy(x)) {
        if (seen.add(need) && !await _inPlace(need, () => inline(need), seen)) return false;
      }
      final (old, err) = p is BistScript ? (null, null) : await _enterLocale(p);
      if (err != null) {
        lastError = err;
        return false;
      }
      try {
        if (!await actions(p, p.pre, 'pre')) return false;
        if (p is BistSequence) {
          for (final before in p.units.takeWhile((o) => !identical(o, x))) {
            if (seen.add(before) && !await inline(before)) return false;
          }
        }
        return await level(i + 1);
      } finally {
        final error = lastError;
        _phase = 'after';
        await actions(p, p.after, 'after', always: true);
        lastError = error;
        await _leaveLocale(old);
      }
    }

    return level(0);
  }

  Future<bool> _execGenerated(BistGeneratedCase c) async {
    final r = _case = result.node(c, bist.numberOf)..status = BistStatus.running;
    bist._changed();
    bist.currentCase.value = c;
    final start = _caseStart = DateTime.now();
    _stepStarts.clear();
    _wasCut = false;
    final errors = _AppErrors()..start();
    _generatedValues = c._deep.values.values.toSet();
    var status = BistStatus.blocked;
    String? note;
    final phase = _phase;
    try {
      _phase = 'pre';
      final reached = await _inPlace(c.source, () async {
        await _backTo(c.source);
        for (final (i, a) in c.pre.indexed) {
          if (!await _runStep(c, a, 'pre${i + 1}', 1)) return false;
        }
        _phase = 'step';
        (status, note) = await _tryForm(c);
        _phase = 'after';
        await _clean(() async {
          for (final (i, a) in c.after.indexed) {
            await _runStep(c, a, 'after${i + 1}', 1);
          }
        });
        return true;
      }, Set.identity());
      if (!reached) note = 'Blocked: the form could not be reached again (${lastError ?? '?'})';
    } finally {
      errors.stop();
      _generatedValues = const {};
      _phase = phase;
    }
    _flushPending(r);
    final news = errors.found.where((e) => !_knownErrors.contains(e)).toList();
    if (news.isNotEmpty) {
      status = BistStatus.failed;
      note = ['App error: ${news.take(3).join(' | ')}', ?note].join(' – ');
    }
    if (_wasCut) {
      status = BistStatus.skipped;
      note = _BistExecutor._stoppedText;
    }
    if (note != null) note = _mask(note!);
    r
      ..error = status == BistStatus.passed ? null : note
      ..duration = DateTime.now().difference(start);
    if (note != null) _write(r, 'step', '→ ${status.label}: $note');
    if (status.isFailure) _writeError(r);
    r.status = status;
    Bist._print({'case': r.number, 'name': c.name, 'status': status.name, 'generated': true, 'note': ?note, 'dir': ?r.dir});
    bist.currentCase.value = null;
    bist._changed();
    return !status.isFailure;
  }

  /// Back to the screen [source] started on: closes dialogs, then goes to its route. Best effort: the first step says
  /// whether it worked.
  Future<void> _backTo(BistCase source) async {
    final from = _startScreens[source];
    if (from == null) return;
    try {
      for (var i = 0; i < 3 && _BistScreen.name(_route()) != from.name && _BistScreen._dialogName() != null; i++) {
        if (!await _p.back()) break;
        await BistTouch.wait(BistTouch.settle);
      }
      if (_route() != from.route && from.route.isNotEmpty) {
        await _p.go(from.route);
        await BistTouch.wait(BistTouch.settle);
      }
    } catch (e) {
      debugPrint('[BIST] deep: cannot go back to ${from.route}: $e');
    }
  }

  /// Fills in the form of [c], sends it and says what the app did
  Future<(BistStatus, String?)> _tryForm(BistGeneratedCase c) async {
    final d = c._deep;
    var before = const <String>{};
    for (var i = 0; i < d.send; i++) {
      // Messages may show while typing: compared with the screen before the first value
      if (i == d.first) {
        await _formShown(_Query.of(c.steps[i], _value));
        before = _BistExecutor._screenTexts().toSet();
      }
      if (!await _runStep(c, c.steps[i], '${i + 1}', 1)) return (BistStatus.blocked, 'Blocked: the form could not be filled in ($lastError)');
    }
    final check = d.form.check;
    final screen = _BistScreen.name(_route());
    final values = _formValues(d.form);
    // The input itself did not take the value (digits only, a maximum length…)
    final changed = [
      for (final MapEntry(:key, :value) in d.values.entries)
        if (values[key] case final v? when v != value) '"${v.length > 30 ? '${v.substring(0, 30)}… (${v.length} characters)' : v}"',
    ];
    final heldBefore = check != null && await _holds(c, check, 100);
    final button = _BistExecutor._visible(_match(_Query.of(c.steps[d.send], _value))).firstOrNull;
    if (button != null && _BistExecutor._isEnabled(button) == false) return (BistStatus.passed, 'not sent: the button is disabled');
    for (var i = d.send; i < d.sent; i++) {
      if (await _runStep(c, c.steps[i], '${i + 1}', 1)) continue;
      // A second tap (a dialog that asks again) with nothing to tap: refused before that. Tapped twice: the first tap already
      // left the screen or showed that it is busy, the rest of the test says whether it was right
      if (i > d.send || d.kind == BistDeepKind.doubleTap) break;
      return (BistStatus.review, 'Not sent: $lastError');
    }
    if (!await _loaded(const Duration(seconds: 10))) return (BistStatus.failed, 'Still loading 10 s after the form was sent');

    if (d.kind == BistDeepKind.doubleTap) {
      for (var i = d.sent; i < c.steps.length; i++) {
        if (!await _runStep(c, c.steps[i], '${i + 1}', 1)) return (BistStatus.review, 'After two quick taps the test no longer passes: $lastError');
      }
      return (BistStatus.passed, null);
    }

    final now = _formValues(d.form);
    final accepted =
        (check != null && !heldBefore && await _holds(c, check, 1000)) ||
        _BistScreen.name(_route()) != screen ||
        now.length < values.length ||
        // a chat box: sent, then emptied
        values.entries.any((e) => e.value.trim().isNotEmpty && now[e.key] == '');
    final counter = RegExp(r'^\d+\s*/\s*\d+$');
    final said = _BistExecutor._screenTexts().where((t) => !before.contains(t) && !counter.hasMatch(t)).take(3).map((t) => '"$t"').join(', ');
    if (accepted) {
      if (d.kind == BistDeepKind.suspicious && changed.isNotEmpty) return (BistStatus.passed, 'accepted, the input kept ${changed.join(', ')}');
      return d.kind == BistDeepKind.suspicious
          ? (BistStatus.review, 'The app accepted it. Is that right?')
          : (BistStatus.passed, 'accepted${said.isEmpty ? '' : ', shows $said'}');
    }
    return said.isEmpty ? (BistStatus.review, 'Nothing happened: still on the form, no message') : (BistStatus.passed, 'refused, shows $said');
  }

  /// Waits until the input [q] is there and the screen stands still (a route still sliding in)
  Future<void> _formShown(_Query q) async {
    final end = DateTime.now().add(const Duration(seconds: 5));
    while (_BistExecutor._visible(_match(q)).isEmpty && _waits(end)) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    await _BistExecutor._waitIdle();
  }

  /// Text now in each input of [f] that is still on screen
  Map<String, String> _formValues(_Form f) => {
    for (final MapEntry(:key, value: i) in f.fields.entries)
      if (_BistExecutor._visible(_match(_Query.of(f.step(i), _value))).firstOrNull case final e?)
        key: ((BistTouch.findEditableText(e) ?? _editableNear(e))?.widget as EditableText?)?.controller.text ?? '',
  };

  /// [check] passes within [ms] (nothing written to the logs)
  Future<bool> _holds(BistUnit owner, BistAction check, int ms) async {
    final outer = _owner;
    _owner = owner;
    try {
      return await _exec1(_resolve(BistAction.custom(check.cmd, {...check.toJson(), 'timeout': ms})), DateTime.now(), Duration(milliseconds: ms)) == null;
    } catch (_) {
      return false;
    } finally {
      _owner = outer;
    }
  }

  /// Waits until nothing on screen shows that the app is loading
  Future<bool> _loaded(Duration max) async {
    await _BistExecutor._waitIdle();
    final end = DateTime.now().add(max);
    while (_BistScreen.isLoading) {
      if (!_waits(end)) return false;
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    return true;
  }
}
