# Writing scripts

*English* · [Tiếng Việt](../vi/references/scripts.md) &emsp;&emsp;&emsp;&emsp; [Overview](../../README.md) &emsp; **Scripts** &emsp; [Commands](commands.md) &emsp; [Install](install.md) &emsp; [MCP](mcp.md)  

A BIST script describes, as a list of steps, what a tester would do in the app: open a screen, type, tap, and check
what shows. A script is data (JSON), not program code. The app reads it and plays the steps on its own screens, just
as a person would.

This page explains what a script is made of and the three ways to write one. For every command and option, see
[Commands](commands.md).

## 1. How a script is built

One script file holds one **`BistScript`**. It says which app the script is for and contains the tests. Its fields:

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
| **`BistCase`** | One test: a list of `steps`. For example, "log in with a wrong password and see the error" |
| **`BistSuite`** | A group of tests that do not depend on each other: if one fails, the others still run. Its `pre` and `after` steps run before and after **each** child test (for example, to open the login screen every time) |
| **`BistSequence`** | Tests that depend on each other and must run in order, for example sign in, then add an order, then delete it. After one fails, the rest are skipped |

Every node can also have:

- `name`: the name testers see;
- `id`: lets you run the node by name, or call it from another test with `runTest`;
- `data`: values for its steps;
- `locale`: the language its texts are written in;
- `writes`: marks that it changes data, so it is refused on a production server;
- `manual`: marks a step that a tester must do by hand;
- `tags`;
- `export: false` (only in a `.bist` file, also for a whole script): the node stays in the file but is left out of the
  app's JSON, with everything inside it. Use it for a test that is not ready yet.

Nodes no longer have a version range. When a test needs a condition, such as a particular server, account or
language, check that condition at the start (in `pre`) and fix it there (see section 5).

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

## 2. Finding things on the screen

Most steps start by finding a widget on the screen. The widget must match **all** the properties you give:

- `id`: the widget's `Key` (`ValueKey('login-submit')`). This is the best choice, because a Key does not change with
  the language or the wording. Ask the developer to add Keys to the buttons and inputs you test.
- `text`: what is written on the widget. This can be the visible text, an input's label or hint, or a tooltip. Texts
  change with the app language, so a suite that finds widgets by text should set `locale`. BIST then switches the app
  to that language first, or warns you.
- Other properties:
  - `type`: `button`, `input`, `text`, `image`, `checkbox`, `radio` or `dropdown`;
  - `icon`: the icon's name, such as `add` or `close`; an icon drawn from an image file goes by its short name
    (`ic_save.svg` becomes `save`);
  - `route`: only on that screen;
  - `inside`: inside a card or row that has that text or Key;
  - `match`: how text is compared, `exact`, `contains` or `regex`.

BIST waits for the widget to appear (up to `timeout`, 5 seconds by default). It scrolls a list to reach the widget, and
closes the keyboard when the keyboard covers it. The full table is in
[Commands – Finding widgets](commands.md#finding-widgets).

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

**`settings`** are the choices a tester makes before a run. Each setting has an `id`, a `label`, a `default` value and
one of three types: `text`, `bool` (on / off) or `choice` (pick one of `options`):

```ts
settings: [
  BistSetting.choice('account', 'Account', ['test', 'review'], 'test'),
  BistSetting.toggle('slow', 'Wait for animations', false),
  BistSetting.text('customer', 'Customer name', 'BIST shop'),
]
```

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
  (`type:`, `id:`, `timeout:`…). Every command and option: [Commands](commands.md).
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

## 5. Good habits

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
