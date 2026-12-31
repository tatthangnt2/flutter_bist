# flutter_bist

*English* · [Tiếng Việt](docs/vi/README.md) &emsp;&emsp;&emsp;&emsp; **Overview** &emsp; [Scripts](docs/references/scripts.md) &emsp; [Install](docs/references/install.md) &emsp; [MCP](docs/references/mcp.md)  

[![CI](https://github.com/tatthangnt2/flutter_bist/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/tatthangnt2/flutter_bist/actions/workflows/ci.yml) [![License: MIT](https://img.shields.io/badge/license-MIT-159B55.svg)](LICENSE) ![Flutter 3.41+](https://img.shields.io/badge/Flutter-3.41%2B-02569B.svg)

**End-to-end tests that live inside your Flutter app.** Testers write short scripts, tap ▶ on a real phone – even in a release
build, with no computer plugged in – and read what passed. AI agents drive the same app over MCP.

<img src="docs/images/bist_demo.gif" alt="The demo app while a script signs in with wrong and right passwords, then adds an order" width="260" align="right">

```dart
test('Wrong password', steps: [
  input('alice', label: 'Username'),
  input('x', label: 'Password'),
  tap('SIGN IN', type: WidgetType.button),
  expect('Wrong password.'),
]),
```

**BIST** (**B**uilt-**I**n **S**elf-**T**est) types, taps, swipes and reads the screen from start to finish, the way a user does.

- **Runs anywhere the app runs**: Debug, Profile or Release, on a phone, a simulator, the web or a desktop. Load a new script by URL or
  by pasting it; the app is not built again.
- **For testers, not only developers**: **BIST Editor** is one HTML file. It completes the commands, shows mistakes as you type and
  needs nothing installed; it also runs in VS Code. [Three lessons](docs/01_getting_started.md) take a tester from zero to a whole project.
- **For AI agents**: an MCP Server in the app and an MCP Bridge on the computer. An agent reads the screen as text, writes steps, runs them
  and reads the logs ([MCP](docs/references/mcp.md)).
- **More than taps**: fake API answers and offline mode, color, contrast and size of widgets, keyboard, background and return, one run in
  several languages and screen sizes, and a Deep mode that tries odd values on your forms by itself.
- **1,514 ready test cases**: a [library](docs/testcase/README.md) of what to check on logins, forms, lists, payments… and checklists for 15 kinds of widgets.
- **Fits your app**: `BistProvider` connects your router, HTTP client, logs, servers and custom widgets.

**Try it now, nothing to install**: [the demo app and BIST Editor in your browser](https://tatthangnt2.github.io/flutter_bist/).

Or on your computer: `git clone https://github.com/tatthangnt2/flutter_bist.git && cd flutter_bist/example && flutter run`, then tap the floating **BIST** button and ▶.

## Documents

| Document | For | What is in it |
|---|---|---|
| **Overview** (this page) | Everyone | What BIST is, Quick start in 4 steps, running scripts and reading results on the app |
| [Lesson 1. Getting started](docs/01_getting_started.md) | New testers | What a test script is; opening BIST Editor and the app; writing a first test and what each command does; running it, reading the result, what to do when a test fails |
| [Lesson 2. Organizing scripts](docs/02_organizing_scripts.md) | Testers | The tree of a project (Components, Screens, Workflows), then growing the login script of Lesson 1: groups and groups in order, calling a test again, shared data, checking and preparing before, cleaning up after |
| [Lesson 3. Managing scripts and good habits](docs/03_managing_scripts.md) | Testers | Saving, putting into the app, sharing, several files, ten good habits, common mistakes |
| [Scripts](docs/references/scripts.md) | Testers, developers | How a script is built, finding widgets, every command and option (`tap`, `input`, `expect`, `snapshot`, `mockApi`…), the BIST Editor, TypeScript and Dart |
| [Install](docs/references/install.md) | Developers | Integrate and set up BIST in the app: the BIST button for testers, script sources, `BistProvider` |
| [MCP](docs/references/mcp.md) | Developers, AI agents | The MCP Server in the app, the MCP Bridge on the computer, every tool |
| [Test case library](docs/testcase/README.md) | Testers, developers | 1,514 general test cases for web and apps in 8 areas, checklists for 15 UI components; put a case code in the `tags` of a script |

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
script('Login', id: 'login', locale: 'en', appIds: {'android:com.example.app': '1.0.0'}, units: [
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
- **Test data** lists the `data` of the scripts: the values their steps use.
- Settings shows or hides the BIST button, and lets you choose the server (if the app lists them) and the script source.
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

## Contributing

Bug reports, ideas and pull requests are welcome: [how to set up, where things are, branches](.github/CONTRIBUTING.md). If BIST saves you
time, a ⭐ helps other Flutter teams find it.

## License

MIT – see [LICENSE](LICENSE).
