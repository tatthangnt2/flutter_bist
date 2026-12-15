# Writing scripts

*English* · [Tiếng Việt](vi/scripts.md) &emsp;&emsp;&emsp;&emsp; [Overview](../README.md) &emsp; **Scripts** &emsp; [Commands](commands.md) &emsp; [Install](install.md) &emsp; [MCP](mcp.md)  

A BIST script describes what a tester would do on the app – open a screen, type, tap, check what shows – as a list of
steps. It is data (JSON), not code: the app reads it and plays the steps on its own screens. This page explains how a
script is built and the three ways to write one. Every command and option: [Commands](commands.md).

## 1. How a script is built

One script file is one **`BistScript`**. It says which app it is for and holds the tests:

| Field | What it is |
|---|---|
| `name`, `id` | Shown to testers; `id` equals the file name (`login.ts` → `id: 'login'`) |
| `appIds` | The apps it is written for: `{ 'android:vn.butta.app': '1.107.0', 'ios:vn.butta.app': '1.107.0' }` – `<platform>:<package or bundle id>` (web: the name the app gives) → the version name. On another app the whole script is "Not applicable"; on another version it still runs, with a warning |
| `publish`, `publishDate` | Who published this copy and when; `createDate`, `lastModify`: when it was made / last saved. BIST Editor fills them; the BIST box shows them under the script so a tester knows which copy runs |
| `data` | Values the steps use as `{{data.<key>}}` (a customer name, a product, an amount) – see section 3 |
| `settings` | Choices asked in a popup before a run from the BIST box (which account, which language…) – see section 3 |
| `pre`, `after` | **Units** (usually a login case) run **once** before / after all the tests. `after` always runs. A failing `pre` unit stops the tests: they are reported "Blocked", not failed one by one |
| `units` | The tests, in a tree of the three nodes below |

| Node | Use it for |
|---|---|
| **`BistCase`** | One test: a list of `steps`, for example "log in with a wrong password and see the error" |
| **`BistSuite`** | A group of independent tests: a failing child does not stop the others. `pre` / `after` (steps) run before / after **each** child (e.g. open the login screen) |
| **`BistSequence`** | Tests that depend on each other and run in order (sign in → add an order → delete it): after a failure the rest is skipped |

Each node can have a `name` (shown to testers), an `id` (to run it by name, or call it with `runTest`), `data`, `locale`
(the language its texts are written in), `writes` (it changes data, so it is refused on a production server), `manual`
(a step a tester must do) and `tags`. There is no version range on a node any more: when a test needs a condition (a
server, an account, a language), check it at the start – in `pre` – and fix it there (section 5).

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

What the steps say: type into the inputs with these Keys, tap the button, then wait until the message shows.
`tc('Admin', 'password')` takes the password from the app's test data instead of writing it in the script;
`dataValue('greeting')` is `{{data.greeting}}`.

Files of the old format (the root was a `BistSuite`, schema 4) still load, with an "old format" warning; their
`minVersion` / `maxVersion` are ignored. Convert them once: `dart run flutter_bist:migrate assets/bist` in the app, or
open the file in BIST Editor and save. A root suite that had `pre` / `after` steps (run around each child) becomes the
one unit of the script, so its tests are numbered `1.x`; ids do not change.

## 2. Finding things on the screen

Most steps first find a widget. A widget must match **all** the properties you give:

- `id` – the widget's `Key` (`ValueKey('login-submit')`). The best choice: it does not change with the language or the
  wording. Ask the developer to add Keys to the buttons and inputs you test.
- `text` – what is written on it: visible text, an input's label or hint, a tooltip. Texts change with the app language,
  so a suite that finds by text should set `locale` (BIST switches the app to that language first, or warns you).
- `type` (`button`, `input`, `text`, `image`, `checkbox`, `radio`, `dropdown`), `icon` (`add`, `close`, `ic_save.svg` →
  `save`), `route` (only on that screen), `inside` (inside a card or row with that text or Key), `match` (`exact`,
  `contains`, `regex`).

BIST waits for the widget (up to `timeout`, 5 s by default), scrolls a list to reach it and closes the keyboard when it
covers it. Full table: [Commands – Finding widgets](commands.md#finding-widgets).

Not sure what a screen contains? Add a `snapshot()` step: it saves every element of the screen (kind, text, Key, state)
to a text file in the result folder. An AI agent gets the same list from the MCP tool `snapshot` ([MCP](mcp.md)).

## 3. Data and run settings

`data` holds plain values the steps share. It is merged from the script down: script → suite → case, and the nearest
one wins (`{...parent, ...child}`). A step uses a value as `{{data.<key>}}` (`dataValue('key')` in TypeScript and Dart);
`{{data.user.name}}` reads inside an object. `data` is plain text in the script file: **never put passwords, codes or
tokens in it** – those come from the app with `tc('<group>', '<field>')`.

`settings` are the choices a tester makes before a run. Each has an `id`, a `label`, a type – `text`, `bool` (on / off)
or `choice` (one of `options`) – and a `default`:

```ts
settings: [
  BistSetting.choice('account', 'Account', ['test', 'review'], 'test'),
  BistSetting.toggle('slow', 'Wait for animations', false),
  BistSetting.text('customer', 'Customer name', 'BIST shop'),
]
```

Every run started from the BIST box (▶ on a row, a tap on a test, a long-press, ▶ Run all) opens the run popup first,
with these fields; the run starts on **Run**. The values chosen are remembered until the app closes. The chosen value goes into `data` under the same key and wins
over every `data`, so the steps read `{{data.account}}`. Without the popup the defaults are used: an AI agent passes
`settings: {"account": "review"}` to the MCP `run` tool, CI builds with `--dart-define=BIST_SETTINGS={"account":"review"}`.

**Pick the login case by a setting.** `runTest` replaces `{{data.…}}` in the id before it looks for the node, so one
step calls the case the tester chose:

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

No node with the id after replacing → the step fails with that id (`No test: "login.prod" (from
"login.{{data.account}}")`). The TypeScript export (`bin/bist.mjs`) checks every id it can become: the options of a
`choice` setting, `true` / `false` of a toggle, the values of that key in `data`; other placeholders are not checked
(a warning says so).

The logs (`step.log`, results, MCP) show each step with its values: `tap id "text-size-xlarge"`, not
`{{data.coChu}}`. Test data from `tc()` shows as `••••`.

## 4. Three ways to write a script

All three produce the same JSON (`schema: 5`), which the app loads.

### 4.1. BIST Editor (no installation)

Open [`bin/editor.html`](../bin/editor.html) in Chrome or Edge: download the file and double-click it. Nothing to install,
but it needs the internet (the code editor part loads from a CDN).

**For testers (no git, no internet):** give them the zip `bist-editor-<version>-<commit>.zip`. It holds
`bist-editor.html` with the code editor and TypeScript inside (about 9 MB, opens offline), `HUONG-DAN.txt` (how to use
it) and an example script. Make it with `npm run zip` in `tools/editor` (after `npm run build`; it needs the internet
once to fetch the libraries) – the file is in `tools/editor/out/`. Put it next to the app build you send the tester,
so the editor matches the app's flutter_bist.

- Left: the tree – the script and its tests. Middle: the code of the selected node, with completion, signatures and error checks. Right: the properties of the selected node – for the script:
  name, id, apps (`platform:package = version`, one per line), published by / date, data and settings (JSON).
- The script's own `pre` / `after` units (run once before / after all the units) are in the script's code, not in the
  tree: `export default { pre: [BistCase({ name: 'Log in', steps: [...] })], after: [...] }`. **Add pre unit** /
  **Add after unit** in the script's ⋯ menu add one there.
- Opening an old file (root `BistSuite`) converts it to a script; **Save** writes the new format and fills
  `createDate` / `lastModify`; **Publish…** asks your name and fills `publish` / `publishDate`, then saves.
- Find / replace, find in project, undo / redo.
- An optional AI assistant (Gemini, OpenRouter, Claude, ChatGPT, Ollama, any OpenAI-compatible server, or WebLLM in the
  browser) that writes or fixes steps for you.
- The menu has **New project…**, **Open project…**, **Save** and **Save as…**; saving writes a `.bist` file (compact
  JSON). Put it in the app's `assets/bist/`, or put it on a web server and give the URL to a tester.
- **View JSON for the app** shows the JSON of the script: copy it and paste it in the app's ⚙ Settings → Add
  ([Overview, Step 3](../README.md#step-3-run-on-the-app)) to try a script without a new build.

The editor's source is `tools/editor/editor.html`; `bin/editor.html` is the built file with the script library inside
(`npm run build` in `tools/editor` writes it).

### 4.2. TypeScript / JavaScript files

Keep one `<id>.ts` file per script in a folder of your project, then export them all:

```bash
cd <flutter_bist>/tools/editor && npm install   # once, installs the typescript package
node <flutter_bist>/bin/bist.mjs <scripts folder> <app>/assets/bist
```

`bin/bist.mjs` type-checks every file, runs it and writes `<id>.json`; it stops with the errors when a script is wrong
and prints the warnings (e.g. a text step without `locale`). It also creates a `tsconfig.json` pointing at
`bin/bist.d.ts`, so VS Code completes the commands. Example: [`example/scripts/demo.ts`](../example/scripts/demo.ts).

### 4.3. Dart

`import 'package:flutter_bist/flutter_bist.dart';` has the same builders with named parameters
(`tap(id: 'login-submit')`) and `BistScript(...)`, `BistSetting.choice(...)`. In a test file add `hide expect` (it
clashes with flutter_test). `script.printJson()` prints the JSON; `Bist.instance.add(script)` loads it directly (a plain
`BistSuite` still works: it becomes the root of a script).

## 5. Good habits

How to build a script that testers can run again and again:

- **Build the tree along the main flow** of the app (open → sign in → do the main job → check), then add the side cases
  next to the step they start from.
- **Give the main login case an `id`** (`login.main`) so the other tests call it with `runTest('login.main')` instead of
  copying its steps. Put it in the script's `pre` when every test needs a signed-in user.
- **Put the wrong-login and log-out cases at the end** of the script: they lose the session, and every new login asks the
  server for a code again (servers limit how many codes an account may ask for in a few minutes).
- **Start each test by checking its state** (in `pre`): the right account signed in, the right language, the right
  server. Check first and act only when it is wrong – e.g. `expect` the account name with `onError: [runTest('login.main')]`.
- **Find by Key** (`id`); when you must use texts, set `locale`.
- **Plain values in `data`, secrets with `tc()`**: names, products and amounts go in `data`; passwords, codes and tokens
  come from the app's test data.
- **3 to 8 steps per test**: one test checks one thing and has a name a tester understands.
- Check the result with `expect` (a text, a route, a state such as `enabled: false`), not with `wait`.
- Mark tests that create or change data with `writes: true`, so nobody runs them on production by mistake.
- Fill `appIds` with the version you wrote the script for, and publish it from BIST Editor: testers see which copy they run.
- Before running a script on a new build, open the screen and tap ☑ **Check scripts** in the BIST box: it lists the
  steps whose element is not on that screen any more, and the scripts written for another app or version.
