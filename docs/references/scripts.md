# Writing scripts

*English* · [Tiếng Việt](../vi/references/scripts.md) &emsp;&emsp;&emsp;&emsp; [Overview](../../README.md) &emsp; **Scripts** &emsp; [Install](install.md) &emsp; [MCP](mcp.md)  

A BIST script describes, as a list of steps, what a tester would do in the app: open a screen, type, tap, and check
what shows. A script is data (JSON), not program code. The app reads it and plays the steps on its own screens, just
as a person would.

This page explains what a script is made of, how a step finds a widget, every command with its options, and the
three ways to write a script.

## 1. How a script is built

<a id="script"></a>One script file holds one **`BistScript`**. It says which app the script is for and contains the tests. Its fields:

| Field | What it is |
|---|---|
| `name`, `id` | `name` is the name testers see. `id` is the same as the file name: the file `login.ts` has `id: 'login'` |
| `appIds` | The apps the script is written for, for example `{ 'android:com.example.app': '1.107.0', 'ios:com.example.app': '1.107.0' }`. Each entry is written `<platform>:<package or bundle id>` (for web, the name the app gives itself) and maps to the version name. On a different app, the whole script shows as "Not applicable". On a different version of the same app it still runs, with a warning |
| `publish`, `publishDate` | Who published this copy of the script, and when. `createDate` and `lastModify` say when it was created and last saved. BIST Editor fills these in, and the BIST box shows them under the script name, so a tester knows which copy is running |
| `data` | Values that the steps use, written `{{data.<key>}}` in a step: a customer name, a product, an amount. See section 3 |
| `settings` | Choices the tester is asked in a popup before a run started from the BIST box, such as which account or which language. See section 3 |
| `pre`, `after` | **Units** (usually a login case) that run **once**: `pre` before all the tests, `after` after them. `after` always runs. If a `pre` unit fails, the tests do not run: they are reported as "Blocked" instead of each being counted as failed |
| `units` | The tests themselves, arranged as a tree made of the three kinds of node below |

| Node | Use it for |
|---|---|
| <a id="test"></a>**`BistCase`** | One test: a list of `steps`, with its own `pre` / `after`. For example, "log in with a wrong password and see the error" |
| <a id="suite"></a>**`BistSuite`** | A group of tests that do not depend on each other: if one fails, the others still run. Its `pre` and `after` steps run before and after **each** child (for example, to open the login screen every time) |
| <a id="sequence"></a>**`BistSequence`** | Tests that depend on each other and must run in order, for example sign in, then add an order, then delete it. After one fails, the rest are skipped. Its children share `{{now}}` and variables; running one child on its own runs the children before it first. Its `pre` / `after` run only once |

Every node (`BistUnit` is the common base of the three above) supports these properties:

| Property | Meaning |
|---|---|
| `name` | The name shown on screen. |
| `id` | A unique identifier, using only the characters `[A-Za-z0-9._-]`. It is what `runTest` and `BIST_RUN_IDS` refer to. |
| `data` | Values that steps read as `{{data.key}}`. Values are merged from the script down to the suite and the case, and the nearest one wins. Never put secrets here; use `tc()` instead. |
| `manual` | The reason this test cannot be automated. The result shows "Needs a tester" and is not counted as a failure. |
| `writes` | Marks a test that creates or changes data. Such tests are refused on production servers. |
| `locale` | The language the steps are written for, such as `vi` or `en-US`. Before the first step (even before a suite's `pre`), the app is switched to this language with `BistProvider.switchLocale`, and it is switched back once the node finishes. Child nodes inherit it. If the app has no `switchLocale` but is already in that language, the node runs normally; if it is in another language, the node fails before its first step and no step runs. |
| `tags` | A list of labels, for example the ids of the cases it covers in a case store (`DN-001`) or a group such as `smoke`. Child nodes inherit their parent's tags. `--dart-define=BIST_RUN_TAGS=smoke` runs every test that has one of the given tags. Tags are written to `junit.xml`. A tag must not contain spaces or commas. |
| `export: false` | Only in a `.bist` file, also for a whole script: the node stays in the file but is left out of the app's JSON, with everything inside it. Use it for a test that is not ready yet. |

Nodes no longer have a version range: `minVersion` / `maxVersion` were removed after schema 4, and old files that still
have them load with a warning. When a test needs a condition, such as a particular server, account or language, check
that condition at the start (in `pre`) and fix it there (see section 6).

```ts
import { BistScript, BistCase, BistSetting, WidgetType, dataValue, expect, input, tap, tc, printJson } from 'flutter_bist';

const login = (user: string, pass: string) => [
  input(user, { id: 'login-user' }),
  input(pass, { id: 'login-pass' }),
  tap({ id: 'login-submit' }),
];

printJson(BistScript({
  id: 'login', name: 'Login', locale: 'en',
  appIds: { 'android:com.example.app': '1.2.0', 'ios:com.example.app': '1.2.0' },
  data: { greeting: 'Welcome' },
  settings: [BistSetting.choice('role', 'Sign in as', ['Admin', 'Staff'], 'Admin')],
  units: [
    BistCase({ name: 'Missing fields', steps: [...login('', ''), expect({ text: 'Please enter your username and password.' })] }),
    BistCase({ id: 'login.main', name: 'Sign in', steps: [...login(tc('Admin', 'userName'), tc('Admin', 'password')), expect({ text: dataValue('greeting'), timeout: 15000 })] }),
  ],
}));
```

In plain words, the steps say: type into the inputs that have these Keys, tap the button, then wait until the message
shows. `tc('Admin', 'password')` takes the password from the app's own test data, so it is never written in the script.
`dataValue('greeting')` means the same as `{{data.greeting}}`.

<a id="versions"></a>**Three versions, each with its own number:**

| Version | Where you see it | What it tells |
|---|---|---|
| `flutter_bist`, the library in the app | `pubspec.yaml`, title bar of the BIST box | what the app can run |
| BIST Editor | next to its name, top left | which build of the editor you use |
| BIST JSON format | `"bist": "1.0"` at the root of the JSON | how the file is written |

The format only changes when the file itself is written differently, so a new library or editor usually keeps it. An app
reads every `1.x`. When the file is of a newer `1.x`, it warns, and a field or command it does not know is an error, never
skipped silently. A file of another major version (`2.0`) is refused with "needs a newer flutter_bist". BIST Editor does the
same, and always writes `1.0`. A `.bist` file holds no format version: the editor adds it when it makes the JSON.

**Update the app before the scripts:** a `flutter_bist` from before `"bist"` only knows `"schema": 5` and refuses a JSON
file that BIST Editor now writes. Files with `"schema": 5` keep working in the new library, without a warning.

**Files in the old format** (the root was a `BistSuite`, schema 4) still load, but show an "old format" warning, and
their `minVersion` and `maxVersion` are ignored. Convert them once, in either of two ways:

- run `dart run flutter_bist:migrate assets/bist` in the app, or
- open the file in BIST Editor and save it.

If the old root suite had `pre` / `after` steps (which ran around each child), it becomes the single unit of the new
script, so its tests are numbered `1.x`. Ids do not change.

## 2. Finding widgets

Most steps start by finding a widget on the screen. Every command that looks for a widget accepts the properties
below, and the widget must match **all** of the properties you give.

| Property | Meaning |
|---|---|
| `text` | The visible text, an input's label or hint, a tooltip, or a Semantics label (including whatever `BistProvider.textsOf` returns). |
| `match` | How `text` and `value` are compared: `exact` (the default), `contains` or `regex`. When a check (`expect` / `notExpect`) gives only `route`, it says how the route is compared. When there is an `id` but no `text`, it says how the Key is compared, which helps with Keys that carry a data id: `id: "lab-job-", match: "contains"` or `id: "^lab-job-\\d+$", match: "regex"` (these do not scroll). |
| `id` | The `ValueKey` of the widget. Together with `text`, it finds a text anywhere inside the element that has this Key, or the joined label shown on that element's snapshot line (`id: "me-card", text: "Demo Review", match: "contains"`). |
| `type` | The kind of widget: `button`, `input`, `text`, `image`, `checkbox` (switches count too), `radio` or `dropdown`. |
| `icon` | The icon of a button that has no text. Use a Material icon name (`add`, `close`, `delete`, `edit`, `logout`, `menu`, `more_vert`, `search`, `send`, `settings`, …) or the file name of an image or SVG icon without its folder, its extension and the `ic_` prefix: `assets/icons/ic_save.svg` becomes `save`. SVG icons only work if the app's provider supports them through `BistProvider.iconOf`. |
| `route` | Only look inside the screen with this route. |
| `inside` | Only look inside the element with this `Key` (its whole subtree), or inside the closest block around this exact text: a `Card`, a `ListTile`, a list row, a dialog or bottom sheet, or a button that holds more than that text (a tappable card). A button outside that block, such as a list header, does not count. |

The runner waits up to `timeout` for the widget (5000 ms if you leave it out). When a step that uses `id` or an exact `text` cannot see its widget on screen, the runner scrolls the largest list that can still scroll. Steps that use `contains` or `regex`, or only a type or only an icon, do not scroll. If the widget is still not found, the list is scrolled back to where it was before the error is reported. The whole step, including waiting, scrolling and scrolling back, ends within about `timeout` plus 0.5 seconds, because a swipe only starts when it can finish in time. So for an element at the end of a long page (a `Key` that has not been built yet), give the step a longer `timeout`. If the keyboard covers the widget, the runner closes the keyboard. `type: button` also matches a disabled button, including an `InkWell` / `GestureDetector` without `onTap`.

Prefer finding by `id` (a `Key`) over `text`, because texts change with the language of the device or the app. A suite or case that has steps finding by `text` only (no `id`) and sets no `locale` gets a warning, not an error. The warning appears when the app loads the script, in MCP `check_scripts`, and from `bin/bist.mjs` or the editor, for example: `1 "Wrong code" step 2: finds by text but no locale is set – add id or locale`. When a text step fails while the app shows a different language from the script's `locale`, the error message says so. Ask the developer to add Keys to the buttons and inputs you test.

Not sure what a screen contains? Add a `snapshot()` step. It saves every element on the screen (its kind, text, Key and
state) to a text file in the result folder. An AI agent gets the same list from the MCP tool `snapshot`
([MCP](mcp.md)).

## 3. Data and run settings

**`data`** holds plain values that the steps share. Values are passed down the tree, from the script to the suite to the
case. When the same key is set at several levels, the one closest to the step wins (`{...parent, ...child}`).

- A step uses a value by writing `{{data.<key>}}`. In TypeScript and Dart you can write `dataValue('key')` instead.
- `{{data.user.name}}` reads a field inside an object.
- `data` is stored as plain text in the script file, so **never put passwords, codes or tokens in it**. Those come from
  the app with `tc('<group>', '<field>')`.

<a id="bistsetting"></a>**`settings`** are the choices a tester makes before a run. Each setting has an `id`, a `label`, a `default` value and
one of three types: `text`, `bool` (on / off) or `choice` (pick one of `options`):

```ts
settings: [
  BistSetting.choice('account', 'Account', ['test', 'review'], 'test'),
  BistSetting.toggle('slow', 'Wait for animations', false),
  BistSetting.text('customer', 'Customer name', 'BIST shop'),
]
```

In JSON a setting is `{ id, label, type: 'text' | 'bool' | 'choice', default, options (choice), hint }`; the builders
are `BistSetting.text(id, label, default)`, `BistSetting.toggle(id, label, default)` and
`BistSetting.choice(id, label, options, default)`.

Every run started from the BIST box first opens the run popup with these fields. That includes ▶ on a row, a tap on a
test, a long-press, and ▶ Run all. The run only starts when the tester taps **Run**. The values chosen are remembered
until the app closes.

The chosen value is put into `data` under the same key, and it wins over every other `data` value, so the steps read
it as `{{data.account}}`. When there is no popup, the defaults are used. Two cases:

- an AI agent passes `settings: {"account": "review"}` to the MCP `run` tool;
- a CI build uses `--dart-define=BIST_SETTINGS={"account":"review"}`.

**Pick the login case with a setting.** Before `runTest` looks for a node, it replaces `{{data.…}}` in the id with the
current value. So a single step can call whichever case the tester chose:

```ts
settings: [BistSetting.choice('account', 'Sign in as', ['test', 'review'], 'test')],
units: [
  BistSuite({ name: 'Login', units: [
    BistCase({ id: 'login.test', name: 'As test@', steps: [/* … */] }),
    BistCase({ id: 'login.review', name: 'As review@', steps: [/* … */] }),
  ] }),
  BistCase({ name: 'Orders', steps: [runTest('login.{{data.account}}'), /* … */] }),
]
```

If no node has the id that results from the replacement, the step fails and names that id, for example
`No test: "login.prod" (from "login.{{data.account}}")`. The TypeScript export (`bin/bist.mjs`) checks in advance
every id the placeholder can turn into: the options of a `choice` setting, `true` and `false` for a toggle, and the
values of that key in `data`. Other placeholders cannot be checked, and a warning says so.

The logs (`step.log`, the results and MCP) show each step with the real values filled in: `tap id "text-size-xlarge"`,
not `{{data.coChu}}`. Test data that comes from `tc()` is shown as `••••`.

## 4. Three ways to write a script

All three ways produce the same JSON (`"bist": "1.0"`), which the app loads.

### 4.1. BIST Editor (no installation)

A script file is a `<id>.bist` file written in **short Dart**: only calls of the BIST commands, text, numbers, lists and
comments. There are no variables, loops or `if`, so a tester can read it, and the editor checks every command, parameter
name and type as you type. The app itself still loads JSON: the editor and the command line turn `.bist` into `.json`.

```dart
// Login screen
main() => script('Login', id: 'login', locale: 'en',
  appIds: {'android:com.example.app': '1.0.0'},
  units: [
    test('Missing fields', id: 'login.empty', steps: [
      nav('/login'),
      input('', id: 'login-user'),
      tap('SIGN IN', type: WidgetType.button),
      expect('Please enter your username and password.'),
    ]),
  ],
);
```

- Commands take their main value first (`tap('SIGN IN')`, `wait(500)`, `nav('/login')`), then named options
  (`type:`, `id:`, `timeout:`…). Every command and option: [section 5](#5-commands).
- Units: `script(...)` is the root, `suite(...)`, `sequence(...)` and `test(...)` go in `units:`, `pre:` and `after:`.
  Settings: `BistSetting.choice(...)` / `BistSetting.toggle(...)`; data: `dataValue('user')`, test data: `tc('account', 'pass')`.
- Text: `'...'`, `"..."` or raw `r'^Order \d+$'` (no `$name` inside text). Comments: `//` and `/* */`.
- Steps used many times can become a one-line helper above `main`, then be called like a command:
  `login(user, pass) => [input(user, id: 'u'), input(pass, id: 'p'), tap(id: 'ok')];`.
- A file without `main()` holds only helpers: it is read and checked, but there is no script to export
  (`bin/bist.mjs` says `No main() – a library of helper functions, nothing to export`). Other files use it with
  `import` ([Several files](#44-a-script-made-of-several-files)).
- Layout, as in Dart: a comma after the last item of a list or of the parameters puts one item per line; without it
  **Format** (Ctrl+Alt+L, or `bin/bist.mjs --format <file or folder>`) keeps them on one line while they fit.

Download [`bin/editor.html`](../../bin/editor.html) and double-click it to open it in Chrome or Edge. There is nothing to
install, but it needs an internet connection, because the code editor part is loaded from a CDN (a public web server
for libraries).

**For testers without git or internet:** give them the zip file `bist-editor-<version>-<commit>.zip`. It contains:

- `bist-editor.html`, with the code editor built in (about 0.5 MB; it opens without internet);
- `HUONG-DAN.txt`, which explains how to use it;
- an example script (`demo.bist`).

To make the zip, run `npm run zip` in `tools/editor`, after `npm run build`. It needs the internet once, to fetch the
libraries. The zip is written to `tools/editor/out/`. Put it next to the app build you send the tester, so the editor
matches the flutter_bist version inside that app.

What you find in the editor:

- **Two panels.** On the left, the tree: the script and its tests (**Tests**), the files (**Folder**), or find and replace (**Search**). In the middle, the code: the whole `.bist` file when
  the script is selected, or only the code of the selected item (for a suite `suite('Login', id: 'login', pre: [...],
  units: [ ... ])`, for a test its `test(…)` call). That code is the item's own text in the file – comments, helper
  calls and line breaks kept – and editing it changes only that part of the file; the rest stays byte for byte. An item made by a helper (`login(…)` returning a `test(…)`) shows the helper call, read only: change it
  where the helper is defined. It completes commands, option names and values as you type (inside a suite: `test`,
  `suite`, `sequence`; inside a test: the steps), shows the command's parameters under the code, and underlines
  mistakes in red with the line and column. Name, id and every other option are in that code too: **Rename** in an item's ⋯ menu selects
  the name there.
- **A copy of one item.** **Export to a file…** in the ⋯ menu writes a suite or a test to a `.bist` file of its own, with
  the helper functions it uses – a backup before you delete it, or a piece for another script. **Import from a file…**
  puts such a file back (a function or an id that is already taken gets a new name).
- **Leaving an item out of the app.** Untick **Include in the app's JSON** in the ⋯ menu: the item gets `export: false`, its
  row says "not exported", and **Save JSON for the app…** and `bin/bist.mjs` leave it out. A suite takes everything inside
  it along. The item can still be edited and exported to a file of its own. A `runTest` that leads to it is a mistake, and
  a script with nothing left to export writes no JSON.
- **The script's own `pre` / `after` units** (which run once before or after all the units) are not in the tree. They
  are in the script's code (`pre: [test('Log in', steps: [...])]`). To add one, use **Add pre unit** or **Add after
  unit** in the script's ⋯ menu.
- **Old files.** A `.json` file, or an old `.bist` file that holds JSON (and an old file whose root is a `BistSuite`),
  opens too; it is shown as code and saved as code.
- **Saving and publishing.** **Save** writes the `.bist` code, with the line endings the file already had. **Save JSON
  for the app…** writes the `<id>.json` the app loads (pretty JSON, it fills `createDate` and `lastModify`).
  **Publish…** asks for your name, fills `publish` and `publishDate`, then saves.
- Questions and confirmations open in the page itself (no browser pop-ups), so they also work inside VS Code.
- **Several files.** **Open folder…** in the menu (or drop the folder on the page) opens a script together with the files
  it imports: [Several files](#44-a-script-made-of-several-files).
- **Search** (Ctrl/Cmd + Shift + F) finds text in every `.bist` file of the folder: names, ids, steps, comments. `Cc` matches
  case, `W` finds whole words, `.*` takes a regular expression. Click a result (or press Enter in the box for the next
  one) to open the test it is in. Type in **Replace** to see each change before it is made, then replace one result, one file
  or all of them (**Replace All**); `×` takes a result out, so **Replace All** leaves it as it is. With `.*`, `$1` in the
  new text is the first group found. The editor warns you when a change would leave a file that can't be read, such as a
  helper renamed in its own file but not where it is called. Undo takes the change back in all files; they are written with **Save**.
- Find and replace in the open code (Ctrl/Cmd + F), undo and redo.
- An optional AI assistant that writes or fixes steps for you. It can use Gemini, OpenRouter, Claude, ChatGPT, Ollama,
  any OpenAI-compatible server, or WebLLM running in the browser.
- **The menu** has **New project…**, **Open project…**, **Save**, **Save as…** and **Save JSON for the app…**. Put the
  JSON in the app's `assets/bist/` folder, or put it on a web server and give the URL to a tester.
- **View JSON for the app** shows the script's JSON. Copy it and paste it in the app under ⚙ Settings → Add
  ([Overview, Step 3](../../README.md#step-3-run-on-the-app)) to try a script without making a new build.

<img src="../images/bist_editor_suite.png" alt="BIST Editor with the suite Login selected: the middle shows only the code of that suite, suite('Login', id: 'login', pre: [nav('/login')], units: [ … ])" width="800">

<img src="../images/bist_editor_search.png" alt="BIST Editor in the Search view: Username is replaced with Email, each result shows the old and the new text, and the test of the chosen result is open with the word selected" width="800">

<img src="../images/bist_editor_errors.png" alt="BIST Editor: a test whose code has three mistakes underlined in red, the list of errors with their lines below, and the completion list for a command being typed" width="800">

**In VS Code.** `npm run vsix` in `tools/editor` packs the editor as a VS Code extension
(`tools/editor/out/bist-editor-vscode-<version>.vsix`; install it with **Extensions → ⋯ → Install from VSIX…**). A
`.bist` file then opens in BIST Editor (tree and code side by side, light or dark like VS Code); **Reopen Editor
With… → Text Editor** shows the plain text, coloured as Dart. A JSON script under a `bist/` folder opens in BIST Editor
with **Open With… → BIST Editor (JSON script)**. Edits go into the VS Code document, so undo, save and git work as usual.
The files a script imports are read from its folder; opening one of them opens its own tab. Renaming or moving a `.bist`
file or its folder in the Explorer corrects the `import` lines that lead to it.

<img src="../images/bist_vscode.png" alt="VS Code with demo.bist open in BIST Editor, dark theme: the tree, the code and side by side" width="800">

**Desktop app (Windows, macOS).** `tools/editor/desktop` is BIST Editor as an app of its own (Tauri 2; the same page,
no internet needed). One window per script (the files it imports open in the same window, and Save writes them too): **File → Open…**, **Open Folder…**, **Save**, **Save As…** and **Save JSON for the App…** use
the system's file dialogs and write straight to the file; the window title shows ● while there are unsaved changes, and
closing the window or quitting asks first. `.bist` files open in it with a double click, a second file opens in the
running app (a new window), the program with a file after it opens that file from the command line (Windows:
`"<install folder>\BIST Editor.exe" a.bist`; macOS: `open -a "BIST Editor" a.bist`), and files dropped on a window open
too. Light or dark follows the system.

- **Install.** The GitHub Actions workflow `desktop` builds the Windows installer (`BIST Editor_<version>_x64-setup.exe`,
  and a `.msi`) and the macOS disk image (`BIST Editor_<version>_universal.dmg`, Apple silicon and Intel); download
  them with `gh run download <run id> -R tatthangnt2/flutter_bist`. On a Mac: `npm run build` in `tools/editor`, then
  `npm ci && npx tauri build --bundles app,dmg` in `tools/editor/desktop` (Rust needed).
- **Not signed yet.** Windows shows SmartScreen "Windows protected your PC": click **More info → Run anyway**. macOS
  says the app can't be checked for malicious software: right-click the app → **Open** → **Open** the first time, or run
  `xattr -dr com.apple.quarantine "/Applications/BIST Editor.app"`.
- The app's version is the VS Code extension's (`tools/editor/vscode/package.json`).

<img src="../images/bist_desktop.png" alt="BIST Editor desktop app on macOS with demo.bist open and the suite Login selected" width="800">

The editor's source is `tools/editor/editor.html` and `tools/editor/bist.ts` (the `.bist` reader, the converters and the
command line). `bin/editor.html` is the built file, with the script library inside; running `npm run build` in
`tools/editor` writes it. `npm test` runs the tests of the reader and the command line.

### 4.2. Script files on your computer: `.bist`, TypeScript / JavaScript

Keep one `<id>.bist` (or `<id>.ts`) file per script in a folder of your project, then export them all at once:

```bash
node <flutter_bist>/bin/bist.mjs <scripts folder> <app>/assets/bist
```

`bin/bist.mjs` reads every file, checks it and writes `<id>.json` (pretty JSON). When a script is wrong, it stops and
shows the errors as `file:line:column: message`. It also prints warnings, for example a step that finds by text when no
`locale` is set. It never deletes the other files in the output folder.

To turn the JSON scripts you already have into `.bist` files:

```bash
node <flutter_bist>/bin/bist.mjs --to-bist <json file or folder> [output folder] [--force]
```

It checks that each `.bist` exports the same JSON again, and does not overwrite a `.bist` file without `--force`.

To lay out `.bist` files like `dart format` (the rule is in 4.1; comments and the exported JSON stay the same):

```bash
node <flutter_bist>/bin/bist.mjs --format <file or folder> [more files…]
```

`.ts` files need the typescript package once (`cd <flutter_bist>/tools/editor && npm install`). For them the command also
creates a `tsconfig.json` that points to `bin/bist.d.ts`, so VS Code can complete the commands as you type. Examples:
[`example/assets/bist/demo.bist`](../../example/assets/bist/demo.bist),
[`example/scripts/demo.ts`](../../example/scripts/demo.ts).

A larger example made of several files is [`example/bist/`](../../example/bist/editor.bist): BIST tests BIST Editor itself.
The app [`example/lib/bist_editor.dart`](../../example/lib/bist_editor.dart) shows the editor in a web page and puts an
invisible widget over each of its buttons, rows and fields, so a script can find them by id. In `tools/editor`:

- `npm run example` gets it ready; then run `flutter run -d chrome -t lib/bist_editor.dart` in `example`;
- `npm run test:ui` runs every test in a Chrome without a window and lists those that failed (`--only <ids>`: only some,
  `--shots <folder>`: a picture of each failed step). It needs Flutter, Chrome and the internet.

### 4.3. Dart in the app

`import 'package:flutter_bist/flutter_bist.dart';` gives you the same builders, with named parameters
(`tap(id: 'login-submit')`), plus `BistScript(...)` and `BistSetting.choice(...)`.

- In a test file, add `hide expect`, because the name clashes with `expect` from flutter_test.
- `script.printJson()` prints the JSON.
- `Bist.instance.add(script)` loads the script straight into the app. A plain `BistSuite` still works here: it becomes
  the root of a script.

### 4.4. A script made of several files

A long script is easier to keep as one file per feature. A `.bist` file uses another one with `import`:

```dart
// main.bist
import 'shared.bist';               // its helper functions: logIn(…)
import 'orders.bist' as orders;     // the same with a name in front: orders.openTab(…), and its script: orders.main()

main() => script('Whole app', id: 'main', units: [
  test('Log in', id: 'login', steps: [logIn('a')]),
  orders.main(),
]);
```

- `orders.main()` puts the script of `orders.bist` in the tree as a suite with the same name and id; `orders.bist` still
  works on its own. Its settings join those of the script; the same setting written differently in two files is an error.
- Paths start from the file's own folder: `'login/otp.bist'`, `'../shared.bist'`. Two helpers with one name, files that
  import each other in a circle and a missing file are errors, shown with the file, line and column.
- If `appIds` is set in the imported files, the script needs it too.
- `runTest('login')` looks in its own script first, then in the other loaded scripts. An id that is in two separate
  scripts gives a warning: the app runs the first one it loads.
- When a `pre` unit of an imported script fails, the tests after it are Skipped, not Blocked.

**In BIST Editor**, open the folder (**Open folder…**; VS Code and the desktop app read it by themselves). The tree
shows the whole script; parts written in another file are grey, with the file's name. Select one to change it here – the
change goes into its own file – or click **Open …** above the code to go there. Cmd / Ctrl + click on a helper, an
`import` or the id in `runTest('…')` goes to where it is written. In an item's ⋯ menu, **Move to its own file…** splits
it off and **Merge into the file that uses it** puts it back. **Save** writes every changed file. In Firefox and Safari,
which can't write to a folder, it downloads them.

**Folder**, above the tree, shows the files instead: how many tests each one has, which ones hold only functions, what is
not saved. Click a file or a test to open it; the ⋯ menu of a file or folder makes new files, renames, moves (dragging onto a
folder too) and deletes. The `import` lines that lead to a moved file are corrected, and so is a script's id when it is the
file name; before deleting, the editor says which files still use it. Nothing changes on the disk until **Save**, and Undo
takes it back; the desktop app puts deleted files in the system's trash. VS Code has its own Explorer for this.

<img src="../images/bist_editor_folder.png" alt="BIST Editor in the Folder view: the folder login with reset.bist (1 test) and shared.bist (functions), demo.bist with its tests, and the code of the test Missing fields" width="800">

On the command line:

```bash
node <flutter_bist>/bin/bist.mjs <scripts folder> <app>/assets/bist --entry main.bist   # one JSON: main.json
node <flutter_bist>/bin/bist.mjs <scripts folder> <app>/assets/bist                     # one JSON per file with main()
node <flutter_bist>/bin/bist.mjs --split main.bist login login.bist                     # item `login` → its own file
node <flutter_bist>/bin/bist.mjs --merge main.bist login.bist                           # and back
```

Load either the whole script or its parts in the app, not both: their tests have the same ids.

## 5. Commands

You can also build scripts in code. The builder functions have the same names as the commands. In TypeScript you import them with `import … from 'flutter_bist'` and pass the options in an object: `tap({ text: 'Send' })`. In Dart you import `package:flutter_bist/flutter_bist.dart` and pass named parameters: `tap(text: 'Send')`. In a `.bist` script file (short Dart, [section 4.1](#41-bist-editor-no-installation)) the main value comes first and the rest are named: `tap('Send', type: WidgetType.button)`.

In Dart, each command is a class that extends `BistAction`, named `<Command>BistAction` (`TapBistAction`, `InputBistAction`, …). The command name is simply that class's constructor: `final tap = TapBistAction.new;`, so writing `tap(...)` and writing `TapBistAction(...)` do exactly the same thing.

**Options every step accepts:**

| Option | Meaning |
|---|---|
| `timeout` | The longest time to wait, in milliseconds. |
| `note` | A note shown in Test results and in the logs. |
| `shot` | Take a screenshot even when the step passes. |
| `onError` | Actions to run when the step fails. If these actions pass, the step counts as passed. Only one level is allowed (no `onError` inside `onError`). `onError: []` means no actions. |

### 5.1. Tap, input

| Command | Meaning |
|---|---|
| <a id="tap"></a>`tap(find)` | Tap the widget. |
| <a id="taplong"></a>`tapLong(find)` | Press and hold the widget for 700 ms. |
| <a id="tapdouble"></a>`tapDouble(find)` | Double-tap the widget. |
| <a id="hover"></a>`hover(find)` | Move the mouse over the widget, on web and desktop. Use it for tooltips, menus that open on hover, and colours that change on hover. |
| <a id="input"></a>`input(value, find)` | Replace the text of an input field with `value` (`''` clears it). Here `text` can be the input's label or hint, or the text right above or before the input. If you give no finding property, the input that currently has focus is used. On a dropdown, it picks the item whose value is `value`. |
| <a id="inputdate"></a>`inputDate(value, find)` | Fill in a date field, as `dd/MM/yyyy` or a placeholder such as `{{date:+1}}`. Date widgets that are special to the app need `BistProvider.inputDate`; a plain text field simply gets the text typed in. |
| <a id="inputdaterange"></a>`inputDateRange(start, end, find)` | Fill in a start and an end date, in the same formats as `inputDate` and with the same rules. |
| <a id="pickfile"></a>`pickFile(url, {name})` | The next time the app opens a file or image picker, it returns this file. This needs support in the app's provider. |

### 5.2. Checks

| Command | Meaning |
|---|---|
| <a id="expect"></a>`expect(find, state)` | Wait until the widget is shown. If you give only `route`, it waits until that screen is open; with `match: contains` or `regex` it compares only part of the route, for example `/sounds/`. |
| <a id="notexpect"></a>`notExpect(find, state)` | Wait until the widget is gone. If you also give state conditions, it instead passes when the widget is there but does not meet them. |

**State conditions (`state`):**

| Condition | Meaning |
|---|---|
| `enabled: true` | The widget is enabled (`enabled: false`: it is disabled). |
| `value` | The current value of the input, compared using `match`. |
| `focused` | The widget has focus. |
| `obscured` | The content is hidden, as in a password field. |
| `maxLength` | The maximum length the input accepts. |
| `count` | How many matching widgets are on screen. |
| `checked` | Whether a checkbox, switch or radio is checked. |
| `selected` | Whether a tab, chip or list item is selected. |

### 5.3. Navigation, waiting

| Command | Meaning |
|---|---|
| <a id="back"></a>`back()` | Close the top dialog or screen. |
| <a id="swipe"></a>`swipe(direction, find?)` | Swipe in the given direction: `up` shows what is further down, `down` pulls the content down. If a widget is given, the swipe happens in the scrollable area that holds it; otherwise in the largest scrollable area. |
| <a id="wait"></a>`wait(ms)` | Wait for a fixed time. Use it only when there is nothing you could `expect` instead. |
| <a id="runtest"></a>`runTest(id)` | Run another node (for example a login test) inside the current one, up to 5 levels deep (for example test → open profile → login → logout). The id may contain `{{data.…}}`: `runTest('login.{{data.account}}')` runs the login case that matches the chosen run setting ([section 3](#3-data-and-run-settings)). The id is looked up in the running script first, then in the other loaded ones. |
| <a id="nav"></a>`nav(path)` | Open a route directly. If the app redirects the route (`/m/12` → `/sounds/12`), the step still passes as long as the app ends on a route different from the one before and it is not an error page; the log then says `redirected to …`. |
| <a id="server"></a>`server(name)` | Switch to another server (through the provider). |
| <a id="locale"></a>`locale(code)` | Switch the app language (`vi`, `en-US`) with `BistProvider.switchLocale` and wait for the screen to rebuild. Unlike the `locale` of a suite or case, it is not switched back afterwards. |
| <a id="toggle"></a>`toggle(id, on)` | Turn one of the app's test toggles on or off (`BistProvider.toggles`; testers can also switch them in BIST ⚙ Settings): `{"cmd":"toggle","id":"new-checkout","on":true}`. It is not turned back afterwards. An unknown id makes the step fail, and the error lists the available toggles. |

### 5.4. Loops, data, variables

| Command | Meaning |
|---|---|
| <a id="loop"></a>`loop(from, to, steps)` | Repeat the steps with `{{i}}` counting from `from` to `to`, at most 200 times. |
| <a id="loopwhile"></a>`loopWhile(condition, steps, {max})` | Repeat the steps as long as the condition, an `expect(...)` or `notExpect(...)`, holds. Without `max`, it stops after 20 rounds. |
| <a id="randint"></a>`randInt(name, min, max, {format})` | Make a random whole number and store it in `{{name}}`. |
| <a id="randtext"></a>`randText(name, minLength, maxLength, {chars, format})` | Make a random text and store it in `{{name}}`. |
| <a id="gettext"></a>`getText(name, find)` | Read the text of a widget or an input and store it in `{{name}}`. |
| <a id="getlog"></a>`getLog(name, tag, {path, level})` | Read a value from the newest app log and store it in `{{name}}`. |
| <a id="getenv"></a>`getEnv(name, key, {value})` | Read an environment value and store it in `{{name}}`. With `value`, the step fails (and runs `onError`) when the stored value is different, ignoring upper and lower case. For example, use it to log in only when the app is not already logged in as that user. |

For `randInt` and `randText`, `format` shapes the stored value, for example `format: 'Order {value}'`.

**Placeholders you can use in every text:**

| Placeholder | Meaning |
|---|---|
| `{{now}}` | The time the run started, as `HHmmss`. Use it to make a unique text, so you can later find the data this run created. |
| `{{date}}` | Today's date, as `dd/MM/yyyy`. |
| `{{date:+1}}` | Today plus 1 day. |
| `{{date:+days}}` | Today plus the number of days stored in the variable `days`. |
| `{{i}}` | The current loop counter. |
| <a id="env"></a>`{{env:key}}` | The environment value with the key `key`. |
| <a id="tc"></a>`{{tc:group.field}}` | Test data: the field `field` of the group `group`. |
| <a id="datavalue"></a>`{{data.key}}` | The value `key` from `data` (and from run settings); `{{data.user.name}}` reads a value inside an object. The builder is `dataValue('key')`. |
| `{{name}}` | The value of the variable `name`. |

Placeholders are replaced before the step runs, and the logs show the replaced values (`tap id "text-size-xlarge"`); values that come from `tc()` show as `••••`.

**Date formats:** add `|` and a format after a date placeholder: `{{date:+1|d}}` gives only the day of the month, and `{{date|dd-MM-yyyy}}` gives the date as `dd-MM-yyyy`. The supported format tokens are `yyyy`, `MM`, `M`, `dd` and `d`.

To use a different day on each run, combine a date with a variable: first `randInt('days', 30, 300)`, then `{{date:+days}}`. This keeps forms from receiving the same date every time.

**Security:** keys and paths that look secret (token, password, cookie, authorization, …) are refused.

### 5.5. Print, ask the tester, developer tools

| Command | Meaning |
|---|---|
| <a id="log"></a>`log(message)` | Write a message into the step log and the `BIST|` console line. |
| <a id="snapshot"></a>`snapshot()` | Save a list of every element on screen, in the same form as the file MCP `snapshot` writes (`button "Save" #save disabled`, with password values hidden), to `snapshot_<phase>_<step>.txt` in the test's result folder next to its screenshots, so the tester can attach it to a bug report. |
| <a id="toast"></a>`toast(message)` | Show a short message on screen. |
| <a id="confirm"></a>`confirm(message, {yes, no})` | Ask the tester to confirm. If the tester answers "no", the step fails. |
| <a id="ask"></a>`ask(name, message, {initial, hint})` | Ask the tester to type a value (for example an OTP code) and store it in `{{name}}`. |
| <a id="expectlog"></a>`expectLog(tag, {level, since})` | Wait for a new app log. By default "new" means since the previous step started; `since` changes that to `'case'` (since the test started), `'run'` (since the run started) or a step number (`3`: since step 3). Use `since` when an optional step, such as a dialog that may or may not appear, sits between the action and the check. |
| <a id="mockapi"></a>`mockApi(api, {status, body, delay, times, method, keep})` | Return a fake response for requests whose URL contains `api`. `body` can be JSON text, or a Map / List, which is sent as JSON. |
| <a id="offline"></a>`offline({on, keep})` | Turn offline mode on or off. While it is on, every request fails as if there were no network, and each blocked request is written as a log line `BIST offline GET /path` (level `warn`; a mocked request shows as `BIST mockApi 404 GET /path`). |
| <a id="resetapi"></a>`resetApi()` | Remove all mocks and offline mode, including the ones set with `keep`. Without `keep`, mocks and offline mode are removed automatically when the run ends; with `keep: true` they stay for the next runs (for example several MCP `run_steps` calls) until `resetApi` or `offline({on: false})`. MCP `app_info` lists them under `network`. |
| <a id="perf"></a>`perf('start')` … `perf('stop', {budgetMs, maxSlowPercent, maxP90Ms})` | Measure frame timing for the steps between the two commands; this works in a release build too. It reports the frame count, build and raster times at p50 / p90 / p99, slow frames, and the worst frame. The result goes into the step log and into `{{perf}}`. The step fails with "Too slow" when any limit is exceeded. Numbers measured on an emulator or a Debug build are only useful for comparing before and after a change. |

## 6. Good habits

How to build a script that testers can run again and again:

- **Build the tree along the main flow** of the app: open it, sign in, do the main job, check the result. Then add the
  side cases next to the step they start from.
- **Give the main login case an `id`** (`login.main`), so other tests can call it with `runTest('login.main')` instead
  of copying its steps. If every test needs a signed-in user, put this case in the script's `pre`.
- **Put the wrong-login and log-out cases at the end** of the script. They end the session, and every new login asks
  the server for a code again. Servers limit how many codes one account may ask for within a few minutes.
- **Start each test by checking its state** (in `pre`): the right account is signed in, the language is right, the
  server is right. Check first, and act only when something is wrong. For example, `expect` the account name with
  `onError: [runTest('login.main')]`.
- **Find widgets by Key** (`id`). When you must use texts, set `locale`.
- **Plain values go in `data`, secrets come from `tc()`.** Names, products and amounts go in `data`. Passwords, codes
  and tokens come from the app's test data.
- **Keep each test to 3 to 8 steps.** One test checks one thing and has a name a tester understands.
- Check the result with `expect` (a text, a route, or a state such as `enabled: false`), not with `wait`.
- Mark tests that create or change data with `writes: true`, so nobody runs them on production by mistake.
- Fill `appIds` with the version you wrote the script for, and publish it from BIST Editor. That way testers see which
  copy they are running.
- Before running a script on a new build, open the screen and tap ☑ **Check scripts** in the BIST box. It lists the
  steps whose element is no longer on that screen, and the scripts written for another app or another version.
