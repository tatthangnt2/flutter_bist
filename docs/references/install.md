# Install BIST

*English* · [Tiếng Việt](../vi/references/install.md) &emsp;&emsp;&emsp;&emsp; [Overview](../../README.md) &emsp; [Scripts](scripts.md) &emsp; **Install** &emsp; [MCP](mcp.md)  

This page is for the developer who adds BIST to a Flutter app: what to put in `pubspec.yaml` and `main()`, how testers
get the BIST button, where the scripts come from, and how to teach BIST about your router, HTTP client and widgets.
A plain Flutter app needs only steps 1–4; step 7 is for apps with go_router, Dio, their own widgets and so on.

## 1. Add the package

```yaml
dependencies:
  flutter_bist:
    git:
      url: https://github.com/tatthangnt2/flutter_bist.git
      ref: main
```

flutter_bist has no plugin dependencies: it works on Android, iOS, desktop and the web (JS and Wasm; MCP through the bridge, see [mcp.md](mcp.md) 2.5).

## 2. Start BIST in `main()`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bist/flutter_bist.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Bist.init(scriptAssets: 'assets/bist/'); // default BistProvider: a plain Flutter app
  runApp(MaterialApp(
    navigatorObservers: [Bist.navigatorObserver], // routes for nav / back / route:
    builder: BistView.overlay,                    // the floating "BIST" button
    routes: {...},
  ));
}
```

`Bist.init` takes:

| Parameter | Default | Meaning |
|---|---|---|
| `provider` | `BistProvider()` | How BIST talks to the app ([step 7](#7-connect-your-app-bistprovider)) |
| `scriptAssets` | `null` (nothing loaded) | Asset folder of the scripts: every `*.json` in it is loaded (and old `*.bist` files that hold JSON; `.bist` code files are skipped) |
| `scripts` | `[]` | The scripts as texts instead of assets ([not in the store build](#not-in-store)) |
| `showBistOverlay` | `null` | Show the BIST button: `true` also in release builds, `false` never, `null` debug / profile only unless `SHOW_BIST_OVERLAY=true` ([step 4](#4-the-bist-button-and-box)) |
| `dartDefine` | `true` | Read `BIST_RUN_IDS`, `BIST_RUN_TAGS`, `BIST_RUN_MODE`, `BIST_MCP_PORT` from `--dart-define` ([step 6](#6-run-from-the-command-line-or-an-agent)) |

It completes when the scripts are loaded and returns how many script files were loaded. Without
`Bist.navigatorObserver` the default provider cannot tell the current route.

## 3. Add the scripts to the app

Write the scripts ([Scripts](scripts.md)), put the exported `.json` files in `assets/bist/` (the `.bist` code can stay next to them) and list the folder
in `pubspec.yaml`:

```yaml
flutter:
  assets:
    - assets/bist/
```

A script file is one `BistScript` whose `id` equals the file name; files load in name order. Files of the old format (root
`BistSuite`, schema 4) still load with an "old format" warning – convert them once with
`dart run flutter_bist:migrate assets/bist` (add `--dry-run` to only list the changes). Scripts can also be added
in code (`Bist.instance.add(...)`, `Bist.instance.loadAssets(...)`) or by testers from a URL / pasted JSON
([step 5](#5-script-sources--settings)). The app checks every script when it loads it: errors are printed and the file is
skipped; warnings (a step that finds by text in a suite without `locale`, an old format, a script written for another version)
are printed only. A script whose `appIds` list other apps only is shown "Not applicable" and does not run; a URL / pasted
source whose scripts are all for other apps is refused. For this, return the package name in
`BistProvider.appPackage` ([below](#screen-app)).

<a id="not-in-store"></a>**Keep the scripts out of the store build.** An asset is in every build of the app, and anyone can open an APK or IPA and read
it. To have the scripts only in the builds you test, export them as Dart code too:

```bash
node <flutter_bist>/bin/bist.mjs <project folder> <JSON folder> --dart bist/scripts.g.dart
```

Do not list the JSON folder in `pubspec.yaml`. Start the test builds from a `main()` of their own (`flutter run -t bist/main.dart`):

```dart
import 'scripts.g.dart';

await Bist.init(scripts: bistScripts);
```

The store build starts from `lib/main.dart`, which does not import `scripts.g.dart`, so the scripts are not in it. When one `main()`
serves both, put the call behind a constant, and the compiler leaves the list out of the store build:

```dart
if (const String.fromEnvironment('ENV') != 'production') await Bist.init(scripts: bistScripts);
```

Check it once on the real file: `unzip -p app.aab | grep -c '<id of one of your tests>'` prints `0`.

## 4. The BIST button and box

`builder: BistView.overlay` puts a draggable round **BIST** button above the app. A tap opens the BIST box over the dimmed
app: a title bar (‹ · "BIST v…" with the script source and server under it · ⚙), then **Test data**, **Test script** and
**Test result**. How testers use it: [Overview, Step 3](../../README.md#step-3-run-on-the-app). **Test data** lists the [`data`](scripts.md#data) of
the scripts, one row per value, named as in a step (`user.name` for `{{data.user.name}}`); a value named like a password shows as `••••`.

| You want | Do |
|---|---|
| The button in debug / profile builds (default) | Nothing |
| The button in a release build for testers | `Bist.init(..., showBistOverlay: true)` or `flutter build … --dart-define=SHOW_BIST_OVERLAY=true` |
| Never the button (e.g. a store build that still runs `BIST_RUN_IDS`) | `showBistOverlay: false`, or `BistView.overlay(context, child, enabled: false)` |
| The sections inside your own debug screen | `BistView.units()` (Test script) and `BistView.results()` (Test result), or the whole `BistView()`. `style: BistSectionStyle(...)` gives the title row (text, count, arrow) the look of your screen. `BistView.pausedBar(onRun:)` under your list: the paused run, **Cancel**, **Continue**; `onRun` closes your box |
| Vietnamese texts | `BistView.overlay(context, child, localizations: const BistLocalizationVi())`, or by the app locale: `localizationsDelegates: [const BistLocalizationsDelegate({'vi': BistLocalizationVi()}), ...]` |

Never ship the button in a store build: anyone could run scripts on a real account.

**Theme.** BIST draws the button, the box and every popup with its own light theme, `BistView.theme` (white,
`Colors.blueAccent`, text black 80 %, grey input borders), so a dark or coloured app theme does not change it. Use
`BistView.theme` if you add your own rows to the box.

## 5. Script sources (⚙ Settings)

The box's ⚙ Settings screen has, from the top: **BIST v…** with a switch that shows or hides the BIST button, **Server** when the app
gives a list of them ([both below](#button-switch-and-servers--settings)), and **BIST source**.

**BIST source** opens the list of script sources: the app's scripts **In the app (default)**,
then sources the tester added – a URL "(URL)" or pasted JSON "(Paste)". One source is in use at a time; **SET** switches,
a long press deletes an added one, **Add** opens a popup with a name and one box: a one-line `http(s)://…` is taken as a
URL, anything else as script JSON. A source is checked like the assets before it is added (an error keeps the popup
open). Sources and the one in use are remembered across app starts in `BistProvider.storageDir()`; a URL is downloaded
again at start and its saved copy is used offline ("saved copy from HH:mm"). On the web, sources are kept in the
browser's `localStorage`, and a URL is fetched by the browser: the server must allow the page's origin (CORS), else the
error says so.

<img src="../images/bist_settings.png" alt="BIST Settings: script source and test toggles" width="260">

The same from code:

| API | Does |
|---|---|
| `Bist.instance.sources` | Every source: `BistSource.app` first, then the added ones, oldest first |
| `Bist.instance.source` | The source in use (`id`, `kind`: `app` / `url` / `paste`, `name`, `url`, `time`, `savedCopy`, `suites`) |
| `Bist.instance.addSource(name:, input: / url: / json:, use: true)` | Adds a source (downloaded / checked now); returns the error, or `null` when added |
| `Bist.instance.useSource(id)` | Switches to a source (a URL is downloaded again); returns the error, or `null` |
| `Bist.instance.useAppScripts()` | Back to the app's scripts (`useSource('app')`) |
| `Bist.instance.removeSource(id)` | Forgets an added source; if it was in use, the app's scripts are used |
| `Bist.isUrl(text)` | How the Add box tells a URL from JSON |
| `Bist.instance.checkScripts()` | The **Check scripts** report: steps of the loaded scripts whose element is not on this screen, text-without-locale warnings, and scripts in the old format or for another app / version |
| `Bist.instance.stop()` | Stops the run in progress as soon as it can; `false` when nothing runs. The step running gives up, cleanup (`after`) still runs. Tests that ended keep their result, the one cut short is `skipped`, the others are not run; the result has `stopped` |
| `Bist.instance.pause()` / `resume()` | Holds the run in progress still, and goes on from there. The tester's tap on the **BIST** button does it: the box opens, with **Cancel** (ends the run, cleanup still runs) and **Continue** at its foot; ▶ also offers **Run from the start**. Time spent paused counts for no timeout. Your own floating debug button: wrap it in `BistTouchThrough` (the touches of a script go through it), and call `await pause()` before you open your box |

The Settings screen also shows the app's **test toggles** – switches for features being tried, declared in
`BistProvider.toggles` ([below](#test-toggles-toggle--settings)).

And the app's **own rows** (`BistProvider.settingItems`), above the toggles: for example the account signed in
([below](#own-rows-in--settings)).

## 6. Run from the command line or an agent

- `flutter run --dart-define=BIST_RUN_IDS=login,orders.add` runs these scripts (ids or numbers like `1.2`) once the app
  is ready (`BistProvider.isReady`); `--dart-define=BIST_RUN_TAGS=smoke` runs every test with one of these tags, in one
  run per script, with what those tests need (`pre`, `needs`, the tests before them in a sequence). Debug / profile builds
  only. `--dart-define=BIST_SETTINGS={"account":"review"}` sets the scripts' run settings (otherwise their
  defaults).
- `--dart-define=BIST_RUN_MODE=quick` runs only the [main scenarios](scripts.md#run-modes), `full` (the default) every
  test, `deep` also the tests BIST makes itself (at most 40 in one run, `--dart-define=BIST_DEEP_MAX=100` for more).
  Without ids and tags it runs every script. A wrong value runs nothing and prints an error.
- `--dart-define=BIST_RUN_LOCALES=en,vi`, `--dart-define=BIST_RUN_SIZES=phone,desktop` run only these
  [languages and screen sizes](scripts.md#locales) of the script; without them, all it has, one run after the other. The `BIST|`
  lines and `junit.xml` name the language and the size of each run.
- Every step prints a `BIST|{...}` JSON line – read it in the `flutter run` output or with
  `adb logcat -d | grep "BIST|"` – so a script can be checked without looking at the screen.
- Each run writes a result folder under `BistProvider.tempDir()/bist/<yyyy-MM-dd HH-mm-ss>/`: one folder per test
  (`1.1.1/`) with `pre.log` / `step.log` / `after.log` (one line per action: `<step> ✓|✗ <command>`, then the error, the
  app's error logs and the screen texts of a failed one), `error.log`, `app_errors.log`, JPEG screenshots `shot_<phase>_<step>.jpg` (failed
  steps and steps with `shot: true`), `snapshot_<phase>_<step>.txt` (the `snapshot()` step), and `junit.xml` for the
  run. The `BIST|` line of each test and run gives its folder (`dir`).
- An error the app throws while a test runs (an exception nobody catches, a screen that overflows) is written under that
  test as `appErrors`, in the BIST box, the `BIST|` line, `app_errors.log` and `junit.xml`. It does not fail the test: when
  every step passed, the test stays passed.
- An AI agent drives the app through the MCP Server in the app and the MCP Bridge on the computer:
  `--dart-define=BIST_MCP_PORT=7357` and `claude mcp add bist -- dart run flutter_bist:bist_mcp`. See [MCP](mcp.md).

## 7. Connect your app: `BistProvider`

`BistProvider` connects the runner to an app. It is **one class**: every method has a default that works with a plain
Flutter app, or reports "not supported" for features that need app knowledge. Extend it and override what you need:

```dart
class MyBistProvider extends BistProvider {
  @override
  String? get currentRoute => router.location; // go_router, beamer, …

  @override
  Future<void> go(String path) async => router.go(path);

  @override
  bool get isProduction => Env.server == Server.production; // scripts with `writes: true` refuse to run

  @override
  String? testData(String group, String field) => testAccounts[group]?[field]; // {{tc:Admin.password}}

  @override
  void attachNetwork(BistNetworkHook hook) => dio.interceptors.insert(0, BistDioInterceptor(hook)); // mockApi / offline

  @override
  List<String?>? textsOf(Widget w) => w is MyButton ? [w.label] : null; // custom widgets
}

await Bist.init(provider: MyBistProvider(), scriptAssets: 'assets/bist/');
```

A UI library ships its own provider (extending `BistProvider` with its navigation, HTTP client and widgets); an app using that
library extends it further (e.g. to add a Dio adapter). The groups of methods:

### Screen, app

| Method | Default | Override when |
|---|---|---|
| `rootContext` | `WidgetsBinding.rootElement` | You render into another root |
| `dialogContext` | the `Navigator` seen by `Bist.navigatorObserver` | `confirm` / `ask` dialogs need another Navigator |
| `isReady` | root element and a Navigator exist | `runFromEnvironment` (`BIST_RUN_IDS`) must wait for login / splash |
| `appVersion` | `null` (no version check) | Return `'1.2.0+15'`: a script whose `appIds` give another version runs with a warning |
| `appPackage` | `null` (every script applies) | Return the package name / bundle id (`com.example.app`; package_info_plus `packageName`; on the web the name the scripts use): scripts whose `appIds` list other apps only are "Not applicable" |
| `platform` | `android`, `ios`, `web`… of the running app | The platform part of the `appIds` keys differs |
| `env(key)` | `null` | `getEnv` / `{{env:key}}`: `user.name`, `app.version`… (secret-looking keys never reach you) |
| `toast(message)` | `SnackBar` | You have your own toast |
| `tempDir()` | `Directory.systemTemp` | Result folders (`bist/<run time>/<test number>/`: logs, error, screenshots) and sample files – should go elsewhere (e.g. `path_provider`) |
| `storageDir()` | iOS `Library/Application Support/flutter_bist`, Android `files/flutter_bist`, else `<tempDir>/flutter_bist` | What ⚙ Settings remembers across app starts (the added script sources and their scripts, the one in use) – e.g. `getApplicationSupportDirectory()` of `path_provider` |

`Bist.instance.values['key'] = () => value;` is checked before `env` – handy for a few app values without a provider.
Built-in keys: `route`, `app.version`, `server.name`, `locale` (the language now), `size` (the [screen size](scripts.md#locales) of the
run; without one: `phone`, `tablet` or `desktop`, by the window).

### Navigation

| Method | Default |
|---|---|
| `currentRoute` | name of the top `PageRoute` (needs `Bist.navigatorObserver` in `navigatorObservers`) |
| `go(path)` (`nav`) | `Navigator.pushNamed` |
| `back()` (`back`) | `Navigator.maybePop` |
| `routeOf(element)` (`route:` filter) | `ModalRoute.of(element).settings.name` |

With go_router / beamer / auto_route, override `currentRoute` and `go` with the router's location and navigation.

### Servers

| Method | Default |
|---|---|
| `isProduction` | `false` |
| `serverName` | `null` |
| `switchServer(name, timeout)` (`server`) | not supported |

A script (or suite) with `writes: true` creates or changes data: BIST refuses to run its steps while `isProduction` is
true. Return `true` when you aren't sure.

### Language

| Method | Default |
|---|---|
| `currentLocale` | locale of the app's `Localizations` (`MaterialApp`), else the device's – e.g. `vi`, `en-US`; shown by MCP `app_info` |
| `switchLocale(code)` (`locale`, suite / case `locale`) | not supported |

Scripts that find widgets by text are written for one language, unless they use [`arb.<key>`](scripts.md#arb). A suite / case with `locale: 'vi'` switches the app to
it before its first step and back after; the `locale` command switches it in the middle of a test. Implement
`switchLocale` like the app's own language setting, wait until the screen is rebuilt and return the language used now:

```dart
@override
Future<String?> switchLocale(String code) async {
  await AppSettings.instance.setLocale(Locale(code)); // whatever the app's language setting does
  await WidgetsBinding.instance.endOfFrame;            // rebuilt in the new language
  return currentLocale;
}
```

Without it, a script with `locale` still runs when the app is already in that language; otherwise it fails before its
first step with `The script is written for locale "vi" but the app is in "en" and cannot switch`.

### Refresh button (`refreshScripts`)

| Method | Default |
|---|---|
| `refreshScripts` | `null`: no button |

For an app that gets its scripts from a server. Give a `BistRefresh` (`Future<String?> Function()`) and **Test script** shows ↻
next to ▶: a tap calls it, a spinner shows until it ends, then ✓. It returns `null` when the scripts are the latest, or what went
wrong, shown in red under the title; the scripts already loaded stay. The app loads the new ones itself (`Bist.add`). The getter is
read each time the section is drawn: return `null` while there is nothing to fetch from, for example before signing in. ↻ is off while
a script runs.

```dart
@override
BistRefresh? get refreshScripts => account == null ? null : () async => (await loadScripts()) ? null : 'no connection';
```

### Test toggles (`toggle`, ⚙ Settings)

| Method | Default |
|---|---|
| `toggles` | none |

Features still being tried, debug switches: declare them and the BIST ⚙ Settings screen shows one switch each, scripts
turn them with `toggle(id, on)`, MCP `app_info` lists them (`toggles: [{id, label, on}]`):

```dart
@override
List<BistToggle> get toggles => [
  BistToggle('new-checkout', 'New checkout screen', read: () => flags.newCheckout, write: (on) => flags.newCheckout = on),
];
```

`write` may be async (the step waits for it); the step fails when `read()` still differs afterwards.

### Button switch and servers (⚙ Settings)

| Method | Default |
|---|---|
| `saveShowOverlay(on)` | nothing: the next start shows the button as `Bist.init(showBistOverlay:)` says |
| `showOverlayInfo` | `null`: "Shows the BIST button over the app" |
| `servers` | empty: no **Server** row |
| `selectServer(name)` | `switchServer(name, 30 s)` |

The switch next to **BIST v…** changes `Bist.instance.showOverlay` at once. The app saves the choice in `saveShowOverlay` and gives it
back to `Bist.init(showBistOverlay:)`; `showOverlayInfo` is the line under the title, for example how to get the button back.

`servers` lists what the tester can choose, whatever it comes from (the build, a remote config): `BistServer(name, url:, note:)`, the
`note` in grey after the name. The one named `serverName` has ✓, the others **SET**, which calls `selectServer` and shows the error it
returns. An app that asks first, or restarts, overrides `selectServer` and calls `BistOwnUi.closeAll()` before its own dialog.

```dart
@override
List<BistServer> get servers => [
  for (final s in config.servers) BistServer(s.name, url: s.url, note: s.isRemote ? 'RemoteConfig' : ''),
];

@override
Future<void> saveShowOverlay(bool on) => prefs.setBool('bist-button', on); // Bist.init(showBistOverlay: prefs.getBool('bist-button'))
```

### Own rows in ⚙ Settings

| Method | Default |
|---|---|
| `settingItems(context)` | none |

Rows the app adds to the BIST ⚙ Settings screen, usually `BistSettingItem`. The BIST box covers the app, so a row that
opens a dialog or a screen of the app calls `BistOwnUi.closeAll()` first and uses a context of the app:

```dart
@override
List<Widget> settingItems(BuildContext context) => [
  BistSettingItem('Account', subtitle: account.email, onPressed: () {
    BistOwnUi.closeAll(); // the BIST box covers the app
    showAccountDialog(navigatorKey.currentContext!);
  }),
];
```

### Test data, logs

| Method | Used by |
|---|---|
| `testData(group, field)` | `{{tc:<group>.<field>}}` – test accounts and other data kept out of scripts |
| `listenLogs(onLog)` → stop function | `expectLog`, app errors in Test results (`BistLog` with `level: 'error'`) |
| `logHistory` | `getLog` also searches logs written before the run |

`BistLog(tag, level:, time:, data:)` – `tag` is the searchable text (e.g. `POST /api/login`), `data` any Map / List /
String; `getLog(path: 'responseBody.data.userId')` walks into it (JSON strings are decoded on the way).

### Network mocking (`mockApi`, `offline`, `resetApi`)

The runner does the matching (url contains `api`, method, `times`, `delay`, offline). Your provider only translates:

```dart
@override
void attachNetwork(BistNetworkHook hook) => _hook = hook; // first mockApi / offline of a run

@override
void detachNetwork() => _hook = null; // end of the run
```

For every request your HTTP layer calls `hook(method, uri)`:

- `null` → send it for real
- `BistOffline()` → fail like a connection error
- `BistMockResponse(status, body, message: …)` → your client's response; `isError` when `status >= 400`, `message` is the
  server message found in the body (`message` / `error` / `title`)

Example for Dio:

```dart
class BistDioInterceptor extends Interceptor {
  final BistNetworkHook hook;
  BistDioInterceptor(this.hook);

  @override
  Future<void> onRequest(RequestOptions o, RequestInterceptorHandler h) async {
    final rs = await hook(o.method, o.uri);
    switch (rs) {
      case null:
        return h.next(o);
      case BistOffline():
        return h.reject(DioException.connectionError(requestOptions: o, reason: 'BIST offline'));
      case BistMockResponse(isError: false):
        return h.resolve(Response(requestOptions: o, statusCode: rs.status, data: jsonDecode(rs.body)));
      case BistMockResponse():
        final res = Response(requestOptions: o, statusCode: rs.status, data: rs.body, statusMessage: rs.message);
        return h.reject(DioException.badResponse(statusCode: rs.status, requestOptions: o, response: res));
    }
  }
}
```

Run the mock through the same response handling as real responses (token refresh, error parsing) so the app shows what
users would see.

### File picking (`pickFile`)

`addPickFile(url, name:)` downloads the file and queues it so the app's next file / image picker returns it instead of the
OS picker; `closePickFiles()` restores the real pickers and returns how many queued files were never used. The core has no
plugin dependencies, so this is up to your provider (e.g. replace `ImagePickerPlatform.instance` /
`FilePicker.platform` while files are queued).

### Custom widgets

`widgetOf(w)` returns the kind of widget (`WidgetType`, `null` = none) – its default knows the Material / Cupertino
widgets, so override it for your widgets and fall back to `super.widgetOf(w)`:

```dart
@override
WidgetType? widgetOf(Widget w) => switch (w) {
  PrimaryButton() => WidgetType.button,
  InputText() => WidgetType.input,
  SvgPicture() => WidgetType.image,
  InputDropdown() => WidgetType.dropdown,
  _ => super.widgetOf(w),
};
```

The other methods return `null` for "not my widget" – then the built-in Material / Cupertino rules decide.

| Method | Used for |
|---|---|
| `textsOf(w)` | texts that find the widget: a button that draws an icon but has a label, an input with its own label |
| `widgetOf(w)` | `type: button / input / text / image / checkbox / radio / dropdown`, the button around a text / icon, the input next to a label, the dropdown of `input(value)` |
| `isEnabled(w)` | `expect(enabled: true)` |
| `checkedOf(w)` / `selectedOf(w)` | `expect(checked: …)` / `expect(selected: …)` |
| `enterText(field, value)` | `input` into a field that needs special handling – return a Future (error or `null`) |
| `inputDate(field, text, date, end:)` | `inputDate` / `inputDateRange` into your date fields |
