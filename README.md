# flutter_bist

*English* · [Tiếng Việt](README.vi.md) &emsp;&emsp;&emsp;&emsp; **Overview** &emsp; [Scripts](docs/scripts.md) &emsp; [Commands](docs/commands.md) &emsp; [Install](docs/install.md) &emsp; [MCP](docs/mcp.md)  

**Built-in self-test for Flutter apps.** Test scripts that run *inside* your app – on a real phone, in a release build, in
front of a tester – and drive the UI like a finger: tap, type, scroll, check what's on screen, fake API errors, ask the
tester to confirm what only a human can judge.

- **Runs anywhere the app runs.** No `flutter_driver`, no test harness, no computer attached. Ship the scripts with a
  tester build; testers (or an AI agent) run them from a floating BIST button.
- **Real input.** Touches go through `GestureBinding.handlePointerEvent`, text through the keyboard path, so covered buttons,
  disabled buttons, input formatters and validation behave exactly as for users.
- **Scripts are data.** A script is JSON (`.bist`), not code – the app never runs downloaded code. Write it in the
  **BIST Editor** (one HTML file, double-click to open), in TypeScript / JavaScript, or in Dart.
- **Works with any app, extends to any library.** The default `BistProvider` works with plain Flutter
  (`Navigator`, Material / Cupertino widgets). Override a few methods to plug in your router, HTTP client, logs, servers or
  custom widgets.
- **AI agents can test too.** An MCP server in the app and an MCP bridge on the computer let Claude Code, Cursor or Codex
  run scripts, write steps on the fly and read the screen as text.

| | flutter_test / integration_test | flutter_bist |
|---|---|---|
| Where it runs | Your computer / CI, debug or profile build | Inside the app, any build, any device |
| Who runs it | Developers, CI | Developers, testers, AI agents |
| Script | Dart code compiled into the test | JSON data loaded at run time |
| Real backend data | Usually mocked | Real server (writes refused on production), or `mockApi` |
| Human checks | – | `confirm` / `ask` dialogs |

## Documents

| Document | For | What is in it |
|---|---|---|
| **Overview** (this page) | Everyone | What BIST is, Quick start in 4 steps, running scripts and reading results on the app |
| [Scripts](docs/scripts.md) | Testers, developers | How a script is built, finding things on the screen, the BIST Editor, TypeScript and Dart |
| [Commands](docs/commands.md) | Script writers | Every command and option (`tap`, `input`, `expect`, `snapshot`, `toggle`, `mockApi`…) |
| [Install](docs/install.md) | Developers | Adding BIST to an app, the BIST button for testers, script sources, `BistProvider` |
| [MCP](docs/mcp.md) | Developers, AI agents | The MCP Server in the app, the MCP Bridge on the computer, every tool |

## Quick start

### Step 1. Install

Get flutter_bist on your computer – you need it for the editor and the command line:

```bash
git clone https://github.com/tatthangnt2/flutter_bist.git
```

The app you test must already contain BIST (a developer adds it once: [Step 4](#step-4-configure-and-integrate)). To try
BIST without an app of your own, run the demo in [`example/`](example): a login screen and an order list with a script that
tests them (`cd example && flutter run`, or `flutter test` to run the script in a test).

### Step 2. Write a script

Open `bin/editor.html` from the cloned folder in Chrome or Edge (double-click it). Create a script (it says which app it is for), add a test, and write
its steps – the editor completes the commands and shows mistakes as you type. Every command: [Commands](docs/commands.md);
more on scripts: [Scripts](docs/scripts.md).

A short example – log in with an empty form and check the error message:

```ts
BistScript({ id: 'login', name: 'Login', locale: 'en', appIds: { 'android:com.example.app': '1.0.0' }, units: [
  BistCase({ name: 'Missing fields', steps: [
    nav('/login'),
    input('', { id: 'login-user' }),
    input('', { id: 'login-pass' }),
    tap({ id: 'login-submit' }),
    expect({ text: 'Please enter your username and password.' }),
  ] }),
] })
```

Save it as a `.bist` file, or use **View JSON for the app** to copy the JSON and paste it in the app (Step 3).

<img src="docs/images/bist-editor.png" alt="BIST Editor: the suite tree on the left, the code of the selected item in the middle (the script: its pre / after units), its properties on the right and the analysis below" width="800">

### Step 3. Run on the app

Open the app and tap the round **BIST** button (drag it anywhere). The BIST box opens over the app:

<p>
  <img src="docs/images/bist-board.png" alt="BIST box: Test data, Test script, Test result" width="200">
  <img src="docs/images/bist-sources.png" alt="Script sources in Settings" width="200">
  <img src="docs/images/bist-add.png" alt="Add a script source: name and URL or script JSON" width="200">
  <img src="docs/images/bist-run.png" alt="Run popup: what will run, the run settings (Sign in as), Screenshot on failure, Cancel / Run" width="200">
</p>

- **The title bar** shows the BIST version, the script source in use and the server. ‹ closes the box; a tap above or
  below the box closes it too. Below it come three sections, each opens and closes with a tap on its title:
- **Test data** – data and files that come with the scripts (coming soon); closed while it is empty.
- **Test script** lists the loaded scripts as a tree, each script with the app version it is for and who published it.
  To run, tap **▶** on a row (a script, a suite or a test), tap a test, long-press a row, or tap **▶** in the Test script
  title to run everything. A popup always opens first: what will run, the script's **run settings** if it has some
  (which account, which language…), screenshot on failure, skip tests that need a tester – the run starts only when you
  tap **Run** (**Cancel** runs nothing). ☑ **Check scripts** lists steps whose element is not on the current screen –
  useful on a new build.
- **Test result** has one row per run with its result tree: passed, failed, skipped, "Needs a tester", the time and the error
  of each test. Tap a test to see its folder and logs (one line per step, the error, the app's error logs, screenshots of
  failed steps). When a step needs you – `confirm` or `ask` – a dialog asks you to answer.
- **⚙ Settings** chooses where the scripts come from: **In the app (default)** – the scripts built into the app – or a
  source you add. Tap **Add**, give it a name and paste a URL (`https://…/scripts.bist`) or the script JSON from the
  editor, then **Save** ("Use it now" switches to it). **SET** switches between sources; long-press one you added to delete
  it. The app remembers your sources, and a URL keeps working offline from its saved copy. Settings also shows the
  app's **test toggles** – switches the developer added for features being tried.

The same run is also printed as `BIST|{...}` lines in the console and saved in a result folder on the device, so a
developer or an AI agent can read it later ([Install, step 6](docs/install.md#6-run-from-the-command-line-or-an-agent)).

### Step 4. Configure and integrate

A developer adds BIST to the app once:

```yaml
dependencies:
  flutter_bist:
    git:
      url: https://github.com/tatthangnt2/flutter_bist.git
      ref: main
flutter:
  assets:
    - assets/bist/
```

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Bist.init(scriptAssets: 'assets/bist/'); // add showBistOverlay: true for a tester build in release
  runApp(MaterialApp(
    navigatorObservers: [Bist.navigatorObserver],
    builder: BistView.overlay, // the floating BIST button (debug / profile builds by default)
    routes: {...},
  ));
}
```

The button shows in debug and profile builds; a release build for testers shows it with `showBistOverlay: true` or
`--dart-define=SHOW_BIST_OVERLAY=true`. Never ship it in a store build. To connect your router, HTTP client, test
accounts and custom widgets, extend `BistProvider`. Full guide: [Install BIST](docs/install.md).

To let an AI agent test the app, start the MCP Server in the app (`--dart-define=BIST_MCP_PORT=7357`) and add the MCP
Bridge to the agent (`claude mcp add bist -- dart run flutter_bist:bist_mcp`): [MCP](docs/mcp.md).

## Limits

BIST controls what Flutter draws. OS dialogs (permissions, pickers – except files queued with `pickFile`), WebViews,
maps, camera previews and other platform views can't be driven (the MCP Bridge can grant permissions and read system
dialogs for an agent). It doesn't replace unit tests; it covers the end-to-end flows testers repeat on every build.

## Repository

| Path | |
|---|---|
| `lib/flutter_bist.dart` | The only public library: everything below is exported from it |
| `lib/src/bist.dart` | `Bist` (runner, script sources), `BistSource` |
| `lib/src/unit.dart` | Script tree: `BistUnit` / `BistCase` / `BistSuite` / `BistSequence`, validation |
| `lib/src/script.dart` | Script root `BistScript` (apps, publish info, `data`, `settings`, `pre` / `after` units), `BistSetting`, old-format conversion – part of `unit.dart` |
| `lib/src/action.dart` | Script actions: `BistAction`, the `<Command>BistAction` classes and the command names (`tap`, `input`, …) – part of `unit.dart` |
| `lib/src/provider.dart` | `BistProvider`, `BistToggle`, `BistNavigatorObserver` |
| `lib/src/bist_view.dart` | `BistView`, `BistView.overlay`, `BistView.units` / `BistView.results`, `BistView.theme`, `BistSettingItem` |
| `lib/src/localizations.dart` | `BistLocalizations` (texts of `BistView`), `BistLocalizationVi`, `BistLocalizationsDelegate` |
| `lib/src/mcp.dart` | MCP Server inside the app (`BistMcpServer`) |
| `icon/logo.svg`, `icon/icon.svg` | BIST logo (680 × 304) and icon (128 × 128); `BistLogo` / `BistIcon` draw the same in Flutter |
| `tools/editor/` | Sources of the editor and the TS library: `editor.html`, `bist.ts`. `npm run build` writes `bin/` |
| `bin/` | Built editor (`editor.html`), command line (`bist.mjs`), types (`bist.d.ts`) – committed, CI checks they match the sources |
| `bin/bist_mcp.dart` | MCP Bridge for agents (stdio → the app's MCP Server) with the `device_*` tools |
| `skills/bist-mcp/` | Agent skill: testing an app through the bridge |
| `docs/` | Documents (English); `docs/vi/` the same in Vietnamese; `docs/images/` screenshots |
| `example/` | Demo app and script |

## License

MIT – see [LICENSE](LICENSE).
