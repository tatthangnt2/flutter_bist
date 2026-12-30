part of '../flutter_bist.dart';

/// Loads and runs BIST scripts. Use the single instance: `Bist.instance` (static helpers forward to it).
///
/// Scripts (JSON of the script model `src/unit.dart`, the root is a [BistScript]) are added with [add] / [loadAssets]; [run]
/// runs a node and its preconditions, results go to [results]. Agents can run scripts without tapping:
/// `--dart-define=BIST_RUN_IDS=<id or number>[,...]` (debug / profile builds). Every action also prints a `BIST|{...}` line.
class Bist extends ChangeNotifier {
  Bist._();

  /// The single instance
  static final instance = Bist._();

  /// Tracks routes for the default [BistProvider] – add it to `MaterialApp.navigatorObservers`
  static final navigatorObserver = BistNavigatorObserver();

  /// Ready-made tests for a kind of widget, one line for each widget of a page:
  /// `Bist.components.button(id: 'post-comment', shows: expect(BistFinder(id: 'comment-input')))`
  static const components = _BistComponent();

  /// The cases of the test case catalog, one function for each code, which returns the steps:
  /// `Bist.testcase.ITA_0301(id: 'post-comment', shows: expect(BistFinder(id: 'comment-input')))`
  static const testcase = _TestCase();

  /// Ids / numbers to run when the app starts (`--dart-define=BIST_RUN_IDS=...`), debug / profile builds only
  // ignore: constant_identifier_names – same name as the --dart-define key
  static const BIST_RUN_IDS = String.fromEnvironment('BIST_RUN_IDS');

  /// Tags whose tests run when the app starts (`--dart-define=BIST_RUN_TAGS=smoke,DN-001`, any of them), after [BIST_RUN_IDS]
  // ignore: constant_identifier_names – same name as the --dart-define key
  static const BIST_RUN_TAGS = String.fromEnvironment('BIST_RUN_TAGS');

  /// How much of the scripts to run when the app starts (`--dart-define=BIST_RUN_MODE=quick`, `full`, `deep`): for
  /// [BIST_RUN_IDS] / [BIST_RUN_TAGS]; without them, every script runs in this mode
  // ignore: constant_identifier_names – same name as the --dart-define key
  static const BIST_RUN_MODE = String.fromEnvironment('BIST_RUN_MODE');

  /// Languages, screen sizes to run in when the app starts (`--dart-define=BIST_RUN_LOCALES=vi,en`, `BIST_RUN_SIZES=phone`), of
  /// those the script has; missing: as [runVariants]
  // ignore: constant_identifier_names – same name as the --dart-define key
  static const BIST_RUN_LOCALES = String.fromEnvironment('BIST_RUN_LOCALES');
  // ignore: constant_identifier_names, public_member_api_docs
  static const BIST_RUN_SIZES = String.fromEnvironment('BIST_RUN_SIZES');

  /// Port of the MCP server started by [init] (`--dart-define=BIST_MCP_PORT=7357`, any build mode; 0 = none)
  // ignore: constant_identifier_names – same name as the --dart-define key
  static const BIST_MCP_PORT = int.fromEnvironment('BIST_MCP_PORT');

  /// WebSocket URL of the MCP bridge to connect to (`--dart-define=BIST_MCP_WS=ws://127.0.0.1:7358/bist-ws`, works on web too)
  // ignore: constant_identifier_names – same name as the --dart-define key
  static const BIST_MCP_WS = String.fromEnvironment('BIST_MCP_WS');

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

  /// Values of the script settings for runs without the popup (CI, `BIST_RUN_IDS`, MCP without `settings`):
  /// `--dart-define=BIST_SETTINGS={"account":"review","slow":true}` – a key applies to every script that has a setting
  /// with that id
  // ignore: constant_identifier_names – same name as the --dart-define key
  static const BIST_SETTINGS = String.fromEnvironment('BIST_SETTINGS');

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
  /// The script sources added in the ⚙ Settings of [BistView] (URLs, pasted JSON) and the one in use are remembered: the
  /// next start loads that one instead of [scriptAssets] ([source], [sources]); a URL loads its saved copy first, then
  /// downloads it again in the background.
  ///
  /// [scripts]: the texts of script `.json` files, read like the assets of [scriptAssets]. An asset is in every build, code only
  /// where it is imported: `bin/bist.mjs … --dart <file.dart>` writes them as a Dart list, and a build whose `main()` does not
  /// import that file does not have the scripts.
  ///
  /// [bundle] replaces `rootBundle` (tests).
  static Future<int> init({
    BistProvider? provider,
    String? scriptAssets,
    List<String> scripts = const [],
    bool dartDefine = true,
    AssetBundle? bundle,
    bool? showBistOverlay,
  }) async {
    instance.provider = provider ?? BistProvider();
    instance.showOverlay = overlayShown(flag: showBistOverlay, define: SHOW_BIST_OVERLAY, release: kReleaseMode);
    instance._assetPrefix = scriptAssets;
    instance._texts = scripts;
    instance._bundle = bundle;
    instance._added.clear();
    instance._source = BistSource.app;
    // No await without assets: an app that does not wait for init() has its scripts at once
    var count = scriptAssets == null ? 0 : await instance.loadAssets(scriptAssets, bundle: bundle);
    count += instance._addTexts();
    instance._source = BistSource.app.withSuites(instance._appSuites = instance._scripts.length);
    count = await instance._restoreSource() ?? count;
    if (dartDefine) unawaited(instance.reportInterrupted());
    await instance._restoreMain();
    if (dartDefine) unawaited(instance.runFromEnvironment());
    if (dartDefine && BIST_MCP_WS.isNotEmpty && instance.mcp == null) {
      unawaited(
        instance
            .connectMcp(Uri.parse(BIST_MCP_WS), token: BIST_MCP_TOKEN)
            .then<void>((_) {}, onError: (Object e) => _print({'mcp': null, 'ok': false, 'error': 'MCP WS: $e'})),
      );
    } else if (dartDefine && BIST_MCP_PORT > 0 && !kIsWeb && instance.mcp == null) {
      unawaited(
        instance
            .serveMcp(port: BIST_MCP_PORT, shared: BIST_MCP_SHARED, token: BIST_MCP_TOKEN)
            .then<void>((_) {}, onError: (Object e) => _print({'mcp': null, 'ok': false, 'error': 'MCP server: $e'})),
      );
    }
    return count;
  }

  /// [BistView.overlay] shows its floating button (set by [init] from `showBistOverlay` / `SHOW_BIST_OVERLAY`). Setting
  /// it shows / hides the button at once (an open box closes with it); the app remembers the choice if it wants to.
  bool get showOverlay => _showOverlay;
  bool _showOverlay = !kReleaseMode;
  set showOverlay(bool on) {
    if (on == _showOverlay) return;
    _showOverlay = on;
    notifyListeners();
  }

  /// Whether the floating button shows: [flag] when given, else in every build with [define]
  /// (`SHOW_BIST_OVERLAY=true`), else only when not [release]
  static bool overlayShown({bool? flag, bool define = false, bool release = false}) => flag ?? (define || !release);

  // ==== Script sources (⚙ Settings): the app's, added URLs / pasted JSON – one in use at a time, remembered ====

  String? _assetPrefix;
  List<String> _texts = const [];
  AssetBundle? _bundle;
  BistSource _source = BistSource.app;
  final _added = <BistSource>[];

  /// Source of the loaded scripts now
  BistSource get source => _source;

  /// Every source: the app's scripts first, then the ones added in Settings ([addSource]), oldest first
  List<BistSource> get sources => [
    _source.id == BistSource.app.id ? _source : BistSource.app.withSuites(_appSuites),
    for (final s in _added) s.id == _source.id ? _source : s,
  ];

  /// Number of roots of the app's scripts, last time they were loaded
  int _appSuites = 0;

  /// Downloads the text at a URL (replace in tests). Default: [httpGet].
  @visibleForTesting
  Future<String> Function(Uri url) download = httpGet;

  /// The default [download]: GET with `dart:io` `HttpClient` (or `fetch` on the web), 20 s; throws on a status other than 200
  static Future<String> httpGet(Uri url) => platformHttpGet(url);

  /// Scripts in [text]: one script file (`{"bist":"1.0","type":"script",…}`; the old format with a root suite too) or a
  /// list of them. Checked like the script assets; throws [FormatException] with the errors.
  static List<BistScript> parseScripts(String text) {
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException catch (e) {
      throw FormatException('Not JSON: ${e.message}');
    }
    final list = json is List ? json : [json];
    if (list.isEmpty) throw const FormatException('No scripts: an empty list');
    final out = <BistScript>[];
    for (final (i, r) in list.indexed) {
      if (r is! Map) throw FormatException('Script ${i + 1}: an object like {"bist":"$kBistFormat","type":"script",…}, not ${r.runtimeType}');
      try {
        out.add(BistScript.fromJson(Map<String, Object?>.from(r)));
      } on UnsupportedError catch (e) {
        throw FormatException('${e.message}');
      }
    }
    return out;
  }

  /// Whether [input] (the one box of the Add popup) is a URL: one line starting with `http://` or `https://` (spaces
  /// around ignored); anything else is taken as script JSON
  static bool isUrl(String input) {
    final t = input.trim();
    return !t.contains('\n') && RegExp(r'^https?://', caseSensitive: false).hasMatch(t);
  }

  /// Adds a source named [name]: the scripts at [url] (downloaded now) or the pasted JSON [json] (one root or a list, see
  /// [parseScripts]); or [input], either of them, told apart by [isUrl]. Checked first: returns the error (download,
  /// JSON, script, a name already used) and adds nothing. Remembered across app starts with its scripts; [use]: switch
  /// to it now. Returns `null` when added.
  Future<String?> addSource({required String name, String? input, String? url, String? json, bool use = true}) async {
    final n = name.trim();
    if (n.isEmpty) return 'Name is empty';
    if (sources.any((s) => s.name == n)) return 'A source named "$n" exists already';
    if (input != null) {
      if (url != null || json != null) return 'Give input, or a URL / the JSON, not both';
      if (input.trim().isEmpty) return 'Give a URL or the JSON of the scripts';
      isUrl(input) ? url = input : json = input;
    }
    if ((url == null) == (json == null)) return 'Give a URL or the JSON of the scripts';
    final kind = url != null ? BistSourceKind.url : BistSourceKind.paste;
    String text;
    Uri? uri;
    if (url != null) {
      uri = Uri.tryParse(url.trim());
      if (uri == null || !uri.hasScheme || !uri.scheme.startsWith('http') || uri.host.isEmpty) return 'Not a URL: $url';
      try {
        text = await download(uri);
      } catch (e) {
        return 'Cannot download: $e';
      }
    } else {
      text = json!;
    }
    final List<BistScript> roots;
    try {
      roots = parseScripts(text);
    } on FormatException catch (e) {
      return e.message;
    }
    final id = appId;
    if (roots.every((r) => !r.isFor(id))) {
      return 'Not for this app ($id): the scripts are for ${{for (final r in roots) ...r.appIds.keys}.join(', ')}';
    }
    final added = BistSource('s${DateTime.now().microsecondsSinceEpoch}', kind, n, url: uri?.toString(), time: DateTime.now(), suites: roots.length);
    _added.add(added);
    await _saveText(added.id, text);
    if (use) {
      _apply(roots, added);
    } else {
      notifyListeners();
    }
    await _saveSources();
    return null;
  }

  /// Uses source [id] ([sources]): the app's scripts, a URL (downloaded again; offline: its saved copy, "saved copy
  /// from …") or pasted JSON. Remembered across app starts. Returns an error (the scripts stay) or `null`.
  Future<String?> useSource(String id) async {
    if (id == BistSource.app.id) {
      final prefix = _assetPrefix;
      final before = List.of(_scripts);
      try {
        _scripts.clear();
        if (prefix != null) await loadAssets(prefix, bundle: _bundle);
        _addTexts();
      } catch (e) {
        _scripts
          ..clear()
          ..addAll(before);
        notifyListeners();
        return '$e';
      }
      _source = BistSource.app.withSuites(_appSuites = _scripts.length);
      notifyListeners();
      await _saveSources();
      return null;
    }
    final s = _added.where((x) => x.id == id).firstOrNull;
    if (s == null) return 'No source $id';
    final err = await _load(s, refresh: true);
    if (err == null) await _saveSources();
    return err;
  }

  /// The app's scripts again (same as `useSource('app')`)
  Future<String?> useAppScripts() => useSource(BistSource.app.id);

  /// Forgets added source [id] and its scripts; the one in use → the app's scripts
  Future<void> removeSource(String id) async {
    if (id == BistSource.app.id) return;
    _added.removeWhere((s) => s.id == id);
    try {
      await storageDeleteSource(provider.storageDir, 'scripts_$id.json');
    } catch (_) {}
    if (_source.id == id) {
      await useAppScripts();
    } else {
      notifyListeners();
      await _saveSources();
    }
  }

  /// Loads [s]: a URL downloads it when [refresh] (saved again), else / offline its saved copy. An error or `null`.
  Future<String?> _load(BistSource s, {required bool refresh}) async {
    String? downloadError;
    if (s.kind == BistSourceKind.url && refresh && s.url != null) {
      try {
        final text = await download(Uri.parse(s.url!));
        final roots = parseScripts(text);
        await _saveText(s.id, text);
        _replaceAdded(s.withTime(DateTime.now()));
        _apply(roots, s.withTime(DateTime.now()).withSuites(roots.length));
        return null;
      } on FormatException catch (e) {
        downloadError = e.message;
      } catch (e) {
        downloadError = 'Cannot download: $e';
      }
    }
    try {
      final saved = await storageReadSource(provider.storageDir, 'scripts_${s.id}.json');
      if (saved == null) return downloadError ?? 'No saved copy of "${s.name}"';
      final roots = parseScripts(saved);
      _apply(roots, downloadError != null ? s.withSuites(roots.length).asSavedCopy() : s.withSuites(roots.length));
      if (downloadError != null) debugPrint('[BIST] ${s.name}: $downloadError – using the copy saved ${s.time}');
      return null;
    } on FormatException catch (e) {
      return e.message;
    }
  }

  void _replaceAdded(BistSource s) {
    final i = _added.indexWhere((x) => x.id == s.id);
    if (i >= 0) _added[i] = s;
  }

  void _apply(List<BistScript> roots, BistSource from) {
    _scripts
      ..clear()
      ..addAll(roots);
    _source = from;
    for (final r in roots) {
      for (final w in scriptWarnings(r).take(10)) {
        debugPrint('[BIST] ${r.id}: $w');
      }
    }
    notifyListeners();
  }

  /// Warnings of a loaded script that do not stop it: old format, `minVersion` ignored, not for this app, written for
  /// another app version, steps that find by text without `locale`
  List<String> scriptWarnings(BistScript s) => [...s.warnings, ?appWarning(s), ...localeWarnings(s.toRootJson())];

  /// `<platform>:<package>` of the app (`android:com.example.app`), `null` when [BistProvider.appPackage] is not given
  String? get appId {
    final p = provider.appPackage;
    return p == null || p.isEmpty ? null : '${provider.platform}:$p';
  }

  /// Why [s] does not run in this app (`appIds` without this app), `null` = it runs
  String? notForApp(BistScript s) => s.isFor(appId) ? null : 'Not for this app ($appId): the script is for ${s.appIds.keys.join(', ')}';

  /// Warning when [s] is not for this app, or was written for another version of it (`null`: none)
  String? appWarning(BistScript s) {
    final na = notForApp(s);
    if (na != null) return na;
    final want = s.versionFor(appId), have = provider.appVersion;
    if (want == null || have == null) return null;
    String name(String v) => v.split('+').first.trim();
    return name(want) == name(have) ? null : 'written for version $want, the app is $have';
  }

  /// Settings values of a run of [s]: the defaults, then `BIST_SETTINGS`, then [given] (the popup, MCP `run`). Returns
  /// (values, errors): [given] keys that are not settings of [s] or wrong values are errors.
  (Map<String, Object?>, List<String>) settingsFor(BistScript s, [Map<String, Object?>? given]) {
    final values = s.settingDefaults;
    final errors = <String>[];
    void put(Map<String, Object?> from, {required bool strict}) {
      for (final MapEntry(:key, :value) in from.entries) {
        final setting = s.settings.where((x) => x.id == key).firstOrNull;
        if (setting == null) {
          if (strict) errors.add('no setting "$key" in ${s.id} (${s.settings.isEmpty ? 'it has none' : s.settings.map((x) => x.id).join(', ')})');
          continue;
        }
        final (v, err) = setting.parse(value);
        err == null ? values[key] = v : errors.add(err);
      }
    }

    if (BIST_SETTINGS.isNotEmpty) {
      try {
        put(Map<String, Object?>.from(jsonDecode(BIST_SETTINGS) as Map), strict: false);
      } catch (e) {
        errors.add('BIST_SETTINGS is not a JSON object: $e');
      }
    }
    if (given != null) put(given, strict: true);
    return (values, errors);
  }

  /// Settings chosen in the popup last time, by script id (the popup starts from them)
  final lastSettings = <String, Map<String, Object?>>{};

  Future<void> _saveText(String id, String text) async {
    try {
      await storageWriteSource(provider.storageDir, 'scripts_$id.json', text);
    } catch (e) {
      debugPrint('[BIST] cannot save the scripts of $id: $e');
    }
  }

  /// Remembers the added sources and the one in use (`sources.json`)
  Future<void> _saveSources() async {
    try {
      await storageWriteSource(
        provider.storageDir,
        'sources.json',
        jsonEncode({
          'current': _source.id,
          'sources': [for (final s in _added) s.toJson()],
        }),
      );
    } catch (e) {
      debugPrint('[BIST] cannot save the script sources: $e');
    }
  }

  /// Reads the remembered sources and loads the one in use (a URL: its saved copy, then a download in the background).
  /// Returns the number of roots loaded, `null` when the app's scripts are in use (or nothing was remembered).
  Future<int?> _restoreSource() async {
    try {
      final text = await storageReadSource(provider.storageDir, 'sources.json');
      if (text == null) return null;
      final j = Map<String, Object?>.from(jsonDecode(text) as Map);
      _added
        ..clear()
        ..addAll([
          for (final x in (j['sources'] as List? ?? const []))
            if (x is Map) BistSource.fromJson(Map<String, Object?>.from(x)),
        ]);
      final current = _added.where((s) => s.id == j['current']).firstOrNull;
      if (current == null) return null;
      final err = await _load(current, refresh: false);
      if (err != null) {
        debugPrint('[BIST] the saved scripts of "${current.name}" are invalid, using the app scripts: $err');
        return null;
      }
      if (current.kind == BistSourceKind.url) {
        // Fresh copy in the background; offline: the saved copy stays ("saved copy from …")
        _source = _source.asSavedCopy();
        unawaited(
          _load(current, refresh: true).then((err) {
            if (err != null) debugPrint('[BIST] $err');
          }),
        );
      }
      return _scripts.length;
    } catch (e) {
      debugPrint('[BIST] cannot read the script sources: $e');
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
    final format = [
      for (final r in scripts)
        for (final w in [...r.warnings, ?appWarning(r)]) '${r.id}: $w',
    ];
    return [
      if (missing.isEmpty)
        'screen $screen: every script step checked here is on screen'
      else ...[
        'screen $screen: ${missing.length} script steps not on screen',
        ...missing,
      ],
      if (format.isNotEmpty) ...['scripts: ${format.length} warnings (format, app, version)', ...format],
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

  /// Connects to an MCP bridge over WebSocket (reverse connection, works on Flutter Web as well as mobile/desktop).
  /// Prints `BIST|{"mcp":"ws://..."}`.
  Future<BistMcpServer> connectMcp(Uri url, {String? token}) async {
    final running = mcp;
    if (running != null) return running;
    final server = mcp = await BistMcpServer.connectWebSocket(this, url: url, token: token);
    _print({'mcp': server.url.toString()});
    return server;
  }

  /// Stops the MCP server
  Future<void> stopMcp() async {
    final server = mcp;
    mcp = null;
    await server?.close();
  }

  final _scripts = <BistScript>[];
  final _results = <BistResult>[];
  final _lastStatus = Expando<BistStatus>('bistStatus');

  /// The tester's choice of main scenarios: script → unit → main or not ([BistMainScenarios.setMain])
  final _mainChoices = <String, Map<String, bool>>{};

  /// Most generated tests in one deep run
  int deepMax = BistDeepPlan.defaultMax;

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
  List<BistScript> get scripts => List.unmodifiable(_scripts);

  /// Runs, newest first
  List<BistResult> get results => List.unmodifiable(_results);

  bool get isRunning => _current != null;

  /// The run in progress was paused ([pause]) and has not gone on yet
  bool get isPaused => _current?.isPaused ?? false;

  void _changed() => notifyListeners();

  /// Stops the run in progress (every language and screen size of [runVariants]) as soon as it can: the step running gives up,
  /// its `after` actions, those of its groups and the `after` units of the script still run. The tests that ended keep their
  /// result, the one cut short is [BistStatus.skipped], the others stay [BistStatus.none]. [run] then returns the result, with
  /// [BistResult.stopped]. Returns false when nothing runs.
  bool stop() {
    final r = _current;
    if (r == null) return false;
    r.stop();
    notifyListeners();
    return true;
  }

  /// Pauses the run in progress: the tester can use the app, open the BIST box or another one over it. The step running ends first,
  /// or stops waiting for what it looks for; no step runs out of time meanwhile. Returns true once the run holds still, false when
  /// nothing runs or the run ended or was stopped first. [resume] goes on, [stop] ends the run.
  Future<bool> pause() {
    final r = _current;
    if (r == null) return Future.value(false);
    final held = r.hold();
    notifyListeners();
    return held;
  }

  /// Goes on with the run [pause] paused, from where it was, after closing the BIST box ([BistOwnUi.closeAll]). A box of your own over
  /// the app has to be closed too. Returns false when no run is paused.
  bool resume() {
    final r = _current;
    if (r == null || !r.isPaused) return false;
    r.resume();
    notifyListeners();
    return true;
  }

  /// Adds a script (replaces the one with the same id). A plain [BistSuite] (the old format) is turned into a script
  /// ([BistScript.wrap]); running that suite runs the script.
  void add(BistSuite suite) {
    final root = BistScript.wrap(suite);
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
  /// are skipped (printed to the console), [localeWarnings] are printed too. A `.bist` written in Dart (the source the editor and
  /// `bin/bist.mjs` read) is skipped quietly: the app reads the `.json` exported from it. Returns the number of files loaded.
  Future<int> loadAssets(String prefix, {AssetBundle? bundle}) async {
    final b = bundle ?? rootBundle;
    var count = 0;
    final manifest = await AssetManifest.loadFromAssetBundle(b);
    final keys = manifest.listAssets().where((k) => k.startsWith(prefix) && (k.endsWith('.bist') || k.endsWith('.json'))).toList()..sort();
    for (final key in keys) {
      try {
        final text = await b.loadString(key);
        if (key.endsWith('.bist') && !text.trimLeft().startsWith('{')) continue;
        if (_addText(key, text)) count++;
      } catch (e) {
        debugPrint('[BIST] Skipped $key: $e');
      }
    }
    return count;
  }

  /// Adds the scripts given to [init] as texts. Returns how many.
  int _addTexts() {
    var count = 0;
    for (final (i, text) in _texts.indexed) {
      if (_addText('script ${i + 1}', text)) count++;
    }
    return count;
  }

  /// Adds the script in [text], the JSON of the file [name]; an invalid one is skipped (printed to the console)
  bool _addText(String name, String text) {
    try {
      final script = BistScript.fromJson(Map<String, Object?>.from(jsonDecode(text) as Map));
      add(script);
      // Not errors: old format, not for this app / version, steps that find by text without locale
      final warnings = scriptWarnings(script);
      for (final w in warnings.take(10)) {
        debugPrint('[BIST] $name: $w');
      }
      if (warnings.length > 10) debugPrint('[BIST] $name: … ${warnings.length - 10} more warnings');
      return true;
    } catch (e) {
      debugPrint('[BIST] Skipped $name: $e');
      return false;
    }
  }

  /// Node with [idOrNumber] (an id, or a number like `2.1.3` – numbers of the n-th root start with n). Two scripts may hold
  /// the same id (a script of its own file, and the main script it is part of): the script of [near] is searched first.
  BistUnit? find(String idOrNumber, {BistUnit? near}) {
    final own = near?.script;
    for (final g in [?own, ..._scripts]) {
      final rs = g.findId(idOrNumber);
      if (rs != null) return rs;
    }
    final parts = idOrNumber.split('.');
    final i = int.tryParse(parts.first);
    if (i == null || i < 1 || i > _scripts.length) return null;
    final root = _scripts[i - 1];
    return parts.length == 1 ? root : root.findNumber(parts.skip(1).join('.'));
  }

  /// Number of [c] in the list of scripts (the n-th root → `n`, children → `n.1.2`, the script's pre units → `n.pre1`)
  String numberOf(BistUnit c) {
    c = _unwrap(c);
    final root = c.path.first;
    final i = _scripts.indexWhere((s) => identical(s, root)) + 1;
    return c.number.isEmpty ? '$i' : '$i.${c.number}';
  }

  /// The script made from [c] when [c] is a plain suite given to [add]
  BistUnit _unwrap(BistUnit c) => c is BistSuite && c is! BistScript && c.parent == null ? _scripts.where((s) => identical(s.wrapped, c)).firstOrNull ?? c : c;

  /// Status of the last run of [c] (a test, or a suite: failed if a child failed)
  BistStatus lastStatus(BistUnit c) {
    c = _unwrap(c);
    if (c is BistCase) return _lastStatus[c] ?? BistStatus.none;
    final all = (c as BistSuite).cases.map(lastStatus).toList();
    if (all.any((e) => e == BistStatus.running)) return BistStatus.running;
    if (all.any((e) => e.isFailure)) return BistStatus.failed;
    if (all.any((e) => e == BistStatus.blocked)) return BistStatus.blocked;
    if (all.isNotEmpty && all.every((e) => e == BistStatus.passed || e == BistStatus.manual || e == BistStatus.notApplicable)) {
      return all.any((e) => e == BistStatus.passed) ? BistStatus.passed : all.first;
    }
    return BistStatus.none;
  }

  /// App version (`null` = unknown), compared with the version in the script `appIds` (a warning when it differs)
  BistVersion? get appVersion {
    final v = provider.appVersion;
    if (v == null) return null;
    try {
      return BistVersion.parse(v);
    } on FormatException {
      return BistVersion.tryFrom(v);
    }
  }

  bool _runFromEnvironmentStarted = false;

  /// Runs [BIST_RUN_IDS] (debug / profile builds) once the app shows its first screen. Only the first call does anything
  /// ([init] already calls it unless `dartDefine: false`), so older code that also calls it does not run scripts twice.
  Future<void> runFromEnvironment({Duration delay = const Duration(seconds: 3)}) async {
    if (kReleaseMode || (BIST_RUN_IDS.isEmpty && BIST_RUN_TAGS.isEmpty && BIST_RUN_MODE.isEmpty) || _runFromEnvironmentStarted) return;
    _runFromEnvironmentStarted = true;
    final mode = BIST_RUN_MODE.isEmpty ? BistRunMode.full : BistRunMode.of(BIST_RUN_MODE);
    if (mode == null) {
      _print({'run': BIST_RUN_IDS, 'ok': false, 'error': 'BIST_RUN_MODE=$BIST_RUN_MODE: quick, full or deep – nothing run'});
      return;
    }
    List<String>? list(String s) => s.isEmpty
        ? null
        : [
            for (final x in s.split(','))
              if (x.trim().isNotEmpty) x.trim(),
          ];
    final locales = list(BIST_RUN_LOCALES), sizes = list(BIST_RUN_SIZES);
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
    if (BIST_RUN_IDS.isEmpty && BIST_RUN_TAGS.isEmpty) {
      for (final s in List.of(scripts)) {
        await runVariants(s, mode: mode, locales: locales, sizes: sizes);
      }
      return;
    }
    for (final id in BIST_RUN_IDS.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty)) {
      final c = find(id);
      if (c == null) {
        _print({'run': id, 'ok': false, 'error': 'No such node: $id'});
        continue;
      }
      await runVariants(c, mode: mode, locales: locales, sizes: sizes);
    }
    final tags = BIST_RUN_TAGS.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toSet();
    if (tags.isEmpty) return;
    final cases = findTagged(tags);
    if (cases.isEmpty) _print({'run': 'tags:$BIST_RUN_TAGS', 'ok': false, 'error': 'No test with these tags'});
    for (final s in scripts) {
      final only = cases.where((c) => identical(c.script, s)).toList();
      if (only.isNotEmpty) await runVariants(s, only: only, mode: mode, locales: locales, sizes: sizes);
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

  /// Runs that never ended – the app stopped (crash, killed by the system or the tester) while a script ran. Each is
  /// reported once as a `BIST|{"run":…,"status":"interrupted","lastStep":…}` line and returned (newest first), with the last
  /// step logged before the stop. [init] calls it.
  Future<List<Map<String, Object?>>> reportInterrupted() async {
    final rs = <Map<String, Object?>>[];
    try {
      for (final line in await runReadInterrupted(provider.tempDir, kBistRunningMarker)) {
        _print(line);
        rs.add(line);
      }
    } catch (e) {
      debugPrint('[BIST] cannot read old runs: $e');
    }
    return rs;
  }

  /// Runs [c]: preconditions of its parent groups, the nodes before it inside a `BistSequence` and what they need
  /// ([BistUnit.needs]), then [c].
  ///
  /// [settings]: values of the script settings (the popup, MCP `run`), over the defaults and `BIST_SETTINGS` – wrong
  /// ones end the run at once with the error ([settingsFor])
  /// [only]: nodes in [c] to run (e.g. [findTagged]), in one run: what several of them need runs once
  /// A project runs without its `api` and `components` groups ([BistProjectTree.runParts]).
  ///
  /// [variant]: the language and screen size of the run (missing: the first ones of the script). [runVariants] runs them all.
  ///
  /// [mode]: [BistRunMode.quick] – only the main scenarios of [c] ([BistMainScenarios.mainOf]) and what they need;
  /// [BistRunMode.deep] – everything, then the tests BIST makes itself
  Future<BistResult> run(
    BistUnit c, {
    Map<String, Object?>? settings,
    Iterable<BistUnit>? only,
    BistRunMode mode = BistRunMode.full,
    BistVariant? variant,
  }) async {
    c = _unwrap(c);
    variant ??= variantsOf(c).first;
    final result = BistResult(c.path.first, numberOf(c.path.first), target: c)
      ..mode = mode
      ..variant = variant;
    if (mode == BistRunMode.quick) {
      final guessed = _unmarkedWarning(c, only);
      only = _mainIn(c, only);
      if (only.isNotEmpty) result.warnings.addAll([?guessed]);
      if (only.isEmpty) {
        result
          ..done = true
          ..error = 'No main scenario in "${c.name}" – nothing run';
        _print({'run': numberOf(c), 'ok': false, 'error': result.error});
        return result;
      }
    }
    if (only == null) {
      final parts = c.runParts;
      if (parts.isEmpty) {
        result
          ..done = true
          ..error = 'Only api and components in "${c.name}" – nothing run';
        _print({'run': numberOf(c), 'ok': false, 'error': result.error});
        return result;
      }
      if (!identical(parts.first, c)) only = parts;
    }
    for (final u in only ?? [c]) {
      result.node(u, numberOf).fill(numberOf);
    }
    if (_current != null) {
      result.done = true;
      _print({'run': numberOf(c), 'ok': false, 'error': 'Another run is in progress'});
      return result;
    }
    final script = c.script;
    final (values, errors) = script == null ? (const <String, Object?>{}, const <String>[]) : settingsFor(script, settings);
    if (errors.isNotEmpty) {
      result
        ..done = true
        ..error = errors.join('; ');
      _print({'run': numberOf(c), 'ok': false, 'error': result.error});
      return result;
    }
    if (script != null) result.warnings.addAll([...script.warnings, ?appWarning(script)]);
    final view = WidgetsBinding.instance.platformDispatcher.views.firstOrNull;
    final frame = BistScreenFrame._show(variant.size, view == null ? null : view.physicalSize / view.devicePixelRatio);
    if (frame != null) {
      if (variant.isFirst) {
        result.warnings.add('$frame – run on the screen as it is');
      } else {
        result
          ..done = true
          ..error = frame;
        _print({'run': numberOf(c), 'variant': variant.label, 'ok': false, 'error': frame});
        return result;
      }
    }
    _results.insert(0, result);
    final r = _current = _BistExecutor(this, result, values);
    notifyListeners();
    try {
      // The BIST box (or a popup of it) open over the app would cover every element the steps tap: close it first, like
      // a run started from the box (from MCP `run` / `run_steps` too); it stays closed after the run
      if (BistOwnUi.closeAll()) await BistTouch.wait(BistTouch.settle);
      await r.open();
      await r.runTarget(c.path.first, c, only);
      // Paused during the last step: what comes next (another language, another script) does not start over the box
      await r._hold();
    } finally {
      r.close();
      BistScreenFrame._show(null, null);
      _current = null;
      currentCase.value = null;
    }
    result
      ..done = true
      ..stopped = r.isStopped
      ..duration = r._now().difference(result.time)
      ..changed();
    // CI reads the run as JUnit: `<run folder>/junit.xml`
    if (result.dir != null) {
      try {
        runWriteText(result.dir!, 'junit.xml', result.toJUnit());
      } catch (_) {}
    }
    _print({
      'run': numberOf(c),
      'name': c.name,
      'done': true,
      if (result.stopped) 'stopped': true,
      if (variant.label.isNotEmpty) 'variant': variant.label,
      'mode': mode.name,
      'status': result.status.name,
      for (final s in BistStatus.values)
        if (s != BistStatus.none && result.count(s) > 0) s.name: result.count(s),
      if (result.cases.any((c) => c.appErrors.isNotEmpty))
        'withAppErrors': [
          for (final c in result.cases)
            if (c.appErrors.isNotEmpty) c.number,
        ],
      'ms': result.duration.inMilliseconds,
      'dir': ?result.dir,
      if (r.unusedFiles > 0) 'warn': '${r.unusedFiles} pickFile file(s) never used (no file picker opened after them)',
      if (result.warnings.isNotEmpty) 'warnings': result.warnings,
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
class BistVersion implements Comparable<BistVersion> {
  final List<int> name;
  final int? code;

  const BistVersion(this.name, [this.code]);

  static final _pattern = RegExp(r'^(\d+)\.(\d+)\.(\d+)(?:\+(\d+))?$');

  static bool isValid(String s) => _pattern.hasMatch(s);

  /// Reads `1.0.0+10`; throws [FormatException] when invalid
  factory BistVersion.parse(String s) {
    final m = _pattern.firstMatch(s.trim());
    if (m == null) throw FormatException('Version must look like 1.0.0+10: "$s"');
    return BistVersion([int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!)], m[4] == null ? null : int.parse(m[4]!));
  }

  /// Reads a version from an app's version name / code (e.g. `1.2.0-beta` + `15`), `null` if it can't
  static BistVersion? tryFrom(String? versionName, [Object? versionCode]) {
    if (versionName == null) return null;
    final name = versionName.split(RegExp(r'[^0-9.]')).first;
    try {
      return BistVersion.parse(versionCode == null ? name : '$name+$versionCode');
    } on FormatException {
      return null;
    }
  }

  @override
  int compareTo(BistVersion o) {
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

/// Kind of script source in the BIST ⚙ Settings
enum BistSourceKind {
  /// The scripts that come with the app (assets, `Bist.init(scriptAssets:)`)
  app,

  /// Downloaded from a URL (a saved copy is used offline)
  url,

  /// JSON pasted in Settings
  paste,
}

/// A script source ([Bist.sources], [Bist.source]): the app's scripts, or one added in Settings
class BistSource {
  /// The app's scripts (always first in [Bist.sources], cannot be removed)
  static const app = BistSource('app', BistSourceKind.app, 'App');

  /// `app`, or made up when added
  final String id;
  final BistSourceKind kind;

  /// Name given when added
  final String name;

  /// URL of [BistSourceKind.url]
  final String? url;

  /// When it was downloaded / pasted
  final DateTime? time;

  /// The download failed (offline): the copy saved at [time] is used
  final bool savedCopy;

  /// Number of script roots (suites) – of the last load
  final int suites;

  const BistSource(this.id, this.kind, this.name, {this.url, this.time, this.savedCopy = false, this.suites = 0});

  BistSource _copy({DateTime? time, bool? savedCopy, int? suites}) =>
      BistSource(id, kind, name, url: url, time: time ?? this.time, savedCopy: savedCopy ?? this.savedCopy, suites: suites ?? this.suites);

  BistSource withSuites(int n) => _copy(suites: n);

  BistSource withTime(DateTime t) => _copy(time: t, savedCopy: false);

  BistSource asSavedCopy() => _copy(savedCopy: true);

  /// Short URL: host and the last part of the path (`example.com/…/login.json`)
  String? get shortUrl {
    final u = url == null ? null : Uri.tryParse(url!);
    if (u == null) return url;
    final parts = u.pathSegments.where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return u.host;
    return parts.length == 1 ? '${u.host}/${parts.single}' : '${u.host}/…/${parts.last}';
  }

  Map<String, Object?> toJson() => {'id': id, 'kind': kind.name, 'name': name, 'url': ?url, 'time': ?time?.toIso8601String(), 'suites': suites};

  factory BistSource.fromJson(Map<String, Object?> j) => BistSource(
    j['id'] as String? ?? 's${j.hashCode}',
    BistSourceKind.values.where((k) => k.name == j['kind']).firstOrNull ?? BistSourceKind.paste,
    j['name'] as String? ?? '?',
    url: j['url'] as String?,
    time: j['time'] is String ? DateTime.tryParse(j['time']! as String) : null,
    suites: j['suites'] is int ? j['suites']! as int : 0,
  );
}
