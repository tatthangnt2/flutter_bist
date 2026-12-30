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
| `publish`, `publishDate` | Who published this copy of the script, and when. `createDate` and `lastModify` say when it was created and last saved. BIST Editor fills these in, and the script's Run dialog in the BIST box shows them, so a tester knows which copy is running |
| `data` | Values that the steps use, written `{{data.<key>}}` in a step: a customer name, a product, an amount. See section 3 |
| `settings` (`.bist`: `setting`) | Choices the tester is asked in a popup before a run started from the BIST box, such as which account or which language. See section 3 |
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
| `tags` | A list of labels, for example the ids of the cases it covers in a case store (`DN-001`) or a group such as `smoke`. Child nodes inherit their parent's tags. `--dart-define=BIST_RUN_TAGS=smoke` runs every test that has one of the given tags. The tag `main` (or `chinh`) on the node itself marks a [main scenario](#run-modes); its children do not inherit that meaning. Tags are written to `junit.xml`. A tag must not contain spaces or commas. |
| `needs` | Ids of tests or groups that must have **passed earlier in the same run**, for example `needs: ['order.send']`. If one of them did not pass, this test does not run and shows "Blocked: needs …", so one real failure is not counted many times. Running the test on its own runs what it needs first. The id must belong to a unit placed before this one in the same script. See [One flow, several accounts](#main-flow). |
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
    BistCase({ name: 'Missing fields', steps: [...login('', ''), expect({ label: 'Please enter your username and password.' })] }),
    BistCase({ id: 'login.main', name: 'Sign in', steps: [...login(tc('Admin', 'userName'), tc('Admin', 'password')), expect({ label: dataValue('greeting'), timeout: 15000 })] }),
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
| BIST JSON format | `"bist": "1.0"` (or `"1.1"`) at the root of the JSON | how the file is written |

The format only changes when the file itself is written differently, so a new library or editor usually keeps it. An app
reads every `1.x`. When the file is of a newer `1.x`, it warns, and a field or command it does not know is an error, never
skipped silently. A file of another major version (`2.0`) is refused with "needs a newer flutter_bist". BIST Editor does the
same. It writes `1.0`, or `1.1` when the script uses something that came with `1.1` (`needs`, the look conditions of `expect`, `if`, comparisons): an
app that does not know them refuses that script instead of running it without the check. A `.bist` file holds no format version: the editor adds it when it makes the JSON.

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
| `label` | The visible text, an input's label or hint, a tooltip, or a Semantics label (including whatever `BistProvider.textsOf` returns). |
| `match` | How `label` and `value` are compared: `exact` (the default), `contains` or `regex`. When a check (`expect` / `notExpect`) gives only `route`, it says how the route is compared. When there is an `id` but no `label`, it says how the Key is compared, which helps with Keys that carry a data id: `id: "lab-job-", match: "contains"` or `id: "^lab-job-\\d+$", match: "regex"` (these do not scroll). |
| `id` | The `ValueKey` of the widget. Together with `label`, it finds a text anywhere inside the element that has this Key, or the joined label shown on that element's snapshot line (`id: "me-card", label: "Demo Review", match: "contains"`). |
| `type` | The kind of widget: `button`, `input`, `text`, `image`, `checkbox` (switches count too), `radio` or `dropdown`. |
| `icon` | The icon of a button that has no text. Use a Material icon name (`add`, `close`, `delete`, `edit`, `logout`, `menu`, `more_vert`, `search`, `send`, `settings`, …) or the file name of an image or SVG icon without its folder, its extension and the `ic_` or `icon_` prefix: `assets/icons/ic_save.svg` becomes `save`. SVG icons only work if the app's provider supports them through `BistProvider.iconOf`. |
| `route` | Only look inside the screen with this route. |
| `inside` | Only look inside the element with this `Key` (its whole subtree), or inside the closest block around this exact text: a `Card`, a `ListTile`, a list row, a dialog or bottom sheet, or a button that holds more than that text (a tappable card). A button outside that block, such as a list header, does not count. |

The runner waits up to `timeout` for the widget (5000 ms if you leave it out). When a step that uses `id` or an exact `label` cannot see its widget on screen, the runner scrolls the largest list that can still scroll. Steps that use `contains` or `regex`, or only a type or only an icon, do not scroll. If the widget is still not found, the list is scrolled back to where it was before the error is reported. The whole step, including waiting, scrolling and scrolling back, ends within about `timeout` plus 0.5 seconds, because a swipe only starts when it can finish in time. So for an element at the end of a long page (a `Key` that has not been built yet), give the step a longer `timeout`. If the keyboard covers the widget, the runner closes the keyboard. `type: button` also matches a disabled button, including an `InkWell` / `GestureDetector` without `onTap`.

Prefer finding by `id` (a `Key`) over `label`, because texts change with the language of the device or the app; for a text, [`arb.<key>`](#arb) follows the language. A suite or case that has steps finding by `label` only (no `id`) and sets no `locale` gets a warning, not an error. The warning appears when the app loads the script, in MCP `check_scripts`, and from `bin/bist.mjs` or the editor, for example: `1 "Wrong code" step 2: finds by text but no locale is set – add id or locale`. When a text step fails while the app shows a different language from the script's `locale`, the error message says so. Ask the developer to add Keys to the buttons and inputs you test.

Not sure what a screen contains? Add a `snapshot()` step. It saves every element on the screen (its kind, text, Key and
state) to a text file in the result folder. An AI agent gets the same list from the MCP tool `snapshot`
([MCP](mcp.md)).

## 3. Data and run settings

<a id="data"></a>**`data`** holds plain values that the steps share. In a project it is one call in the file `data.bist`
([4.4](#44-a-script-made-of-several-files)):

```dart
data(
  customer: 'BIST shop',
  admin: {name: 'An', email: 'an@example.com'},
);
```

A step reads them with a dot: `input(data.customer, id: 'name')`, `expect(data.admin.name)`. Inside a text, write
`'Hello {{data.admin.name}}'`.

- In a script of one file it is written in `script(…)`: `data: {customer: 'BIST shop'}`; a suite or a test can have its own too.
  Values are passed down from the script to the suite to the case; when a name is set at several levels, the one closest to
  the step wins.
- <a id="names"></a>A name has only letters without accents, digits and `_`, and does not start with a digit: `customerName`,
  `customer_name`. It is declared in `data` or in `setting`, not in both. A name that is not declared is an error.
- `data` is stored as plain text in the script file, so **never put passwords, codes or tokens in it**. Those come from
  the app with `tc('<group>', '<field>')`.

<a id="setting"></a><a id="settings"></a><a id="bistsetting"></a>**`setting`** holds the choices a tester makes before a run. Each has a name, a label, a default value and one of
three types: `text`, `bool` (on / off) or `choice` (pick one of a list). In a project it is one call in the file `setting.bist`:

```dart
setting(
  account: choice('Account', ['test', 'review'], 'test'),
  slow: bool('Wait for animations', false),
  customer: text('Customer name', 'BIST shop'),
);
```

A step reads them like `data`: `tap(setting.account)`, `if (setting.slow) { … }`, `'account-{{setting.account}}'`. In a script of one
file it is written in `script(…)`: `setting: {account: choice(…)}`.

In JSON the script has a list `settings`, each one `{ id, label, type: 'text' | 'bool' | 'choice', default, options (choice), hint }`;
TypeScript and Dart write `BistSetting.text(id, label, default)`, `BistSetting.toggle(…)`,
`BistSetting.choice(id, label, options, default)` and read it with `dataValue('id')`.

Every run started from the BIST box first opens the run popup with these fields. That includes ▶ on a row, a tap on a
test, a long-press, and ▶ Run all. The run only starts when the tester taps **Run**. The values chosen are remembered
until the app closes.

The chosen value is what every `setting.account` reads; in the JSON it is in `data` under the same name, written `{{data.account}}`. When there is no popup, the defaults are used. Two cases:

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
comments. Steps can be put in `if`, `switch`, `while` and `for` blocks ([conditions](#conditions)). There are no variables or arithmetic, so a tester
can read it, and the editor checks every command, parameter name and type as you type. The app itself still loads JSON: the editor and the command line turn `.bist` into `.json`.

```dart
// Login screen
script('Login', id: 'login', locale: 'en',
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
  Values you declare: `data.user`, `setting.account`; values of the app: `env.user.name`, its texts: [`arb.close`](#arb); test data: `tc('account', 'pass')`.
- Text: `'...'`, `"..."` or raw `r'^Order \d+$'` (no `$name` inside text). Comments: `//` and `/* */`.
- Steps used many times can become a one-line helper at the top of the file, then be called like a command:
  `login(user, pass) => [input(user, id: 'u'), input(pass, id: 'p'), tap(id: 'ok')];`.
- A file has at most one item: `script(...)`, or in a project `suite(...)`, `sequence(...)` or `test(...)`. A file with only
  helpers is read and checked, but there is nothing to export. Other files use it with
  `import` ([Several files](#44-a-script-made-of-several-files)).
- Layout, as in Dart: a comma after the last item of a list or of the parameters puts one item per line; without it
  **Format** (Ctrl+Alt+L, or `bin/bist.mjs --format <file or folder>`) keeps them on one line while they fit.

Download [`bin/editor.html`](../../bin/editor.html) and double-click it to open it in Chrome or Edge. There is nothing to
install, but it needs an internet connection, because the code editor part is loaded from a CDN (a public web server
for libraries).

**For testers without git or internet:** give them the zip file `bist-editor-<version>-<commit>.zip`. It contains:

- `bist-editor.html`, with the code editor built in (about 0.5 MB; it opens without internet);
- `HUONG-DAN.txt`, which explains how to use it;
- an example project (`vi-du/demo`).

To make the zip, run `npm run zip` in `tools/editor`, after `npm run build`. It needs the internet once, to fetch the
libraries. The zip is written to `tools/editor/out/`. Put it next to the app build you send the tester, so the editor
matches the flutter_bist version inside that app.

What you find in the editor:

- **Two panels.** On the left, the tree: the script and its tests. The magnifying glass beside Undo and Redo opens find and replace above it. In the middle, the code: the whole `.bist` file when
  the script is selected, or only the code of the selected item (for a suite `suite('Login', id: 'login', pre: [...],
  units: [ ... ])`, for a test its `test(…)` call). That code is the item's own text in the file – comments, helper
  calls and line breaks kept – and editing it changes only that part of the file; the rest stays byte for byte. An item made by a helper (`login(…)` returning a `test(…)`) shows the helper call, read only: change it
  where the helper is defined. It completes commands, option names and values as you type (inside a suite: `test`,
  `suite`, `sequence`; inside a test: the steps), shows the command's parameters under the code, and underlines
  mistakes in red with the line and column. Name, id and every other option are in that code too: **Rename** in an item's ⋮ menu selects
  the name there.
- **A copy of one item.** **Export to a file…** in the ⋮ menu writes a suite or a test to a `.bist` file of its own, with
  the helper functions it uses – a backup before you delete it, or a piece for another script. **Import from a file…**
  puts such a file back (a function or an id that is already taken gets a new name).
- **Leaving an item out of the app.** Untick **Include in the app's JSON** in the ⋮ menu: the item gets `export: false`, its
  row says "not exported", and **Save JSON for the app…** and `bin/bist.mjs` leave it out. A suite takes everything inside
  it along. The item can still be edited and exported to a file of its own. A `runTest` that leads to it is a mistake, and
  a script with nothing left to export writes no JSON.
- **The script's own `pre` / `after` units** (which run once before or after all the units) are not in the tree. They
  are in the script's code (`pre: [test('Log in', steps: [...])]`). To add one, use **Add pre unit** or **Add after
  unit** in the script's ⋮ menu.
- **Old files.** A `.json` file, or an old `.bist` file that holds JSON (and an old file whose root is a `BistSuite`),
  opens too; it is shown as code and saved as code.
- **Saving and publishing.** **Save** writes the `.bist` code, with the line endings the file already had. **Save JSON
  for the app…** writes the `<id>.json` the app loads (pretty JSON, it fills `createDate` and `lastModify`).
  **Publish…** asks for your name, fills `publish` and `publishDate`, then saves.
- Questions and confirmations open in the page itself (no browser pop-ups), so they also work inside VS Code.
- **The path over the code** goes from the project to the open item (`Shop › Screens › Login`); click a step to go there.
- <a id="host"></a>**Inside another page.** A web site can show `bin/editor.html` with projects of its own: it defines
  `acquireVsCodeApi()` before the editor's script and exchanges messages with it, as the VS Code extension does. The message
  `{type: 'can', …}` tells what the page can do; without it the editor stays as it is in VS Code.

  | In `can` | In the editor | The page gets |
  |---|---|---|
  | `phone: true` | A narrow window shows the list and the code as two screens | |
  | `run: true` | **▶** on the project, Screens, Workflows, suites and tests | `{type: 'run', id, number, name, kind, file, tests}` |
  | `projectMenu: {project, script}` | Import and export of the whole project in the ⋮ menu of the project; `false` when there is nothing to export yet | `{type: 'import', from: 'zip' or 'folder'}`, `{type: 'export', what: 'project' or 'script'}` |
  | `saveState: true` | The dot of unsaved changes and the save error follow `{type: 'state', dirty, error}` from the page | |

  `{type: 'select', id, number, name}` from the page opens an item, for example a failed test in the results of a run.
- **Several files.** **Open folder…** in the menu (or drop the folder on the page) opens a script together with the files
  it imports: [Several files](#44-a-script-made-of-several-files).
- **Search** (the magnifying glass beside Undo and Redo, or Ctrl/Cmd + Shift + F; again or Esc closes it) finds text in every `.bist` file of the folder: names, ids, steps, comments. `Cc` matches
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

<img src="../images/bist_editor_search.png" alt="BIST Editor with the search open: Username is replaced with Email, each result shows the old and the new text, and the test of the chosen result is open with the word selected" width="800">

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
[`example/demo/`](../../example/demo/project.bist),
[`example/scripts/demo.ts`](../../example/scripts/demo.ts).

A larger example made of several files is [`example/bist/`](../../example/bist/project.bist): BIST tests BIST Editor itself.
The app [`example/lib/bist_editor.dart`](../../example/lib/bist_editor.dart) shows the editor in a web page and puts an
invisible widget over each of its buttons, rows and fields, so a script can find them by id. In `tools/editor`:

- `npm run example` gets it ready; then run `flutter run -d chrome -t lib/bist_editor.dart` in `example`;
- `npm run test:ui` runs every test in a Chrome without a window and lists those that failed (`--only <ids>`: only some,
  `--shots <folder>`: a picture of each failed step). It needs Flutter, Chrome and the internet.

### 4.3. Dart in the app

`import 'package:flutter_bist/flutter_bist.dart';` gives you the same commands, plus `BistScript(...)` and
`BistSetting.choice(...)`. Write scripts in `.bist` files; Dart is for code that builds or runs steps inside the app.

A Dart command takes the widget as a `BistFinder`, which has every option of [Finding widgets](#2-finding-widgets):

| `.bist` | Dart |
|---|---|
| `tap('SIGN IN', type: WidgetType.button)` | `tap(BistFinder(label: 'SIGN IN', type: WidgetType.button))` |
| `expect(id: 'title', timeout: 3000)` | `expect(BistFinder(id: 'title'), timeout: 3000)` |
| `getText('code', id: 'order-code')` | `getText('code', BistFinder(id: 'order-code'))` |
| `input('abc', id: 'user')` | `input('abc', finder: BistFinder(id: 'user'))` |

`input`, `inputDate`, `inputDateRange`, `swipe` and `touchMove` can work without a widget, so there it is the named option `finder:`.

- In a test file, add `hide expect`, because the name clashes with `expect` from flutter_test.
- `script.printJson()` prints the JSON.
- `Bist.instance.add(script)` loads the script straight into the app. A plain `BistSuite` still works here: it becomes
  the root of a script.

<a id="test-cases"></a>**Ready-made test cases.** `testcase` has one function for every case of the
[test case catalog](../testcase/README.md), named after its code; it returns the steps. `components` puts together the
cases of a kind of widget, so a page is one line for each widget:

```dart
script('Post', id: 'post', units: [
  components.text(id: 'post-title', label: 'Hello'),
  components.button(
    id: 'post-comment',
    shows: expect(id: 'comment-input'), // what the user sees once the action ran
    skip: {'ITA-0201': 'small on purpose, inside a dense toolbar'},
  ),
  test('Share: slide off the button', id: 'post.slide', steps: testcase.ITA_0301(id: 'post-share', shows: expect(id: 'share-sheet'))),
]);
```

**Two kinds of cases:**

- **BIST does it** (48 cases): the function takes the widget, does the steps and checks the result.
- **A tester does it** (the others): BIST cannot do the case by itself yet, or it depends on the app. BIST says what to do,
  leaves the app free for `seconds` (30), then asks whether the result is right. Once you can automate it in your app, give
  `steps` that do **and** check it: `testcase.ITA_0102(steps: [...])`. Don't leave the first form in an unattended run:
  nobody answers, so it fails; `Bist.instance.skipTester` skips it.

**Finding widgets:** `label`, `id`, `type`, `icon`, `route`, `inside`, `match`, like in a command. In `components.text`, a
`label` given with an `id` is what that widget must say. `shows`, `error`, `other`… take an `expect(…)` that only finds a widget
(and `timeout`); `submit`, `clear` and `close` take the step that does it: `submit: tap(id: 'send')`.

**Components:** `text`, `button`, `input`, `checkbox`, `toggle` (a switch), `radio`, `select`, `slider`, `icon`, `image`,
`scrollView`, `list`, `dialog`, `progress`, `keyboard`: the 15 [component checklists](../testcase/components/README.md).

- Each case is a test of its own, named after its code and tagged with it: `BIST_RUN_TAGS=ITA-0301` runs it on every widget.
- Only the cases BIST does are made. One that needs a value, such as a design colour or `maxLength`, is made only when you
  give the value; so a run that passes does not cover the whole checklist.
- `steps: {'ITA-0102': [...]}` adds your own steps for a case of the checklist. `tester: true` adds all the rest, for a full
  pass by hand.
- Buttons are really tapped, up to twice in a row. Set `writes: true` on a widget that changes data, and leave out buttons
  that delete, pay or send to other people.
- In a `.bist` file they are turned into ordinary steps when it is exported, so the JSON has no new command.
- In Dart, write `Bist.testcase` and `Bist.components`, with the same options. They need Flutter, so `dart run` can't print
  such a script: load it with `Bist.instance.add(post)`. TypeScript files don't have them.

### 4.4. A script made of several files

A project is a file `project.bist` with four folders and two files beside it, all required:

| Folder, file | Holds | In the tree |
|---|---|---|
| `project.bist` | `script('Name', id: 'project', …);`: name, `locale`, [`locales`, `sizes`](#locales), `appIds`, `pre`, `after` | The root |
| `api/` | Functions with `mockApi` | – |
| `components/` | Tests other tests call; shared components; functions many files share, in `common.bist` | Group `<project id>.components` |
| `screens/` | One file per screen | Group `<project id>.screens` |
| `workflows/` | One file per business flow | Group `<project id>.workflows` |
| `localizations/` | Only `.arb` files, one per language; not required ([Texts of the app](#arb)) | Its files |
| `data.bist` | `data(name: 'value');` | – |
| `setting.bist` | `setting(name: choice(…));` | – |

```dart
// project.bist
script('Demo app', id: 'project', locale: 'en', appIds: {'android:com.example.app': '1.0.0'});
```

```dart
// screens/login.bist
import '../components/common.bist'; // its functions: signIn(…)

suite('Login', id: 'login', units: [
  test('Sign in', id: 'login.ok', steps: [signIn(setting.staff), expect('Hello')]),
]);
```

- Each file of `components`, `screens` and `workflows` holds one `suite(…)`, `sequence(…)` or `test(…)`, and is in the tree
  by itself, in the group of its folder. A file with only functions is not. Without an `id`, the item takes the file name.
- Nothing else goes beside `project.bist`: other files and folders there are ignored when exporting, and importing one is
  an error. An empty folder holds a `.gitkeep`; `data.bist`, `setting.bist` can be empty.
- <a id="order"></a>**Order:** by file name. `order: ['workflows/sign_in', 'workflows/orders']` in `script(…)` puts these files first, in
  this order (paths without `.bist`); dragging in BIST Editor writes it.
- <a id="group"></a>**Groups in a group:** files of one folder with the same `group: 'Account'` are together in a suite **Account**, with
  the id `<project id>.account`, at the place of the first of them. Only the item that is the whole file can have it.
- `data:` of a suite or a test inside a file can be written in place; what the whole file or project needs goes in `data.bist`.
- Running the project runs Screens and Workflows. The group Components, and the groups in it, have no **▶** in the
  BIST box; `runTest`, `needs`, a run of one test, and MCP or `BIST_RUN_IDS` with their id work as for any other.
- `node bin/bist.mjs <folder> <out>` exports a folder with a `project.bist` as one `<project id>.json`, and stops when the
  project breaks one of these rules.
- **New project…** in BIST Editor makes all of this; a sample is in [examples/project](../examples/project), and
  [Lesson 2](../02_organizing_scripts.md) tells how to choose the group. For a quick test to run the main flow, mark that flow
  with `tags: ['main']` ([6.2](#run-modes)).

A file uses the functions of another one with `import`:

- `import 'common.bist';` takes them under their own names, `signIn(…)`; `import 'common.bist' as common;` puts a name in
  front, `common.signIn(…)`.
- Paths start from the file's own folder: `'login/otp.bist'`, `'../components/common.bist'`. Two functions with one name, files
  that import each other in a circle and a missing file are errors, shown with the file, line and column.
- `runTest('login')` needs no import. It looks in its own project first, then in the other loaded scripts. An id that is in two
  separate scripts gives a warning: the app runs the first one it loads.

**In BIST Editor**, open the folder (**Open folder…**; VS Code and the desktop app read it by themselves). The tree
shows the whole project. Its folders are always there, also the empty ones: select one and
click **⋮** to add to it, such as **New screen…** or **Import from a file…**. Select one to change it here – the
change goes into its own file – or click **Open …** above the code to go there. Cmd / Ctrl + click on a helper, an
`import` or the id in `runTest('…')` goes to where it is written. In an item's ⋮ menu, **Move to its own file…** splits
it off. **Save** writes every changed file. In Firefox and Safari, which can't write to a folder, it downloads them.

Files with only functions are in the tree too, marked "functions". The ⋮ menu of a folder makes new files; the one of a file, or of
an item that is a whole file, renames or moves it (**Rename / move the file…**) and deletes it. The `import` lines that lead to a moved file are corrected, and so is an item's id when it is the
file name; before deleting, the editor says which files still use it. Nothing changes on the disk until **Save**, and Undo
takes it back; the desktop app puts deleted files in the system's trash. VS Code has its own Explorer for this.

<img src="../images/bist_editor_folder.png" alt="BIST Editor with a project open: the tree of Demo app with Api, Components, Screens and Workflows, and the code of components/common.bist" width="800">

<a id="phone"></a>**On a phone**, BIST Editor in the browser shows the list and the code as two screens. Every row has a **⋮** menu; over
the keyboard are the keys the code needs, with **⚡** for suggestions. Changes are saved by themselves: into the file when the
browser can write to it, else in the browser, where **Reopen** on the first screen finds them. A black dot by the name means the
code is not saved yet, or has a mistake. **Share or download the project…** in the ⋮ menu at the top takes the files out.

On the command line:

```bash
node <flutter_bist>/bin/bist.mjs <project folder> <app>/assets/bist                                      # one JSON: <project id>.json
node <flutter_bist>/bin/bist.mjs --split <project folder>/project.bist login.wrong screens/login_wrong.bist   # item `login.wrong` → its own file
```

<a id="pack"></a>**With every build, give the testers the scripts that belong to it:**

```bash
node <flutter_bist>/bin/bist.mjs --pack <project folder> my_app-1.2.0-34.zip --build "1.2.0 (34) a1b2c3d"
```

- The zip holds only the files of the project, with the `.arb` files of the app in `localizations`. A script with an error stops
  it, and no zip is written. `--build` is written on the first line of `project.bist`.
- The tester unzips it, opens the folder in BIST Editor, corrects what is wrong and sends the folder back; on a phone, **Share or
  download the project…** makes the zip.
- The developer copies the corrected scripts into the project. Corrected texts go into the `.arb` files of the app, not into a
  `localizations` folder in the project: it would be read instead of them.
- Do not write passwords or keys in the scripts: read them with `env.<name>`. A step that types a password written in the script
  gives a warning. Keep the zip beside the build; do not upload it to a store.

A folder without `project.bist` can hold separate scripts, each a whole `script(…)` in one file: each gives a JSON of its own,
and `--entry <file>` exports only that one.

### 4.5. Several languages and screen sizes

One script checks every language and every screen size: the steps are the same, only what they stand on changes.

<a id="arb"></a>**Texts of the app: `arb.<key>`.** Instead of the words, write the key they have in the `.arb` files of the app:

```dart
tap(arb.close);                                     // "Close", "Đóng"…
expect(arb.added(name: 'Tea'));                     // "Added {name}"
expect('{{arb.total}}: 3', match: TextMatch.contains);
```

- A step reads the text in the language the app shows at that moment. Plurals and `select` of the `.arb` files work: `arb.items(count: 3)`.
  A text that is not translated is read as the app shows it, in the language of the template file, and there is a warning.
- **The `.arb` files of the project come first:** those in its folder `localizations`, one per language. Use it when the scripts
  are not beside the code of the app. Add them in BIST Editor: **Localizations** → **⋮** → **Add .arb files…**; a language that is
  there already is replaced only after you agree.
- **Without them, the `.arb` files of the app are read where they are.** They are found by the `l10n.yaml` of the nearest
  folder above the scripts that has a `l10n.yaml` or a `pubspec.yaml`. An app that keeps them somewhere else says where, in
  `project.bist`: `texts: '../assets/lang/app_{locale}.arb'` (from the folder of `project.bist`).
- A key the app does not have is an error when the script is exported. The JSON takes along only the texts it uses, so export
  again after the texts of the app change.
- `node <flutter_bist>/bin/bist.mjs --to-arb <file or project folder>` changes the words written in the steps to `arb.<key>` where
  one key says exactly that, and lists the others: several keys to choose from, or words that are data.
- BIST Editor shows what each key says next to it, in the language chosen with the globe button, suggests keys by their name
  **or by their words** (with or without accents), and finds them in **Search** by what the app shows. It reads the `.arb` files by
  itself when the folder of the app is open; when only the folder of the scripts is open, choose the folder of the app once with
  the globe button. The VS Code extension and the desktop app find it by themselves.

<a id="locales"></a><a id="sizes"></a>**What to run on**, in `project.bist`:

```dart
script(
  'Demo app',
  id: 'project',
  locale: 'en',
  locales: ['en', 'vi'],
  sizes: ['phone', 'tablet', 'desktop'],
);
```

| Property | Meaning |
|---|---|
| `locale` | The main language |
| `locales` | Every language to run in |
| `sizes` | The screens to run on: `phone` (390 × 844), `tablet` (820 × 1180), `desktop` (1280 × 800), or one of your own: `'fold=344x882'` |

| Run | Language | Size | Runs |
|---|---|---|---|
| 1 | The main one | The first of `sizes` | Everything |
| Next | The main one | Each other size | Screens |
| Next | Each other language | `phone` (if there is none: the first size) | Screens |

- Three languages and three sizes are five runs, not nine. A script that is not a project runs all of it each time. A quick test
  is the first run only.
- The BIST box asks which languages and sizes before a run. From the command line and MCP: [`BIST_RUN_LOCALES`,
  `BIST_RUN_SIZES`](install.md#6-run-from-the-command-line-or-an-agent), [`locales`, `sizes`](mcp.md#4-tools).
- **A test for some sizes only:** `test('Menu at the side', id: 'home.side', sizes: ['desktop'], steps: […])`; a suite too.
- **A step for some sizes only:** `if (env.size == 'phone') { tap(id: 'menu'); }`. `env.locale` is the language.
  Without `sizes`, `env.size` is the kind of screen the app is on.
- In every run but the first, each test also looks at the screen it ends on: text that is cut off, text still in the main language, an
  overflow. Those give **Needs review**, with a picture, because only a person can tell whether it is wrong.
- Steps that find by words written in the script fail in another language: use `arb.<key>` or `id`. There is a warning for each.

The app is laid out in the chosen size inside the window, smaller when there is no room, so all sizes can run on one device.
On a real phone the `phone` size is the phone itself. This needs `BistView.overlay` ([install](install.md)). The app sees the size through
`MediaQuery` and `LayoutBuilder`; code that reads `View.of(context).physicalSize` itself still sees the real screen.

## 5. Commands

You can also build scripts in code. The builder functions have the same names as the commands. In TypeScript you import them with `import … from 'flutter_bist'` and pass the options in an object: `tap({ label: 'Send' })`. In Dart you import `package:flutter_bist/flutter_bist.dart` and pass the widget as a `BistFinder`: `tap(BistFinder(label: 'Send'))` ([section 4.3](#43-dart-in-the-app)). In a `.bist` script file (short Dart, [section 4.1](#41-bist-editor-no-installation)) the main value comes first and the rest are named: `tap('Send', type: WidgetType.button)`.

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
| <a id="touchdown"></a>`touchDown(find)` | Put a finger on the widget and keep it there. The three `touch…` commands do by hand what `tap` does at once, to check what happens in between. |
| <a id="touchmove"></a>`touchMove(find)`, `touchMove(dx, dy)` | Move that finger. With a widget: off it, just outside. With `dx` / `dy`: by that many logical pixels (negative: left / up), for example `touchMove(dy: -120)` to scroll. |
| <a id="touchup"></a>`touchUp()` | Lift the finger. If a test ends with the finger still down, BIST takes it away without a tap. |
| <a id="input"></a>`input(value, find)` | Replace the text of an input field with `value` (`''` clears it). Here `label` can be the input's label or hint, or the text right above or before the input. If you give no finding property, the input that currently has focus is used. On a dropdown, it picks the item whose value is `value`. |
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

<a id="look"></a>**Look conditions**, also given to `expect` and `notExpect`, together with state conditions if you like:

| Condition | Meaning |
|---|---|
| `color: '#1D1D1F'` | The colour of the text or icon, `#RRGGBB` or `#AARRGGBB`. |
| `background` | The colour really seen behind it, or the fill of a button. |
| `contrast: 4.5` | The contrast between the two is at least this (WCAG: 4.5 for text, 3 for large text and icons). |
| `font` | The font family. `Be Vietnam Pro` also matches `BeVietnamPro_700`, the name `google_fonts` gives. |
| `fontSize`, `fontWeight` | The size as written in the app, before the phone's text size; the weight from 100 to 900. |
| `width`, `height` | The size on screen, in logical pixels, within 0.5. |
| `minWidth`, `minHeight` | At least this size, for example 48 for something to tap. |
| `minGap: 12, gapTo: 'pin'` | At least this far from the widget with id `pin`. If one is inside the other, it is the smallest padding. |
| `clipped: false` | No text in the widget is cut in the middle: by a box too low or too narrow, or by the edge of the screen. It compares boxes, so it does not see an accent or the foot of a letter painted outside its own line: add `shot: true` and look at the picture. |
| `ellipsis: false` | No text in the widget is shortened with "…". Use it where the user must be able to read all of it, for example an amount. |
| `keyboard: true` | The on-screen keyboard is open (`false`: closed). |
| `aboveKeyboard: true` | The keyboard is open and the whole widget is above it. |

```dart
script('settings', id: 'settings', data: {brand: '#8A3324'}, units: [
  test('Save looks as designed', steps: [
    expect(id: 'save', enabled: true, background: data.brand, contrast: 4.5, minHeight: 48),
    expect(id: 'save', minGap: 12, gapTo: 'change-pin'),
  ]),
]);
```

- **Take the expected values from the design, not from the app's code.** A value copied from the code only tells you that
  the code has changed: if the code forgot a space, the test expects no space. Put the colours and fonts of the design in
  `data`, so there is one place to change.
- When a check fails, the error gives the real value: `color #1D1D1F (expected #8A3324)`.
- A picture, a gradient or a shader has no single colour. BIST then says `can not be read` and `expect` fails; look at a
  screenshot for these.
- A widget with several texts is checked by its first one. Find the text itself to check another. `clipped` and `ellipsis`
  check all of them.
- With `keyboard` or `aboveKeyboard`, BIST looks at the page as it is. Other steps close the keyboard or scroll when the
  keyboard covers the widget, so a `tap` that passes does not tell that the user could see the button.
- A simulator that uses the computer's keyboard never opens the on-screen one. In the iOS Simulator, turn off
  **I/O > Keyboard > Connect Hardware Keyboard** first.

### 5.3. Navigation, waiting

| Command | Meaning |
|---|---|
| <a id="back"></a>`back()` | Close the top dialog or screen. |
| <a id="swipe"></a>`swipe(direction, find?)` | Swipe in the given direction: `up` shows what is further down, `down` pulls the content down. If a widget is given, the swipe happens in the scrollable area that holds it; otherwise in the largest scrollable area. |
| <a id="wait"></a>`wait(ms)` | Wait for a fixed time. Use it only when there is nothing you could `expect` instead. |
| <a id="tobackground"></a>`toBackground(ms)` | Send the app to the background for `ms` milliseconds, then bring it back, as when the user presses Home and returns. The app gets the same lifecycle states (`inactive`, `hidden`, `paused`, then `resumed`). The system does not really suspend the app: timers and connections keep running, so check those, and closing the app completely, on a device. |
| <a id="runtest"></a>`runTest(id)` | Run another node (for example a login test) inside the current one, up to 5 levels deep (for example test → open profile → login → logout). The id may contain `{{data.…}}`: `runTest('login.{{data.account}}')` runs the login case that matches the chosen run setting ([section 3](#3-data-and-run-settings)). The id is looked up in the running script first, then in the other loaded ones. |
| <a id="nav"></a>`nav(path)` | Open a route directly. If the app redirects the route (`/m/12` → `/sounds/12`), the step still passes as long as the app ends on a route different from the one before and it is not an error page; the log then says `redirected to …`. |
| <a id="server"></a>`server(name)` | Switch to another server (through the provider). |
| <a id="locale"></a>`locale(code)` | Switch the app language (`vi`, `en-US`) with `BistProvider.switchLocale` and wait for the screen to rebuild. Unlike the `locale` of a suite or case, it is not switched back afterwards, unless the test fails. |
| <a id="toggle"></a>`toggle(id, on)` | Turn one of the app's test toggles on or off (`BistProvider.toggles`; testers can also switch them in BIST ⚙ Settings): `{"cmd":"toggle","id":"new-checkout","on":true}`. It is not turned back afterwards. An unknown id makes the step fail, and the error lists the available toggles. |

### 5.4. Conditions, loops, data, variables

| Command | Meaning |
|---|---|
| <a id="if"></a>`if (condition) { … } else { … }` | Run the first steps when the condition holds, the ones after `else` when it does not. `else` can be left out: the step then passes without doing anything. In Dart and TypeScript: `ifThen(condition, steps)`. See [conditions](#conditions). |
| <a id="compare"></a>`compare(left, op, right)` | What `left == right` in a condition becomes in Dart, TypeScript and JSON: `compare(env('userName'), '==', '')`. On its own as a step, it fails when the comparison is not true. |
| <a id="and"></a>`and(conditions)` | What `a && b` becomes: every condition holds. |
| <a id="or"></a>`or(conditions)` | What `a \|\| b` becomes: at least one condition holds. |
| <a id="not"></a>`not(condition)` | What `!a` becomes: the condition does not hold. |
| <a id="loop"></a>`for (var i = 1; i <= 3; i++) { … }` | Repeat the steps with `{{i}}` counting from the first number to the last, at most 200 times. In Dart and TypeScript: `loop(from, to, steps)`. |
| <a id="loopwhile"></a>`while (condition, {max}) { … }` | Repeat the steps as long as the [condition](#conditions) holds. In Dart and TypeScript: `loopWhile(condition, steps)`. Without `max`, it stops after 20 rounds. |
| <a id="randint"></a>`randInt(name, min, max, {format})` | Make a random whole number and store it in `{{name}}`. |
| <a id="randtext"></a>`randText(name, minLength, maxLength, {chars, format})` | Make a random text and store it in `{{name}}`. |
| <a id="gettext"></a>`getText(name, find)` | Read the text of a widget or an input and store it in `{{name}}`. |
| <a id="getlog"></a>`getLog(name, tag, {path, level})` | Read a value from the newest app log and store it in `{{name}}`. |
| <a id="getenv"></a>`getEnv(name, key, {value})` | Read an environment value and store it in `{{name}}`. With `value`, the step fails (and runs `onError`) when the stored value is different, ignoring upper and lower case. For example, use it to log in only when the app is not already logged in as that user. |

<a id="conditions"></a>**Conditions and blocks in `.bist` files:**

```dart
if (env.userName != '' && (env.userRole == 'admin' || env.userRole == 'member')) {
  tap('Approve'),
} else {
  runTest('login'),
}

switch (setting.account) {
  case 'admin':
    expect('Approve'),
  case 'member':
    notExpect('Approve'),
  default:
    back(),
}

while (expect('Load more', timeout: 500), max: 5) {
  tap('Load more'),
}

for (var i = 1; i <= 3; i++) {
  input('Line {{i}}', id: 'note'),
}
```

- A condition is a comparison with `==`, `!=`, `>`, `>=`, `<` or `<=`, or a check of the screen: `expect(…)` or `notExpect(…)`.
  Give a check a short `timeout`, otherwise it waits 5 seconds before it says no.
- Each side of a comparison is a text, a number, `true` / `false`, or `data.…`, `setting.…`, `env.…`, `tc('…', '…')`. Write a
  value stored during the run as `'{{name}}'`.
- `==` and `!=` compare two texts exactly, upper and lower case included. When one side is a number (`3`, not `'3'`), they
  compare numbers. `>`, `>=`, `<`, `<=` always compare numbers, and the step fails if a side is not one.
- An `env.…` the app has no value for counts as an empty text, so `env.userName == ''` means "not signed in". Any other
  placeholder without a value makes the step fail: it is most likely a typing mistake.
- Join conditions with `&&` and `||`, and group them with `( )`. `&&` goes before `||`. Checking stops as soon as the result is
  known.
- A value that is `true` or `false` is a condition by itself, and `!` turns a condition around: `if (!env.isLogged) { … }`,
  `!expect('Sign in', timeout: 500)`, `!(a == b)`. An empty value, or an `env` the app does not have, is not true. Any other
  text, such as a name, makes the step fail: compare it instead, `env.userName != ''`.
- `switch` runs only the case that matches, so `break` is not needed. It is a short way to write `if … else if …`.
- `while` stops after 20 rounds, or `max`, and then fails. `for` counts up (`i++`) or down (`i--`), at most 200 times; its
  counter is always `i`, read as `'{{i}}'`. The JSON calls them `loopWhile` and `loop`; a `.bist` file has only the blocks.

For `randInt` and `randText`, `format` shapes the stored value, for example `format: 'Order {value}'`.

**Placeholders you can use in every text:**

| Placeholder | Meaning |
|---|---|
| `{{now}}` | The time the run started, as `HHmmss`. Use it to make a unique text, so you can later find the data this run created. |
| `{{date}}` | Today's date, as `dd/MM/yyyy`. |
| `{{date:+1}}` | Today plus 1 day. |
| `{{date:+days}}` | Today plus the number of days stored in the variable `days`. |
| `{{i}}` | The current loop counter. |
| <a id="env"></a>`{{env:key}}` | The environment value with the key `key`. When it is the whole value a `.bist` file writes `env.key`: `expect(env.user.name)`; TypeScript and Dart write `env('key')`. |
| <a id="tc"></a>`{{tc:group.field}}` | Test data: the field `field` of the group `group`. |
| <a id="datavalue"></a>`{{data.key}}` | The value `key` from `data` (and from run settings); `{{data.user.name}}` reads a value inside an object. A `.bist` file writes `data.key` when it is the whole value, and `{{setting.key}}` for a setting; TypeScript and Dart write `dataValue('key')`. |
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
| <a id="mockapi"></a>`mockApi(api, {status, body, delay, times, method, keep, enable})` | Return a fake response for requests whose URL contains `api`. `body` can be JSON text, or a Map / List, which is sent as JSON. `enable: false` (default `true`) fakes nothing: the requests go to the real API ([one switch for every test](../02_organizing_scripts.md#61-fake-api-answers-the-folder-api)). |
| <a id="offline"></a>`offline({on, keep})` | Turn offline mode on or off. While it is on, every request fails as if there were no network, and each blocked request is written as a log line `BIST offline GET /path` (level `warn`; a mocked request shows as `BIST mockApi 404 GET /path`). |
| <a id="resetapi"></a>`resetApi()` | Remove all mocks and offline mode, including the ones set with `keep`. Without `keep`, mocks and offline mode are removed automatically when the run ends; with `keep: true` they stay for the next runs (for example several MCP `run_steps` calls) until `resetApi` or `offline({on: false})`. MCP `app_info` lists them under `network`. |
| <a id="perf"></a>`perf('start')` … `perf('stop', {budgetMs, maxSlowPercent, maxP90Ms})` | Measure frame timing for the steps between the two commands; this works in a release build too. It reports the frame count, build and raster times at p50 / p90 / p99, slow frames, and the worst frame. The result goes into the step log and into `{{perf}}`. The step fails with "Too slow" when any limit is exceeded. Numbers measured on an emulator or a Debug build are only useful for comparing before and after a change. |

## 6. Good habits

How to build a script that testers can run again and again:

- **What is used again is a component.** Write signing in, opening a screen or cleaning up once in `components/` and call it as a step. Do
  not repeat it as a test of its own inside each group, such as "The right account is signed in".
- **No group with a single item.** With one item, take the `suite` or `sequence` away and write that item directly: a file with one
  test is `test(…)` itself. A `components.input(…)` is the exception, it must be inside a suite.
- **Build the tree along the main flow** of the app: open it, sign in, do the main job, check the result. Then add the
  side cases next to the step they start from.
- **Put the main flow first, from start to end**, when a job passes through several accounts. See
  [One flow, several accounts](#main-flow).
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
- Before running a script on a new build, open the screen, then tap **Check scripts** in the run popup. It lists the
  steps whose element is no longer on that screen, and the scripts written for another app or another version.

<a id="main-flow"></a>
### 6.1. One flow, several accounts

Many jobs pass from one person to the next: a member sends a request, a manager approves it, an accountant closes it.
Arrange such a script like this:

1. **The main flow first**, as a `BistSequence`: one request goes from the first step to the last, one test per step. After
   a few tests you know whether the whole flow works.
2. **Then the side cases, one group per account** (`BistSuite`): everything the member does, then everything the manager
   does. This way each account signs in once more, not once per side case. Each side case uses its own request, never the
   one of the main flow.
3. **Link the tests with `needs`** instead of putting everything in one long sequence. In one long sequence the first
   failure skips all the rest. With `needs`, only the tests that really depend on the failed one are blocked.
4. **Test the actions that must not be possible**, one per test: the member opens a sent request and has no **Approve** button.
5. **Check the state, not only the message.** After **Approve**, look at the status in the list, and look again with the
   account of the next person.

```ts
units: [
  BistSequence({ id: 'main_flow', name: 'Send, then approve', writes: true, units: [
    BistCase({ id: 'send', name: 'Member sends', pre: [runTest('login.member')], steps: [/* … */] }),
    BistCase({ id: 'approve', name: 'Manager approves', pre: [runTest('login.manager')], steps: [/* … */] }),
  ]}),
  BistSuite({ name: 'Member', pre: [runTest('login.member')], units: [
    BistCase({ id: 'send.second', name: 'Send a request to be rejected', writes: true, steps: [/* … */] }),
    BistCase({ name: 'A member can not approve', needs: ['send.second'], steps: [/* … */] }),
  ]}),
  BistSuite({ name: 'Manager', pre: [runTest('login.manager')], units: [
    BistCase({ name: 'Reject', needs: ['send.second'], writes: true, steps: [/* … */] }),
  ]}),
]
```

`login.member` and `login.manager` are two sign-in tests elsewhere in the scripts. They check who is signed in and sign
in only when it is someone else. If **Send a request to be rejected** fails, **Reject** is blocked instead of failing
for a reason that is not its own. Running only **Reject** sends that request first.

When signing in is very slow, put each step of the main flow at the start of the group of its account, instead of in a
sequence of its own. There are fewer sign-ins, but you only know that the main flow works near the end of the run.

Empty fields, limits and wrong formats do not belong in this script: check them in widget or unit tests, which are much
faster.

<a id="run-modes"></a>
### 6.2. Quick, Full and Deep test

The run dialog (**▶**) has three choices:

| Choice | What runs | When to use it |
|---|---|---|
| **Quick test** | Only the main scenarios, and what they need (`pre`, `needs`) | A new build: does the main flow still work? |
| **Full test** | Every test in the scripts | Before giving a build to testers or customers |
| **Deep test** | Full test, then tests BIST makes itself from the forms in your scripts | Looking for cases nobody wrote |

**Which tests are main scenarios.** A script, a suite and a sequence are points where the flow branches. From the script
down, a quick test takes only the main branch at each point:

- **One or more branches marked**: only those. They also run first and are listed first. The items of a sequence keep
  their order, because they depend on each other, and so does a test that has `needs`.
- **None marked, but something inside a branch is**: BIST goes into that branch.
- **Nothing marked at all**: the first branch, with a warning in the run dialog and in the result, because the first one
  may be "Cancel". A group with one branch gives no warning. Tests for a tester (`manual`) are passed over.

The other branches do not run, even when something inside them is marked: that mark counts when you run that group on its
own. A star shows what a quick test of the script runs. Mark one branch at each point, and a quick test is exactly the
main flow.

Mark one in the script with `tags: ['main']`, or tap **▶** on its row and tick **Main scenario**. A tick is remembered on
that device only and does not change the script.

In a sequence that is not marked, a quick test runs only the first item. When the whole flow is the main scenario, mark
the sequence itself:

```ts
BistSequence({ id: 'main_flow', name: 'Send, then approve', tags: ['main'], units: [/* … */] })
```

**What a deep test adds.** A form is one or more `input` steps followed by the `tap` that sends them, in a test that
passed. BIST fills the form again and changes one thing at a time:

- each field empty, only spaces, 1,000 characters, special characters; text, `0`, a negative number and 30 digits in a
  number field; an email without `@`;
- every field empty; the send button tapped twice;
- combinations of the checkboxes, radio buttons and optional fields, so that every pair of values is tried at least once.

Cases your scripts already have are left out. BIST does not know the rules of your business, so it judges only what it
can see:

| Result | When |
|---|---|
| Failed | The app logs an error, or stays loading for 10 seconds |
| **Needs review** | The app accepts an odd value, or shows nothing after sending. Read the note and decide |
| Passed | The app refuses the value with a message, or its button is disabled |
| Blocked | BIST could not get back to the form |

A deep test creates data, so it never runs on a production server. It does not look into forms that are inside `pre` or
`runTest`, and it can not see data saved twice on the server. At most 40 made tests run each time; the result says how
many were left out (`BIST_DEEP_MAX` changes the limit). When a made test finds a real bug, write it into your script.
