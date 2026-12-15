# Commands

*English* · [Tiếng Việt](vi/commands.md) &emsp;&emsp;&emsp;&emsp; [Overview](../README.md) &emsp; [Scripts](scripts.md) &emsp; **Commands** &emsp; [Install](install.md) &emsp; [MCP](mcp.md)  

Every command a script can use, with its options. How a script is built and how to write one: [Scripts](scripts.md).

Script JSON `schema: 5` (files with `schema: 4` – root `BistSuite` – still load, with an "old format" warning). Builders have the same names in TypeScript (`import … from 'flutter_bist'`, options in an object:
`tap({ text: 'Send' })`) and Dart (`package:flutter_bist/flutter_bist.dart`, named parameters: `tap(text: 'Send')`).
In Dart each command is a class extending `BistAction` (`<Command>BistAction`: `TapBistAction`, `InputBistAction`, …) and the
command name is its constructor: `final tap = TapBistAction.new;` – `tap(...)` and `TapBistAction(...)` are the same.

## Script tree

| Node | Meaning |
|---|---|
| `BistScript` | The root of every script file; `id` equals the file name. `appIds` (`{"android:vn.butta.app": "1.107.0"}`: `<platform>:<package>` → version name the script is written for; on another app the whole script is "Not applicable", on another version it runs with a warning), `publish` / `publishDate` / `createDate` / `lastModify` (who published it and when; shown in the BIST box), `data`, `settings` (below), `pre` / `after`: **units** run once before / after all `units` (`after` always runs; a failing `pre` unit marks the tests "Blocked"). |
| `BistSuite` | Children are independent: a failing child doesn't stop the others. `pre` / `after` (steps) run before / after **each** child. |
| `BistSequence` | Children run in order (they share `{{now}}` and variables); after a failure the rest is skipped. Running one child alone runs the children before it first. `pre` / `after` run once. |
| `BistCase` | One test: `steps`, plus its own `pre` / `after`. |

Every node (`BistUnit`, the base of the three): `name`, `id` (unique, `[A-Za-z0-9._-]`, for `runTest` and `BIST_RUN_IDS`), `data` (values for `{{data.key}}`, merged script → suite → case, the nearest wins; never secrets – use `tc()`),
`manual` (reason it can't be automated → "Needs a tester",
not a failure), `writes` (creates / changes data → refused on production servers), `locale` (language the steps are
written for, `vi` / `en-US`: the app is switched to it before the first step – before a suite's `pre` – and back after the
node, with `BistProvider.switchLocale`; children inherit it; an app already in that language runs without `switchLocale`,
otherwise the node fails before its first step), `tags` (ids of the cases it covers in a
case store, or groups such as `smoke`; inherited by the children; `--dart-define=BIST_RUN_TAGS=smoke` runs every test with one
of them; written to `junit.xml`). `minVersion` / `maxVersion` were removed in schema 5 (ignored, with a warning, in old
files): check conditions in `pre` instead.

Run settings (`BistSetting`, in the script's `settings`): `{ id, label, type: 'text' | 'bool' | 'choice', default,
options (choice), hint }` – builders `BistSetting.text(id, label, default)`, `BistSetting.toggle(id, label, default)`,
`BistSetting.choice(id, label, options, default)`. The BIST box asks them in the popup that opens before every run;
MCP `run` takes `settings: {"id": value}`, CI `--dart-define=BIST_SETTINGS={"id":value}`; otherwise the defaults. The values
go into `data` under the same key and win over it.

## Finding widgets

Every finding command accepts these properties; the widget must match **all** of them:

| Property | |
|---|---|
| `text` | Visible text, input label / hint, tooltip, Semantics label (plus what `BistProvider.textsOf` returns) |
| `match` | How `text` / `value` compare: `exact` (default), `contains`, `regex`; with only `route` (expect / notExpect): how the route compares; with `id` and no `text`: how the Key compares – for Keys that carry a data id: `id: "lab-job-", match: "contains"` or `id: "^lab-job-\\d+$", match: "regex"` (these do not scroll) |
| `id` | `ValueKey` of the widget. With `text`: a text anywhere inside the element with that Key, or the joined label its snapshot line shows (`id: "me-card", text: "Butta Review", match: "contains"`) |
| `type` | `button`, `input`, `text`, `image`, `checkbox` (also switches), `radio`, `dropdown` |
| `icon` | Icon of icon-only buttons: Material icon name (`add`, `close`, `delete`, `edit`, `logout`, `menu`, `more_vert`, `search`, `send`, `settings`, …) or image / SVG icon file name without folder, extension and `ic_` prefix (`assets/icons/ic_save.svg` → `save`; SVG needs the app's provider: `BistProvider.iconOf`) |
| `route` | Only inside the screen with this route |
| `inside` | Only inside the element with this `Key` (its whole subtree), or the closest block around this exact text: a `Card`, `ListTile`, list row, dialog / bottom sheet, or a button holding more than that text (a tappable card) – a button outside that block (a list header) does not count |

The runner waits up to `timeout` (default 5000 ms), scrolls the largest list that can scroll when a step with `id` or an
exact `text` isn't on screen (`contains` / `regex`, a type or an icon alone do not scroll), puts the list back where it was
when the widget is not found, and closes the keyboard when it covers the widget. The whole step – waiting, scrolling and
scrolling back – ends within about `timeout` (+0.5 s): a swipe starts only when it can end in time, so give an element at
the end of a long page (a `Key` not built yet) a longer `timeout`. `type: button` also matches a disabled button, including
an `InkWell` / `GestureDetector` without `onTap`.

Options of every step: `timeout` (ms), `note` (shown in Test results and the logs), `shot` (screenshot even when it passes), `onError`
(actions to run when the step fails – if they pass, the step counts as passed; one level only; `onError: []` = none).

Prefer `id` (a `Key`) to `text`: texts change with the device / app language. A suite or case with steps that find by
`text` only (no `id`) and no `locale` gets a warning (not an error) when the app loads it, in MCP `check_scripts` and from
`bin/bist.mjs` / the editor: `1 "Wrong code" step 2: finds by text but no locale is set – add id or locale`. A text step
that fails while the app shows another language than the script's `locale` says so in its error.

## Tap, input

| Command | |
|---|---|
| `tap(find)` / `tapLong(find)` / `tapDouble(find)` | Tap / long press (700 ms) / double tap |
| `hover(find)` | Move the mouse over the widget (web, desktop: tooltips, hover menus, hover colours) |
| `input(value, find)` | Replace the text of an input (`''` clears it). `text` = label / hint, or the text right above / before the input. No finding property → the focused input. Dropdowns: picks the item `value`. |
| `inputDate(value, find)` / `inputDateRange(start, end, find)` | Date fields (`dd/MM/yyyy`, or `{{date:+1}}`) – app-specific widgets need `BistProvider.inputDate`; a plain text field gets the text typed |
| `pickFile(url, {name})` | The next file / image picker returns this file (needs provider support) |

## Checks

| Command | |
|---|---|
| `expect(find, state)` | Waits until shown. Only `route` → waits until that screen is open (`match: contains` / `regex`: part of the route, e.g. `/sounds/`). |
| `notExpect(find, state)` | Waits until gone. With state conditions → the widget is there but doesn't meet them. |

State conditions: `enabled: true` (enabled) / `enabled: false` (disabled), input `value` (uses `match`), `focused`, `obscured`, `maxLength`, `count` (number of
matching widgets on screen), `checked` (checkbox / switch / radio), `selected` (tab / chip / list item).

## Navigation, waiting

| Command | |
|---|---|
| `back()` | Close the top dialog / screen |
| `swipe(direction, find?)` | `up` = see what's below, `down` = pull down; inside the scrollable of the found widget, else the largest |
| `wait(ms)` | Only when there is nothing to expect |
| `runTest(id)` | Run another node (e.g. login) inline, up to 5 levels deep (test → open profile → login → logout). The id may hold `{{data.…}}`: `runTest('login.{{data.account}}')` runs the login case of the chosen run setting ([Scripts, section 3](scripts.md#3-data-and-run-settings)) |
| `nav(path)` | Open a route directly. A route the app redirects (`/m/12` → `/sounds/12`) passes when the app ends on another route than before that is not an error page; the log says `redirected to …` |
| `server(name)` | Switch server (provider) |
| `locale(code)` | Switch the app language (`vi`, `en-US`) with `BistProvider.switchLocale` and wait for the rebuilt screen; not switched back by itself (a suite / case `locale` is) |
| `toggle(id, on)` | Turn a test toggle of the app on / off (`BistProvider.toggles`, also switched in BIST ⚙ Settings): `{"cmd":"toggle","id":"new-checkout","on":true}`; not turned back by itself. An unknown id fails and lists the toggles |

## Loops, data, variables

| Command | |
|---|---|
| `loop(from, to, steps)` | `{{i}}` = from..to (max 200 iterations) |
| `loopWhile(condition, steps, {max})` | While `expect(...)` / `notExpect(...)` holds (default max 20) |
| `randInt(name, min, max, {format})` / `randText(name, minLength, maxLength, {chars, format})` | Random value into `{{name}}`; `format: 'Order {value}'` |
| `getText(name, find)` | Text of a widget / input into `{{name}}` |
| `getLog(name, tag, {path, level})` | Value from the newest app log into `{{name}}` |
| `getEnv(name, key, {value})` | Environment value into `{{name}}`; with `value`: fails (→ `onError`) when different, case-insensitive – e.g. log in only when not already that user |

Placeholders in every string: `{{now}}` (run start `HHmmss`, unique text to find data the run created), `{{date}}`,
`{{date:+1}}` (`dd/MM/yyyy`; other formats with `|`: `{{date:+1|d}}` = day number, `{{date|dd-MM-yyyy}}`; tokens `yyyy MM M dd d`; offset from a variable: `randInt('days', 30, 300)` then `{{date:+days}}` – a different day each run, e.g. so forms do not repeat a date), `{{i}}`, `{{env:key}}`, `{{tc:group.field}}` (test data), `{{data.key}}` (`data` and run settings; `{{data.user.name}}` reads inside an object; builder `dataValue('key')`), `{{name}}` (variables). Secret-looking keys and
paths (token, password, cookie, authorization…) are refused. Placeholders are replaced before the step runs, and the
logs show the values (`tap id "text-size-xlarge"`); values of `tc()` show as `••••`.

## Print, ask the tester, developer tools

| Command | |
|---|---|
| `log(message)` | Into the step log and the `BIST|` console line |
| `snapshot()` | Save every element on screen (as MCP `snapshot` writes its file: `button "Save" #save disabled`, password values hidden) to `snapshot_<phase>_<step>.txt` in the test's result folder, next to its screenshots – for the tester to send with a bug report |
| `toast(message)` | Short message on screen |
| `confirm(message, {yes, no})` | Tester answers; "no" fails the step |
| `ask(name, message, {initial, hint})` | Tester types a value (e.g. an OTP) into `{{name}}` |
| `expectLog(tag, {level, since})` | Waits for a new app log: new since the previous step started, or `since`: `'case'` (the test started), `'run'` (the run started), a step number (`3`: since step 3) – when an optional step (a dialog that may show) sits between the action and the check |
| `mockApi(api, {status, body, delay, times, method, keep})` | Fake response for requests whose URL contains `api`; `body`: JSON text, or a Map / List (sent as JSON) |
| `offline({on, keep})` | Every request fails like no network; each blocked request is a log line `BIST offline GET /path` (level `warn`; a mocked one: `BIST mockApi 404 GET /path`) |
| `resetApi()` | Remove mocks and offline, kept ones too. Without `keep` they are removed when the run ends; `keep: true` keeps them for the next runs (several MCP `run_steps`) until `resetApi` / `offline({on: false})` – MCP `app_info` lists them under `network` |
| `perf('start')` … `perf('stop', {budgetMs, maxSlowPercent, maxP90Ms})` | Frame timing of the steps in between (also in a release build): count, build / raster p50 / p90 / p99, slow frames, worst. Into the step log and `{{perf}}`; fails "Too slow" past a limit |
