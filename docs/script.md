# Writing scripts

English · [Tiếng Việt](vi/script.md) · [Overview](../README.md) · **Scripts** · [Commands](commands.md) ·
[Install](install.md) · [MCP](mcp.md)

A BIST script describes what a tester would do on the app – open a screen, type, tap, check what shows – as a list of
steps. It is data (JSON), not code: the app reads it and plays the steps on its own screens. This page explains how a
script is built and the three ways to write one. Every command and option: [Commands](commands.md).

## 1. How a script is built

A script is a tree with three kinds of nodes:

| Node | Use it for |
|---|---|
| **`BistCase`** | One test: a list of `steps`, for example "log in with a wrong password and see the error" |
| **`BistSuite`** | A group of independent tests: a failing child does not stop the others. `pre` / `after` run before / after **each** child (e.g. open the login screen) |
| **`BistSequence`** | Tests that depend on each other and run in order (sign in → add an order → delete it): after a failure the rest is skipped |

A script file is one root suite whose `id` equals the file name (`login.ts` → `id: 'login'`). Each node can have a
`name` (shown to testers), an `id` (to run it by name), `locale` (the language its texts are written in), `writes`
(it changes data, so it is refused on a production server), `manual` (a step a tester must do) and `tags`.

```ts
import { BistSuite, BistCase, WidgetType, expect, input, tap, tc, printJson } from 'flutter_bist';

const login = (user: string, pass: string) => [
  input(user, { id: 'login-user' }),
  input(pass, { id: 'login-pass' }),
  tap({ id: 'login-submit' }),
];

printJson(BistSuite({ id: 'login', name: 'Login', locale: 'en', units: [
  BistCase({ name: 'Missing fields', steps: [...login('', ''), expect({ text: 'Please enter your username and password.' })] }),
  BistCase({ id: 'login.admin', name: 'Admin', steps: [...login(tc('Admin', 'userName'), tc('Admin', 'password')), expect({ route: '/home', timeout: 15000 })] }),
] }));
```

What the steps say: type into the inputs with these Keys, tap the button, then wait until the message (or the `/home`
screen) shows. `tc('Admin', 'password')` takes the password from the app's test data instead of writing it in the
script.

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

## 3. Three ways to write a script

All three produce the same JSON (`schema: 4`), which the app loads.

### 3.1. BIST Editor (no installation)

Open [`bin/editor.html`](../bin/editor.html) in Chrome or Edge: download the file and double-click it. Nothing to install,
but it needs the internet (the code editor part loads from a CDN).

- Left: the tree of suites and tests. Middle: the steps, with completion, signatures and error checks. Right: the
  properties of the selected node.
- Find / replace, find in project, undo / redo.
- An optional AI assistant (Gemini, OpenRouter, Claude, ChatGPT, Ollama, any OpenAI-compatible server, or WebLLM in the
  browser) that writes or fixes steps for you.
- The menu has **New project…**, **Open project…**, **Save** and **Save as…**; saving writes a `.bist` file (compact
  JSON). Put it in the app's `assets/bist/`, or put it on a web server and give the URL to a tester.
- **View JSON for the app** shows the JSON of the script: copy it and paste it in the app's ⚙ Settings → Add
  ([Overview, Step 3](../README.md#step-3-run-on-the-app)) to try a script without a new build.

The editor's source is `tools/editor/editor.html`; `bin/editor.html` is the built file with the script library inside
(`npm run build` in `tools/editor` writes it).

### 3.2. TypeScript / JavaScript files

Keep one `<id>.ts` file per script in a folder of your project, then export them all:

```bash
cd <flutter_bist>/tools/editor && npm install   # once, installs the typescript package
node <flutter_bist>/bin/bist.mjs <scripts folder> <app>/assets/bist
```

`bin/bist.mjs` type-checks every file, runs it and writes `<id>.json`; it stops with the errors when a script is wrong
and prints the warnings (e.g. a text step without `locale`). It also creates a `tsconfig.json` pointing at
`bin/bist.d.ts`, so VS Code completes the commands. Example: [`example/scripts/demo.ts`](../example/scripts/demo.ts).

### 3.3. Dart

`import 'package:flutter_bist/flutter_bist.dart';` has the same builders with named parameters
(`tap(id: 'login-submit')`). In a test file add `hide expect` (it clashes with flutter_test). `script.printJson()`
prints the JSON; `Bist.instance.add(script)` loads it directly.

## 4. Good habits

- One test checks one thing; give it a name a tester understands.
- Prefer `id` to `text`; when you must use texts, set `locale` on the suite.
- Check the result with `expect` (a text, a route, a state such as `enabled: false`), not with `wait`.
- Keep passwords and accounts out of scripts: `{{tc:group.field}}` reads them from the app's test data.
- Mark tests that create or change data with `writes: true`, so nobody runs them on production by mistake.
- Before running a script on a new build, open the screen and tap ☑ **Check scripts** in the BIST box: it lists the
  steps whose element is not on that screen any more.
