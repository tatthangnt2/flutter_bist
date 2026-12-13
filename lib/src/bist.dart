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

  /// Show the floating BIST button in release builds too (`--dart-define=SHOW_BIST_OVERLAY=true`), e.g. a build for
  /// testers; see [Bist.init] `showBistOverlay`
  // ignore: constant_identifier_names – same name as the --dart-define key
  static const SHOW_BIST_OVERLAY = bool.fromEnvironment('SHOW_BIST_OVERLAY');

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
  /// - [showBistOverlay]: show the floating button of [BistView.overlay] – `true` also in release builds (a build for
  ///   testers), `false` never; `null` (default): `--dart-define=SHOW_BIST_OVERLAY=true` shows it in every build, else
  ///   debug / profile builds only ([showOverlay]).
  ///
  /// The script source picked in the ⚙ Settings of [BistView] (a URL, pasted JSON) is remembered: the next start loads
  /// it instead of [scriptAssets] ([source]); a URL loads its saved copy first, then downloads it again in the
  /// background.
  ///
  /// [bundle] replaces `rootBundle` (tests).
  static Future<int> init({BistProvider? provider, String? scriptAssets, bool dartDefine = true, AssetBundle? bundle, bool? showBistOverlay}) async {
    instance.provider = provider ?? BistProvider();
    instance.showOverlay = overlayShown(flag: showBistOverlay, define: SHOW_BIST_OVERLAY, release: kReleaseMode);
    instance._assetPrefix = scriptAssets;
    instance._bundle = bundle;
    instance._source = const BistSource(BistSourceKind.app);
    var count = scriptAssets == null ? 0 : await instance.loadAssets(scriptAssets, bundle: bundle);
    instance._source = BistSource(BistSourceKind.app, suites: instance._scripts.length);
    count = await instance._restoreSource() ?? count;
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

  /// [BistView.overlay] shows its floating button (set by [init] from `showBistOverlay` / `SHOW_BIST_OVERLAY`)
  bool showOverlay = !kReleaseMode;

  /// Whether the floating button shows: [flag] when given, else in every build with [define]
  /// (`SHOW_BIST_OVERLAY=true`), else only when not [release]
  static bool overlayShown({bool? flag, bool define = false, bool release = false}) => flag ?? (define || !release);

  // ==== Script source (⚙ Settings): in the app, a URL, pasted JSON – one at a time, remembered ====

  String? _assetPrefix;
  AssetBundle? _bundle;
  BistSource _source = const BistSource(BistSourceKind.app);

  /// Where the loaded scripts come from now
  BistSource get source => _source;

  /// Downloads the text at a URL (replace in tests). Default: `HttpClient` of `dart:io` (not on the web), 20 s.
  @visibleForTesting
  Future<String> Function(Uri url) download = httpGet;

  /// The default [download]: GET with `HttpClient`, the body as text; throws on a status other than 200
  static Future<String> httpGet(Uri url) async {
    if (kIsWeb) throw UnsupportedError('Loading scripts from a URL is not supported on the web');
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final req = await client.getUrl(url).timeout(const Duration(seconds: 20));
      final res = await req.close().timeout(const Duration(seconds: 20));
      final body = await utf8.decoder.bind(res).join().timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) throw HttpException('HTTP ${res.statusCode}', uri: url);
      return body;
    } finally {
      client.close(force: true);
    }
  }

  /// Script roots in [text]: one root (`{"schema":…,"type":"suite",…}`, a script file) or a list of them. Checked like the
  /// script assets; throws [FormatException] with the errors.
  static List<BistSuite> parseScripts(String text) {
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException catch (e) {
      throw FormatException('Not JSON: ${e.message}');
    }
    final list = json is List ? json : [json];
    if (list.isEmpty) throw const FormatException('No scripts: an empty list');
    final out = <BistSuite>[];
    for (final (i, r) in list.indexed) {
      if (r is! Map) throw FormatException('Script ${i + 1}: an object like {"schema":$kTestScriptSchema,"type":"suite",…}, not ${r.runtimeType}');
      try {
        out.add(BistSuite.fromJson(Map<String, Object?>.from(r)));
      } on UnsupportedError catch (e) {
        throw FormatException('${e.message}');
      }
    }
    return out;
  }

  /// Uses the scripts that come with the app ([init] `scriptAssets`) and remembers it. Returns an error or `null`.
  Future<String?> useAppScripts() async {
    final roots = <BistSuite>[];
    final prefix = _assetPrefix;
    final before = List.of(_scripts);
    try {
      _scripts.clear();
      if (prefix != null) await loadAssets(prefix, bundle: _bundle);
      roots.addAll(_scripts);
    } catch (e) {
      _scripts
        ..clear()
        ..addAll(before);
      notifyListeners();
      return '$e';
    }
    _source = BistSource(BistSourceKind.app, suites: roots.length);
    await _saveSource();
    notifyListeners();
    return null;
  }

  /// Downloads the scripts at [url] (one root or a list, see [parseScripts]) and uses them instead of the current ones;
  /// remembered with a saved copy for the next start. Returns an error (download / JSON) or `null`: on error the
  /// current scripts stay.
  Future<String?> loadUrl(String url) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null || !uri.hasScheme || !uri.scheme.startsWith('http') || uri.host.isEmpty) return 'Not a URL: $url';
    final String text;
    try {
      text = await download(uri);
    } catch (e) {
      return 'Cannot download: $e';
    }
    final err = _use(text, BistSource(BistSourceKind.url, url: uri.toString(), time: DateTime.now()));
    if (err != null) return err;
    await _saveSource(text);
    return null;
  }

  /// Uses the pasted scripts [text] (one root or a list, see [parseScripts]) instead of the current ones; remembered for
  /// the next start. Returns the errors or `null`: on error the current scripts stay.
  Future<String?> loadPasted(String text) async {
    final err = _use(text, BistSource(BistSourceKind.paste, time: DateTime.now()));
    if (err != null) return err;
    await _saveSource(text);
    return null;
  }

  /// Replaces the scripts with those in [text]; an error (nothing changed) or `null`
  String? _use(String text, BistSource from) {
    final List<BistSuite> roots;
    try {
      roots = parseScripts(text);
    } on FormatException catch (e) {
      return e.message;
    }
    _scripts
      ..clear()
      ..addAll(roots);
    _source = from.withSuites(roots.length);
    for (final r in roots) {
      for (final w in localeWarnings(r.toRootJson()).take(10)) {
        debugPrint('[BIST] ${r.id}: $w');
      }
    }
    notifyListeners();
    return null;
  }

  Future<File> _sourceFile(String name) async {
    final dir = await provider.storageDir();
    if (!dir.existsSync()) dir.createSync(recursive: true);
    return File('${dir.path}/$name');
  }

  /// Remembers [source] (and the scripts of a URL / paste: [text])
  Future<void> _saveSource([String? text]) async {
    try {
      final s = _source;
      if (text != null) (await _sourceFile('scripts_${s.kind.name}.json')).writeAsStringSync(text, flush: true);
      (await _sourceFile('source.json')).writeAsStringSync(jsonEncode(s.toJson()), flush: true);
    } catch (e) {
      debugPrint('[BIST] cannot save the script source: $e');
    }
  }

  /// Loads the remembered source (a URL: its saved copy, then a fresh download in the background). Returns the number of
  /// roots loaded, `null` when the source is the app's scripts (or nothing was remembered).
  Future<int?> _restoreSource() async {
    try {
      final f = await _sourceFile('source.json');
      if (!f.existsSync()) return null;
      final saved = BistSource.fromJson(Map<String, Object?>.from(jsonDecode(f.readAsStringSync()) as Map));
      if (saved.kind == BistSourceKind.app) return null;
      final copy = await _sourceFile('scripts_${saved.kind.name}.json');
      if (!copy.existsSync()) return null;
      final err = _use(copy.readAsStringSync(), saved.kind == BistSourceKind.url ? saved.asSavedCopy() : saved);
      if (err != null) {
        debugPrint('[BIST] the saved scripts (${saved.kind.name}) are invalid, using the app scripts: $err');
        return null;
      }
      if (saved.kind == BistSourceKind.url && saved.url != null) {
        // Fresh copy in the background; offline: the saved copy stays ("saved copy from …")
        unawaited(
          loadUrl(saved.url!).then((err) {
            if (err != null) debugPrint('[BIST] $err – using the copy saved ${saved.time}');
          }),
        );
      }
      return _scripts.length;
    } catch (e) {
      debugPrint('[BIST] cannot read the script source: $e');
      return null;
    }
  }

  /// Every problem of the loaded scripts on the screen now, as MCP `check_scripts` reports it: steps that run on this
  /// screen whose element is not on it, steps that find by text without a `locale`. The first line sums it up.
  List<String> checkScripts() {
    final missing = _BistScreen.missingSteps(this);
    final screen = _BistScreen.name(provider.currentRoute);
    final warnings = [
      for (final r in scripts)
        for (final w in localeWarnings(r.toRootJson())) '${r.id}: $w',
    ];
    return [
      if (missing.isEmpty)
        'screen $screen: every script step checked here is on screen'
      else ...[
        'screen $screen: ${missing.length} script steps not on screen',
        ...missing,
      ],
      if (warnings.isNotEmpty) ...[
        'locale: ${warnings.length} steps find by text in a suite / case without locale (app in "${BistMcpServer._locale(provider) ?? '?'}")',
        ...warnings.take(20),
        if (warnings.length > 20) '… ${warnings.length - 20} more',
      ],
    ];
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

/// Kind of script source picked in the BIST ⚙ Settings
enum BistSourceKind {
  /// The scripts that come with the app (assets, `Bist.init(scriptAssets:)`)
  app,

  /// Downloaded from a URL (a saved copy is used offline)
  url,

  /// JSON pasted in Settings
  paste,
}

/// Where the loaded scripts come from ([Bist.source]): shown under the [BistView] title
class BistSource {
  final BistSourceKind kind;

  /// URL of [BistSourceKind.url]
  final String? url;

  /// When they were downloaded / pasted
  final DateTime? time;

  /// The download failed (offline): the copy saved at [time] is used
  final bool savedCopy;

  /// Number of script roots (suites) loaded
  final int suites;

  const BistSource(this.kind, {this.url, this.time, this.savedCopy = false, this.suites = 0});

  BistSource withSuites(int n) => BistSource(kind, url: url, time: time, savedCopy: savedCopy, suites: n);

  BistSource asSavedCopy() => BistSource(kind, url: url, time: time, savedCopy: true, suites: suites);

  /// Short URL for the title line: host and the last part of the path (`example.com/…/login.json`)
  String? get shortUrl {
    final u = url == null ? null : Uri.tryParse(url!);
    if (u == null) return url;
    final parts = u.pathSegments.where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return u.host;
    return parts.length == 1 ? '${u.host}/${parts.single}' : '${u.host}/…/${parts.last}';
  }

  Map<String, Object?> toJson() => {'kind': kind.name, 'url': ?url, 'time': ?time?.toIso8601String()};

  factory BistSource.fromJson(Map<String, Object?> j) => BistSource(
    BistSourceKind.values.where((k) => k.name == j['kind']).firstOrNull ?? BistSourceKind.app,
    url: j['url'] as String?,
    time: j['time'] is String ? DateTime.tryParse(j['time']! as String) : null,
  );
}
