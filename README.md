# flutter_bist

*English* · [Tiếng Việt](docs/vi/README.md) &emsp;&emsp;&emsp;&emsp; **Overview** &emsp; [Scripts](docs/references/scripts.md) &emsp; [Install](docs/references/install.md) &emsp; [MCP](docs/references/mcp.md)  

**BIST** (**B**uilt-**I**n **S**elf-**T**est): test scripts that run *inside* the app – on a real device, in a Debug,
Profile or Release build. They use the screen and check what it shows from start to finish (E2E), the way a user does.

- **Runs anywhere**: scripts run inside the app and are easy to load. No test framework, no computer plugged in.
- **Real input**: typing on the keyboard, tapping, swiping and scrolling, so input formats and data checks behave exactly as
  they do for a user.
- **Scripts**: write them in **BIST Editor** – one HTML file, just download it and open it in a browser, or open it in
  VS Code. A script is a `.bist` file in short Dart (only command calls, no variables or loops), checked as you type and
  saved as the JSON the app loads, so you can also make scripts in any programming language you know.
- **BistProvider**: the methods that connect BIST to your router, HTTP client, logs, servers and custom widgets, so it
  works with any app and extends to any library.
- **AI agent support**: an MCP Server in the app and an MCP Bridge on the computer let agents write and run scripts
  quickly and efficiently.

## Documents

| Document | For | What is in it |
|---|---|---|
| **Overview** (this page) | Everyone | What BIST is, Quick start in 4 steps, running scripts and reading results on the app |
| [Lesson 1. Getting started](docs/01_getting_started.md) | New testers | What a test script is; opening BIST Editor and the app; writing a first test and what each command does; running it, reading the result, what to do when a test fails |
| [Lesson 2. Organizing scripts](docs/02_organizing_scripts.md) | Testers | Growing the login script of Lesson 1: groups and groups in order, calling a test again, shared data, checking and preparing before, cleaning up after |
| [Lesson 3. Managing scripts and good habits](docs/03_managing_scripts.md) | Testers | Saving, putting into the app, sharing, several files, ten good habits, common mistakes |
| [Scripts](docs/references/scripts.md) | Testers, developers | How a script is built, finding widgets, every command and option (`tap`, `input`, `expect`, `snapshot`, `mockApi`…), the BIST Editor, TypeScript and Dart |
| [Install](docs/references/install.md) | Developers | Integrate and set up BIST in the app: the BIST button for testers, script sources, `BistProvider` |
| [MCP](docs/references/mcp.md) | Developers, AI agents | The MCP Server in the app, the MCP Bridge on the computer, every tool |
| [Test case library](docs/vi/testcase/README.md) (in Vietnamese) | Testers, developers | 1,506 general test cases for web and apps in 8 areas, checklists for 15 UI components; put a case code in the `tags` of a script |

Testers new to BIST: take Lessons 1, 2 and 3 in order, trying each part on the demo app as you read; no programming needed. Words in bold in the lessons are exactly what BIST Editor and the BIST box show. Every example script of the lessons is in [`docs/examples/`](docs/examples) and is run on the demo app every time the code changes. The pages in [`docs/references/`](docs/references) are the technical reference, for when you need every command and option.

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
its steps – the editor completes the commands and shows mistakes as you type. Every command: [Scripts – Commands](docs/references/scripts.md#5-commands);
more on scripts: [Scripts](docs/references/scripts.md).

A short example – log in with an empty form and check the error message:

```dart
main() => script('Login', id: 'login', locale: 'en', appIds: {'android:com.example.app': '1.0.0'}, units: [
  test('Missing fields', steps: [
    nav('/login'),
    input('', id: 'login-user'),
    input('', id: 'login-pass'),
    tap(id: 'login-submit'),
    expect('Please enter your username and password.'),
  ]),
]);
```

Save it as a `.bist` file, then **Save JSON for the app…** for the app's `assets/bist/` (or `node bin/bist.mjs <folder> <app>/assets/bist`), or use **View JSON for the app** to copy the JSON and paste it in the app (Step 3).

<img src="docs/images/bist_editor.png" alt="BIST Editor: the suite tree on the left, the .bist code on the right (the whole script when the script is selected) and the analysis below" width="800">

### Step 3. Run on the app

<p>
  <img src="docs/images/bist_board.png" alt="BIST box: Test data, Test script, Test result" width="200">
  <img src="docs/images/bist_sources.png" alt="Script sources in Settings" width="200">
  <img src="docs/images/bist_add.png" alt="Add a script source: name and URL or script JSON" width="200">
  <img src="docs/images/bist_run.png" alt="Run popup: what will run, the run settings (Sign in as), Screenshot on failure, Cancel / Run" width="200">
</p>

**Put the script in the app.** Skip this part when the script is already in the app's `assets/bist/`.

1. In BIST Editor, click **JSON** at the top right, then **Copy**. When the JSON file is on the web, copy its URL instead.
2. Open the app and tap the floating **BIST** button (drag it anywhere). The BIST box opens.
3. Tap **⚙** (Settings) at the top right of the box.
4. Tap the first row, **BIST v…**; the small text under it names the script source in use. The list of sources opens, at
   first with only **In the app (default)**, the scripts built into the app.
5. Tap **+ Add** at the bottom.
6. Fill in **Name**, paste the JSON or the URL into **URL or script JSON**, leave **Use it now** ticked, then tap **Save**.
   When the script has a mistake, it shows in red in the same popup and nothing is saved.
7. A green ✓ marks the source in use. Tap **‹** twice to go back to the BIST box.

To switch, tap **SET** on another source in that list; long-press a source you added to delete it. The app remembers your
sources, and a URL keeps working offline from its saved copy.

**Run and read the result.**

1. Under **Test script**, tap **▶** on the row to run: a whole script, a suite or one test. The **▶** in the section title
   runs everything.
2. A popup shows what will run. Choose the script's run settings if it has some (which account, which language…), keep or
   clear **Screenshot on failure**, then tap **Run**. **Cancel** runs nothing.
3. The BIST box closes so that the steps run on the real screen. When a step needs your answer (`confirm` or `ask`), a
   dialog opens.
4. When it is done, tap **BIST** again. **Test result** has one row for the run: passed, failed, skipped and the time. Tap
   it to see each test, and a test to see its steps, the error and the screenshots of failed steps.

**The rest of the box:**

- The title bar shows the `flutter_bist` version, the script source in use and the server. Tap **‹**, or above or
  below the box, to close it.
- ☑ **Check scripts** lists steps whose element is not on the current screen, useful on a new build.
- **Test data** is for data and files that come with the scripts (coming soon).
- Settings also has the switches the developer added for features being tried.

The same run is also printed as `BIST|{...}` lines in the console and saved in a result folder on the device, so a
developer or an AI agent can read it later ([Install, step 6](docs/references/install.md#6-run-from-the-command-line-or-an-agent)).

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
accounts and custom widgets, extend `BistProvider`. Full guide: [Install BIST](docs/references/install.md).

To let an AI agent test the app, start the MCP Server in the app (`--dart-define=BIST_MCP_PORT=7357`) and add the MCP
Bridge to the agent (`claude mcp add bist -- dart run flutter_bist:bist_mcp`): [MCP](docs/references/mcp.md).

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
| `example/` | Demo app and script; `example/bist/` tests BIST Editor itself (`npm run test:ui` in `tools/editor`) |

Branches: `main` holds the released code (apps take it with `ref: main`), `develop` the work for the next release.

- Work: a branch from `develop`, a pull request into `develop`, **Squash and merge**.
- Release: a pull request `develop` → `main`, **Create a merge commit**, then `main` → `develop` the same way.
- Urgent fix: a branch `hotfix/*` from `main`, a pull request into `main`, **Create a merge commit**, then `main` → `develop`.

## License

MIT – see [LICENSE](LICENSE).
