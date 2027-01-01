# Changelog

## 0.9.0 – 2027-01-01

With BIST Editor 0.8.0.

- **Test data** lists the `data` of the scripts, one row per value, named the way a step reads it (`user.name`). A value named like a
  password shows as `••••`.
- `BistProvider.refreshScripts`: ↻ next to ▶ in **Test script**, for an app that gets its scripts from a server
  ([guide](docs/references/install.md)). Without it there is no button, as before.
- **⚙ Settings**: "BIST v…" has a switch that shows or hides the BIST button (`BistProvider.saveShowOverlay`, `showOverlayInfo`), then
  **Server**, a list to choose from (`BistProvider.servers`, `selectServer`; no row without servers), then **BIST source**, which
  opened from "BIST v…" before. An app with its own rows for the button or the server can remove them.
- **Test script** and **Test result**: the line is under the whole section, no longer between the title and its rows. Section titles are always
  black and bold, no longer blue while open.

## 0.8.0 – 2026-12-30

With BIST Editor 0.8.0.

- A paused run shows at the foot of the box: its name, how many tests have ended, **Cancel** (ends the run, its cleanup still runs,
  nothing runs again) and **Continue**. In a box of your own: `BistView.pausedBar(onRun:)` ([guide](docs/references/install.md)).
- `BistLocalizationVi`: the ways to run (**Chạy nhanh**, **Chạy đủ**, **Chạy sâu**), the statuses, "Hôm nay" and a few more words are no
  longer in English.

## 0.7.0 – 2026-12-30

With BIST Editor 0.8.0.

- `BistView.units` / `BistView.results` take `style:` (`BistSectionStyle`), so that their title rows look like the other sections of your
  own debug screen ([guide](docs/references/install.md)). Without it, as before.
- **Check scripts** is in the run popup, next to Quick / Full / Deep test, no longer in the title row of Test script.
- **Test script** and **Test result** show nothing under the title while empty. `BistLocalizations.noScripts` / `noResults` are gone: an
  app that passes them removes them.
- Pausing a run: tap the **BIST** button while a script runs. The run holds still, the box opens, the button turns orange. ▶ then
  offers **Continue** (from where it was) and **Run from the start** (ends the paused run, runs what the popup says). In code:
  `Bist.pause()`, `resume()`, `isPaused`; `BistTouchThrough` for a debug button of your own
  ([guide](docs/references/install.md)). Before, the button did nothing while a script ran.
- `Bist.stop()` during **Run all** ends all of it, not only the script running.

## 0.6.0 – 2026-12-29

With BIST Editor 0.8.0.

- `Bist.instance.stop()` stops the run in progress: the step running gives up, cleanup (`after`) still runs, the tests that ended keep
  their result, the others are not run. `BistResult.stopped` says so ([guide](docs/references/install.md#5-script-sources--settings)).

BIST Editor:

- The path over the code shows every folder and group down to the open item, and each step is a link.
- The **JSON** and language buttons are labels of the same shape; the language menu says the names (`vi - Vietnamese`). Buttons take
  the main color under the mouse. Files with functions only are no longer gray in the list, and the list is at least 260 px wide.
- On a phone the name of the item stays on one line, and an open item stays open when the window becomes narrow.
- A page that shows the editor says what it can do – run on a phone, import and export the project, save by itself, the layout for a
  phone – and the editor shows the buttons for it ([guide](docs/references/scripts.md#host)). ▶ is also on **Screens** and
  **Workflows**, to run them as a whole. The page can open an item, such as a failed test. Without it, as before.
- In a narrow panel of VS Code the **Open** button no longer covers the language and **JSON** buttons.

## 0.5.0 – 2026-12-28

With BIST Editor 0.7.0.

- The BIST box no longer lists the `pre` / `after` units of a script: they run by themselves. In a result, one is there only when it
  did not pass or saw an error of the app.
- The line with the app version, publisher and save time of a script is only in its Run dialog, no longer in the list.
- **Components**, **Screens** and **Workflows** say how many they have in the list: `Screens (5)`.
- The Run dialog with many choices: **Languages** and **Screen sizes** have a title, a count and a button for all / only the first
  one; **Run** stays in sight while the settings scroll; an on / off setting shows its `hint`.
- The agent skill `skills/bist-write`: how an AI agent writes scripts, where each part goes, what to check before handing them over.
- BIST Editor: the tree has no tabs. It shows the whole project, files with only functions too; the magnifying glass beside Undo and Redo
  opens find and replace. The rows sit closer together from left to right.
- The demo app has its script as a project, `example/demo/`: its tests are in **Components**, **Screens** and **Workflows**.

## 0.4.0 – 2026-12-27

With BIST Editor 0.6.1.

- **The scripts can stay out of the store build**: `Bist.init(scripts: …)` takes them as texts, and `bin/bist.mjs … --dart <file.dart>`
  writes them as a Dart list. Only a build that imports the file has them, while an asset is in every build
  ([guide](docs/references/install.md#not-in-store)).
- A step that types a password written in the script gives a warning: read it with `env.<name>`.
- The scripts in the app's BIST box start folded: tap one to see its tests.
- A test keeps the errors the app threw while it ran (`appErrors`): in the BIST box, the `BIST|` line, MCP results,
  `app_errors.log` and `junit.xml`. The test still passes when its steps did.
- Steps find the text of a plain `RichText`, once, as they do for `Text`.
- A run without a tester (`skipTester`) also skips a test that calls a `confirm` / `ask` through `runTest`, and what comes after it in a
  sequence, instead of waiting for an answer nobody gives.
- The zip of `--pack` and of **Share or download the project…** is compressed.

## BIST Editor 0.6.0 – 2026-12-26

The library stays 0.3.0.

- **BIST Editor on a phone**: the list and the code are two screens, menus open from the bottom, the keys the code needs are over the
  keyboard, and changes are saved by themselves ([guide](docs/references/scripts.md#phone)).
- **New folder `localizations` in a project**: the `.arb` files the steps read with `arb.<key>`, for scripts that are not beside
  the code of the app. Without it, the files of the app are read as before ([guide](docs/references/scripts.md#arb)).
- **New command `bin/bist.mjs --pack <project folder> <out.zip>`**: the scripts to give testers with a build, checked, with the
  `.arb` files of the app inside ([guide](docs/references/scripts.md#pack)).
- BIST Editor: the tab **Tests** is now **Testcase** and always shows the folders of the project; select one to add a screen,
  a workflow, a component, a mock API or `.arb` files to it.

## 0.3.0 – 2026-12-26

With BIST Editor 0.5.0. Try both in the browser: <https://tatthangnt2.github.io/flutter_bist/>.

When you upgrade: update the library in the app first, then the scripts. The entries marked **Changed** need an edit in your code or scripts.

- **`needs`: a test says which tests must have passed before it** (`needs: ['order.send']`), in Dart, `.bist` files and BIST
  Editor's JSON. If one did not pass, the test is "Blocked" and names it, instead of failing for a reason that is not its
  own; tests that do not depend on it still run. Running one test runs what it needs first. New part of the guide:
  [One flow, several accounts](docs/references/scripts.md#main-flow).
- **`expect` checks how a widget looks**: `color`, `background`, `contrast`, `font`, `fontSize`, `fontWeight`, `width`,
  `height`, `minWidth`, `minHeight`, and `minGap` with `gapTo` ([guide](docs/references/scripts.md#look)). MCP `snapshot` takes
  `look: true` and shows these values.
- **`expect` checks long text and the keyboard**: `clipped`, `ellipsis`, `keyboard`, `aboveKeyboard`
  ([guide](docs/references/scripts.md#look)). The last two look at the page as it is, without scrolling or closing the keyboard.
- Errors the app throws while the tests run, such as a layout overflow, are listed in the warnings of every run.
- **New command `toBackground(ms)`**: sends the app to the background and brings it back, to check what a screen keeps or
  refreshes ([guide](docs/references/scripts.md#tobackground)).
- **New commands `touchDown`, `touchMove`, `touchUp`**: a press done by hand, to check what happens in between, such as sliding
  off a button before lifting the finger ([guide](docs/references/scripts.md#touchdown)).
- **`if`, `else`, `switch`, `while`, `for` in `.bist` files**, with comparisons, checks of the screen, `&&`, `||`, `!` and `( )`:
  `if (env.userName != '' && (env.userRole == 'admin' || env.userRole == 'member')) { … } else { … }`. In Dart and
  TypeScript: `ifThen`, `compare`, `and`, `or`, `not`. `loopWhile` takes the same conditions
  ([guide](docs/references/scripts.md#conditions)).
- **Changed: `loop(…)` and `loopWhile(…)` are gone from `.bist` files**: write `for (var i = 1; i <= 3; i++) { … }` and
  `while (…) { … }`. JSON files and Dart code stay the same.
- **One layout for every project**: `project.bist`, the folders `api`, `components`, `screens`, `workflows` and the files
  `data.bist`, `setting.bist`, checked by BIST Editor and by `bin/bist.mjs`. `script(…)` is only in `project.bist` and says what the project is;
  the items of the folders are in the tree by themselves, in the order of the file names or of `order:`, `group:` puts some together. Anything else beside `project.bist` is ignored. Running the project runs Screens and Workflows; the tests of API and Components are
  there for `runTest`. **New project…** in BIST Editor makes the layout, Lesson 2 shows how to use it, with a sample
  ([`docs/examples/project`](docs/examples/project)).
- **Several languages and screen sizes**: `locales: ['en', 'vi']`, `sizes: ['phone', 'tablet', 'desktop']` in `script(…)` run the
  project in the main language on every size, then its screens in each other language; `arb.close`, `arb.added(name: 'Tea')` in a
  step is the text of the app, read from its own `.arb` files. BIST Editor shows, suggests and finds what each key says;
  `bin/bist.mjs --to-arb` changes the words of a script to keys. New: `Bist.runVariants`, MCP `run` (`locales`, `sizes`),
  `BIST_RUN_LOCALES`, `BIST_RUN_SIZES` ([guide](docs/references/scripts.md#arb)).
- **`data.name`, `setting.name`, `env.name` in `.bist` files** read a value: `input(data.customer)`, `if (setting.slow)`, `if (!env.isLogged)`;
  inside a text `'Hi {{data.customer}}'`. They are declared by name, `data(customer: 'An')` and `setting(slow: bool('Slow', false))`, and the
  editor suggests them after the dot and reports a name that is not there. Names are letters without accents, digits and `_`
  ([guide](docs/references/scripts.md#data)).
- **`mockApi(…, enable: false)`** does nothing: the requests go to the real API. For an API the server does not have yet: put
  the mock in one function, use it in every test, and turn it off in one place when the API is ready
  ([guide](docs/02_organizing_scripts.md#61-fake-api-answers-the-folder-api)).
- **`testcase` and `components`** in `.bist` files, `Bist.testcase` and `Bist.components` in Dart: one function for every case of the test case catalog, and the 15 kinds of
  widgets of the component checklists in one line: `components.button(id: …, shows: expect(id: …))`. BIST does 48 cases by
  itself; for the others it asks a tester, or runs the `steps` you give ([guide](docs/references/scripts.md#test-cases)).
- `enabled` also works for checkboxes and switches, `checked` for the radio buttons of a `RadioGroup`; `tapDouble` no longer
  fails when the first tap already opened another page.
- **Format `"bist": "1.1"`**, written only when a script uses `needs`, a look condition, `toBackground`, a `touch…` command, `if` or a comparison; the others stay `1.0`. An app
  with an older `flutter_bist` refuses such a script: update the library first.
- **Changed: Dart commands take a `BistFinder`**: `tap(id: 'send')` is now `tap(BistFinder(id: 'send'))`, `input('a', id: 'user')` is
  `input('a', finder: BistFinder(id: 'user'))` ([table](docs/references/scripts.md#43-dart-in-the-app)). Code that
  builds steps in Dart has to change.
- **A widget is found by its `label`**: the visible text, the label or hint of an input, a tooltip. The name is the same in Dart
  (`BistFinder(label: 'SIGN IN')`), `.bist` files, TypeScript and JSON (`{"cmd":"tap","label":"SIGN IN"}`).
- **Changed: `TestVersion` is now `BistVersion`**, the type of `Bist.instance.appVersion`. Rename it where you use it.
- **Changed: `BIST_RUN_TAGS` makes one run per script**, not one per test, so `pre` and `after` of the script run once.
- **Fixed**: MCP `logs` failed on data JSON does not know (a `Duration`); `app_info` and `snapshot` failed while the app was
  still starting or asked for a permission; a page that closed during a search made the step fail with "ScrollPosition was
  used after being disposed"; `input` right after a page opened
  failed with "Covered" while the page was still sliding in.
- MCP `run` takes `tags`, `list_scripts` shows `needs`; `Bist.instance.run(only: …)` runs some tests of a node in one run.
- **Quick, Full and Deep test** in the run dialog, MCP `run` (`mode`), `--dart-define=BIST_RUN_MODE` and `Bist.instance.run(mode: …)`
  ([guide](docs/references/scripts.md#run-modes)):
  - Quick runs only the main scenarios: at each suite and sequence, from the script down, the branch marked with the tag
    `main` / ticked in the run dialog, else the first one, with a warning. Marked ones run first and are listed first; a
    star shows what a quick test runs.
  - Full runs every written test, as before, and stays the default.
  - Deep also runs tests BIST makes from the forms of the tests that passed: odd values, a double tap, pairs of options. At
    most 40 in one run (`BIST_DEEP_MAX`), never on production.
- **New status "Needs review"** (`BistStatus.review`), only for tests made by a deep test. A `switch` over `BistStatus` in an
  app needs one more case.
- **The app's own rows in ⚙ Settings**: `BistProvider.settingItems(context)`, above the test toggles.
- `Bist.instance.showOverlay` can be set while the app runs: `BistView.overlay` shows or hides the button at once and the app under it keeps its state.
- **Lessons for testers**, in English and Vietnamese: [Lesson 1](docs/01_getting_started.md), [Lesson 2](docs/02_organizing_scripts.md), [Lesson 3](docs/03_managing_scripts.md) ([Tiếng Việt](docs/vi/01_getting_started.md)) teach writing, running and organizing a script in BIST Editor on the demo app; their examples (`docs/examples/`, `docs/vi/examples/`) run in CI.
- Docs: the technical pages moved to `docs/references/` and `docs/vi/references/` (`scripts.md`, `install.md`, `mcp.md`). The command list (`commands.md`) is now section 5 of `scripts.md`, and BIST Editor's **See** link opens it there.
- Docs: file names follow the naming standard. The Vietnamese README moved to `docs/vi/README.md`, the Vietnamese skill guide to `docs/vi/skills/bist-mcp/SKILL.md`; images in `docs/images/` use snake_case (`bist_editor.png`); the test case scripts are `check-cases.py`, `update-catalog.py`, `bist-coverage.py` and print English messages.
- **Test case library in English**: [`docs/testcase/`](docs/testcase/README.md) has the same files, cases and codes as `docs/vi/testcase/`. About 190 cases were rewritten in the Vietnamese one so that each has a single clear result and complete steps, and 101 were added; 1,514 cases in total. A case whose result depends on a design choice is "not tested" until the project records that choice; [`components/`](docs/testcase/components/README.md) lists the choices.
- **Test case library**: first known issue page, [the on-screen keyboard](docs/testcase/known-issues/keyboard.md): why the keyboard stays up with no focused field on iOS 26 and later, what to look for in the code, how to fix it.

## 0.2.0 – 2026-12-17

With BIST Editor 0.4.0. It writes the new format `"bist": "1.0"`.

**Updating an app from 0.1.0**, in this order:

1. Update the library: `flutter pub upgrade flutter_bist`. Scripts with schema 4 and 5 already in the app still load.
2. `minVersion` / `maxVersion`, `BistUnit.appliesTo` are gone and `Bist.instance.scripts` is a `List<BistScript>`: correct
   the Dart code that uses them.
3. Then convert the scripts: `dart run flutter_bist:migrate assets/bist`, or open and save them in BIST Editor. Do not do
   this before step 1: 0.1.0 can not read the new files.

- **Breaking for apps not updated yet – the BIST JSON format has a version of its own: `"bist": "1.0"`** at the root, instead
  of `"schema": 5`. It is not the version of `flutter_bist`, nor the one of BIST Editor ([three versions](docs/references/scripts.md#versions)).
  - This version still reads `"schema": 5` (no warning) and `"schema": 4` ("old format" warning).
  - **An app with an older `flutter_bist` can not read JSON that BIST Editor, `bin/bist.mjs` or `toRootJson` write from now
    on** ("schema must be 5"): update the library in the app first, then the scripts. Scripts already in the app keep working.
  - A newer `1.x` is read with a warning, what is unknown in it is an error; another major version is refused ("needs a
    newer flutter_bist"), by BIST Editor too, which used to open it and write it as its own.
  - `dart run flutter_bist:migrate` also turns `schema: 5` into `bist`. New constant `kBistFormat`; `kTestScriptSchema` is
    only for reading.
- **BIST Editor, help on a command** (mouse over, and next to the suggestions): one parameter per line with its type, then
  the description and a **See** link to the command in `docs/commands.md`. The text can be selected and copied, a long one
  scrolls, Esc closes it. Suggestions show an icon for the kind (command, parameter, helper function, value) instead of a word.
- **BIST Editor, left panel**: the version next to the name is the real one of the build (it always said v1.0.0); the name
  opens the GitHub repository, in VS Code and the desktop app too.
- **BIST Editor, AI source & mode**: a button shows / hides the API key; even padding, and the arrows of the lists sit at
  the right edge.
- README, step 3: each step from the **BIST** button to the result.
- **Scripts made of several `.bist` files**: every file of `components`, `screens` and `workflows` beside `project.bist` holds
  one suite, sequence or test, and is in the tree by itself; `import 'x.bist';` takes the helper functions of a file. Problems are reported with the file, line and column. BIST Editor opens
  the whole folder, shows which file each item is in, writes a change into that file, goes to a declaration with Cmd /
  Ctrl + click, and moves an item to a file of its own, also on the command line: `--split`. The VS Code
  extension and the desktop app read the files of the folder.
- **BIST Editor, Folder view**: the files of the open folder with their tests; new, rename, move (also by dragging), delete.
  The imports that lead to a moved file are corrected, and Undo takes it back until Save. In VS Code, renaming a `.bist`
  file in the Explorer corrects the imports. The desktop app has **Open Folder…**.
- **BIST Editor, Search view** (Ctrl/Cmd + Shift + F, it replaces the search dialog): find and replace in every file of the
  folder, with match case, whole words (Vietnamese letters too) and regular expressions; a preview of each change, a warning
  when a file could no longer be read, and one Undo for all files.
- **BIST Editor, export / import of one suite or test** to a `.bist` file of its own, with the functions it uses.
- **Leave a suite, a test or a whole script out of the app's JSON**: `export: false` in a `.bist` file, or **Include in the
  app's JSON** in the ⋯ menu of BIST Editor. It stays in the file, with a "not exported" mark; a suite takes all its tests
  along. `bin/bist.mjs` names what it left out, and a `runTest` that leads to such an item is a mistake.
- **Example: BIST tests BIST Editor** (`example/bist/`, several files; `npm run test:ui` in `tools/editor` runs it). Fixed
  with it:
  - moving an item out of / into a suite, duplicating it, or importing it under new ids lost its comments;
  - leaving an item whose code had a mistake threw the typed code away: the editor asks first, and moving, duplicating or
    adding waits until it is fixed;
  - a click on the open item itself, or on its … button, threw away code with a mistake too;
  - **Fold pre / steps / after** did nothing when `steps: [` is at the end of the line, as Format writes it; Esc closed the
    find bar only from its text fields;
  - Save wrote over a file another program had changed meanwhile: it asks first;
  - Undo was greyed for a moment after a change, and ● stayed after Undo back to the saved text of a single file;
  - a file that can't be read showed an extra "units needs at least 1 item"; Ctrl/Cmd + F did nothing with the focus in the
    tree; Ctrl/Cmd + / put `//` at the start of the line instead of in front of the code;
  - a file that could not be opened (cut off JSON, not a script) left the open project half replaced: nothing changes now;
  - Save wrote a file another program had deleted again without a word: it asks first;
  - Delete says what it deleted; OK waits until something is typed;
  - a long menu scrolls in a low window, a narrow window no longer cuts the right side off, and grey text is darker in the
    light theme;
  - the tree, the search fields and the questions have names and roles for screen readers.
- **`tapDouble` really double-taps**: the second tap came after Flutter's limit (300 ms), so `onDoubleTap` was never called.
- **BIST Editor: no Properties panel any more**; name, id and options are in the code. The AI assistant has its own button.
- **Format** lays out `.bist` like `dart format`: a comma after the last item keeps one item per line, without it lines
  are joined while they fit; comments stay. On the command line: `bin/bist.mjs --format <file or folder>`.
- `runTest(id)` looks in the running script first, then in the other loaded scripts (it took the first script loaded).
- **Script files in short Dart (`<id>.bist`)**: only command calls (main value first, then named options), text, raw
  text, numbers, lists, comments and one-line helpers `f(a, b) => …;`; no variables, loops or `if`. The root is
  `script(...)`; a file with only helpers is read and checked, nothing is exported. BIST Editor and `bin/bist.mjs` read it with their own reader (no `eval`), check every command,
  option name and value type with `line:column`, and turn it into the same JSON the app loads; the app
  still reads `.json` (`scriptAssets` skips `.bist` files that are code, old `.bist` files holding JSON still load).
  Example: `example/assets/bist/demo.bist` (exports exactly `demo.json`).
- `bin/bist.mjs <folder> <out>` reads `.bist` (and `.ts` as before), writes pretty `<id>.json`, prints errors as
  `file:line:column: message` and never deletes other files in `<out>`. `bin/bist.mjs --to-bist <json file or folder>
  [out] [--force]` turns JSON scripts into `.bist` code (keeps the order, uses helpers for repeated steps) and checks that
  the `.bist` exports the same JSON again.
- BIST Editor works on `.bist` code: the script shows as the whole file, an item as its own text in the file (its `suite(…)` /
  `test(…)` call with comments and helper calls); editing it, or its properties, changes only that part of the file;
  completion of commands, option names and values, the parameter bar, red underlines with line and column. TypeScript
  is no longer loaded in the page (the offline zip is about 0.5 MB instead of 9 MB). **Save** keeps the file's line
  endings; **Save JSON for the app…** writes pretty JSON. Questions and confirmations are dialogs of the page (no
  `alert` / `confirm` / `prompt`).
- **Desktop app** (`tools/editor/desktop`, Tauri 2): BIST Editor for Windows (NSIS `.exe`, `.msi`) and macOS (universal
  `.dmg`), built by the GitHub Actions workflow `desktop`, not signed yet. One window per file, Open / Save / Save As /
  Save JSON through the system's file dialogs, ● in the title while unsaved, asks before closing; `.bist` opens with a
  double click, a second file goes to the running app, the program with a file after it from the command line.
- **VS Code extension** (`npm run vsix` in `tools/editor`): `*.bist` opens in BIST Editor by default (tree and code side
  by side, VS Code light / dark theme), JSON scripts under `bist/` via **Open With…**; `.bist` text is coloured as Dart.
  The page loads only files of the extension (CSP with a nonce, no `unsafe-eval`).
- BIST box sections in a new order and with new names: **Test data** (closed while empty) → **Test script** (was
  Scripts) → **Test result** (was Results); Vietnamese (`BistLocalizationVi`): Dữ liệu thử, Kịch bản, Kết quả. Same
  buttons and behaviour (☑ check, ▶ run all, ▶ per row, run popup); apps or tests that look for "Scripts (" / "Results ("
  should look for "Test script (" / "Test result (".
- `runTest` replaces `{{data.…}}` in the id before it looks for the node: `runTest('login.{{data.account}}')` runs the
  login case of the chosen run setting; no node → the error names the id after replacing. `bin/bist.mjs` checks every
  id it can become (choice / toggle settings, `data` values) and only warns for other placeholders.
- Placeholders are replaced in every text field of a step before it runs, and the logs (`step.log`, results, `BIST|`
  lines, MCP) show the values (`tap id "text-size-xlarge"`, not `{{data.coChu}}`); test data from `tc()` shows as `••••`,
  also inside error messages.
- BIST Editor: the script's `pre` / `after` units left the tree; they are written in the script's code
  (`export default { pre: [BistCase({...})], after: [...] }`), the JSON is the same. `BistCase` / `BistSuite` /
  `BistSequence` are available in the code.
- **Breaking – script schema 5: the root of every script file is a `BistScript`** (`"type": "script"`) with `name`,
  `id`, `appIds` (`{"android:com.example.app": "1.107.0", "ios:…": …, "web:<name>": …}` – the apps and the version name it
  is written for), `publish` / `publishDate` / `createDate` / `lastModify`, `data`, `settings`, `pre` / `after` (lists of
  **units**, run once before / after all `units`; `after` always runs) and `units`.
  - Not for this app (`BistProvider.appPackage` + `platform` not in `appIds`) → the whole script is "Not applicable"; a
    URL / pasted source whose scripts are all for other apps is refused. Another version (`appVersion`) → a warning in
    the result, the BIST box and `check_scripts`; it still runs.
  - A failing script `pre` unit stops the tests: they get the new status **Blocked** (`BistStatus.blocked`, not a failure,
    JUnit skipped), the `after` units still run.
  - `data` on every node (`BistUnit.data`), merged script → suite → case (`{...parent, ...child}`), used as
    `{{data.key}}` (`{{data.a.b}}` into objects; builder `dataValue('key')`). Secret-looking keys get a warning: secrets
    stay in `tc()`.
  - `settings`: `BistSetting.text / toggle / choice` (`{id, label, type: text|bool|choice, default, options, hint}`).
    Long-press in the BIST box opens the run popup with them (remembered until the app closes); MCP `run` takes
    `settings: {...}`, CI `--dart-define=BIST_SETTINGS=<json>`; otherwise the defaults. Chosen values go into `data`
    under the same key and win over it.
  - Every run from the BIST box opens the run popup first – ▶ in the Scripts title (all scripts), the new ▶ on each row,
    a tap on a test, a long-press – with the run settings of the scripts involved; it runs only on **Run**. MCP, CI and
    `BIST_RUN_IDS` never show it. Selected chips use BIST's light blue, not the app's colours.
  - The BIST box shows the script's version, publisher and dates under it, tags "⚙ has settings" / "old format";
    `list_scripts` shows them too; `app_info` gives `appId`; `run` results carry `warnings`.
- **Breaking – `minVersion` / `maxVersion` removed** from `BistUnit` / `BistCase` / `BistSuite` / `BistSequence` (Dart
  constructors, JSON, TypeScript, editor), together with `BistUnit.appliesTo` and the localizations `versions` /
  `notForVersion` ("Not for this version" → "Not applicable"). Put conditions (server, account, language) in `pre`.
- **Breaking – `Bist.instance.scripts` is a `List<BistScript>`**; `Bist.instance.add(BistSuite)` still works (a plain
  suite becomes the root of a script; `BistScript.wrap`). `BistSuite.fromJson` / `decode` / `validate` read scripts
  (they return a `BistScript`).
- **Old files still load**: a schema-4 root `BistSuite` is converted when it is read, with an "old format" warning
  (console, `check_scripts`, the BIST box); `minVersion` / `maxVersion` in it are ignored with a warning. A root suite
  without `pre` / `after` steps gives its tests to the script (numbers unchanged); one with them (or a sequence) becomes
  the one unit of the script, so its tests are numbered `1.x` – ids are unchanged, so prefer ids in `BIST_RUN_IDS`.
- **How to convert**: in the app run `dart run flutter_bist:migrate assets/bist` (new command; files or folders,
  `--dry-run` lists the changes, pretty / compact JSON is kept), or open the file in BIST Editor (it converts on open)
  and **Save**. TypeScript scripts: replace the root `BistSuite({...})` with `BistScript({...})`, add `appIds`, remove
  `minVersion` / `maxVersion`.
- BIST Editor: the tree root is the script – its fields (apps as `platform:package = version` lines, publisher, data and
  settings as JSON), "Add pre unit…" / "Add after unit…" ("runs first" / "runs last" in the tree); **Save** fills
  `createDate` / `lastModify`, **Publish…** fills `publish` / `publishDate`. No Min / Max version fields.
- `BistProvider.appPackage` (default `null`: every script applies) and `BistProvider.platform`.
- Docs: `docs/script.md` – the script root, data and run settings, and good habits for testers (main flow tree, a login
  case with an id, wrong-login / log-out at the end, check the state in `pre`, Key first, `data` vs `tc()`, 3–8 steps).

- Docs rewritten: README is the overview with a 4-step Quick start (install, write a script, run on the app, integrate)
  and screenshots of the BIST box; new `docs/script.md` (writing scripts); `docs/install.md` "Install BIST" takes in
  `docs/provider.md` (provider, toggles, `showBistOverlay`, theme, script sources); `docs/mcp.md` covers both the MCP
  Server (in the app) and the MCP Bridge (on the computer, was `docs/bridge.md`). Vietnamese docs in `docs/vi/` now use
  the same file names as the English ones.

- Fix: a run from MCP (`run`, `run_steps`) or `BIST_RUN_IDS` while the BIST box is open closed nothing, so every tap
  failed "Covered" – now every run (and `tap_ref`) closes the box and its popups first; BIST's own UI (`BistOwnUi`) is
  left out of steps and `snapshot` (a line says the box is open), and a step aimed at the BIST button fails with "cannot
  tap the BIST button" instead of "Covered".
- BIST box like the TLT popup: a draggable "BIST" `FloatingActionButton` (60 % blue); open, a white box 95 % × 85 % of
  the screen over the dimmed app (a tap on the top 10 % / bottom 20 % closes it); title bar ‹ · "BIST v…" with the script
  source and server under it · ⚙. Sections renamed **Scripts** / **Results** (were Test units / Test results), titles
  blue and bold while open; "Test data" stays closed at the bottom. BIST has its own light theme (`BistView.theme`: white,
  `Colors.blueAccent`, text black 80 %, grey input borders) on the button, the box and every popup – the app's theme (dark,
  another colour) no longer changes it.
- `Bist.init(showBistOverlay: true)` / `--dart-define=SHOW_BIST_OVERLAY=true` shows the button in release builds
  (testers); `BistView.overlay` defaults to `Bist.instance.showOverlay` – unchanged when neither is set.
- ⚙ Settings, in the same box, rows like the TLT settings (`BistSettingItem`; a row can open a screen of its own with
  `BistView.open`, ‹ goes back): "BIST v…" with the **script source** in use → the list of sources, like the TLT server
  list – the app's scripts "(default)", added URLs "(URL)" / pasted JSON "(Paste)", SET to use one, long-press → Delete,
  "Add" pinned at the end opens a popup (a name and one box: a one-line `http(s)://…` is a URL, anything else script
  JSON – `Bist.isUrl`, `addSource(input:)`; checked like the assets, an error keeps it open). Sources and
  the one in use are remembered across starts (`BistProvider.storageDir`); a URL is downloaded again with `HttpClient`
  and its saved copy is used offline ("saved copy from HH:mm"; no URL on the web). `Bist.sources` / `source` /
  `addSource` / `useSource` / `removeSource` / `useAppScripts`. **Test toggles** the app declares
  (`BistProvider.toggles`, `BistToggle`): a row with a `CupertinoSwitch` each, the new `toggle(id, on)` step, MCP
  `app_info.toggles`.
- New step `snapshot()`: saves the screen's elements (snapshot file lines) to `snapshot_<phase>_<step>.txt` next to the
  screenshots. ☑ **Check scripts** in Scripts shows the `check_scripts` report (`Bist.checkScripts()`).
- `inside: "<text>"` only looks in the closest card / list row / dialog / tappable card around the text (was: up to 10
  ancestors, so a button outside the card – a list header – matched).
- `id` without `text` takes `match: contains` / `regex` (Keys with a data id: `lab-job-<id>`); such steps do not scroll.
- MCP `logs` takes `find` (tag or data contains it, case and accents ignored).

- Language: suites / cases take `locale` (`vi`, `en-US`) – the app is switched to it before the first step (before a
  suite's `pre`) and back after, with the new `BistProvider.switchLocale(code)` (not supported by default; an app already
  in that language still runs, another language fails before the first step). New command `locale(code)`. MCP
  `app_info` shows `locale` (`BistProvider.currentLocale`: the app's `Localizations`, else the device), `run_steps`
  takes `locale`. Steps that find by `text` only in a suite / case without `locale` give a warning (app load,
  `check_scripts`, `bin/bist.mjs`, editor); a text step failing in another language than the script's says so.
- A step ends within about its `timeout` (+0.5 s), searching, scrolling and scrolling back included: no more going on
  up to 15 s while scrolling a long page (a failed `expect` with `timeout: 2000` took 4–18 s). Give a long page a longer
  `timeout`.
- `onError: []` is the same as no `onError` (was refused: "onError must be a list of commands"), in Dart and `bist.ts`.
- `id` + `text`: the text may sit anywhere inside the element with that Key (a card's `InkWell` with a `Column` of
  texts), or match the card's joined label (`match: contains`); `inside` also takes a Key (the element's subtree).
- Snapshot: a button with a long label keeps its `#id` – also a text Key inside it (a card's `KeyedSubtree`) – with its
  state and centre after the cut (`…`), in the lines and the snapshot file.
- Finding scrolls the page only for a step with `id` or an exact `text`; a failed search puts every list it scrolled
  back where it was (the error picture and the next step see the page as before). A Key at the end of a long page is
  still scrolled to.
- MCP `run_steps`: wrong steps are not run; the answer gives one line per problem (`step 2 (tap): tap has no parameter
  "txt" – did you mean "text"?`) and the screen now. Names agents often write are renamed and listed (`command` → `cmd`,
  `key` → `id`, `label` → `text`, runTest `id` → `script`, nav `route` → `path`…); `steps` may be JSON text or one step.
  Script errors everywhere say "did you mean" for a near parameter / command name.
- `mockApi` `body` takes a Map / List (sent as JSON); a wrong type says what it got.
- Snapshot labels: a button's label is every text inside it (tooltip, Semantics label, texts; a card `Name · @handle ·
  TB`, avatar initials last), else a tooltip just around it, else `icon:<name>`; popup menu items show their text; a
  smaller button inside a tappable card has its own line. Labels cut at 60 characters.
- `nav` to a route the app redirects (`/m/12` → `/sounds/12`) passes when it ends on another route that is not an error
  page (`redirected to …` in the log).
- Finding a widget scrolls the largest list that can scroll, from 500 ms (within `timeout`, see above).
- `expect(type: button)` matches disabled buttons (`InkWell` / `GestureDetector` without `onTap`); `enabled: false`
  checks a disabled one (it was ignored).
- `expectLog(since: 'case' | 'run' | <step number>)`: logs from earlier than the previous step.
- `expect(route:, match: contains | regex)`.
- `offline(keep: true)` / `mockApi(keep: true)` stay across runs (several MCP `run_steps`) until `resetApi` /
  `offline(on: false)`; MCP `app_info` lists them under `network`. Without `keep` they still end with the run.
- Each request blocked by `offline` (or answered by `mockApi`) is a log line `BIST offline GET /path` (level `warn`),
  seen by `expectLog` and MCP `logs`.
- A page pushed with `Navigator.push` over a router route: snapshot / `app_info` / `screen` give `page <Class>` and the
  snapshot file is `<route>-page-<class>`.
- A `find` with no match compares the `Key` too and the text without spaces / dashes (`logout` ~ `Log out`), with a lower
  bar for one word.
- MCP `snapshot` gives only what is asked: `find` (text or `Key`, case and Vietnamese accents ignored) / `only`
  (kinds); neither: buttons and inputs. A `find` with no match lists similar labels. Lines show the `Key` (`#save`), the
  first line the screen name (`post_id-dialog-xoa-bai`, `home-tab-ban-be`).
- Bridge `--out <dir>` (`$BIST_OUT`): `snapshot` and `run_steps` save every element to
  `<dir>/snapshot/<platform>/<screen>.txt` (one file per screen, not on production, while loading or after failed
  steps); `snapshot` `diff` gives the lines that changed; `screenshot` `out` saves the picture and returns only its path.
- `run_steps` ends with the screen it reached (`find` / `only` for its lines).
- MCP `check_scripts`: steps of the loaded scripts that would fail on the screen now; `snapshot` says how many.
- Example adapters (`test/adapters/bist_adapters.dart`): a mocked 4xx / 5xx follows the request's `validateStatus` (an app
  with `validateStatus: (_) => true` gets the answer, as from a real server, instead of an error);
  `BistGoRouterDioProvider.of(() => router)` reads the router on each use (apps that make a new router, e.g. when the
  server changes).
- `perf('start')` / `perf('stop', budgetMs:, maxSlowPercent:, maxP90Ms:)`: frame timing (Flutter `FrameTiming`, also in
  release builds) of the steps in between; summary in the step log, the `BIST|` line and `{{perf}}`; fails past a limit.
  `BistFrameStats` for the numbers.
- What is typed into a password field is shown as `***` in step logs, `BIST|` lines, errors and screen texts (an
  `expect` on it printed the value).
- MCP tools `snapshot` (one short line per element with a ref), `tap_ref` and `logs` (newest app logs, secrets hidden).
- A run killed half way (crash, app closed) is reported on the next start: `{"status":"interrupted","lastStep":…}`
  (`Bist.reportInterrupted`).
- `tags` on every node (case ids of a case store, `smoke`…), inherited by the children; `--dart-define=BIST_RUN_TAGS=…`
  runs every test with one of them (`Bist.findTagged`); listed in `junit.xml`.
- Each run also writes `junit.xml` into its run folder (`BistResult.toJUnit()`) for CI.
- Example adapters for `dio` and `go_router` (`test/adapters/bist_adapters.dart`): copy into the app.
- Bridge (`bin/bist_mcp.dart`) device tools, run on the computer even before the app is up: `device_permission`
  (`simctl privacy` / `pm grant`), `device_open_url`, `device_push` (iOS simulator), `device_ocr` (text of the whole
  device screen by macOS Vision, also system dialogs); `--simulator <id>`.
- `docs/bridge.md` (what the bridge is, setup, use, troubleshooting) and the agent skill `skills/bist-mcp/SKILL.md`.
- `runTest` nests up to 5 levels (was 3): a test → shared step → `login.<role>` (logs out first when another user is in)
  → logout.
- `getEnv(name, key, value:)`: fails (→ `onError`) when the value differs, case-insensitive – log in only when not
  already logged in as that user: `getEnv('u', 'user.userName', value: tc('Admin', 'userName'), onError: [logout, login…])`.
- Closing the keyboard before a tap / input waits until it is really gone (its animation; was a fixed 350 ms – a field
  half under the keyboard was still "Covered").
- `type: button` with several matches: the one whose button is smallest first – the button "SIGN IN", not the heading
  "SIGN IN" that only sits inside a page-wide tap area (`GestureDetector` closing the keyboard).
- MCP server inside the app (`BistMcpServer`, Streamable HTTP, no extra package): `Bist.instance.serveMcp(port:, shared:,
  token:)` / `stopMcp()`, or `--dart-define=BIST_MCP_PORT=7357` (+ `BIST_MCP_SHARED`, `BIST_MCP_TOKEN`) read by
  `Bist.init`. Tools: `app_info`, `list_scripts`, `get_script`, `run`, `run_steps` (steps written by the agent),
  `results`, `read_file` (logs, screenshots under `tempDir()/bist` only), `screenshot`, `screen`. Loopback only unless
  `shared` (then a token is required, made up when missing); non-localhost `Origin` refused. See `docs/mcp.md`.
- `bin/bist_mcp.dart` – stdio MCP bridge for agents (`claude mcp add bist -- dart run flutter_bist:bist_mcp`): forwards
  to the app's MCP server, runs `adb forward` itself (`--device`, `--port`, `--token`, `--host`, `--no-adb`), answers
  `initialize` while the app is not up and sends `tools/list_changed` once it is, re-forwards after an emulator restart.
- `{{date}}` takes a format after `|`: `{{date:+1|d}}` (day number, e.g. to tap a day in a calendar),
  `{{date|dd-MM-yyyy}}`; tokens `yyyy MM M dd d`. Default still `dd/MM/yyyy`. The offset can be a variable:
  `randInt('days', 30, 300)` then `{{date:+days}}` (a different date each run).
- `icon:` also finds image / SVG icons by file name (`assets/icons/ic_save.svg` → `icon: 'save'`): asset `Image`s built in,
  other widgets through the new `BistProvider.iconOf(widget)` (helper `BistProvider.iconName(path)`).
- Fix: the screen size and the keyboard were read from `View.maybeOf(rootContext)`, always null (the root element is
  above the `View` widget): texts that take no touches were never "on screen" (`Covered`), and a keyboard covering a
  button was never closed. Now read from the app window.
- A widget found but off screen inside a scrollable (a tab of a scrolling `TabBar`, a row of a side list) is scrolled
  into view (`Scrollable.ensureVisible`) before "Covered" is reported.
- Fix: `selected` of a tab in a scrolling `TabBar` was `null` (the tab text is ~70 levels below the `TabBar`).
- Texts of widgets extending `RichText` (e.g. an app's `Rich`) are found (a plain `RichText` still not: every `Text` draws one).
- Fix: the text of a `CupertinoButton` (e.g. "Done" of a bottom sheet) was not a `button` (looked 12 levels up, needs ~15).
- Fix: screenshots under a dialog / bottom sheet / pushed page were black (the bottom page of the Navigator was taken);
  now the whole window.
- Fix: `input` in a field under the keyboard closes the keyboard first, a field under something else (a bottom button bar
  over the end of a form) is scrolled to the middle first (was "Covered, cannot tap").
- Auto run (`BIST_RUN_IDS`): the app still not ready after 2 minutes (e.g. a system permission dialog at start) → one
  error line, nothing run (was: every step failing on an empty screen, and a crash reading the screen texts).
- `package:image` `>=3.0.2 <5.0.0` (apps still on image 3 can use BIST): screenshots are taken as PNG and turned into
  JPEG with `decodePng` / `encodeJpg` only.
- `BistLocalizationVi`: Vietnamese texts of the BIST UI (`localizations: const BistLocalizationVi()` or
  `BistLocalizationsDelegate({'vi': BistLocalizationVi()})`), moved from flutter_tlt.
- Files: `lib/src/model.dart` renamed `lib/src/unit.dart` (script tree, validation; `lib/src/action.dart` is its part);
  `TestVersion` moved to `lib/src/bist.dart`. Still all exported by `package:flutter_bist/flutter_bist.dart`.
- Breaking: script classes take the `Bist` prefix – `TestAction` → `BistAction`, `TestUnit` → `BistUnit`, `TestCase` →
  `BistCase`, `TestSuite` → `BistSuite`, `TestSequence` → `BistSequence` (Dart and TypeScript, also the TypeScript node
  types `BistUnitNode` / `BistSuiteNode` / `BistCaseNode`). JSON unchanged (`schema` 4, `"type": "case" | "suite" | "sequence"`).
- Dart: every command is a class extending `BistAction` – `TapBistAction`, `InputBistAction`, `ExpectBistAction`, …
  (`<Command>BistAction`, 30 classes, Dart 3 super parameters: `TapBistAction({super.text, …}) : super('tap')`) –
  and the command name is its constructor tear-off, e.g. `final tap = TapBistAction.new;`. Scripts call `tap(text: 'Send')` as before; the JSON is unchanged. `BistAction.fromJson`
  still returns a plain `BistAction`. `BistAction(cmd, {text, id, …})` is the constructor of the command classes (Dart 3 super parameters, validated); `BistAction.custom(cmd, [json])` builds a raw action (not validated) for custom actions later. Every `BistAction` property is documented. `BistAction` and the command classes live in `lib/src/action.dart` (part of `unit.dart`).
- `WidgetType` adds `checkbox` (also switches), `radio`, `dropdown` (Dart and TypeScript). Breaking:
  `BistProvider.widgetOf(w)` (default: Material / Cupertino widgets; override for your widgets and fall back to
  `super.widgetOf(w)`) replaces `isButton` / `isInput` / `isImage` / `isDropdown`, which now all go through it. `input` also targets a dropdown found by its label.
- Breaking: "report" names follow `BistResult` – `Bist.results` / `clearResults()` (was `reports` / `clearReports()`),
  `BistView.results` (was `BistView.reports`), `BistLocalizations.results` / `noResults` (was `reports` / `noReports`).
- Breaking: one result class – `BistCaseResult` merged into `BistResult`, now a tree shaped like the script: `unit`,
  `number`, `status` (a suite: from its tests), `error`, `duration`, `dir`, `children`, `cases` (every test inside),
  `find(unit)`. A run is the root: the top suite of the node that was run (`target`), with the suites on the way to it,
  the tests run before it (earlier items of a `TestSequence`) and every node inside it (not run yet: `none`); `time`,
  `done`, `progress` on the root. The Test results tree is drawn from it.
- Breaking: `BistStepResult` and `BistCaseResult.steps` removed – a run writes files instead: folder
  `tempDir()/bist/<yyyy-MM-dd HH-mm-ss>/` (root `BistResult.dir`), one folder per test `<number>/` (its `dir`) with
  `pre.log` / `step.log` / `after.log`, `error.log` (only the error) and JPEG screenshots `shot_<phase>_<step>.jpg`
  (new dependency `image`). Tapping a test in Test results shows its folder and logs. `BIST|` lines: no `ms` per step,
  a line per finished test (`case`, `status`, `error`, `dir`), `dir` on the run line. `BistLocalizations`: `folder`
  replaces `appErrors` / `screen` / `shot`.
- Breaking: script tree renamed – `TestUnit` is now the abstract base of every node (was `TestCase`), **`TestCase`** is
  one test with `steps` (was `TestUnit`), **`TestSuite`** is the group (was `TestGroup`; `TestSequence` extends it).
  Children of a suite: `units` (was `cases`); every test inside it: `cases` (was `units`). JSON: `"type": "case" | "suite"
  | "sequence"` (was `unit` / `group`), children key `"units"` (was `"cases"`) – `schema` stays 4. Also `BistCaseResult`
  (was `BistUnitResult`, field `testCase`), `BistResult.cases`, `Bist.currentCase`, `BistLocalizations.suite`; TypeScript
  `TestUnitNode` / `TestCaseNode` / `TestSuiteNode`, `UnitProps`. BIST log: `"case"` key for a test's result.
- Breaking: `BistReport` renamed `BistResult` (one run: target, time, tests, status, progress). Sources: `src/report.dart` →
  `src/result.dart`, `src/runner.dart` → `src/executor.dart` (the runner class is `_BistExecutor`).
- Breaking: `package:flutter_bist/flutter_bist.dart` is the only public library. It now exports everything: the script
  model **and builders** (`tap`, `expect`, `log`…; was `package:flutter_bist/model.dart`), `BistView` / `BistLogo` /
  `BistIcon` (was `bist_view.dart`), `BistLocalizations` (was `localizations.dart`). Test files that also import
  flutter_test: `import 'package:flutter_bist/flutter_bist.dart' hide expect;` (or a prefix). `doc/` renamed `docs/`.
- Run dialog: statistics (tests in the node, how many need a tester) and "Skip tests that need a tester"
  (`Bist.skipTester`; `TestCase.needsTester` = `manual`, or `confirm` / `ask` in its steps / loops / the `pre` / `after`
  of its groups) – skipped tests are reported as Skipped.
- BIST logo: `icon/logo.svg` and the `BistLogo` widget (drawn from the same paths, no font or asset needed); short icon
  `icon/icon.svg` (the B in a circle) and `BistIcon` – the floating button of `BistView.overlay`, with a progress ring
  around it while a script runs (`BistResult.progress`: share of the tests finished).
- `BistView` header: BIST logo with the library version (`kBistVersion`), the app name / version / build mode and the
  device (`BistProvider.appName`, `deviceName`, new – default: the OS name), close button. Sections Test data (data and
  files that come with the scripts – coming soon), Test units, Test results (was Test reports).
- Breaking: `BistPanel` renamed `BistView` and redesigned. Test units: script tree, long-press a node for the run dialog
  (info, "Screenshot on failure", Run), ▶ in the header runs all. Test reports: one row per run (time · duration · counts,
  red on failure), opening to the result tree ("name ✓ 1.2s", errors in red, tap a test for its steps).
  `BistView.overlay` opens it in a dialog; `BistView.units` / `BistView.reports` embed the sections (`package:flutter_bist/bist_view.dart`, was `ui.dart`); texts via
  `BistLocalizations` (English by default; `BistLocalizationsDelegate` picks them by the app locale, or pass
  `localizations:`).
- `Bist.init({provider, scriptAssets, dartDefine = true})` now also loads the scripts under `scriptAssets` and starts the
  `--dart-define=BIST_RUN_IDS=...` auto-run; it returns a `Future<int>` (script files loaded). Replaces
  `Bist.init()` + `loadAssets(...)` + `unawaited(autoRun())`.
- Breaking: `autoRun()` renamed `runFromEnvironment()`, `autoRunIds` renamed `BIST_RUN_IDS` (same name as the define), and the define is now
  `--dart-define=BIST_RUN_IDS=<id or number>[,...]` (was `BIST_RUN`). `runFromEnvironment()` runs only on its first call,
  so calling it again after `init` does not run scripts twice.
- **Test case library** (`docs/vi/testcase`, in Vietnamese): 1,413 general test cases for web, iOS and Android in 8 areas
  (interaction, UI, data, reliability, function, compatibility, security, performance), checklists for 15 UI components,
  templates, and scripts that check the codes and compare the library with your BIST scripts (case codes in `tags`).

## 0.1.0

First release, split out of an in-house Flutter library.

- Script model (`package:flutter_bist/model.dart`, JSON `schema: 4`): `TestGroup` / `TestSequence` / `TestUnit`, 31 commands
  (tap, input, dates, expect / notExpect with input state, count, checked / selected, text match exact / contains / regex,
  swipe, nav, back, runTest, loops, random data, variables from screen / logs / environment, tester dialogs, mockApi /
  offline, pickFile, server).
- Runner `Bist`: real pointer and keyboard input (`BistTouch`), waits, auto-scroll, keyboard handling, reports,
  `BIST|` console lines, screenshots, `--dart-define=BIST_RUN=<id>`, writes refused on production servers.
- `BistProvider`: one class to connect an app or a UI library (screen, navigation, servers, test data, logs, network
  mocking, file picking, custom widgets); defaults work with plain Flutter.
- `BistPanel` / `BistPanel.overlay`: scripts and reports in the app.
- BIST Editor (`bin/editor.html`) and command line (`bin/bist.mjs`), sources in `tools/editor`.
