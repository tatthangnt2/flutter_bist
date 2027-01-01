part of '../flutter_bist.dart';

/// Thrown by [BistProvider] methods for features the app doesn't support; the step fails with a clear message.
class BistUnsupportedError extends UnsupportedError {
  /// Name of the feature, e.g. `mockApi`
  final String feature;

  BistUnsupportedError(this.feature) : super('$feature is not supported by this app (override it in its BistProvider)');
}

/// One app log line, for `expectLog`, `getLog` and the "app errors" in the logs
class BistLog {
  /// Short text to search in, e.g. `POST /api/login`
  final String tag;

  /// `debug`, `info`, `warn`, `error`, `damage`, `success` (see `LogLevel` in `unit.dart`)
  final String level;
  final DateTime time;

  /// Any data (Map / List / String); `getLog(path: ...)` reads inside it
  final Object? data;

  const BistLog(this.tag, {this.level = 'info', required this.time, this.data});

  /// Error-level log (written as an app error in the logs)
  bool get isError => level == 'error' || level == 'damage';
}

/// Result of a faked request, given by the runner to [BistProvider.attachNetwork]
sealed class BistMockResult {
  const BistMockResult();
}

/// Fake response of `mockApi`
class BistMockResponse extends BistMockResult {
  final int status;

  /// Response body (JSON text), `'{}'` when the script didn't give one
  final String body;

  /// Error message found in the body (`message` / `error` / `title`), or the body itself when it is plain text – for apps that
  /// show the server's message
  final String? message;

  const BistMockResponse(this.status, this.body, {this.message});

  bool get isError => status >= 400;
}

/// No network (`offline`): the request should fail like a connection error
class BistOffline extends BistMockResult {
  const BistOffline();
}

/// A test toggle the app's developers declare in [BistProvider.toggles]: a feature still being tried, a debug switch…
/// The BIST ⚙ Settings screen shows one switch per toggle; scripts turn it on / off with
/// `{"cmd":"toggle","id":"<id>","on":true}`; MCP `app_info` lists them.
///
/// ```dart
/// @override
/// List<BistToggle> get toggles => [
///   BistToggle('new-checkout', 'New checkout screen', read: () => flags.newCheckout, write: (on) => flags.newCheckout = on),
/// ];
/// ```
class BistToggle {
  /// Used by the `toggle` command, e.g. `new-checkout`
  final String id;

  /// Shown next to the switch in Settings
  final String label;

  /// Current state
  final bool Function() read;

  /// Turns it on / off (may be async: the step waits for it)
  final FutureOr<void> Function(bool on) write;

  const BistToggle(this.id, this.label, {required this.read, required this.write});
}

/// Called by the app's HTTP layer for every request while mocking is on: a fake result, or `null` to send it for real
typedef BistNetworkHook = Future<BistMockResult?> Function(String method, Uri uri);

/// Fetches the app's scripts again ([BistProvider.refreshScripts]): `null` when done, changed or not, else what went wrong,
/// in words for the tester
typedef BistRefresh = Future<String?> Function();

/// Connects BIST to an app: screen, navigation, servers, test data, logs, network mocking, file picking and custom widgets.
///
/// Every method has a default that works with any Flutter app (or throws [BistUnsupportedError] / returns `null` = not
/// supported), so an app or a UI library only overrides what it needs:
///
/// ```dart
/// class MyBistProvider extends BistProvider {
///   @override
///   String? get currentRoute => myRouter.location;
///
///   @override
///   List<String?>? textsOf(Widget w) => w is MyButton ? [w.label] : null;
/// }
///
/// A server the tester can choose in ⚙ Settings ([BistProvider.servers])
class BistServer {
  /// Also what the `server` command and [BistProvider.serverName] call it
  final String name;

  /// Its address, under the name
  final String url;

  /// Grey after the name, where it comes from: `default`, `RemoteConfig`
  final String note;

  const BistServer(this.name, {this.url = '', this.note = ''});
}

/// await Bist.init(provider: MyBistProvider(), scriptAssets: 'assets/bist/');
/// ```
class BistProvider {
  BistProvider();

  // ── Screen, app ──

  /// Root of the widget tree to search in (includes dialogs and overlays above the Navigator)
  BuildContext get rootContext => WidgetsBinding.instance.rootElement!;

  /// Context for the tester dialogs of `confirm` / `ask` (must be below a Navigator)
  BuildContext? get dialogContext => Bist.navigatorObserver.navigator?.context;

  /// The app is started and shows its first screen – `BIST_RUN_IDS` auto runs wait for this
  bool get isReady => WidgetsBinding.instance.rootElement != null && Bist.navigatorObserver.navigator != null;

  /// App version `1.2.0+15` (`null` = unknown): a script written for another version (its `appIds`) gets a warning
  String? get appVersion => null;

  /// Package name / bundle id of the app (`com.example.app`; on the web any name, the same as in the scripts' `appIds`).
  /// With it a script whose `appIds` list other apps only is "Not applicable"; `null` (default): every script runs.
  /// With package_info_plus: `String? get appPackage => _info.packageName;`
  String? get appPackage => null;

  /// Platform part of the `appIds` keys: `android`, `ios`, `web`, `macos`, `windows`, `linux`
  String get platform => kIsWeb
      ? 'web'
      : switch (defaultTargetPlatform) {
          TargetPlatform.android => 'android',
          TargetPlatform.iOS => 'ios',
          TargetPlatform.macOS => 'macos',
          TargetPlatform.windows => 'windows',
          TargetPlatform.linux => 'linux',
          TargetPlatform.fuchsia => 'fuchsia',
        };

  /// App name shown in the [BistView] header (`null` = not shown)
  String? get appName => null;

  /// Device shown in the [BistView] header, e.g. `Samsung SM-A515F, Android 13` (`null` = the OS name and version)
  String? get deviceName => null;

  /// Environment value for `getEnv` / `{{env:<key>}}`, e.g. `user.name` (`null` = unknown). `Bist.values` is checked first;
  /// secret-looking keys never reach here.
  String? env(String key) => null;

  /// Shows a short message (`toast` command)
  void toast(String message) {
    final context = dialogContext;
    if (context == null) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 3)));
  }

  /// Folder for screenshots of failed steps and sample files of `pickFile`
  Future<Directory> tempDir() async => defaultTempDir();

  /// Folder kept across app starts, for what the BIST Settings screen remembers (script source, the downloaded / pasted
  /// scripts). Default: the app's own data folder on iOS (`Library/Application Support/flutter_bist`) and Android
  /// (`files/flutter_bist`), else `<tempDir>/flutter_bist`. With path_provider:
  /// `Directory('${(await getApplicationSupportDirectory()).path}/flutter_bist')`.
  Future<Directory> storageDir() async => defaultStorageDir(tempDir);

  /// Test toggles the app declares ([BistToggle]): a switch each in the BIST Settings screen, the `toggle` command
  List<BistToggle> get toggles => const [];

  /// The tester turned the switch of the BIST button in ⚙ Settings ([Bist.showOverlay] already changed): save it and give it
  /// back to `Bist.init(showBistOverlay:)`, else the next start shows the button as the build says
  Future<void> saveShowOverlay(bool on) async {}

  /// Under "BIST v…" in ⚙ Settings: how to get the button back once it is hidden. `null`: BIST's own words
  String? get showOverlayInfo => null;

  /// The app's own rows in the BIST ⚙ Settings screen, above the [toggles]: usually [BistSettingItem]s, e.g. the server
  /// to use, or a switch for [Bist.showOverlay]. Asked again on every change of [Bist.instance].
  ///
  /// The BIST box covers the app: a row that opens a dialog or a screen of the app calls [BistOwnUi.closeAll] first and
  /// uses a context of the app (its navigator), [context] is gone once the box is closed.
  List<Widget> settingItems(BuildContext context) => const [];

  /// For an app that gets its scripts from a server: ↻ shows next to ▶ in the title row of Test script and calls this, which
  /// downloads the scripts and puts them in ([Bist.add]); the scripts stay as they were when it returns an error. `null`
  /// (default): no button. Asked again on every change of [Bist.instance], e.g. `null` while the tester is signed out.
  ///
  /// ```dart
  /// @override
  /// BistRefresh? get refreshScripts => session.isSignedIn ? () => session.downloadScripts() : null;
  /// ```
  BistRefresh? get refreshScripts => null;

  // ── Navigation ──

  /// Route of the screen on top, e.g. `/orders/detail` (default: [Bist.navigatorObserver])
  String? get currentRoute => Bist.navigatorObserver.currentRoute;

  /// Opens route [path] (`nav` command). Default: `Navigator.pushNamed`.
  Future<void> go(String path) async {
    final nav = Bist.navigatorObserver.navigator;
    if (nav == null) throw StateError('No Navigator – add Bist.navigatorObserver to navigatorObservers');
    unawaited(nav.pushNamed(path));
  }

  /// Closes the top dialog / screen (`back` command); `false` when there is nothing to close
  Future<bool> back() async => await Bist.navigatorObserver.navigator?.maybePop() ?? false;

  /// Route of the screen that contains [e] (default: its `ModalRoute` name)
  String? routeOf(Element e) => ModalRoute.of(e)?.settings.name;

  // ── Servers (`server` command; scripts with `writes` never run on production) ──

  /// The current server is production – scripts that write data are refused. Default `false`.
  bool get isProduction => false;

  /// Name of the current server (shown in Test results and the [BistView] header)
  String? get serverName => null;

  /// Servers the tester can choose in ⚙ Settings, for example those of the build and those of a remote config; empty: no
  /// such row. The one in use is the one named [serverName].
  List<BistServer> get servers => const [];

  /// SET of a server in ⚙ Settings; returns an error message or `null`. An app that asks the tester first, or restarts,
  /// overrides it and calls [BistOwnUi.closeAll] before its own dialog.
  Future<String?> selectServer(String name) => switchServer(name, const Duration(seconds: 30));

  /// Switches to server [name] and waits until the app uses it; returns an error message or `null`
  Future<String?> switchServer(String name, Duration timeout) async => throw BistUnsupportedError('server');

  // ── Language (`locale` command, suite / case `locale`) ──

  /// Language the app shows now, e.g. `vi` or `en-US` (`app_info`, and a suite's `locale` is only switched when it
  /// differs). Default: the locale of the app's `Localizations` (the first one below the root, i.e. `MaterialApp`'s),
  /// else the device's ([ui.PlatformDispatcher.locale]).
  String? get currentLocale {
    Locale? found;
    void visit(Element e) {
      if (found != null) return;
      if (e.widget is Localizations) {
        found = (e.widget as Localizations).locale;
        return;
      }
      e.visitChildren(visit);
    }

    final root = WidgetsBinding.instance.rootElement;
    if (root != null) visit(root);
    return (found ?? WidgetsBinding.instance.platformDispatcher.locale).toLanguageTag();
  }

  /// Switches the app to language [code] (`vi`, `en-US`), waits until the screen is rebuilt in it and returns the
  /// language used now (`null` = [code]). Throws [BistUnsupportedError] by default: a script whose suite / case sets a
  /// `locale` still runs when the app is already in that language, otherwise it fails before its first step.
  ///
  /// ```dart
  /// @override
  /// Future<String?> switchLocale(String code) async {
  ///   appSettings.locale.value = Locale(code);           // what the app's language setting does
  ///   await WidgetsBinding.instance.endOfFrame;          // rebuilt in the new language
  ///   return currentLocale;
  /// }
  /// ```
  Future<String?> switchLocale(String code) async => throw BistUnsupportedError('locale');

  // ── Test data, logs ──

  /// Test data for `{{tc:<group>.<field>}}` (e.g. test accounts), `null` = unknown (the placeholder stays as is)
  String? testData(String group, String field) => null;

  /// Starts delivering app logs to [onLog] for `expectLog` / `getLog` / app errors; returns a function that stops it,
  /// or `null` when the app has no logs (default)
  void Function()? listenLogs(void Function(BistLog log) onLog) => null;

  /// Logs written before the run started (searched by `getLog` after the run's own logs)
  Iterable<BistLog> get logHistory => const [];

  // ── Network mocking (`mockApi`, `offline`, `resetApi`) ──

  /// Starts calling [hook] for every HTTP request of the app; the provider turns a [BistMockResult] into its HTTP client's
  /// response / error. Default: not supported.
  void attachNetwork(BistNetworkHook hook) => throw BistUnsupportedError('mockApi / offline');

  /// Stops calling the hook (end of the run)
  void detachNetwork() {}

  // ── File picking (`pickFile`) ──

  /// Queues the file at [url] for the next file / image picker of the app; returns a short description for the log
  Future<String> addPickFile(String url, {String? name}) async => throw BistUnsupportedError('pickFile');

  /// Restores the real pickers at the end of the run; returns how many queued files were never used
  int closePickFiles() => 0;

  // ── Custom widgets: [widgetOf]; the others return `null` = not mine, the built-in Material / Cupertino reader decides ──

  /// Name of the image / SVG icon [w] shows, for `icon:` (Material `Icon`s are known by name already). Default: an asset
  /// `Image` → [iconName] of its file. Apps with SVG icons override it (`SvgPicture` → `iconName(assetName)`).
  String? iconOf(Widget w) => switch (w) {
    Image(image: AssetImage(:final assetName)) => iconName(assetName),
    Image(image: ExactAssetImage(:final assetName)) => iconName(assetName),
    _ => null,
  };

  /// Icon name of an asset file: `assets/icons/ic_save.svg` → `save` (no folder, extension, `ic_` / `icon_` prefix)
  static String iconName(String path) {
    final file = path.split('/').last;
    final dot = file.lastIndexOf('.');
    return (dot > 0 ? file.substring(0, dot) : file).replaceFirst(RegExp(r'^(ic|icon)_'), '');
  }

  /// Texts used to find [w]: visible text, tooltip, label / hint of an input…
  List<String?>? textsOf(Widget w) => null;

  /// Kind of [w] (`null`: none of them) – used by `type:`, finding the button around a text / icon, the input next to a
  /// label and the dropdown of `input(value)`. Default: Material / Cupertino widgets. Custom widgets: override and fall
  /// back to `super.widgetOf(w)`.
  WidgetType? widgetOf(Widget w) => switch (w) {
    ButtonStyleButton() || IconButton() || FloatingActionButton() || CupertinoButton() => WidgetType.button,
    // Without onTap too: a disabled button (`onTap: enabled ? save : null`)
    InkWell() => WidgetType.button,
    GestureDetector() when w.onTap != null || w.onLongPress != null || _noGesture(w) => WidgetType.button,
    TextField() || EditableText() => WidgetType.input,
    Text() => WidgetType.text,
    Image() || Icon() => WidgetType.image,
    Checkbox() || CheckboxListTile() || CupertinoCheckbox() || Switch() || SwitchListTile() || CupertinoSwitch() => WidgetType.checkbox,
    Radio() || RadioListTile() || CupertinoRadio() => WidgetType.radio,
    DropdownButton() || DropdownMenu() => WidgetType.dropdown,
    _ => null,
  };

  /// A GestureDetector that reacts to nothing: a custom button while disabled
  static bool _noGesture(GestureDetector w) =>
      w.onTapDown == null &&
      w.onTapUp == null &&
      w.onDoubleTap == null &&
      w.onLongPressStart == null &&
      w.onSecondaryTap == null &&
      w.onPanStart == null &&
      w.onPanUpdate == null &&
      w.onPanEnd == null &&
      w.onVerticalDragStart == null &&
      w.onVerticalDragUpdate == null &&
      w.onVerticalDragEnd == null &&
      w.onHorizontalDragStart == null &&
      w.onHorizontalDragUpdate == null &&
      w.onHorizontalDragEnd == null &&
      w.onScaleStart == null &&
      w.onScaleUpdate == null &&
      w.onScaleEnd == null &&
      w.onForcePressStart == null;

  /// Button / input [w] is enabled
  bool? isEnabled(Widget w) => null;

  /// Checkbox / switch / radio [w] is on
  bool? checkedOf(Widget w) => null;

  /// Tab / chip / item [w] is selected
  bool? selectedOf(Widget w) => null;

  /// `input` into a custom field: return a Future (error message or `null`) when you handled it, `null` to let BIST type
  /// into the field's `EditableText`
  Future<String?>? enterText(Element field, String value) => null;

  /// `inputDate` / `inputDateRange` into a custom date field: [text] is the date as written in the script (`dd/MM/yyyy`),
  /// [end] is set for ranges. Return a Future (error message or `null`), or `null` when [field] isn't a date field of yours.
  Future<String?>? inputDate(Element field, String text, DateTime date, {DateTime? end}) => null;
}

/// Tracks the top route for the default [BistProvider] – add it to `MaterialApp.navigatorObservers`
class BistNavigatorObserver extends NavigatorObserver {
  final _stack = <Route<dynamic>>[];

  /// Name of the top page route (dialogs / popups are skipped)
  String? get currentRoute {
    for (final r in _stack.reversed) {
      if (r is PageRoute && r.settings.name != null) return r.settings.name;
    }
    return null;
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => _stack.add(route);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => _stack.remove(route);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) => _stack.remove(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final i = oldRoute == null ? -1 : _stack.indexOf(oldRoute);
    if (newRoute == null) return;
    if (i >= 0) {
      _stack[i] = newRoute;
    } else {
      _stack.add(newRoute);
    }
  }
}
