part of '../flutter_bist.dart';

/// Loads and runs BIST scripts. Use the single instance: `Bist.instance` (static helpers forward to it).
///
/// Scripts (JSON of the script model `src/unit.dart`, the root is a `BistSuite`) are added with [add] / [loadAssets]; [run]
/// runs a node and its preconditions, results go to [results]. Agents can run scripts without tapping:
/// `--dart-define=BIST_RUN_IDS=<id or number>[,...]` (debug / profile builds). Every action also prints a `BIST|{...}` line.
class Bist extends ChangeNotifier {
  Bist._();

  /// The single instance
  static final instance = Bist._();

  /// Tracks routes for the default [BistProvider] – add it to `MaterialApp.navigatorObservers`
  static final navigatorObserver = BistNavigatorObserver();

  /// Ids / numbers to run when the app starts (`--dart-define=BIST_RUN_IDS=...`), debug / profile builds only
  // ignore: constant_identifier_names – same name as the --dart-define key
  static const BIST_RUN_IDS = String.fromEnvironment('BIST_RUN_IDS');

  /// Tags whose tests run when the app starts (`--dart-define=BIST_RUN_TAGS=smoke,DN-001`, any of them), after [BIST_RUN_IDS]
  // ignore: constant_identifier_names – same name as the --dart-define key
  static const BIST_RUN_TAGS = String.fromEnvironment('BIST_RUN_TAGS');

  /// Port of the MCP server started by [init] (`--dart-define=BIST_MCP_PORT=7357`, any build mode; 0 = none)
  // ignore: constant_identifier_names – same name as the --dart-define key
  static const BIST_MCP_PORT = int.fromEnvironment('BIST_MCP_PORT');

  /// Listen on every network interface (`--dart-define=BIST_MCP_SHARED=true`), see [serveMcp]
  // ignore: constant_identifier_names – same name as the --dart-define key
  static const BIST_MCP_SHARED = bool.fromEnvironment('BIST_MCP_SHARED');

  /// Token of the MCP server (`--dart-define=BIST_MCP_TOKEN=...`), see [serveMcp]
  // ignore: constant_identifier_names – same name as the --dart-define key
  static const BIST_MCP_TOKEN = String.fromEnvironment('BIST_MCP_TOKEN');

  /// Connects BIST to the app; replace it with [init]
  BistProvider provider = BistProvider();

  /// Fake server of `mockApi` / `offline` (one for the app: `keep: true` mocks outlive a run)
  late final _network = _NetworkMock()..onLog = _emitLog;

  final _logListeners = <void Function(BistLog)>[];

  /// Lines BIST itself logs (a request blocked by `offline`, answered by `mockApi`), next to the app's logs
  void _emitLog(BistLog l) {
    for (final f in List.of(_logListeners)) {
      f(l);
    }
  }

  void Function() _listenOwnLogs(void Function(BistLog) f) {
    _logListeners.add(f);
    return () => _logListeners.remove(f);
  }

  /// Connects BIST to the app and loads its scripts:
  ///
  /// - [provider]: how BIST talks to the app (default: plain Flutter app).
  /// - [scriptAssets]: asset path prefix of the scripts, e.g. `'assets/bist/'` – loads every `*.bist` / `*.json` there
  ///   ([loadAssets]); `null` loads nothing (add scripts later with [add] / [loadAssets]).
  /// - [dartDefine]: run the scripts named by `--dart-define=BIST_RUN_IDS=<id or number>[,...]` once the app is ready
  ///   ([runFromEnvironment], in the background; debug / profile builds only, nothing happens without `BIST_RUN_IDS`),
  ///   and start the MCP server when `--dart-define=BIST_MCP_PORT=<port>` is set ([serveMcp], any build mode).
  ///
  /// Completes when the scripts are loaded (not when the auto-run ends), with the number of script files loaded:
  /// ```dart
  /// await Bist.init(scriptAssets: 'assets/bist/');
  /// runApp(const MyApp());
  /// ```
  ///
  /// [bundle] replaces `rootBundle` (tests).
  static Future<int> init({BistProvider? provider, String? scriptAssets, bool dartDefine = true, AssetBundle? bundle}) async {
    instance.provider = provider ?? BistProvider();
    final count = scriptAssets == null ? 0 : await instance.loadAssets(scriptAssets, bundle: bundle);
    if (dartDefine) unawaited(instance.reportInterrupted());
    if (dartDefine) unawaited(instance.runFromEnvironment());
    if (dartDefine && BIST_MCP_PORT > 0 && !kIsWeb && instance.mcp == null) {
      unawaited(
        instance
            .serveMcp(port: BIST_MCP_PORT, shared: BIST_MCP_SHARED, token: BIST_MCP_TOKEN)
            .then<void>((_) {}, onError: (Object e) => _print({'mcp': null, 'ok': false, 'error': 'MCP server: $e'})),
      );
    }
    return count;
  }

  /// MCP server started by [serveMcp] (`null`: not started)
  BistMcpServer? mcp;

  /// Starts the MCP server so AI agents can list / run scripts, run their own steps and read results over MCP
  /// ([BistMcpServer]); returns the running one when already started. Prints `BIST|{"mcp":"http://localhost:7357/mcp"}`.
  ///
  /// - [port]: `0` = any free port ([BistMcpServer.url] tells which).
  /// - [shared]: listen on every network interface (a device on Wi-Fi) instead of loopback only; needs a [token] (made
  ///   up and printed when missing).
  /// - [token]: required from the agent as `Authorization: Bearer <token>`.
  ///
  /// Only start it in builds for testing: anything on the device (or, with [shared], on the network with the token) can
  /// then drive the app.
  Future<BistMcpServer> serveMcp({int port = BistMcpServer.defaultPort, bool shared = false, String? token}) async {
    final running = mcp;
    if (running != null) return running;
    final server = mcp = await BistMcpServer.start(this, port: port, shared: shared, token: token);
    _print({'mcp': server.url.toString(), if (shared && server.token != null && (token == null || token.isEmpty)) 'token': server.token});
    return server;
  }

  /// Stops the MCP server
  Future<void> stopMcp() async {
    final server = mcp;
    mcp = null;
    await server?.close();
  }

  final _scripts = <BistSuite>[];
  final _results = <BistResult>[];
  final _lastStatus = Expando<BistStatus>('bistStatus');
  _BistExecutor? _current;

  /// Values the app declares for `getEnv` / `{{env:<key>}}`, e.g. `Bist.instance.values['user.code'] = () => user.code;`
  /// (checked before [BistProvider.env]). Never declare tokens or passwords.
  final values = <String, String? Function()>{};

  /// Take a screenshot when a step fails / has `shot` (turn off in widget tests: screenshots need real time)
  bool screenshots = true;

  /// Skip the tests that need a tester ([BistCase.needsTester]: `confirm` / `ask`) – reported as skipped, not run
  bool skipTester = false;

  /// Test running now – logs / errors at this moment belong to it
  final currentCase = ValueNotifier<BistCase?>(null);

  /// Roots of the loaded scripts (one per script file)
  List<BistSuite> get scripts => List.unmodifiable(_scripts);

  /// Runs, newest first
  List<BistResult> get results => List.unmodifiable(_results);

  bool get isRunning => _current != null;

  void _changed() => notifyListeners();

  /// Adds a script tree (replaces the one with the same root id)
  void add(BistSuite root) {
    final i = _scripts.indexWhere((e) => e.id == root.id);
    if (i >= 0) {
      _scripts[i] = root;
    } else {
      _scripts.add(root);
    }
    notifyListeners();
  }

  /// Removes every script
  void clear() {
    _scripts.clear();
    notifyListeners();
  }

  /// Removes every result
  void clearResults() {
    _results.clear();
    notifyListeners();
  }

  /// Loads every `*.bist` / `*.json` asset whose path starts with [prefix] (e.g. `assets/bist/`), sorted by name. Invalid files
  /// are skipped (printed to the console), [localeWarnings] are printed too. Returns the number of files loaded.
  Future<int> loadAssets(String prefix, {AssetBundle? bundle}) async {
    final b = bundle ?? rootBundle;
    var count = 0;
    final manifest = await AssetManifest.loadFromAssetBundle(b);
    final keys = manifest.listAssets().where((k) => k.startsWith(prefix) && (k.endsWith('.bist') || k.endsWith('.json'))).toList()..sort();
    for (final key in keys) {
      try {
        final json = Map<String, Object?>.from(jsonDecode(await b.loadString(key)) as Map);
        add(BistSuite.fromJson(json));
        count++;
        // Not errors: steps that find by text in a suite / case without locale fail on a device in another language
        final warnings = localeWarnings(json);
        for (final w in warnings.take(10)) {
          debugPrint('[BIST] $key: $w');
        }
        if (warnings.length > 10) debugPrint('[BIST] $key: … ${warnings.length - 10} more steps find by text without locale');
      } catch (e) {
        debugPrint('[BIST] Skipped $key: $e');
      }
    }
    return count;
  }

  /// Node with [idOrNumber] (an id, or a number like `2.1.3` – numbers of the n-th root start with n)
  BistUnit? find(String idOrNumber) {
    for (final g in _scripts) {
      final rs = g.findId(idOrNumber);
      if (rs != null) return rs;
    }
    final parts = idOrNumber.split('.');
    final i = int.tryParse(parts.first);
    if (i == null || i < 1 || i > _scripts.length) return null;
    final root = _scripts[i - 1];
    return parts.length == 1 ? root : root.findNumber(parts.skip(1).join('.'));
  }

  /// Number of [c] in the list of scripts (the n-th root → `n`, children → `n.1.2`)
  String numberOf(BistUnit c) {
    final root = c.path.first;
    final i = _scripts.indexOf(root as BistSuite) + 1;
    return c.number.isEmpty ? '$i' : '$i.${c.number}';
  }

  /// Status of the last run of [c] (a test, or a suite: failed if a child failed)
  BistStatus lastStatus(BistUnit c) {
    if (c is BistCase) return _lastStatus[c] ?? BistStatus.none;
    final all = (c as BistSuite).cases.map(lastStatus).toList();
    if (all.any((e) => e == BistStatus.running)) return BistStatus.running;
    if (all.any((e) => e.isFailure)) return BistStatus.failed;
    if (all.isNotEmpty && all.every((e) => e == BistStatus.passed || e == BistStatus.manual || e == BistStatus.notApplicable)) {
      return all.any((e) => e == BistStatus.passed) ? BistStatus.passed : all.first;
    }
    return BistStatus.none;
  }

  /// App version for `minVersion` / `maxVersion` (`null` = unknown, every script applies)
  TestVersion? get appVersion {
    final v = provider.appVersion;
    if (v == null) return null;
    try {
      return TestVersion.parse(v);
    } on FormatException {
      return TestVersion.tryFrom(v);
    }
  }

  bool _runFromEnvironmentStarted = false;

  /// Runs [BIST_RUN_IDS] (debug / profile builds) once the app shows its first screen. Only the first call does anything
  /// ([init] already calls it unless `dartDefine: false`), so older code that also calls it does not run scripts twice.
  Future<void> runFromEnvironment({Duration delay = const Duration(seconds: 3)}) async {
    if (kReleaseMode || (BIST_RUN_IDS.isEmpty && BIST_RUN_TAGS.isEmpty) || _runFromEnvironmentStarted) return;
    _runFromEnvironmentStarted = true;
    final until = DateTime.now().add(const Duration(minutes: 2));
    while (!provider.isReady && DateTime.now().isBefore(until)) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
    if (!provider.isReady) {
      // e.g. a system permission dialog blocks the app start: every step would fail on an empty screen
      _print({'run': BIST_RUN_IDS, 'ok': false, 'error': 'The app is not ready after 2 minutes – nothing run'});
      return;
    }
    await Future<void>.delayed(delay);
    for (final id in BIST_RUN_IDS.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty)) {
      final c = find(id);
      if (c == null) {
        _print({'run': id, 'ok': false, 'error': 'No such node: $id'});
        continue;
      }
      await run(c);
    }
    final tags = BIST_RUN_TAGS.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toSet();
    if (tags.isEmpty) return;
    final cases = findTagged(tags);
    if (cases.isEmpty) _print({'run': 'tags:$BIST_RUN_TAGS', 'ok': false, 'error': 'No test with these tags'});
    for (final c in cases) {
      await run(c);
    }
  }

  /// Every test whose tags (its own or a parent's) include one of [tags], in tree order
  List<BistCase> findTagged(Iterable<String> tags) {
    final want = tags.toSet();
    return [
      for (final s in scripts)
        for (final c in s.cases)
          if (c.allTags.any(want.contains)) c,
    ];
  }

  /// Runs [c]: preconditions of its parent groups, the nodes before it inside a `BistSequence`, then [c]
  /// Runs that never ended – the app stopped (crash, killed by the system or the tester) while a script ran. Each is
  /// reported once as a `BIST|{"run":…,"status":"interrupted","lastStep":…}` line and returned (newest first), with the last
  /// step logged before the stop. [init] calls it.
  Future<List<Map<String, Object?>>> reportInterrupted() async {
    final rs = <Map<String, Object?>>[];
    try {
      final root = Directory('${(await provider.tempDir()).path}/bist');
      if (!root.existsSync()) return rs;
      for (final dir in root.listSync().whereType<Directory>()) {
        final marker = File('${dir.path}/$kBistRunningMarker');
        if (!marker.existsSync()) continue;
        final info = jsonDecode(marker.readAsStringSync()) as Map<String, Object?>;
        // Last step written before the stop: newest line of the newest .log of the run
        final logs = dir.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.log')).toList()
          ..sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
        final last = logs.isEmpty ? null : logs.first.readAsLinesSync().lastWhere((l) => l.trim().isNotEmpty && !l.startsWith(' '), orElse: () => '');
        final line = {...info, 'status': 'interrupted', 'lastStep': ?last, 'dir': dir.path};
        _print(line);
        rs.add(line);
        marker.renameSync('${dir.path}/interrupted');
      }
    } catch (e) {
      debugPrint('[BIST] cannot read old runs: $e');
    }
    return rs;
  }

  Future<BistResult> run(BistUnit c) async {
    final result = BistResult(c.path.first, numberOf(c.path.first), target: c);
    result.node(c, numberOf).fill(numberOf);
    if (_current != null) {
      result.done = true;
      _print({'run': numberOf(c), 'ok': false, 'error': 'Another run is in progress'});
      return result;
    }
    _results.insert(0, result);
    final r = _current = _BistExecutor(this, result);
    notifyListeners();
    try {
      await r.open();
      await r._exec(c.path.first, c);
    } finally {
      r.close();
      _current = null;
      currentCase.value = null;
    }
    result
      ..done = true
      ..duration = DateTime.now().difference(result.time)
      ..changed();
    // CI reads the run as JUnit: `<run folder>/junit.xml`
    if (result.dir != null) {
      try {
        File('${result.dir}/junit.xml').writeAsStringSync(result.toJUnit());
      } catch (_) {}
    }
    _print({
      'run': numberOf(c),
      'name': c.name,
      'done': true,
      'status': result.status.name,
      for (final s in BistStatus.values)
        if (s != BistStatus.none && result.count(s) > 0) s.name: result.count(s),
      'ms': result.duration.inMilliseconds,
      'dir': ?result.dir,
      if (r.unusedFiles > 0) 'warn': '${r.unusedFiles} pickFile file(s) never used (no file picker opened after them)',
    });
    notifyListeners();
    return result;
  }

  static void _print(Map<String, Object?> line) {
    // ignore: avoid_print
    print('$kBistLogPrefix${jsonEncode(line)}');
  }
}

/// App version `versionName+versionCode`, e.g. `1.0.21+146` (without `+code` only versionName is compared)
class TestVersion implements Comparable<TestVersion> {
  final List<int> name;
  final int? code;

  const TestVersion(this.name, [this.code]);

  static final _pattern = RegExp(r'^(\d+)\.(\d+)\.(\d+)(?:\+(\d+))?$');

  static bool isValid(String s) => _pattern.hasMatch(s);

  /// Reads `1.0.0+10`; throws [FormatException] when invalid
  factory TestVersion.parse(String s) {
    final m = _pattern.firstMatch(s.trim());
    if (m == null) throw FormatException('Version must look like 1.0.0+10: "$s"');
    return TestVersion([int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!)], m[4] == null ? null : int.parse(m[4]!));
  }

  /// Reads a version from an app's version name / code (e.g. `1.2.0-beta` + `15`), `null` if it can't
  static TestVersion? tryFrom(String? versionName, [Object? versionCode]) {
    if (versionName == null) return null;
    final name = versionName.split(RegExp(r'[^0-9.]')).first;
    try {
      return TestVersion.parse(versionCode == null ? name : '$name+$versionCode');
    } on FormatException {
      return null;
    }
  }

  @override
  int compareTo(TestVersion o) {
    for (var i = 0; i < 3; i++) {
      final c = name[i].compareTo(o.name[i]);
      if (c != 0) return c;
    }
    if (code == null || o.code == null) return 0;
    return code!.compareTo(o.code!);
  }

  @override
  String toString() => '${name.join('.')}${code == null ? '' : '+$code'}';
}
