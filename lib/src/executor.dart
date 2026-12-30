part of '../flutter_bist.dart';

/// One run
class _BistExecutor {
  final Bist bist;
  final BistResult result;
  final DateTime startTime = DateTime.now();
  final _logs = <BistLog>[];
  void Function()? _stopLogs;

  /// Values of the script settings for this run (over `data`: `{{data.<setting id>}}`)
  final Map<String, Object?> settings;

  /// Node whose step runs now – `{{data.…}}` reads its [BistUnit.effectiveData]
  BistUnit? _owner;

  BistProvider get _p => bist.provider;

  /// Folder of this run (see [BistResult.dir]); `null`: no files written
  String? _runDir;

  /// Log lines and screenshots of a suite's `pre` actions, waiting for the next test's folder
  final _pendingLines = <(String, String)>[];
  final _pendingShots = <(String, String)>[];
  BistResult? _case;
  String _phase = 'step';
  DateTime _prevStepStart = DateTime.now();

  /// Variables of `randInt` / `randText` / `loop` / `get*` (`{{name}}`, `{{i}}`)
  final _vars = <String, String>{};
  final _random = math.Random();

  /// Fake server of `mockApi` / `offline` (the app's: `keep` mocks outlive the run)
  _NetworkMock get _api => bist._network;

  /// Start of the test running (`expectLog` `since: "case"`) and of its steps by number (`since: 3`)
  DateTime? _caseStart;
  final _stepStarts = <String, DateTime>{};
  void Function()? _stopOwnLogs;
  int unusedFiles = 0;
  bool _pickUsed = false;

  /// Extra info about the action just run (e.g. a generated value), shown in Test results and the logs
  String? _info;
  String? lastError;

  /// Content of the file a `snapshot` step saves (written next to the screenshots by [_runStep])
  String? _snapText;

  /// Deep run ([_BistDeepRun]): what was on the screen of each form just before it was sent (test → step index), the
  /// screen each test started on, errors of the app while the written tests ran, values of the generated test running
  final _formScreens = <BistCase, Map<int, _FormScreen>>{};
  final _startScreens = <BistCase, ({String name, String route})>{};
  final _knownErrors = <String>{};
  Set<String> _generatedValues = const {};

  /// A run that is not the first of its script ([BistVariant.isFirst]): what looks wrong, by test; what was said already;
  /// status of the tests before the run; errors of the app
  final _looks = <BistResult, List<String>>{};
  final _seenLooks = <String>{};
  final _before = <BistUnit, BistStatus>{};
  _AppErrors? _variantErrors;

  /// Errors of the app since the last test ended ([BistResult.appErrors])
  final _appErrors = _AppErrors();
  Map<String, String>? _others;

  bool get _isFirst => result.variant?.isFirst ?? true;

  /// Status of [u] in the list of scripts: a test that failed in one language, size stays failed after it passed in another
  void _setLast(BistUnit u, BistStatus s) {
    final old = _before.putIfAbsent(u, () => bist._lastStatus[u] ?? BistStatus.none);
    final keep = !_isFirst && s != BistStatus.running && old != BistStatus.none && old != BistStatus.notApplicable && !s.isFailure;
    bist._lastStatus[u] = keep && (old.isFailure || s != BistStatus.review) ? old : s;
  }

  /// Completed by [Bist.stop]
  final _stopAsked = Completer<void>();

  static const _stoppedText = 'Stopped before it ended';

  bool get isStopped => _stopAsked.isCompleted;

  void stop() {
    if (!isStopped) _stopAsked.complete();
    _gate = null;
    _tellHeld(false);
  }

  // ==== Pause ====

  /// Not `null`: [Bist.pause] was called; completed (a moment after it is `null` again) by [resume]
  Completer<void>? _gate, _opening;

  /// Completed by [hold]: a wait of a step breaks off to hold
  var _holdAsked = Completer<void>();

  /// For the callers of [hold]: true once the run holds still
  Completer<bool>? _held;
  Future<void>? _holding;

  /// How long the run has been held, and since when it is now
  Duration _heldFor = Duration.zero;
  DateTime? _heldSince;

  bool get isPaused => _gate != null;

  /// The clock of the run: stands still while it is held, so that no step runs out of time
  DateTime _now() {
    final now = DateTime.now(), since = _heldSince;
    return now.subtract(since == null ? _heldFor : _heldFor + now.difference(since));
  }

  void _tellHeld(bool held) {
    _held?.complete(held);
    _held = null;
  }

  /// Asks the run to hold still; true once it does, false when it ended, stopped or went on before that
  Future<bool> hold() async {
    if (isStopped) return false;
    if (_gate != null && _heldSince != null) return true;
    if (_gate == null) {
      _gate = Completer<void>();
      if (!_holdAsked.isCompleted) _holdAsked.complete();
    }
    return (_held ??= Completer<bool>()).future;
  }

  /// Goes on: closes BIST's own UI, waits until it is off the screen, then lets the steps run
  void resume() {
    final gate = _gate;
    if (gate == null) return;
    _gate = null;
    _opening = gate;
    _holdAsked = Completer<void>();
    _tellHeld(false);
    BistOwnUi.closeAll();
    unawaited(
      BistTouch.wait(BistTouch.settle).then((_) {
        if (identical(_opening, gate)) _opening = null;
        gate.complete();
      }),
    );
  }

  /// Stays here while the run is paused. Not with a finger on the screen: a press would turn into a long press
  Future<void> _hold() async {
    if (isStopped || BistTouch.isDown || (_gate == null && _opening == null)) return;
    await (_holding ??= _holdStill().whenComplete(() => _holding = null));
  }

  Future<void> _holdStill() async {
    _heldSince = DateTime.now();
    while (!isStopped) {
      final gate = _opening ?? _gate;
      if (gate == null) break;
      if (_opening == null) _tellHeld(true);
      await Future.any([gate.future, _stopAsked.future]);
    }
    _heldFor += DateTime.now().difference(_heldSince!);
    _heldSince = null;
  }

  /// Between two looks at the screen: waits [d], and as long as the run is paused
  Future<void> _poll(Duration d) async {
    await Future<void>.delayed(d);
    await _hold();
  }

  /// Above 0 while cleanup runs (`after`): [stop] does not cut it
  int _cleaning = 0;

  /// The run was stopped: no step may start or wait any longer, but for cleanup
  bool get _halted => isStopped && _cleaning == 0;

  /// A step was cut short, or not run, because of [stop]
  bool _wasCut = false;

  /// Whether a step may go on waiting until [end]
  bool _waits(DateTime end) => !_halted && _now().isBefore(end);

  /// Runs cleanup, which [stop] does not cut
  Future<T> _clean<T>(Future<T> Function() body) async {
    _cleaning++;
    try {
      return await body();
    } finally {
      _cleaning--;
    }
  }

  /// Waits [d], or until the run is stopped. [holds]: a pause does not count. [or]: ends the wait too
  Future<void> _pause(Duration d, {bool holds = true, Future<void>? or}) async {
    final until = _now().add(d);
    var left = d, ended = false;
    final other = or?.then((_) => ended = true);
    while (true) {
      final end = Completer<void>();
      final timer = Timer(left, end.complete);
      await Future.any([end.future, if (_cleaning == 0) _stopAsked.future, if (holds) _holdAsked.future, ?other]);
      timer.cancel();
      if (ended || end.isCompleted || _halted) break;
      await _hold();
      left = until.difference(_now());
      if (left <= Duration.zero) break;
      if (_holdAsked.isCompleted) holds = false; // stopped, or a finger is down: nothing holds here
    }
    if (_halted) _wasCut = true;
  }

  bool get _isDeep => result.mode == BistRunMode.deep;

  _BistExecutor(this.bist, this.result, [this.settings = const {}]) {
    _stopLogs = _p.listenLogs(_logs.add);
    _stopOwnLogs = bist._listenOwnLogs(_logs.add);
  }

  /// Creates the folder of this run: `tempDir/bist/<yyyy-MM-dd HH-mm-ss>` (` (2)`… when it exists)
  Future<void> open() async {
    _appErrors.start();
    try {
      final path = await runOpenDir(_p.tempDir, result.time, kBistRunningMarker, jsonEncode({'run': bist.numberOf(result.unit), 'name': result.unit.name}));
      _runDir = path;
      result.dir = path;
    } catch (e) {
      debugPrint('[BIST] cannot create the result folder: $e');
    }
  }

  /// Folder of [r] (created on first use)
  String? _caseDir(BistResult r) {
    final run = _runDir;
    if (run == null) return null;
    final dir = runEnsureCaseDir(run, r.number);
    if (dir != null && r.dir == null) r.dir = dir;
    return dir;
  }

  /// Appends [line] to `<phase>.log` of [r]
  void _write(BistResult r, String phase, String line) {
    final dir = _caseDir(r);
    if (dir == null) return;
    try {
      runAppendLog(dir, phase, line);
    } catch (_) {}
  }

  /// Writes `app_errors.log` of [r], one error a line
  void _writeAppErrors(BistResult r) {
    if (r.appErrors.isEmpty) return;
    final dir = _caseDir(r);
    if (dir == null) return;
    try {
      runWriteText(dir, 'app_errors.log', '${r.appErrors.join('\n')}\n');
    } catch (_) {}
  }

  /// Writes `error.log` of [r] (only the error)
  void _writeError(BistResult r) {
    final dir = _caseDir(r);
    if (dir == null || r.error == null) return;
    try {
      runWriteText(dir, 'error.log', '${r.error}\n');
    } catch (_) {}
  }

  /// Moves what a suite's `pre` left (log lines, screenshots) into the folder of [r]
  void _flushPending(BistResult r) {
    for (final (phase, line) in _pendingLines) {
      _write(r, phase, line);
    }
    _pendingLines.clear();
    final dir = _caseDir(r);
    for (final (name, fromPath) in _pendingShots) {
      try {
        if (dir != null) runMoveFile(fromPath, '$dir/$name');
      } catch (_) {}
    }
    _pendingShots.clear();
  }

  void close() {
    _appErrors.stop();
    try {
      if (_runDir != null) runRemoveMarker(_runDir!, kBistRunningMarker);
    } catch (_) {}
    _perfOff();
    _stopLogs?.call();
    _stopOwnLogs?.call();
    if (_pickUsed) unusedFiles = _p.closePickFiles();
    _api.endRun();
  }

  // ==== Tree ====

  /// Running a part of a script: what runs – the node, the items before it in its sequences, what they need
  /// ([BistUnit.needs]). `null`: everything.
  Set<BistUnit>? _only;

  /// Whether [u] runs: it is in [_only], or inside / above a node of it
  bool _inScope(BistUnit u) {
    final only = _only;
    if (only == null) return true;
    final path = u.path;
    return path.any(only.contains) || only.any((o) => o.path.contains(u));
  }

  /// What runs when only [targets] are run
  Set<BistUnit> _scopeOf(List<BistUnit> targets) {
    final scope = Set<BistUnit>.identity();
    void add(BistUnit u) {
      if (!scope.add(u)) return;
      void needsOf(BistUnit x) {
        for (final n in _neededBy(x)) {
          add(n);
        }
      }

      void inside(BistUnit x) {
        needsOf(x);
        if (x is BistSuite) x.units.forEach(inside);
      }

      inside(u);
      for (final x in u.path) {
        needsOf(x);
        final p = x.parent;
        if (p is BistSequence) p.units.takeWhile((s) => !identical(s, x)).forEach(add);
      }
    }

    targets.forEach(add);
    return scope;
  }

  Iterable<BistUnit> _neededBy(BistUnit u) => u.needs.map((n) => u.path.first.findId(n)).nonNulls;

  /// The first unit [u] needs that has not passed in this run (`null`: it can run)
  BistUnit? _missingNeed(BistUnit u) {
    for (final n in _neededBy(u)) {
      final cases = n is BistSuite ? n.cases : [n as BistCase];
      if (cases.any((c) => !const {BistStatus.passed, BistStatus.review}.contains(result.find(c)?.status))) return n;
    }
    return null;
  }

  /// Why [u] is not for the language, screen size of this run (`null`: it is), or for what it needs
  String? _notHere(BistUnit u) {
    final v = result.variant;
    if (v == null) return null;
    final sizes = u.effectiveSizes;
    if (v.size != null && sizes.isNotEmpty && !sizes.contains(v.size!.name)) return 'Only for ${sizes.join(', ')}, not ${v.size!.name}';
    final own = u.locale, base = result.unit.script?.locale;
    // In the language of the first run it is switched to, as there
    final other = v.locale != null && base != null && !sameLocale(v.locale!, base);
    if (!_isFirst && other && own != null && !sameLocale(own, base) && !sameLocale(own, v.locale!)) return 'Only for $own, not ${v.locale}';
    for (final n in _neededBy(u)) {
      final cases = n is BistSuite ? n.cases : [n as BistCase];
      if (cases.isNotEmpty && cases.every((c) => result.find(c)?.status == BistStatus.notApplicable)) return 'Needs "${n.name}", which is not for this run';
    }
    return null;
  }

  /// Marks [u] "Blocked" when a unit it needs has not passed; true when it did
  bool _blockedByNeed(BistUnit u) {
    final need = _missingNeed(u);
    if (need == null) return false;
    _mark(u, BistStatus.blocked, 'Blocked: needs "${need.name}", which did not pass');
    return true;
  }

  /// Runs [target] of the tree [root], or only the nodes [only] in it, and what they need first. Returns false when a
  /// test failed.
  Future<bool> runTarget(BistUnit root, BistUnit target, [Iterable<BistUnit>? only]) async {
    final part = only?.toList() ?? (identical(root, target) ? null : [target]);
    if (root is BistScript) return _execScript(root, part);
    return _within(part, () => _exec(root));
  }

  /// Runs [body] limited to [part] of the tree and what it needs (`null`: everything)
  Future<bool> _within(List<BistUnit>? part, Future<bool> Function() body) async {
    _only = part == null ? null : _scopeOf(part);
    try {
      return await body();
    } finally {
      _only = null;
    }
  }

  /// Runs [node] (the nodes in it that are in scope). Returns false when a test failed.
  Future<bool> _exec(BistUnit node) async {
    if (_notHere(node) case final why?) {
      _mark(node, BistStatus.notApplicable, why);
      return true;
    }
    if (_blockedByNeed(node)) return false;
    if (node.manual != null) {
      _mark(node, BistStatus.manual, node.manual);
      return true;
    }
    if (node is BistCase && bist.skipTester && node.needsTester) {
      _mark(node, BistStatus.skipped, 'Skipped: needs a tester');
      return true;
    }
    if (node is BistCase) return _execCase(node);

    final g = node as BistSuite;
    final (old, err) = await _enterLocale(g);
    if (err != null) {
      _mark(g, BistStatus.preFailed, err);
      return false;
    }
    try {
      return await _execSuite(g);
    } finally {
      await _leaveLocale(old);
    }
  }

  /// The script: not for this app → "Not applicable"; else its `pre` units once, the units (like a suite), its `after`
  /// units (always). A `pre` unit fails → the units are "Blocked". Running a `pre` / `after` unit alone runs only it.
  Future<bool> _execScript(BistScript s, List<BistUnit>? part) async {
    void mark(BistStatus status, String reason) {
      for (final u in part ?? [s]) {
        _mark(u, status, reason);
      }
    }

    final na = bist.notForApp(s);
    if (na != null) {
      mark(BistStatus.notApplicable, na);
      return true;
    }
    final (old, err) = await _enterLocale(s);
    if (err != null) {
      mark(BistStatus.preFailed, err);
      return false;
    }
    try {
      if (part != null && part.length == 1 && s.isSetup(part.single)) {
        return await _within(part, () => _exec(part.single.path[1]));
      }
      var ok = true;
      for (final u in s.preUnits) {
        if (await _exec(u)) continue;
        ok = false;
        final failed = lastError;
        mark(BistStatus.blocked, 'Blocked: pre "${u.name}" failed${failed == null ? '' : ' ($failed)'}');
        break;
      }
      if (ok) {
        ok = await _within(part, () async {
          final errors = _AppErrors()..start();
          if (!_isFirst) _variantErrors = errors;
          final bool written;
          try {
            written = await _execSuite(s);
          } finally {
            errors.stop();
          }
          if (errors.found.isNotEmpty && _isFirst) result.warnings.add('App errors while the written tests ran: ${errors.found.take(5).join(' | ')}');
          if (!_isDeep || isStopped) return written;
          _knownErrors.addAll(errors.found);
          return await _deep(s, part) && written;
        });
      }
      for (final u in s.afterUnits) {
        ok = await _clean(() => _exec(u)) && ok;
      }
      return ok;
    } finally {
      await _leaveLocale(old);
    }
  }

  Future<bool> _execSuite(BistSuite g) async {
    final scope = g.runOrder.where(_inScope).toList();

    if (g is BistSequence) {
      if (!await _actions(g.pre, g, 'pre')) {
        for (final c in scope) {
          _mark(c, BistStatus.preFailed, lastError);
        }
        await _actions(g.after, g, 'after', always: true);
        return false;
      }
      var ok = true;
      BistUnit? left; // left to a tester: what comes after it builds on what it does
      for (final c in scope) {
        if (_halted) break;
        if (!ok || left != null) {
          _mark(c, BistStatus.skipped, ok ? 'Skipped: "${left!.name}" before it in the sequence needs a tester' : 'A previous item in the sequence failed');
          continue;
        }
        if (c is BistCase && c.manual == null && bist.skipTester && c.needsTester) left = c;
        ok = await _exec(c);
      }
      await _actions(g.after, g, 'after', always: true);
      return ok;
    }

    var ok = true;
    for (final c in scope) {
      if (_halted) break;
      if (_notHere(c) != null) {
        await _exec(c); // before the pre actions of the suite
        continue;
      }
      if (_blockedByNeed(c)) {
        ok = false;
        continue;
      }
      if (!await _actions(g.pre, g, 'pre')) {
        _mark(c, BistStatus.preFailed, lastError);
        ok = false;
      } else {
        ok = await _exec(c) && ok;
      }
      await _actions(g.after, g, 'after', always: true);
    }
    return ok;
  }

  Future<bool> _execCase(BistCase u) async {
    if (_halted) return false;
    _wasCut = false;
    final r = _case = result.node(u, bist.numberOf)..status = BistStatus.running;
    _flushPending(r);
    _setLast(u, BistStatus.running);
    bist._changed();
    bist.currentCase.value = u;
    _caseStart = DateTime.now();
    final began = _now();
    _stepStarts.clear();

    if (_isDeep) _startScreens[u] = (name: _BistScreen.name(_route()), route: _route());
    var status = BistStatus.passed;
    final (old, localeError) = await _enterLocale(u);
    final started = _appLocale();
    if (localeError != null) {
      // Wrong language and no way to switch: no step run (every text step would fail for nothing)
      status = BistStatus.preFailed;
      lastError = localeError;
    } else if (!await _actions(u.pre, u, 'pre')) {
      status = BistStatus.preFailed;
    } else if (!await _actions(u.steps, u, 'step')) {
      status = BistStatus.failed;
    }
    if (_wasCut) {
      status = BistStatus.skipped;
      r.error = _stoppedText;
    } else if (status != BistStatus.passed) {
      r.error = lastError;
      _writeError(r);
    }
    if (status == BistStatus.passed) {
      if (_looks[r] case final looks?) {
        status = BistStatus.review;
        r.error = looks.join('\n');
      }
    }
    if (localeError == null) {
      await _actions(u.after, u, 'after', always: true);
      // Stopped between two `locale` steps: the next test must not get the language of this one
      final now = _appLocale();
      if (status != BistStatus.passed && started != null && now != null && !sameLocale(now, started)) await _leaveLocale(started);
      await _leaveLocale(old);
    }

    r
      ..appErrors = [for (final e in _appErrors.take()) _mask(e)]
      ..duration = _now().difference(began)
      ..status = status;
    _writeAppErrors(r);
    Bist._print({
      'case': r.number,
      'name': u.name,
      'status': status.name,
      'error': ?r.error,
      if (r.appErrors.isNotEmpty) 'appErrors': r.appErrors,
      'dir': ?r.dir,
    });
    _setLast(u, status);
    bist.currentCase.value = null;
    result.changed();
    bist._changed();
    return !status.isFailure;
  }

  /// Sets the status of every test in [c] (without running them)
  void _mark(BistUnit c, BistStatus status, String? reason) {
    if (_halted) return; // not run because the run was stopped
    for (final u in c is BistCase ? [c] : (c as BistSuite).cases.where(_inScope)) {
      final r = result.node(u, bist.numberOf)
        ..error = reason
        ..status = status;
      _setLast(u, status);
      if (_pendingLines.isNotEmpty || _pendingShots.isNotEmpty) _flushPending(r);
      if (status.isFailure) _writeError(r);
      Bist._print({'case': r.number, 'name': u.name, 'status': status.name, 'reason': ?reason, 'dir': ?r.dir});
    }
    result.changed();
  }

  /// Runs the actions in order, stops at a failing one ([always]: runs them all – cleanup). True when all passed.
  Future<bool> _actions(List<BistAction> list, BistUnit owner, String phase, {bool always = false}) =>
      always ? _clean(() => _runActions(list, owner, phase, always: true)) : _runActions(list, owner, phase);

  Future<bool> _runActions(List<BistAction> list, BistUnit owner, String phase, {bool always = false}) async {
    final old = _phase;
    _phase = phase;
    var ok = true;
    for (var i = 0; i < list.length; i++) {
      final label = phase == 'step' ? '${i + 1}' : '$phase${i + 1}';
      if (_isDeep && phase == 'step' && owner is BistCase) _scanForm(owner, i);
      final rs = await _runStep(owner, list[i], label, 1);
      ok = ok && rs;
      if (rs && !_isFirst && phase == 'step' && _case != null) await _lookOver(_case!, label);
      if (!rs && !always) break;
    }
    BistTouch.release();
    _phase = old;
    return ok;
  }

  /// Runs [c] inside a `runTest` action (no separate test row in Test results); a whole script: its units only
  Future<bool> _execInline(BistUnit c, String prefix, int depth) async {
    if (_notHere(c) case final why?) {
      lastError = 'runTest "${c.name}": $why';
      return false;
    }
    if (c is BistScript) {
      final na = bist.notForApp(c);
      if (na != null) {
        lastError = 'runTest "${c.name}": $na';
        return false;
      }
    }
    final need = c is BistScript ? null : _missingNeed(c);
    if (need != null) {
      lastError = 'runTest: "${c.name}" needs "${need.name}", which has not passed in this run';
      return false;
    }
    if (c.manual != null) {
      lastError = 'runTest: "${c.name}" needs a tester (${c.manual})';
      return false;
    }
    final (old, err) = await _enterLocale(c);
    if (err != null) {
      lastError = 'runTest "${c.name}": $err';
      return false;
    }
    try {
      return await _execInlineBody(c, prefix, depth);
    } finally {
      await _leaveLocale(old);
    }
  }

  Future<bool> _execInlineBody(BistUnit c, String prefix, int depth) async {
    Future<bool> run(List<BistAction> list, String phase, {bool always = false}) async {
      if (always && _cleaning == 0) return _clean(() => run(list, phase, always: true));
      var ok = true;
      for (var i = 0; i < list.length; i++) {
        final rs = await _runStep(c, list[i], '$prefix$phase${i + 1}', depth);
        ok = ok && rs;
        if (!rs && !always) break;
      }
      return ok;
    }

    if (c is BistCase) {
      final ok = await run(c.pre, 'pre') && await run(c.steps, '');
      await run(c.after, 'after', always: true);
      return ok;
    }
    final g = c as BistSuite;
    var ok = true;
    if (g is BistSequence && !await run(g.pre, 'pre')) return false;
    for (var i = 0; i < g.units.length && (ok || g is! BistSequence); i++) {
      if (g is! BistSequence && !await run(g.pre, 'pre')) {
        ok = false;
        continue;
      }
      ok = await _execInline(g.units[i], '$prefix${i + 1}.', depth) && ok;
      if (g is! BistSequence) await run(g.after, 'after', always: true);
    }
    if (g is BistSequence) await run(g.after, 'after', always: true);
    return ok;
  }

  // ==== Language ====

  /// Language [u] itself asks for: its `locale`; that of the run where the script, or [u], says the one the script is written for
  String? _localeOf(BistUnit u) {
    final own = u.locale, run = result.variant?.locale, base = result.unit.script?.locale;
    if (run == null) return own;
    if (identical(u, result.unit)) return run;
    return own != null && base != null && sameLocale(own, base) ? run : own;
  }

  /// Puts the app in the own `locale` of [u] (if any and different). Returns (the language to switch back to after [u],
  /// error): the error when the app is in another language and cannot switch – then nothing of [u] may run.
  Future<(String?, String?)> _enterLocale(BistUnit u) async {
    final want = _localeOf(u);
    if (want == null) return (null, null);
    final now = _appLocale();
    if (now != null && sameLocale(now, want)) return (null, null);
    final String? got;
    try {
      got = await _p.switchLocale(want);
    } on BistUnsupportedError {
      return (
        null,
        'The script is written for locale "$want" but the app is in "${now ?? 'an unknown language'}" and cannot switch '
            '(BistProvider.switchLocale) – nothing run. Switch the device / app language, or implement switchLocale',
      );
    } catch (e) {
      return (null, 'locale "$want": $e – nothing run');
    }
    if (got != null && !sameLocale(got, want)) return (null, 'locale "$want": the app is still in "$got" – nothing run');
    Bist._print({'unit': bist.numberOf(u), 'locale': want, 'was': ?now});
    return (now, null);
  }

  /// Switches back to [old] (the language before a unit with `locale`)
  Future<void> _leaveLocale(String? old) async {
    if (old == null) return;
    try {
      await _p.switchLocale(old);
    } catch (e) {
      debugPrint('[BIST] cannot switch the language back to $old: $e');
    }
  }

  String? _appLocale() {
    try {
      return _p.currentLocale;
    } catch (_) {
      return null;
    }
  }

  /// Why a step that finds by text may have failed: the app shows another language than the script is written for
  String? _localeHint(BistUnit owner, BistAction step) {
    final want = owner.path.reversed.map(_localeOf).nonNulls.firstOrNull;
    if (want == null || step.label == null || step.id != null) return null;
    final now = _appLocale();
    if (now == null || sameLocale(now, want)) return null;
    return 'the app is in locale "$now", the script is written for "$want": texts are translated (find by id, or switch with locale)';
  }

  Future<bool> _runStep(BistUnit owner, BistAction step, String label, int depth, {bool nested = false}) async {
    final outer = _owner;
    _owner = owner;
    try {
      return await _runStep1(owner, step, label, depth, nested: nested);
    } finally {
      _owner = outer;
    }
  }

  Future<bool> _runStep1(BistUnit owner, BistAction step, String label, int depth, {bool nested = false}) async {
    await _hold();
    if (_halted) {
      _wasCut = true;
      lastError = _stoppedText;
      return false;
    }
    final start = DateTime.now();
    final logStart = _prevStepStart;
    _prevStepStart = start;
    if (_phase == 'step') _stepStarts.putIfAbsent(label, () => start);
    final errorCount = _logs.where((e) => e.isError).length;
    lastError = null;
    _info = null;
    _snapText = null;
    // Placeholders replaced once, before the step runs: it runs with the values and the logs show them
    // (`tap id "text-size-xlarge"`, not `{{data.coChu}}`); values from tc() show as •••• in the logs
    final template = step;
    final shown = _resolve(step, hideSecrets: true);
    step = _resolve(step);

    String? error;
    if (owner.isWrites && step.cmd != 'server' && _p.isProduction) {
      error = 'Production server: scripts that write data only run on a non-production server (${_p.serverName ?? 'current server'})';
    } else {
      try {
        if (step.cmd == 'runTest') {
          error = await _runTest(owner, step, template, label, depth);
        } else if (step.cmd == 'loop' || step.cmd == 'loopWhile') {
          error = await _loop(owner, step, label, depth);
        } else if (step.cmd == 'if') {
          error = await _if(owner, step, label, depth);
        } else {
          // The step's timeout covers everything it does: waiting for the screen to calm down, finding, scrolling
          final limit = Duration(milliseconds: step.timeout ?? 5000);
          // (not with a finger on the screen: the wait would turn a press into a long press)
          if (!BistTouch.isDown) await _waitIdle(max: limit ~/ 4 < const Duration(seconds: 2) ? limit ~/ 4 : const Duration(seconds: 2));
          error = await _exec1(step, logStart, limit - DateTime.now().difference(start));
        }
      } on BistUnsupportedError catch (e) {
        error = '${e.message}';
      } catch (e, trace) {
        error = 'Exception: $e';
        debugPrint('[BIST] ${owner.name} $label: $e\n$trace');
      }
    }

    if (error != null && _halted) {
      _wasCut = true;
      error = _stoppedText;
    } else if (error != null && kFindCommands.contains(step.cmd)) {
      final hint = _localeHint(owner, step);
      if (hint != null) error = '$error ($hint)';
    }
    final newErrors = _logs.where((e) => e.isError).skip(errorCount).map((e) => e.tag).toSet().take(5).toList();
    // Values typed into password inputs never leave the runner (log files, `BIST|` lines, results, MCP)
    if (error != null) error = _mask(error);
    final screen = error != null && !_halted && step.cmd != 'runTest' ? _screenTexts().map(_mask).toList() : const <String>[];
    final cmd = _mask([shown.describe(), ?_info].join(' → '));
    // Step id in the file names / log lines: `2`, `1` (of pre1), `2.1.3` (inside runTest); a suite's actions: `<suite>_<n>`
    var id = _phase != 'step' && label.startsWith(_phase) ? label.substring(_phase.length) : label;
    if (owner is BistSuite) id = '${bist.numberOf(owner)}_$id';
    // A suite's pre: goes to the next test; anything else: the test running / just run
    final target = _case == null || (owner is BistSuite && _phase == 'pre') ? null : _case;
    final shotName = 'shot_${_phase}_$id.jpg';
    final shotPath = bist.screenshots && (error != null && !_halted || step.shot) ? await _shot(target, shotName) : null;
    final snapName = 'snapshot_${_phase}_$id.txt';
    final snapPath = _snapText == null ? null : _saveText(target, snapName, _snapText!);
    final line = [
      '$id ${error == null ? '✓' : '✗'} $cmd',
      if (shown.note != null) '   note: ${shown.note}',
      if (error != null) '   → $error',
      if (newErrors.isNotEmpty) '   app errors: ${newErrors.join(', ')}',
      if (screen.isNotEmpty) '   screen: ${screen.join(' | ')}',
      if (shotPath != null) '   shot: $shotName',
      if (snapPath != null) '   snapshot: $snapName',
    ].join('\n');
    if (target == null) {
      _pendingLines.add((_phase, line));
    } else {
      _write(target, _phase, line);
    }
    Bist._print({
      'unit': bist.numberOf(owner),
      'step': label,
      'cmd': cmd,
      'ok': error == null,
      'error': ?error,
      'note': ?shown.note,
      if (newErrors.isNotEmpty) 'appErrors': newErrors,
      'shot': ?shotPath,
      'snapshot': ?snapPath,
      if (screen.isNotEmpty) 'screen': screen,
    });

    if (error == null) return true;
    if (!nested && !_halted && step.onError.isNotEmpty) {
      var ok = true;
      for (var j = 0; j < step.onError.length && ok; j++) {
        ok = await _runStep(owner, step.onError[j], '$label.e${j + 1}', depth, nested: true);
      }
      if (ok) return true;
    }
    lastError = error;
    return false;
  }

  /// [step] with its placeholders replaced, [template] as written (`runTest('login.{{data.account}}')`). The script of
  /// [owner] is searched first, then the other ones.
  Future<String?> _runTest(BistUnit owner, BistAction step, BistAction template, String label, int depth) async {
    final c = bist.find(step.script!, near: owner);
    if (c == null) {
      final from = template.script == step.script ? '' : ' (from "${template.script}")';
      final left = kTestValuePattern.hasMatch(step.script!) ? ' – a placeholder has no value (data / run settings)' : '';
      return 'No test: "${step.script}"$from$left';
    }
    // 5: test → shared step (open profile) → login.<role> → logout → … (guard against a runTest loop)
    if (depth >= 5) return 'runTest nested more than 5 levels: ${step.script}';
    final ok = await _execInline(c, '$label.', depth + 1);
    return ok ? null : 'Failed in ${step.script}: $lastError';
  }

  // ==== Commands ====

  /// Runs one command; [left]: what remains of the step's timeout
  Future<String?> _exec1(BistAction step, DateTime logStart, Duration left) async {
    final timeout = left < const Duration(milliseconds: 100) ? const Duration(milliseconds: 100) : left;
    final q = _Query.of(step, _value);
    switch (step.cmd) {
      case 'tap':
      case 'tapLong':
      case 'tapDouble':
        final (e, err) = await _find(q, timeout, hittable: true);
        if (e == null) return err;
        await _hideKeyboardIfCovering(e);
        final name = q.describe();
        if (step.cmd == 'tapLong') return BistTouch.longPress(e, name: name);
        return step.cmd == 'tapDouble' ? BistTouch.doubleTap(e, name: name) : BistTouch.tap(e, name: name);

      case 'compare' || 'and' || 'or' || 'not':
        final (:ok, :error) = await _holds(step);
        return ok ? null : error ?? 'Not true: ${step.describe()}';

      case 'hover':
        final (e, err) = await _find(q, timeout, hittable: true);
        if (e == null) return err;
        return BistTouch.hover(e, name: q.describe());

      case 'touchDown':
        final (e, err) = await _find(q, timeout, hittable: true);
        if (e == null) return err;
        await _hideKeyboardIfCovering(e);
        return BistTouch.down(e, name: q.describe());

      case 'touchMove':
        final dx = step['dx'] as num?, dy = step['dy'] as num?;
        if (dx != null || dy != null) return BistTouch.moveBy(Offset((dx ?? 0).toDouble(), (dy ?? 0).toDouble()));
        if (!BistTouch.isDown) return 'No finger on the screen (touchDown first)';
        final (e, err) = await _find(q, timeout, hittable: false);
        if (e == null) return err;
        return BistTouch.moveOff(e, name: q.describe());

      case 'touchUp':
        return BistTouch.up();

      case 'input':
        return _input(q, _value(step.value!), timeout);

      case 'inputDate':
      case 'inputDateRange':
        return _inputDate(q, step, timeout);

      case 'getText':
        final (e, err) = await _find(q, timeout, hittable: false);
        if (e == null) return err;
        final text = _textOfElement(e);
        if (text == null) return 'Cannot read the text of ${q.describe()}';
        return _setVar(step, text);

      case 'getLog':
        final tag = _value(step.tag!);
        final end = _now().add(timeout);
        while (true) {
          final (found, v) = _findLog(tag, step.level?.name, step.dataPath == null ? null : _value(step.dataPath!));
          if (found) return v == null ? 'Log "$tag" has no ${step.dataPath}' : _setVar(step, v);
          if (!_waits(end)) return 'No log: $tag';
          await _poll(const Duration(milliseconds: 100));
        }

      case 'getEnv':
        final key = _value(step.key!);
        final v = _env(key);
        if (v == null) return 'No value: $key';
        if (step.value != null) {
          final expected = _value(step.value!);
          if (v.trim().toLowerCase() != expected.trim().toLowerCase()) return '$key = "$v" ≠ "$expected"';
        }
        return _setVar(step, v);

      case 'log':
        _info = _value(step.message!);
        return null;

      case 'toast':
        final msg = _value(step.message!);
        _p.toast(msg);
        _info = msg;
        return null;

      case 'confirm':
      case 'ask':
        return _askTester(step, Duration(milliseconds: step.timeout ?? 300000));

      case 'pickFile':
        _pickUsed = true;
        _info = await _p.addPickFile(_value(step.url!), name: step.name == null ? null : _value(step.name!));
        return null;

      case 'randInt':
        final v = step.min! + _random.nextInt(step.max! - step.min! + 1);
        return _setVar(step, '$v');

      case 'randText':
        final chars = step.chars ?? 'abcdefghijklmnopqrstuvwxyz0123456789';
        final len = step.minLength! + _random.nextInt(step.maxLength! - step.minLength! + 1);
        return _setVar(step, String.fromCharCodes(List.generate(len, (_) => chars.codeUnitAt(_random.nextInt(chars.length)))));

      case 'expect':
        if (!q.hasTarget) return _waitRoute(q.route!, timeout, equal: true, match: step.match);
        if (step.count != null) return _waitCount(q, step, timeout, equal: true);
        final (e, err) = await _find(q, timeout, hittable: false, asIs: _asIs(step), where: _stateCheck(step), stateOf: (e) => _stateOf(e, step));
        return e == null ? err : null;

      case 'notExpect':
        if (!q.hasTarget) return _waitRoute(q.route!, timeout, equal: false, match: step.match);
        if (step.count != null) return _waitCount(q, step, timeout, equal: false);
        final state = _stateCheck(step);
        if (state != null) {
          // With state conditions: the widget must be there, but not meet them
          final (e, err) = await _find(
            q,
            timeout,
            hittable: false,
            asIs: _asIs(step),
            where: (e) => !state(e),
            whereLabel: 'Still meets the condition',
            stateOf: (e) => _stateOf(e, step),
          );
          return e == null ? err : null;
        }
        final end = _now().add(timeout);
        while (_waits(end)) {
          if (_visible(_match(q)).isEmpty) return null;
          await _poll(const Duration(milliseconds: 100));
        }
        return 'Still visible: ${q.describe()}';

      case 'back':
        if (!await _p.back()) return 'Cannot go back';
        await BistTouch.wait(BistTouch.settle);
        return null;

      case 'swipe':
        return _swipe(step.direction!, q, timeout);

      case 'wait':
        await _pause(Duration(milliseconds: step.ms ?? 0));
        return null;

      case 'toBackground':
        try {
          _lifecycle(AppLifecycleState.paused);
          // In the background the app draws nothing, BIST's own box neither: held at the next step
          await _pause(Duration(milliseconds: step.ms ?? 0), holds: false);
        } finally {
          _lifecycle(AppLifecycleState.resumed);
        }
        await BistTouch.wait(BistTouch.settle);
        return null;

      case 'perf':
        return _perf(step);

      case 'nav':
        final path = _value(step.path!);
        final before = _route();
        await _p.go(path.startsWith('/') ? path : '/$path');
        final end = _now().add(timeout);
        DateTime? movedAt;
        while (_waits(end)) {
          final now = _route();
          if (_trimRoute(now) == _trimRoute(path)) return null;
          // Redirected (`/m/12` → `/sounds/12`): another route than before, stable for 500 ms, and not an error page
          if (now != before && now.isNotEmpty && !_errorRoute(now)) {
            movedAt ??= DateTime.now();
            if (DateTime.now().difference(movedAt) >= const Duration(milliseconds: 500)) {
              _info = 'redirected to $now';
              return null;
            }
          } else {
            movedAt = null;
          }
          await _poll(const Duration(milliseconds: 100));
        }
        return 'Unknown route: $path (now on ${_route()})';

      case 'server':
        return _p.switchServer(_value(step.name!), timeout);

      case 'toggle':
        final id = _value(step.id!);
        final on = step['on'] == true;
        final all = _p.toggles;
        final t = all.where((t) => t.id == id).firstOrNull;
        if (t == null)
          return 'No toggle "$id" (${all.isEmpty ? 'the app declares none: BistProvider.toggles' : 'toggles: ${all.map((t) => t.id).join(', ')}'})';
        await t.write(on);
        await BistTouch.wait(BistTouch.settle);
        if (t.read() != on) return 'toggle "$id": still ${on ? 'off' : 'on'} after switching';
        _info = 'toggle $id ${on ? 'on' : 'off'}';
        return null;

      case 'snapshot':
        final lines = _snapLines();
        _snapText = _mask(_BistScreen.fileText(_p, _BistScreen.name(_p.currentRoute), lines));
        _info = '${lines.length} elements';
        return null;

      case 'locale':
        final want = _value(step.value!);
        final got = await _p.switchLocale(want);
        if (got != null && !sameLocale(got, want)) return 'locale "$want": the app is in "$got"';
        _info = 'locale ${got ?? want}';
        return null;

      case 'mockApi':
        if (!step.enable) {
          _info = 'off (enable: false): ${step.api} goes to the real API';
          return null;
        }
        _api.add(
          _ApiMock(_value(step.api!), step.status ?? 200, step.body == null ? null : _value(step.body!), step.delay, step.times, step.method, keep: step.keep),
        );
        _info = 'mock ${step.method ?? '*'} ${step.api} → ${step.status ?? 200}${step.keep ? ' (kept after the run: resetApi removes it)' : ''}';
        return null;

      case 'offline':
        _api.setOffline(step.on, keep: step.keep);
        if (step.on && step.keep) _info = 'kept after the run: offline(on: false) or resetApi ends it';
        return null;

      case 'resetApi':
        _api.reset();
        return null;

      case 'expectLog':
        final tag = _value(step.tag!);
        final since = switch (step.since) {
          'run' => startTime,
          'case' => _caseStart ?? startTime,
          final int n => _stepStarts['$n'],
          _ => logStart,
        };
        if (since == null) return 'expectLog since ${step.since}: step ${step.since} has not run in this test';
        final end = _now().add(timeout);
        while (_waits(end)) {
          final hit = _logs.where((e) => !e.time.isBefore(since) && e.tag.contains(tag) && (step.level == null || e.level == step.level!.name));
          if (hit.isNotEmpty) return null;
          await _poll(const Duration(milliseconds: 100));
        }
        return 'No log: $tag${step.level == null ? '' : ' (${step.level!.name})'}';
    }
    return 'Unknown command: ${step.cmd}';
  }

  String _route() => _p.currentRoute ?? '';

  /// Route of an error / not found page (a `nav` that ends there is not a redirect)
  static bool _errorRoute(String r) => RegExp(r'(^|/)(error|404|not[-_]?found)(/|$|\?)', caseSensitive: false).hasMatch(r);

  /// Waits until the current route is (not) [route]: `exact` compares without the slashes around, `contains` / `regex`
  /// look in the whole route (`/sounds/12?tab=1`)
  Future<String?> _waitRoute(String route, Duration timeout, {required bool equal, TextMatch match = TextMatch.exact}) async {
    final r = _trimRoute(_value(route));
    final re = match == TextMatch.regex ? RegExp(_value(route)) : null;
    bool on() => switch (match) {
      TextMatch.exact => _trimRoute(_route()) == r,
      TextMatch.contains => _route().contains(_value(route)),
      TextMatch.regex => re!.hasMatch(_route()),
    };
    final end = _now().add(timeout);
    while (_waits(end)) {
      if (on() == equal) return null;
      await _poll(const Duration(milliseconds: 100));
    }
    final want = match == TextMatch.exact ? '/$r' : '${match.name} "${_value(route)}"';
    return equal ? 'Route: ${_route()} ≠ $want' : 'Still on route $want';
  }

  Future<String?> _input(_Query q, String value, Duration timeout) async {
    Element? field;
    if (!q.hasTarget) {
      field = _all((e) => e.widget is EditableText && (e.widget as EditableText).focusNode.hasFocus).firstOrNull;
      if (field == null) return 'Not found: the focused input';
    } else {
      final (e, err) = await _find(q, timeout, hittable: false, input: true);
      if (e == null) return err;
      field = e;
      await _waitPageIn(field, timeout);
    }
    final name = q.describe();
    // A field under the keyboard (after typing in the one above): close it, the tap that focuses the field opens it again
    await _hideKeyboardIfCovering(field);
    // On screen but under something (a bottom button bar over the end of a form): bring it to the middle first
    if (!BistTouch.isHittable(field) && Scrollable.maybeOf(field) != null) {
      await Scrollable.ensureVisible(field, alignment: .5);
      await BistTouch.wait(BistTouch.settle);
    }

    final target = BistTouch.findEditableText(field) ?? _editableNear(field);
    if (target?.widget case EditableText(obscureText: true) when value.isNotEmpty && !_generatedValues.contains(value)) _secrets.add(value);
    final custom = _p.enterText(field, value);
    if (custom != null) return custom;

    // Dropdown: tap to open, then tap the item with text [value]
    if (_ancestorOrSelf(field, _W.isDropdown) != null) {
      final open = await BistTouch.tap(field, name: name);
      if (open != null) return open;
      await _waitIdle();
      final (item, err) = await _find(_Query(text: value), timeout, hittable: true);
      if (item == null) return 'Dropdown $name: $err';
      return BistTouch.tap(item, name: value);
    }

    final editable = BistTouch.findEditableText(field) ?? _editableNear(field);
    if (editable == null) return 'Not found: input $name';
    return BistTouch.enterText(editable, value, name: name);
  }

  /// Date fields are app-specific: [BistProvider.inputDate] sets the value; a plain text input gets the text typed
  Future<String?> _inputDate(_Query q, BistAction step, Duration timeout) async {
    final (field, err) = await _find(q, timeout, hittable: false, input: true);
    if (field == null) return err;
    await _waitPageIn(field, timeout);
    final range = step.cmd == 'inputDateRange';
    final text = _value(range ? step.start! : step.value!);
    final d = _parseDmy(text);
    final end = range ? _parseDmy(_value(step.end!)) : null;
    if (d == null || (range && end == null)) return 'Bad date: "$text${range ? ' – ${step.end}' : ''}" (dd/MM/yyyy)';
    final custom = _p.inputDate(field, text, d, end: end);
    if (custom != null) {
      final rs = await custom;
      await BistTouch.wait(BistTouch.settle);
      return rs;
    }
    if (range) return 'Not a date range field: ${q.describe()}';
    final ed = BistTouch.findEditableText(field);
    if (ed == null) return 'Not a date field: ${q.describe()}';
    return BistTouch.enterText(ed, text, name: q.describe());
  }

  /// Text of [e]: `Text`, the text in an input, or the first `Text` inside
  String? _textOfElement(Element e) {
    final t = _W.textOf(e);
    if (t != null) return t.trim();
    final ed = BistTouch.findEditableText(e);
    if (ed != null) return (ed.widget as EditableText).controller.text;
    String? rs;
    void visit(Element c) {
      if (rs != null) return;
      rs = _W.textOf(c)?.trim();
      if (rs == null) c.visitChildren(visit);
    }

    e.visitChildren(visit);
    return rs;
  }

  /// Newest log whose tag contains [tag] (this run first, then the app's earlier logs). Returns (found, value at [path]).
  (bool, String?) _findLog(String tag, String? level, String? path) {
    bool match(BistLog e) => e.tag.contains(tag) && (level == null || e.level == level);
    final hit = _logs.reversed.where(match).firstOrNull ?? _p.logHistory.where(match).lastOrNull;
    if (hit == null) return (false, null);
    if (path == null) return (true, hit.tag);
    if (kSecretPattern.hasMatch(path)) return (true, null);
    Object? cur = hit.data;
    for (final seg in path.split('.')) {
      if (cur is String) {
        try {
          cur = jsonDecode(cur);
        } on FormatException {
          // plain text
        }
      }
      final i = int.tryParse(seg);
      cur = switch (cur) {
        Map() => cur[seg],
        List() when i != null && i >= 0 && i < cur.length => cur[i],
        _ => null,
      };
      if (cur == null) return (true, null);
    }
    return (true, cur is Map || cur is List ? jsonEncode(cur) : '$cur');
  }

  /// Environment value for `getEnv` / `{{env:<key>}}` (secret keys → null)
  String? _env(String key) {
    if (kSecretPattern.hasMatch(key)) return null;
    final custom = bist.values[key];
    if (custom != null) return custom();
    final v = _p.env(key);
    if (v != null) return v;
    return switch (key) {
      'route' => _route(),
      'app.version' => _p.appVersion,
      'server.name' => _p.serverName,
      'locale' => _appLocale(),
      'size' => BistScreenFrame.sizeName(result.variant?.size),
      _ => null,
    };
  }

  /// Tester dialog: `confirm` (Yes / No) or `ask` (type a value, saved to a variable)
  Future<String?> _askTester(BistAction step, Duration timeout) async {
    final context = _p.dialogContext;
    if (context == null) return 'No Navigator to show the dialog (add Bist.navigatorObserver or override BistProvider.dialogContext)';
    final isAsk = step.cmd == 'ask';
    final controller = TextEditingController(text: step.initial == null ? null : _value(step.initial!));
    final message = _value(step.message!);
    final yes = step.yes ?? 'Yes', no = step.no ?? 'No';
    var open = true;
    Bist._print({'case': _case?.number, 'waiting': step.cmd, 'message': message});
    final answer = showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (c) => AlertDialog(
        title: Text('BIST · ${_case?.number ?? result.number}', style: const TextStyle(fontSize: 14, color: Colors.grey)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message),
            if (isAsk)
              TextField(
                controller: controller,
                autofocus: true,
                decoration: InputDecoration(hintText: step.hint == null ? null : _value(step.hint!)),
              ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(isAsk ? null : 'no'), child: Text(isAsk ? 'Cancel' : no)),
          FilledButton(onPressed: () => Navigator.of(c).pop(isAsk ? controller.text : 'yes'), child: Text(isAsk ? 'OK' : yes)),
        ],
      ),
    ).whenComplete(() => open = false);

    String? rs;
    var timedOut = false;
    try {
      rs = await Future.any([
        answer,
        if (_cleaning == 0) _stopAsked.future.then((_) => throw TimeoutException(_stoppedText)),
        // Counts no pause; an answer ends it too, and may get here first
        _pause(timeout, or: answer).then((_) => open ? throw TimeoutException(null) : answer),
      ]);
    } on TimeoutException {
      timedOut = true;
      if (open && context.mounted) Navigator.of(context, rootNavigator: true).pop();
    }
    controller.dispose();
    if (timedOut) return 'No answer after ${timeout.inSeconds} s: $message';
    if (!isAsk) {
      _info = rs == 'yes' ? yes : no;
      return rs == 'yes' ? null : 'The tester answered "$no": $message';
    }
    if (rs == null) return 'Cancelled by the tester: $message';
    return _setVar(step, rs);
  }

  // ==== Secrets ====

  /// Values typed into obscured (password) inputs in this run
  final _secrets = <String>{};

  /// Values of `{{tc:…}}` used in this run (test data: passwords, test accounts)
  final _testData = <String>{};

  /// [s] with every secret of this run replaced: typed into a password input → `***`, test data from tc() → `••••`
  String _mask(String s) {
    for (final x in _secrets) {
      s = s.replaceAll(x, '***');
    }
    for (final x in _testData) {
      if (x.length >= 3) s = s.replaceAll(x, '••••');
    }
    return s;
  }

  /// [step] with the placeholders of its text fields replaced (`{{data.…}}`, `{{env:…}}`, variables…); nested steps
  /// (`onError`, `steps`, `condition`) are replaced when they run. [hideSecrets]: `{{tc:…}}` becomes `••••` (for logs).
  BistAction _resolve(BistAction step, {bool hideSecrets = false}) {
    Map<String, Object?>? json;
    step.toJson().forEach((k, v) {
      if (k == 'cmd' || v is! String || !v.contains('{{')) return;
      final r = _value(hideSecrets ? v.replaceAll(_tcPattern, '••••') : v);
      if (r != v) (json ??= step.toJson())[k] = r;
    });
    return json == null ? step : BistAction.custom(step.cmd, json!);
  }

  static final _tcPattern = RegExp(r'\{\{tc:[^{}]+\}\}');

  // ==== Background (`toBackground`) ====

  /// Moves the app to [state] the way the platform does: Flutter adds the states in between and tells every observer
  static void _lifecycle(AppLifecycleState state) =>
      ui.channelBuffers.push(SystemChannels.lifecycle.name, const StringCodec().encodeMessage(state.toString()), (_) {});

  // ==== Frame timing (`perf`) ====

  final _frames = <ui.FrameTiming>[];
  TimingsCallback? _perfCallback;

  Future<String?> _perf(BistAction step) async {
    switch (step.mode) {
      case 'start':
        _perfOff();
        _frames.clear();
        _perfCallback = _frames.addAll;
        SchedulerBinding.instance.addTimingsCallback(_perfCallback!);
        _info = 'measuring frames';
        return null;
      case 'stop':
        if (_perfCallback == null) return 'perf stop without perf start';
        // The engine reports frame timings in batches: about every second in release, every 100 ms in debug / profile
        SchedulerBinding.instance.scheduleFrame();
        await Future<void>.delayed(Duration(milliseconds: kReleaseMode ? 1200 : 200));
        _perfOff();
        final s = BistFrameStats.of(_frames, budgetMs: (step.budgetMs ?? 16).toDouble());
        _vars['perf'] = jsonEncode(s.toJson());
        _info = s.describe();
        final over = [
          if (step.maxSlowPercent != null && s.slowPercent > step.maxSlowPercent!) 'slow frames ${s.slowPercent.toStringAsFixed(1)}% > ${step.maxSlowPercent}%',
          if (step.maxP90Ms != null && math.max(s.buildP90, s.rasterP90) > step.maxP90Ms!)
            'p90 ${math.max(s.buildP90, s.rasterP90).toStringAsFixed(1)} ms > ${step.maxP90Ms} ms',
        ];
        return over.isEmpty ? null : 'Too slow: ${over.join(', ')} (${s.describe()})';
    }
    return 'perf: mode is "start" or "stop"';
  }

  void _perfOff() {
    if (_perfCallback != null) SchedulerBinding.instance.removeTimingsCallback(_perfCallback!);
    _perfCallback = null;
  }

  String? _setVar(BistAction step, String v) {
    final value = step.format == null ? v : _value(step.format!).replaceAll('{value}', v);
    _vars[step.name!] = value;
    _info = '{{${step.name}}} = "$value"';
    return null;
  }

  /// `loop` / `loopWhile`: runs the child actions, each one is written to the log
  Future<String?> _loop(BistUnit owner, BistAction step, String label, int depth) async {
    if (step.cmd == 'loop') {
      final from = step.from!, to = step.to!;
      final dir = to >= from ? 1 : -1;
      for (var i = from; dir > 0 ? i <= to : i >= to; i += dir) {
        _vars['i'] = '$i';
        for (var k = 0; k < step.steps.length; k++) {
          if (!await _runStep(owner, step.steps[k], '$label.$i.${k + 1}', depth)) return 'Failed at {{i}} = $i: $lastError';
        }
      }
      return null;
    }
    final max = step.max ?? kLoopWhileMax;
    final cond = step.condition!;
    for (var n = 1; n <= max + 1; n++) {
      // Condition false → stop, passed
      final (:ok, :error) = await _holds(cond);
      if (error != null) return error;
      if (!ok) return null;
      if (n > max) break;
      for (var k = 0; k < step.steps.length; k++) {
        if (!await _runStep(owner, step.steps[k], '$label.$n.${k + 1}', depth)) return 'Failed at iteration $n: $lastError';
      }
    }
    return 'Still true after $max iterations: ${cond.describe()}';
  }

  /// `if`: runs the child actions, or those of `else`
  Future<String?> _if(BistUnit owner, BistAction step, String label, int depth) async {
    final cond = step.condition!;
    final (:ok, :error) = await _holds(cond);
    if (error != null) return error;
    // The values it was decided with: they may change in the child actions
    final seen = cond.cmd == 'expect' || cond.cmd == 'notExpect' ? '' : ' (${_resolveAll(cond).describe()})';
    final list = ok ? step.steps : step.orElse;
    for (var k = 0; k < list.length; k++) {
      if (!await _runStep(owner, list[k], '$label.${ok ? '' : 'else'}${k + 1}', depth)) return 'Failed inside ${ok ? 'if' : 'else'}: $lastError';
    }
    _info = '$ok$seen${!ok && list.isEmpty ? ', skipped' : ''}';
    return null;
  }

  /// Whether the condition of an `if` / `loopWhile` holds; [error]: it can't be decided
  Future<({bool ok, String? error})> _holds(BistAction cond) async {
    if (cond.cmd == 'compare') return _compare(_resolve(cond));
    if (cond.cmd == 'not') {
      final r = await _holds(cond.condition!);
      return r.error != null ? r : (ok: !r.ok, error: null);
    }
    if (cond.cmd == 'and' || cond.cmd == 'or') {
      final any = cond.cmd == 'or';
      for (final c in cond.conditions) {
        final r = await _holds(c);
        if (r.error != null || r.ok == any) return r;
      }
      return (ok: !any, error: null);
    }
    return (ok: await _exec1(cond, _prevStepStart, Duration(milliseconds: cond.timeout ?? 5000)) == null, error: null);
  }

  /// [cond] with the values it is compared with, for the log
  BistAction _resolveAll(BistAction cond) => cond.cmd == 'not'
      ? BistAction.custom('not', {'condition': _resolveAll(cond.condition!).toJson()})
      : cond.conditions.isEmpty
      ? _resolve(cond, hideSecrets: true)
      : BistAction.custom(cond.cmd, {
          'conditions': [for (final c in cond.conditions) _resolveAll(c).toJson()],
        });

  ({bool ok, String? error}) _compare(BistAction c) {
    final sides = [c.left!, c.right!];
    for (final (i, v) in sides.indexed) {
      // Information the app does not have (e.g. the user's name before signing in) is empty; anything else is a mistake
      final text = v is! String ? v : v.replaceAllMapped(_envPattern, (m) => kSecretPattern.hasMatch(m[1]!) ? m[0]! : '');
      final m = text is String ? kTestValuePattern.firstMatch(text) : null;
      if (m != null) return (ok: false, error: '${m[0]} has no value');
      sides[i] = text;
    }
    return compareValues(sides[0], c.op!, sides[1]);
  }

  static final _envPattern = RegExp(r'\{\{env:([^{}]+)\}\}');

  Future<String?> _swipe(SwipeDirection direction, _Query q, Duration timeout) async {
    final axis = switch (direction) {
      SwipeDirection.up => AxisDirection.down,
      SwipeDirection.down => AxisDirection.up,
      SwipeDirection.left => AxisDirection.right,
      SwipeDirection.right => AxisDirection.left,
    };
    Element? e;
    if (q.hasTarget) {
      final (t, err) = await _find(q, timeout, hittable: false, autoScroll: false);
      if (t == null) return err;
      Element? s;
      t.visitAncestorElements((a) {
        if (a.widget is Scrollable && axisDirectionToAxis((a.widget as Scrollable).axisDirection) == axisDirectionToAxis(axis)) s = a;
        return s == null;
      });
      e = s;
    } else {
      e = _largestScrollable(axis);
    }
    if (e == null) return 'Not found: scrollable';
    return BistTouch.scroll(e, direction: axis, distance: (BistTouch.rectOf(e)?.height ?? 600) * .6);
  }

  // ==== Finding elements ====

  /// Every element on screen (from [BistProvider.rootContext]) that passes [test], not inside BIST's own UI ([BistOwnUi])
  /// unless [_ownUi]
  static List<Element> _all(bool Function(Element e) test) {
    final rs = <Element>[];
    void visit(Element e) {
      if (!_ownUi && e.widget is BistOwnUi) return;
      if (test(e)) rs.add(e);
      e.visitChildren(visit);
    }

    Bist.instance.provider.rootContext.visitChildElements(visit);
    return rs;
  }

  /// [_all] also looks inside BIST's own UI (see [_ownUiError])
  static var _ownUi = false;

  /// A step found nothing in the app but [q] matches BIST's own button / box ([BistOwnUi]): say so instead of "Covered" /
  /// "Not found" (the button ignores touches while a script runs, the box closes before it)
  String? _ownUiError(_Query q) {
    // Only what BIST's own UI adds: the app's own matches (covered, disabled…) are not the BIST button
    final app = _match(q).toSet();
    _ownUi = true;
    try {
      if (_match(q).every(app.contains)) return null;
    } finally {
      _ownUi = false;
    }
    return '${q.describe()} is the BIST button / panel: a script cannot tap the BIST button or use its panel (they are '
        'left out while a script runs) – open BIST by hand';
  }

  static bool _canScroll(ScrollPosition p) => p.hasContentDimensions && p.maxScrollExtent > p.minScrollExtent;

  /// Largest hittable scrollable on screen along the axis of [direction]; [canScroll]: only those with content to scroll
  /// (not a page-wide list that fits the screen around the real one)
  Element? _largestScrollable([AxisDirection direction = AxisDirection.down, bool canScroll = false]) {
    final axis = axisDirectionToAxis(direction);
    final list = _all(
      (e) =>
          e.widget is Scrollable &&
          axisDirectionToAxis((e.widget as Scrollable).axisDirection) == axis &&
          BistTouch.isHittable(e) &&
          (!canScroll || _canScroll(((e as StatefulElement).state as ScrollableState).position)),
    );
    double area(Element e) {
      final s = BistTouch.sizeOf(e);
      return s == null ? 0 : s.width * s.height;
    }

    list.sort((a, b) => area(b).compareTo(area(a)));
    return list.firstOrNull;
  }

  /// expect / notExpect with `count`: number of matching widgets on screen (meeting the state conditions) equals / differs
  /// from `count`, waiting up to [timeout]
  Future<String?> _waitCount(_Query q, BistAction step, Duration timeout, {required bool equal}) async {
    final want = step.count!;
    final state = _stateCheck(step);
    final end = _now().add(timeout);
    var n = 0;
    while (true) {
      final list = _visible(_match(q));
      n = (state == null ? list : list.where(state)).length;
      if ((n == want) == equal) return null;
      if (!_waits(end)) break;
      await _poll(const Duration(milliseconds: 150));
    }
    return equal ? 'Count is $n, expected $want: ${q.describe()}' : 'Count is still $want: ${q.describe()}';
  }

  /// Extra conditions of expect / notExpect (enabled, value, focused, obscured, maxLength, checked, selected); `null` if none
  bool Function(Element e)? _stateCheck(BistAction step) {
    final value = step.fieldValue == null ? null : _value(step.fieldValue!);
    final noField = value == null && step.focused == null && step.obscured == null && step.maxLength == null;
    final enabled = step.enabledState;
    final look = kLookKeys.any((k) => step[k] != null);
    if (enabled == null && noField && step.checked == null && step.selected == null && !look) return null;
    final valueQ = value == null ? null : _Query(text: value, match: step.match);
    return (e) {
      // Unknown (no button / input around): not enabled, not disabled either
      if (enabled != null && _isEnabled(e) != enabled) return false;
      if (step.checked != null && _checkedOf(e) != step.checked) return false;
      if (step.selected != null && _selectedOf(e) != step.selected) return false;
      if (look && _lookErrors(e, step).isNotEmpty) return false;
      if (noField) return true;
      final ed = BistTouch.findEditableText(e) ?? _editableNear(e);
      final w = ed?.widget;
      if (w is! EditableText) return false;
      if (valueQ != null && !valueQ.textMatches(w.controller.text)) return false;
      if (step.focused != null && w.focusNode.hasFocus != step.focused) return false;
      if (step.obscured != null && w.obscureText != step.obscured) return false;
      if (step.maxLength != null && _maxLengthOf(ed!) != step.maxLength) return false;
      return true;
    };
  }

  /// Max characters of an input: `LengthLimitingTextInputFormatter` or `TextField.maxLength`
  static int? _maxLengthOf(Element editable) {
    final w = editable.widget as EditableText;
    for (final f in w.inputFormatters ?? const <TextInputFormatter>[]) {
      if (f is LengthLimitingTextInputFormatter) return f.maxLength;
    }
    final tf = _ancestorOrSelf(editable, (w) => w is TextField)?.widget as TextField?;
    return tf?.maxLength;
  }

  List<String> _lookErrors(Element e, BistAction step) => [
    ..._Look.mismatches(e, step, _value, (id) => _visible(_match(_Query(id: id))).firstOrNull),
    ..._keyboardErrors(e, step),
  ];

  /// Conditions `keyboard`, `aboveKeyboard` of [step] that [e] does not meet
  List<String> _keyboardErrors(Element e, BistAction step) {
    final view = _view, open = (view?.viewInsets.bottom ?? 0) > 0;
    final want = step['keyboard'] as bool?, above = step['aboveKeyboard'] as bool?;
    if (want != null && want != open || above != null && !open) {
      final hardware = open ? '' : ' (a simulator with "Connect Hardware Keyboard" on never shows it)';
      return ['the keyboard is ${open ? 'open' : 'closed'}$hardware'];
    }
    final r = above == null || view == null ? null : BistTouch.rectOf(e);
    if (r == null) return const [];
    final top = (view!.physicalSize.height - view.viewInsets.bottom) / view.devicePixelRatio;
    if ((r.bottom <= top + .5) == above) return const [];
    return [above! ? 'the keyboard covers ${_Look._num(r.bottom - top)} of it' : 'all of it is above the keyboard'];
  }

  /// Whether [step] looks at the page with the keyboard as it is: finding the widget must not scroll or close the keyboard
  static bool _asIs(BistAction step) => step['keyboard'] != null || step['aboveKeyboard'] != null;

  /// State of an input / button for error messages, e.g. `value "abc", focused false`; with [step], first what does not look
  /// as it asks
  String _stateOf(Element e, [BistAction? step]) {
    final ed = BistTouch.findEditableText(e) ?? _editableNear(e);
    final w = ed?.widget;
    return [
      if (step != null) ..._lookErrors(e, step),
      'enabled ${_isEnabled(e)}',
      if (w is EditableText) ...[
        'value "${w.obscureText ? '***' : _mask(w.controller.text)}"',
        'focused ${w.focusNode.hasFocus}',
        'obscured ${w.obscureText}',
        'maxLength ${_maxLengthOf(ed!)}',
      ],
      if (_checkedOf(e) != null) 'checked ${_checkedOf(e)}',
      if (_selectedOf(e) != null) 'selected ${_selectedOf(e)}',
    ].join(', ');
  }

  /// On / off state of the checkbox / switch / radio nearest to [e] (itself, inside, or a close container); `null` if none
  static bool? _checkedOf(Element e) => _nearState(e, _W.checkedOf);

  /// Selected: tab of a TabBar / NavigationBar, chip, ListTile, Semantics `selected`; `null` if none
  static bool? _selectedOf(Element e) => _tabSelected(e) ?? _nearState(e, _W.selectedOf);

  /// Whether the tab containing [e] is open: position of the tab in `TabBar.tabs` / `NavigationBar.destinations` vs the index
  static bool? _tabSelected(Element e) {
    final chain = <Widget>[];
    bool? r;
    var level = 0;
    e.visitAncestorElements((a) {
      final w = a.widget;
      int indexIn(List<Widget> items) => items.indexWhere((t) => chain.any((c) => identical(c, t)));
      if (w is TabBar) {
        final i = indexIn(w.tabs);
        final ctl = w.controller ?? DefaultTabController.maybeOf(a);
        if (i >= 0 && ctl != null) r = ctl.index == i;
        return false;
      }
      if (w is NavigationBar) {
        final i = indexIn(w.destinations);
        if (i >= 0) r = w.selectedIndex == i;
        return false;
      }
      chain.add(w);
      // A scrolling TabBar puts the tab text ~70 levels below it
      return ++level < 150;
    });
    return r;
  }

  /// State near [e]: itself and inside (6 levels); then up to 50 ancestors – each ancestor itself (SwitchListTile, ChoiceChip,
  /// Semantics of a tab), the 4 closest also inside (a switch next to the text in the same row)
  static bool? _nearState(Element e, bool? Function(Widget w) of) {
    bool? inside(Element root, int depth) {
      final v = of(root.widget);
      if (v != null) return v;
      if (depth == 0) return null;
      bool? r;
      root.visitChildren((c) => r ??= inside(c, depth - 1));
      return r;
    }

    var r = inside(e, 6);
    if (r != null) return r;
    var level = 0;
    e.visitAncestorElements((a) {
      r = of(a.widget) ?? (level < 4 ? inside(a, 4) : null);
      return r == null && ++level < 50;
    });
    return r;
  }

  /// Elements matching **every** property of [q]
  List<Element> _match(_Query q) {
    final icon = q.icon;
    final key = q.id;

    // Start from the narrowest property, then filter by the others
    List<Element> base;
    if (q.text != null) {
      base = _all((e) => _W.textsOf(e).any((t) => t != null && q.textMatches(t.trim())));
      // id + text: also the element with that Key when its label (texts of a card joined, as the snapshot shows it) matches
      if (key != null) base.addAll(_all((e) => _keyOf(e.widget) == key && q.textMatches(_labelAround(e))).where((e) => !base.contains(e)));
      // A label copied from a snapshot line (`Me · AF`: the texts of a button joined): the button with that label
      if (base.isEmpty && key == null && q.text!.contains(' · ')) base = _outermost(_all((e) => _W.widgetOf(e.widget) != null && q.textMatches(_labelOf(e))));
    } else if (key != null) {
      base = _all((e) => q.idMatches(_keyOf(e.widget)));
    } else if (icon != null) {
      // The button around the icon is what gets tapped (an image / SVG icon itself may take no touches)
      base = _all((e) => _isIcon(e.widget, icon)).map((e) => _buttonOf(e) ?? e).toSet().toList();
    } else {
      base = _all((e) => _isType(e, q.type!));
    }

    final blocks = q.inside == null ? null : _insideBlocks(q.inside!);
    return base.where((e) {
      if (key != null && q.text != null && !_hasKeyAround(e, key)) return false;
      if (icon != null && (q.text != null || key != null) && !_hasIconAround(e, icon)) return false;
      if (q.type != null && !_isType(e, q.type!)) return false;
      if (q.route != null && !_inRoute(e, q.route!)) return false;
      if (q.inside != null && !_isInside(e, q.inside!, blocks!)) return false;
      return true;
    }).toList();
  }

  /// [es] without the ones inside another of them (the `InkWell` inside an `ElevatedButton`: the same button)
  static List<Element> _outermost(List<Element> es) {
    if (es.length < 2) return es;
    final set = es.toSet();
    return es.where((e) {
      var inner = false;
      e.visitAncestorElements((a) {
        inner = set.contains(a);
        return !inner;
      });
      return !inner;
    }).toList();
  }

  static String? _keyOf(Widget w) => w.key is ValueKey ? '${(w.key as ValueKey).value}' : null;

  /// [e] or an ancestor has `Key` [key]: [e] is in the subtree of that element (a text deep inside a keyed card – an
  /// `InkWell` alone adds a dozen levels)
  static bool _hasKeyAround(Element e, String key) {
    if (_keyOf(e.widget) == key) return true;
    var found = false;
    e.visitAncestorElements((a) {
      found = _keyOf(a.widget) == key;
      return !found;
    });
    return found;
  }

  /// Label of the element with a Key, as its snapshot line shows it: of the button it is (or sits in), else every text
  /// inside joined with ` · `
  static String _labelAround(Element e) {
    final button = _W.isButton(e.widget) ? e : _buttonOf(e);
    if (button != null) return _labelOf(button);
    final texts = <String>[];
    void visit(Element c) {
      for (final t in _W.textsOf(c)) {
        final s = t?.trim().replaceAll(RegExp(r'\s+'), ' ');
        if (s != null && s.isNotEmpty && !texts.contains(s)) texts.add(s);
      }
      c.visitChildren(visit);
    }

    visit(e);
    return texts.join(' · ');
  }

  /// [w] shows icon [name]: a Material icon of that name, or an image / SVG icon named so by [BistProvider.iconOf]
  bool _isIcon(Widget w, String name) {
    if (w is Icon) return w.icon != null && w.icon!.codePoint == _W.icons[name]?.codePoint;
    return _p.iconOf(w) == name;
  }

  /// The button containing [e] (or [e]) has icon [icon]
  bool _hasIconAround(Element e, String icon) {
    final root = _buttonOf(e) ?? e;
    var found = false;
    void visit(Element c) {
      if (found) return;
      if (_isIcon(c.widget, icon)) {
        found = true;
        return;
      }
      c.visitChildren(visit);
    }

    visit(root);
    return found;
  }

  /// Closest button containing [e] (or [e]), up to 12 levels
  static Element? _buttonOf(Element e) => _ancestorOrSelf(e, _W.isButton);

  /// [list] with the elements whose button is smallest first: the text of a real button before the same text in a heading
  /// that only sits inside a page-wide tap area (`GestureDetector` closing the keyboard). Same size: original order.
  static List<Element> _closestToButton(List<Element> list) {
    double area(Element e) {
      final r = BistTouch.rectOf(_buttonOf(e) ?? e);
      return r == null ? double.infinity : r.width * r.height;
    }

    final areas = {for (final e in list) e: area(e)};
    final order = {for (var i = 0; i < list.length; i++) list[i]: i};
    return [...list]..sort((a, b) => areas[a] != areas[b] ? areas[a]!.compareTo(areas[b]!) : order[a]!.compareTo(order[b]!));
  }

  static bool _isType(Element e, WidgetType type) => switch (type) {
    WidgetType.button => _buttonOf(e) != null,
    WidgetType.input => _ancestorOrSelf(e, _W.isInput) != null,
    WidgetType.text => _W.widgetOf(e.widget) == WidgetType.text,
    WidgetType.image => _W.isImage(e.widget),
    WidgetType.checkbox || WidgetType.radio || WidgetType.dropdown => _ancestorOrSelf(e, (w) => _W.widgetOf(w) == type, levels: 40) != null,
  };

  /// [e] is inside the element with `Key` [text] (its whole subtree), or inside one of [blocks] ([_insideBlocks]: the
  /// closest card / list row / dialog around each text [text])
  static bool _isInside(Element e, String text, List<Element> blocks) {
    if (_hasKeyAround(e, text)) return true;
    if (blocks.any((b) => identical(b, e))) return true;
    var found = false;
    e.visitAncestorElements((a) {
      found = blocks.any((b) => identical(b, a));
      return !found;
    });
    return found;
  }

  /// Blocks of `inside: <text>`: for each text [text] on screen, the closest block around it – a `Card`, `ListTile`,
  /// dialog / bottom sheet, row of a list (child of a sliver list), or a button that holds more than that text (a
  /// tappable card). Not a block further up: a button outside the card (a list header) no longer counts as inside.
  /// No such block within 40 levels: the closest ancestor (up to 10 levels) that holds something besides the text.
  static List<Element> _insideBlocks(String text) {
    final out = <Element>[];
    for (final t in _all((e) => _W.textOf(e)?.trim() == text)) {
      Element? block, fallback;
      var level = 0;
      t.visitAncestorElements((a) {
        level++;
        final w = a.widget;
        final isBlock =
            w is Card ||
            w is ListTile ||
            w is Dialog ||
            w is AlertDialog ||
            w is BottomSheet ||
            w is CupertinoAlertDialog ||
            (a.renderObject?.parent is RenderSliverMultiBoxAdaptor) ||
            (_W.isButton(w) && _holdsMore(a, t));
        if (isBlock) {
          block = a;
          return false;
        }
        if (fallback == null && level <= 10 && _holdsMore(a, t)) fallback = a;
        return level < 40;
      });
      final b = block ?? fallback;
      if (b != null && !out.contains(b)) out.add(b);
    }
    return out;
  }

  /// [root] holds a text, button, input or icon outside the subtree of [t]
  static bool _holdsMore(Element root, Element t) {
    var more = false;
    void visit(Element c) {
      if (more || identical(c, t)) return;
      final w = c.widget;
      if ((_W.textOf(c)?.trim().isNotEmpty ?? false) || w is Icon || w is EditableText) {
        more = true;
        return;
      }
      c.visitChildren(visit);
    }

    visit(root);
    return more;
  }

  /// [e] is on the screen with route [route] (route of its page; unknown → the current route)
  bool _inRoute(Element e, String route) {
    final name = _p.routeOf(e);
    final r = _trimRoute(route);
    if (_trimRoute(name ?? _route()) == r) return true;
    // Tab / sub-page inside a parent route (e.g. tab `/root/settings` inside route `/root`): use the current path
    final parent = name == null ? null : _trimRoute(name);
    return parent != null && r.startsWith('$parent/') && _trimRoute(_route()) == r;
  }

  /// The app's window. Not `View.maybeOf(rootContext)`: the root element is above the `View` widget, so that is null.
  static ui.FlutterView? get _view {
    final d = WidgetsBinding.instance.platformDispatcher;
    return d.implicitView ?? d.views.firstOrNull;
  }

  /// Elements shown: hittable, or on screen and on the top route
  static List<Element> _visible(List<Element> list, {bool hittable = false}) {
    final view = _view;
    final screen = BistScreenFrame.rect ?? Offset.zero & (view == null ? Size.zero : view.physicalSize / view.devicePixelRatio);
    return list.where((e) {
      if (BistTouch.isHittable(e)) return true;
      if (hittable) return false;
      final r = BistTouch.rectOf(e);
      return r != null && r.width > 0 && r.height > 0 && screen.overlaps(r) && (ModalRoute.of(e)?.isCurrent ?? true);
    }).toList();
  }

  /// Finds [q], waiting up to [timeout]. With an `id` or an exact `label` (an element that may sit further down the page),
  /// after 500 ms without a match it scrolls the largest scrollable that can scroll (up to 20 swipes, back to the top once
  /// at the end of the list); `contains` / `regex`, a type or an icon alone do not scroll. Scrolling only uses what is left
  /// of [timeout] (a swipe starts only when it can end in time), so the search, its scrolls and the way back end within
  /// about [timeout]: give a long page (a Key at its end, not built yet) a longer timeout. When the search fails, every
  /// list it scrolled goes back where it was (the next step, the error picture see the page as before). Returns
  /// (element, error).
  Future<(Element?, String?)> _find(
    _Query q,
    Duration timeout, {
    required bool hittable,
    bool input = false,
    bool autoScroll = true,
    bool asIs = false,
    bool Function(Element e)? where,
    String? whereLabel,
    String Function(Element e)? stateOf,
  }) async {
    final origin = <ScrollPosition, double>{};
    final rs = await _search(
      q,
      timeout,
      origin,
      hittable: hittable,
      input: input,
      // An exact Key / text only (a Key compared by contains / regex does not scroll either)
      autoScroll: autoScroll && !asIs && ((q.id != null && (q.text != null || q.match == TextMatch.exact)) || (q.text != null && q.match == TextMatch.exact)),
      asIs: asIs,
      where: where,
      whereLabel: whereLabel,
      stateOf: stateOf,
    );
    if (rs.$1 == null && origin.isNotEmpty) {
      for (final MapEntry(key: pos, value: px) in origin.entries) {
        if (_isAttached(pos) && pos.hasPixels && pos.hasContentDimensions) pos.jumpTo(px.clamp(pos.minScrollExtent, pos.maxScrollExtent));
      }
      // A jump, no animation: one frame redraws the page
      await BistTouch.wait(const Duration(milliseconds: 50));
    }
    return rs;
  }

  /// Whether [pos] still belongs to a list on the screen: the page may have closed, or the list been rebuilt with another
  /// position, while the search was running
  static bool _isAttached(ScrollPosition pos) {
    final c = pos.context;
    return c is! ScrollableState || (c.mounted && identical(c.position, pos));
  }

  /// Longest a search swipe takes (drag, list stopping, settle): one starts only with this much time left (see [_find])
  static const _swipeTime = Duration(milliseconds: 900);

  /// Remembers where [pos] was before the search first moves it (see [_find])
  static void _keep(Map<ScrollPosition, double> origin, ScrollPosition? pos) {
    if (pos != null && pos.hasPixels) origin.putIfAbsent(pos, () => pos.pixels);
  }

  Future<(Element?, String?)> _search(
    _Query q,
    Duration timeout,
    Map<ScrollPosition, double> origin, {
    required bool hittable,
    required bool input,
    required bool autoScroll,
    required bool asIs,
    bool Function(Element e)? where,
    String? whereLabel,
    String Function(Element e)? stateOf,
  }) async {
    final start = _now();
    final end = start.add(timeout);
    var scrolls = 0;
    var rewound = false;
    var covered = false;
    final revealed = <Element>{};
    while (true) {
      var all = _match(q);
      if (input) all = all.map((e) => _W.isField(e.widget) ? e : (_inputNear(e) ?? e)).toSet().toList();
      final list = _visible(all, hittable: hittable);
      covered = all.isNotEmpty && list.isEmpty;
      // Read once: time running out between two looks at the clock would call an element that is there "Not found"
      final now = _now();
      if (list.isNotEmpty) {
        final ranked = q.type == WidgetType.button && list.length > 1 ? _closestToButton(list) : list;
        if (where == null) return (ranked.first, null);
        final ok = ranked.where(where);
        if (ok.isNotEmpty) return (ok.first, null);
        if (_halted || now.isAfter(end)) return (null, '${whereLabel ?? 'Condition not met'}: ${q.describe()} (${(stateOf ?? _stateOf)(list.first)})');
      }
      // Found but off screen inside a scrollable (a tab of a scrolling TabBar, a row of a side list): scroll it into view
      if (list.isEmpty && all.isNotEmpty && !asIs && !_keyboardOpen()) {
        final e = all.where((e) => !revealed.contains(e) && (ModalRoute.of(e)?.isCurrent ?? true) && Scrollable.maybeOf(e) != null).firstOrNull;
        if (e != null) {
          revealed.add(e);
          e.visitAncestorElements((a) {
            if (a is StatefulElement && a.state is ScrollableState) _keep(origin, (a.state as ScrollableState).position);
            return true;
          });
          await Scrollable.ensureVisible(e, alignment: .5);
          await BistTouch.wait(BistTouch.settle);
          continue;
        }
      }
      // Covered / not found while the keyboard is open (button under the keyboard, overflowing screen, app hides buttons
      // while typing): close the keyboard like a user and look again
      if (list.isEmpty && !asIs && (covered ? hittable : _now().difference(start) > const Duration(milliseconds: 500)) && _keyboardOpen()) {
        FocusManager.instance.primaryFocus?.unfocus();
        await _waitKeyboardClosed();
        continue;
      }
      if (_halted || now.isAfter(end)) break;
      if (autoScroll && list.isEmpty && now.difference(start) > const Duration(milliseconds: 500) && scrolls < 20 && end.difference(now) > _swipeTime) {
        final s = _largestScrollable(AxisDirection.down, true);
        final pos = s is StatefulElement && s.state is ScrollableState ? (s.state as ScrollableState).position : null;
        if (pos != null && _canScroll(pos)) {
          _keep(origin, pos);
          if (pos.pixels >= pos.maxScrollExtent - 1) {
            if (!rewound) {
              rewound = true;
              pos.jumpTo(pos.minScrollExtent);
            }
          } else {
            await BistTouch.scroll(s!, fling: false, distance: (BistTouch.rectOf(s)?.height ?? 600) * .7);
          }
          scrolls++;
        }
      }
      final rest = end.difference(_now());
      await _poll(rest < const Duration(milliseconds: 100) && rest > Duration.zero ? rest : const Duration(milliseconds: 100));
    }
    return (
      null,
      _ownUiError(q) ?? (covered ? 'Covered${asIs && _keyboardOpen() ? ', with the keyboard open' : ''}: ${q.describe()}' : 'Not found: ${q.describe()}'),
    );
  }

  /// Closest input below / right of the label text [label] (a label placed next to the input, not its `labelText`)
  Element? _inputNear(Element label) {
    final r = BistTouch.rectOf(label);
    if (r == null) return null;
    Element? best;
    var bestD = 160.0;
    bool insideCustomInput(Element e) => _ancestorOrSelf(e, (w) => w is! EditableText && w is! TextField && _W.isField(w), levels: 12) != null;
    final candidates = _all(
      (e) => (_W.isField(e.widget) && e.widget is! EditableText && e.widget is! TextField) || (e.widget is EditableText && !insideCustomInput(e)),
    );
    for (final e in candidates) {
      final f = BistTouch.rectOf(e);
      if (f == null || f.bottom < r.top - 4) continue;
      final d = (f.top - r.top).abs() + (f.left - r.left).abs() * .3;
      if (d < bestD) {
        bestD = d;
        best = e;
      }
    }
    return best;
  }

  Element? _editableNear(Element e) {
    final near = _inputNear(e);
    return near == null ? null : BistTouch.findEditableText(near);
  }

  /// [e] or the closest ancestor (up to [levels]) whose widget passes [test]
  // 24: a CupertinoButton puts its text ~15 levels below it
  static Element? _ancestorOrSelf(Element e, bool Function(Widget w) test, {int levels = 24}) {
    if (test(e.widget)) return e;
    Element? rs;
    var level = 0;
    e.visitAncestorElements((a) {
      if (test(a.widget)) rs = a;
      return rs == null && ++level < levels;
    });
    return rs;
  }

  /// Whether the closest button / input containing [e] is enabled (`null` = unknown)
  static bool? _isEnabled(Element e) {
    bool? rs = _W.isEnabled(e.widget);
    if (rs == null) {
      var level = 0;
      e.visitAncestorElements((a) {
        rs = _W.isEnabled(a.widget);
        return rs == null && ++level < 15;
      });
    }
    return rs;
  }

  bool _keyboardOpen() {
    final view = _view;
    return FocusManager.instance.primaryFocus != null && view != null && view.viewInsets.bottom > 0;
  }

  /// After `unfocus`: wait until the keyboard is really gone (its animation takes ~300 ms; tapping before that still hits it),
  /// at most 1.5 s, then let the layout settle
  Future<void> _waitKeyboardClosed() async {
    final until = DateTime.now().add(const Duration(milliseconds: 1500));
    while ((_view?.viewInsets.bottom ?? 0) > 0 && DateTime.now().isBefore(until)) {
      await BistTouch.wait(const Duration(milliseconds: 50));
    }
    await BistTouch.wait(BistTouch.settle);
  }

  Future<void> _hideKeyboardIfCovering(Element e) async {
    final focus = FocusManager.instance.primaryFocus;
    final view = _view;
    if (focus == null || view == null || view.viewInsets.bottom <= 0) return;
    final r = BistTouch.rectOf(e);
    if (r != null && r.bottom > (view.physicalSize.height - view.viewInsets.bottom) / view.devicePixelRatio) {
      focus.unfocus();
      await _waitKeyboardClosed();
    }
  }

  /// Waits, at most [max], for the page of [e] to stop moving in: until then the middle of [e] may still be off the screen
  static Future<void> _waitPageIn(Element e, Duration max) async {
    final end = DateTime.now().add(max);
    while (e.mounted && (ModalRoute.of(e)?.animation?.isAnimating ?? false) && DateTime.now().isBefore(end)) {
      await BistTouch.wait(const Duration(milliseconds: 50));
    }
  }

  /// Waits until the screen is idle: no pending frame / animation (at most 2 s – some screens animate forever)
  static Future<void> _waitIdle({Duration max = const Duration(seconds: 2)}) async {
    final end = DateTime.now().add(max);
    var calm = 0;
    while (DateTime.now().isBefore(end) && calm < 2) {
      final b = SchedulerBinding.instance;
      calm = (!b.hasScheduledFrame && b.transientCallbackCount == 0) ? calm + 1 : 0;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  }

  /// Texts on screen (at most 40) – written with a failed step so agents know what the screen shows without the screenshot
  /// (empty when the screen cannot be read, e.g. the app has no screen yet – never fails the run)
  // ==== Snapshot for agents (MCP `snapshot` / `tap_ref`) ====

  /// Elements of the last [_snapshot], by ref (`e1`, `e2`…)
  static final _refs = <String, Element>{};

  /// How the element [ref] of the last [_snapLines] looks ([_Look.describe])
  static String lookOf(String ref) => _refs[ref] == null ? '' : _Look.describe(_refs[ref]!);

  /// What is on screen, one short line each – `e3 button "Save" @200,640`, `e4 input "Phone" value "09…"`, `e5 text "Total"`:
  /// buttons, inputs, checkboxes… with their label and state, then the other texts; a ref per line for `tap_ref`. Texts inside
  /// a listed button / input are its label, not separate lines; a smaller button inside a tappable card (Like, Follow) has
  /// its own line. Values of password inputs are hidden.
  static List<String> _snapshot({int max = 60}) {
    final all = _snapLines();
    return [for (final l in all.take(max)) l.line, if (all.length > max) '… ${all.length - max} more (scroll, or find with run_steps)'];
  }

  /// Elements the last [_snapLines] left out because a dialog / sheet / menu covers them
  static int underBarrier = 0;

  /// Every element on screen (no limit), each with a fresh ref – see [_snapshot]
  static List<_SnapLine> _snapLines() {
    _refs.clear();
    final lines = <_SnapLine>[];
    final owners = <Element>{};
    // A dialog, bottom sheet or menu is open (a barrier that closes it or dims the app): what lies under it takes no
    // touches, so it is left out ([underBarrier] counts it)
    final barrier = _visible(
      _all((e) => e.widget is ModalBarrier && ((e.widget as ModalBarrier).dismissible || ((e.widget as ModalBarrier).color?.a ?? 0) > 0)),
    ).isNotEmpty;
    underBarrier = 0;
    for (final e in _all((e) => _W.widgetOf(e.widget) != null || _W.textOf(e) != null)) {
      final type = _W.widgetOf(e.widget);
      Element? owner;
      e.visitAncestorElements((a) {
        if (owners.contains(a)) owner = a;
        return owner == null;
      });
      if (owner != null && !_ownLine(e, owner!)) continue;
      if (_visible([e]).isEmpty) continue;
      final r = BistTouch.rectOf(e);
      if (r == null) continue;
      if (barrier && !BistTouch.isHittable(e, r.center)) {
        underBarrier++;
        continue;
      }
      final label = type == null ? _W.textOf(e)!.trim() : _labelOf(e);
      if (type == null && label.isEmpty) continue;
      if (type != null) owners.add(e);
      final ref = 'e${_refs.length + 1}';
      _refs[ref] = e;
      lines.add(_SnapLine(ref, type?.name ?? 'text', _cut(label), type == null ? null : _keyAround(e), type == null ? '' : _shortState(e), r.center));
    }
    return lines;
  }

  /// `Key` of a button / input, as steps find it with `id`: on it or a close ancestor (4 levels); for a button, else the
  /// closest Key inside it (a card whose `InkWell` wraps a `KeyedSubtree(key: …)`), not one of a smaller button inside
  static String? _keyAround(Element e) {
    var key = _keyOf(e.widget);
    var level = 0;
    if (key == null) {
      e.visitAncestorElements((a) {
        key = _keyOf(a.widget);
        return key == null && ++level < 4;
      });
    }
    if (key != null || !_W.isButton(e.widget)) return key;
    // Breadth first: the Key closest to the button
    var row = <Element>[e];
    for (var depth = 0; depth < 40 && row.isNotEmpty && key == null; depth++) {
      final next = <Element>[];
      for (final c in row) {
        c.visitChildren((d) {
          if (key != null || _ownLine(d, e)) return;
          // A text Key only (`ValueKey(count)` of an AnimatedSwitcher child is no id)
          if (d.widget.key is ValueKey<String>) key = _keyOf(d.widget);
          next.add(d);
        });
      }
      row = next;
    }
    return key;
  }

  static String _cut(String s) {
    final t = s.replaceAll('\n', ' ');
    return t.length > 60 ? '${t.substring(0, 60)}…' : t;
  }

  /// [e] (a button / input inside the listed [owner]) gets its own snapshot line: a button clearly smaller than the button
  /// around it (Like inside a post card), not the inner part of the same button (the `InkWell` of an `ElevatedButton`)
  static bool _ownLine(Element e, Element owner) {
    if (!_W.isButton(owner.widget) || !_W.isButton(e.widget)) return false;
    final a = BistTouch.rectOf(e), b = BistTouch.rectOf(owner);
    if (a == null || b == null || b.isEmpty) return false;
    return a.width * a.height < b.width * b.height * .5;
  }

  /// Label of a button / input: every text inside (tooltip, Semantics label, texts, input label / hint – a card gives
  /// `name · subtitle`, initials of an avatar last), else a tooltip / Semantics label just around it, else the icon name.
  /// Texts of a smaller button inside (see [_ownLine]) are not part of it.
  static String _labelOf(Element e) {
    final texts = <String>[];
    String? icon;
    void add(String? t) {
      final s = t?.trim().replaceAll(RegExp(r'\s+'), ' ');
      if (s != null && s.isNotEmpty && !texts.contains(s)) texts.add(s);
    }

    void visit(Element c) {
      if (!identical(c, e) && _ownLine(c, e)) return;
      final w = c.widget;
      _W.textsOf(c).forEach(add);
      if (w is Icon) {
        add(w.semanticLabel);
        if (icon == null && w.icon != null) {
          final name = _W.icons.entries.where((i) => i.value.codePoint == w.icon!.codePoint).firstOrNull?.key;
          icon = 'icon:${name ?? w.icon!.codePoint.toRadixString(16)}';
        }
      } else if (w is Image) {
        add(w.semanticLabel);
      }
      if (icon == null && w is! Icon) {
        final name = Bist.instance.provider.iconOf(w);
        if (name != null) icon = 'icon:$name';
      }
      c.visitChildren(visit);
    }

    visit(e);
    if (texts.isEmpty) {
      // `Tooltip(message: 'More', child: InkWell(…))`: the label sits just above the button
      var level = 0;
      e.visitAncestorElements((a) {
        final w = a.widget;
        if (w is Tooltip || w is Semantics) _W.textsOf(a).forEach(add);
        if (w is Semantics) add(w.properties.tooltip);
        return texts.isEmpty && !_W.isButton(w) && ++level < 10;
      });
    }
    if (texts.isEmpty) return icon ?? '';
    // An input: its label (or hint), not every text of its decoration
    if (!_W.isButton(e.widget)) return texts.first;
    // Avatar initials ("TB") after the name
    bool initials(String t) => t.length <= 3 && t == t.toUpperCase() && t != t.toLowerCase();
    return [...texts.where((t) => !initials(t)), ...texts.where(initials)].join(' · ');
  }

  /// ` disabled`, ` checked`, ` value "…"` (password inputs: `***`)
  static String _shortState(Element e) {
    final parts = <String>[];
    if (_isEnabled(e) == false) parts.add('disabled');
    final checked = _checkedOf(e);
    if (checked != null) parts.add(checked ? 'checked' : 'unchecked');
    if (_selectedOf(e) == true) parts.add('selected');
    final ed = BistTouch.findEditableText(e)?.widget;
    if (ed is EditableText && ed.controller.text.isNotEmpty) parts.add('value "${ed.obscureText ? '***' : _cut(ed.controller.text)}"');
    return parts.isEmpty ? '' : ' ${parts.join(' ')}';
  }

  static List<String> _screenTexts() {
    final rs = <String>[];
    try {
      for (final e in _all((e) => e.widget is Text)) {
        final t = _W.textOf(e)?.trim() ?? '';
        if (t.isEmpty || rs.contains(t) || _visible([e]).isEmpty) continue;
        rs.add(t.length > 40 ? '${t.substring(0, 40)}…' : t);
        if (rs.length >= 40) break;
      }
    } catch (_) {}
    return rs;
  }

  /// JPEG screenshot `<folder of [r]>/<name>` (no test yet – a suite's `pre`: the run folder, moved later). Returns the
  /// path (`null` if it can't).
  Future<String?> _shot(BistResult? r, String name) async {
    try {
      final dir = r == null ? _runDir : _caseDir(r);
      if (dir == null) return null;
      final jpg = await _captureJpg();
      if (jpg == null) return null;
      final fileName = r == null ? '.pending_${_pendingShots.length}_$name' : name;
      final filePath = '$dir/$fileName';
      if (r == null) _pendingShots.add((name, filePath));
      runWriteBytes(dir, fileName, jpg);
      return r == null ? name : filePath;
    } catch (_) {
      return null;
    }
  }

  /// Text file `<folder of [r]>/<name>` (no test yet: the run folder, moved with the screenshots). Returns the path.
  String? _saveText(BistResult? r, String name, String text) {
    try {
      final dir = r == null ? _runDir : _caseDir(r);
      if (dir == null) return null;
      final fileName = r == null ? '.pending_${_pendingShots.length}_$name' : name;
      final filePath = '$dir/$fileName';
      if (r == null) _pendingShots.add((name, filePath));
      runWriteText(dir, fileName, text);
      return r == null ? name : filePath;
    } catch (_) {
      return null;
    }
  }

  /// JPEG of the whole window now, at logical size (`null` if it can't, e.g. nothing painted yet)
  static Future<List<int>?> _captureJpg() async {
    // The whole window (the root layer), not the first RepaintBoundary: that is the bottom page of the Navigator, not
    // painted under a dialog or another page → a black picture
    final view = WidgetsBinding.instance.renderViews.firstOrNull;
    // ignore: invalid_use_of_protected_member
    final layer = view?.layer;
    if (view == null || layer is! OffsetLayer || view.debugNeedsPaint) return null;
    final ratio = view.flutterView.devicePixelRatio;
    // The root layer draws in physical pixels: take all of them, scaled back to logical size (smaller file)
    // The app at a size of the script: only that part, at that size
    final area = BistScreenFrame.rect ?? Offset.zero & view.size;
    final image = await layer.toImage(area.topLeft * ratio & area.size * ratio, pixelRatio: 1 / (ratio * BistScreenFrame.scale));
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (png == null) return null;
    return compute(_pngToJpg, png.buffer.asUint8List());
  }

  // ==== Placeholders ====

  String _value(String s) => s.replaceAllMapped(kTestValuePattern, (m) {
    final key = m[1]!;
    if (key == 'now') return _two(startTime.hour) + _two(startTime.minute) + _two(startTime.second);
    if (key.startsWith('env:')) return _env(key.substring(4)) ?? m[0]!;
    if (key.startsWith('arb.')) return _arb(key.substring(4)) ?? m[0]!;
    if (key.startsWith('data.')) return _data(key.substring(5)) ?? m[0]!;
    if (key.startsWith('date')) {
      // date[:±n][|format] – format tokens yyyy, MM, M, dd, d (default dd/MM/yyyy)
      final bar = key.indexOf('|');
      final head = bar < 0 ? key : key.substring(0, bar);
      // offset: a number or a variable (`randInt`): {{date:+days}}
      final off = head.length > 6 ? head.substring(6) : '0';
      final v = int.tryParse(off) ?? int.tryParse(_vars[off] ?? '');
      if (v == null) return m[0]!;
      final n = head.length > 5 && head[5] == '-' ? -v : v;
      final d = DateTime.now().add(Duration(days: n));
      return bar < 0 ? _dmy(d) : _formatDate(d, key.substring(bar + 1));
    }
    if (!key.startsWith('tc:')) return _vars[key] ?? m[0]!;
    final dot = key.indexOf('.');
    final group = key.substring(3, dot < 0 ? key.length : dot);
    final field = dot < 0 ? '' : key.substring(dot + 1);
    final v = _p.testData(group, field);
    if (v == null) return m[0]!;
    _testData.add(v);
    return v;
  });

  /// `{{arb.<key>}}`: the text of the app in the language it shows now, else that of the run, of the script. A script made on the
  /// spot (MCP `run_steps`) reads those of the loaded scripts.
  String? _arb(String key) {
    final own = _owner?.script;
    for (final s in [?own, ...bist.scripts]) {
      final of = s.texts[key];
      if (of == null || of.isEmpty) continue;
      for (final l in [_appLocale(), result.variant?.locale, s.locale].nonNulls) {
        if (_textIn(of, l) case final t?) return _value(t);
      }
      return _value(of.values.first);
    }
    return null;
  }

  /// `{{data.<path>}}`: the owner's merged `data` with the run's settings on top; `user.name` reads inside an object
  /// (a key with the whole path is read first). Objects / lists as JSON.
  String? _data(String path) {
    final all = {...?_owner?.effectiveData, ...settings};
    Object? v;
    if (all.containsKey(path)) {
      v = all[path];
    } else {
      Object? cur = all;
      for (final part in path.split('.')) {
        if (cur is Map && cur.containsKey(part)) {
          cur = cur[part];
        } else if (cur is List && int.tryParse(part) != null && int.parse(part) < cur.length) {
          cur = cur[int.parse(part)];
        } else {
          return null;
        }
      }
      v = cur;
    }
    if (v == null) return null;
    return v is Map || v is List ? jsonEncode(v) : '$v';
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  static String _formatDate(DateTime d, String f) => f.replaceAllMapped(
    RegExp('yyyy|MM|M|dd|d'),
    (m) => switch (m[0]) {
      'yyyy' => '${d.year}',
      'MM' => _two(d.month),
      'M' => '${d.month}',
      'dd' => _two(d.day),
      _ => '${d.day}',
    },
  );

  static String _dmy(DateTime d) => '${_two(d.day)}/${_two(d.month)}/${d.year}';

  /// `dd/MM/yyyy` → date (`null` if invalid, e.g. 31/02)
  static DateTime? _parseDmy(String s) {
    final m = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})$').firstMatch(s.trim());
    if (m == null) return null;
    final d = DateTime(int.parse(m[3]!), int.parse(m[2]!), int.parse(m[1]!));
    return d.day == int.parse(m[1]!) && d.month == int.parse(m[2]!) ? d : null;
  }

  static String _trimRoute(String s) => s.replaceAll(RegExp(r'^/+|/+$'), '');
}

/// Widget-finding properties of a step (placeholders already replaced)
class _Query {
  final String? text, id, icon, route, inside;
  final WidgetType? type;
  final TextMatch match;
  final RegExp? _re;

  /// `match` compares the Key (no `label` in the step)
  final RegExp? _idRe;

  _Query({this.text, this.id, this.type, this.icon, this.route, this.inside, this.match = TextMatch.exact})
    : _re = match == TextMatch.regex && text != null ? RegExp(text) : null,
      _idRe = match == TextMatch.regex && text == null && id != null ? RegExp(id) : null;

  /// Key [key] is [id]: compared by `match` when the step has no `label` (`lab-job-` contains, `^lab-job-\d+$` regex),
  /// else exactly
  bool idMatches(String? key) {
    if (key == null) return false;
    if (text != null) return key == id;
    return switch (match) {
      TextMatch.exact => key == id,
      TextMatch.contains => key.contains(id!),
      TextMatch.regex => _idRe!.hasMatch(key),
    };
  }

  /// Whether [s] (trimmed) matches `label` according to [match]
  bool textMatches(String s) => switch (match) {
    TextMatch.exact => s == text,
    TextMatch.contains => s.contains(text!),
    TextMatch.regex => _re!.hasMatch(s),
  };

  factory _Query.of(BistAction s, String Function(String) value) => _Query(
    text: s.label == null ? null : value(s.label!),
    id: s.id == null ? null : value(s.id!),
    type: s.type,
    icon: s.icon,
    route: s.route == null ? null : value(s.route!),
    inside: s.inside == null ? null : value(s.inside!),
    match: s.match,
  );

  bool get hasTarget => text != null || id != null || icon != null || type != null;

  String describe() => [
    if (text != null) match == TextMatch.exact ? 'label "$text"' : 'label ${match.name} "$text"',
    if (id != null) text == null && match != TextMatch.exact ? 'id ${match.name} "$id"' : 'id "$id"',
    if (type != null) 'type ${type!.name}',
    if (icon != null) 'icon $icon',
    if (route != null) 'route $route',
    if (inside != null) 'inside "$inside"',
  ].join(' ');
}

/// PNG → JPEG (in an isolate: ~100 ms). Only `decodePng` / `encodeJpg`, the same in package:image 3 and 4, so apps
/// still on image 3 can use BIST.
List<int> _pngToJpg(Uint8List png) => img.encodeJpg(img.decodePng(png)!, quality: 80);
