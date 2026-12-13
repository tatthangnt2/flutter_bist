# BistProvider

English · [Tiếng Việt](vi/provider.vi.md)

`BistProvider` connects the runner to an app. It is **one class**: every method has a default that works with a plain
Flutter app, or reports "not supported" for features that need app knowledge. Extend it and override what you need:

```dart
await Bist.init(provider: MyBistProvider(), scriptAssets: 'assets/bist/');
```

A UI library ships its own provider (extending `BistProvider` with its navigation, HTTP client and widgets); an app using that
library extends it further (e.g. to add a Dio adapter).

## Screen, app

| Method | Default | Override when |
|---|---|---|
| `rootContext` | `WidgetsBinding.rootElement` | You render into another root |
| `dialogContext` | the `Navigator` seen by `Bist.navigatorObserver` | `confirm` / `ask` dialogs need another Navigator |
| `isReady` | root element and a Navigator exist | `runFromEnvironment` (`BIST_RUN_IDS`) must wait for login / splash |
| `appVersion` | `null` (every script applies) | You use `minVersion` / `maxVersion` – return `'1.2.0+15'` (see `TestVersion.tryFrom`) |
| `env(key)` | `null` | `getEnv` / `{{env:key}}`: `user.name`, `app.version`… (secret-looking keys never reach you) |
| `toast(message)` | `SnackBar` | You have your own toast |
| `tempDir()` | `Directory.systemTemp` | Result folders (`bist/<run time>/<test number>/`: logs, error, screenshots) and sample files – should go elsewhere (e.g. `path_provider`) |
| `storageDir()` | iOS `Library/Application Support/flutter_bist`, Android `files/flutter_bist`, else `<tempDir>/flutter_bist` | What ⚙ Settings remembers across app starts (the added script sources and their scripts, the one in use) – e.g. `getApplicationSupportDirectory()` of `path_provider` |

`Bist.instance.values['key'] = () => value;` is checked before `env` – handy for a few app values without a provider.
Built-in keys: `route`, `app.version`, `server.name`.

## Navigation

| Method | Default |
|---|---|
| `currentRoute` | name of the top `PageRoute` (needs `Bist.navigatorObserver` in `navigatorObservers`) |
| `go(path)` (`nav`) | `Navigator.pushNamed` |
| `back()` (`back`) | `Navigator.maybePop` |
| `routeOf(element)` (`route:` filter) | `ModalRoute.of(element).settings.name` |

With go_router / beamer / auto_route, override `currentRoute` and `go` with the router's location and navigation.

## Servers

| Method | Default |
|---|---|
| `isProduction` | `false` |
| `serverName` | `null` |
| `switchServer(name, timeout)` (`server`) | not supported |

A script (or suite) with `writes: true` creates or changes data: BIST refuses to run its steps while `isProduction` is
true. Return `true` when you aren't sure.

## Language

| Method | Default |
|---|---|
| `currentLocale` | locale of the app's `Localizations` (`MaterialApp`), else the device's – e.g. `vi`, `en-US`; shown by MCP `app_info` |
| `switchLocale(code)` (`locale`, suite / case `locale`) | not supported |

Scripts that find widgets by text are written for one language. A suite / case with `locale: 'vi'` switches the app to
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

## Test toggles (`toggle`, ⚙ Settings)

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

## Test data, logs

| Method | Used by |
|---|---|
| `testData(group, field)` | `{{tc:<group>.<field>}}` – test accounts and other data kept out of scripts |
| `listenLogs(onLog)` → stop function | `expectLog`, app errors in Test results (`BistLog` with `level: 'error'`) |
| `logHistory` | `getLog` also searches logs written before the run |

`BistLog(tag, level:, time:, data:)` – `tag` is the searchable text (e.g. `POST /api/login`), `data` any Map / List /
String; `getLog(path: 'responseBody.data.userId')` walks into it (JSON strings are decoded on the way).

## Network mocking (`mockApi`, `offline`, `resetApi`)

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

## File picking (`pickFile`)

`addPickFile(url, name:)` downloads the file and queues it so the app's next file / image picker returns it instead of the
OS picker; `closePickFiles()` restores the real pickers and returns how many queued files were never used. The core has no
plugin dependencies, so this is up to your provider (e.g. replace `ImagePickerPlatform.instance` /
`FilePicker.platform` while files are queued).

## Custom widgets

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
