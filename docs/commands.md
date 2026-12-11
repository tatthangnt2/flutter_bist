# Commands

English · [Tiếng Việt](vi/commands.vi.md)

Script JSON `schema: 4`. Builders have the same names in TypeScript (`import … from 'flutter_bist'`, options in an object:
`tap({ text: 'Send' })`) and Dart (`package:flutter_bist/flutter_bist.dart`, named parameters: `tap(text: 'Send')`).
In Dart each command is a class extending `BistAction` (`<Command>BistAction`: `TapBistAction`, `InputBistAction`, …) and the
command name is its constructor: `final tap = TapBistAction.new;` – `tap(...)` and `TapBistAction(...)` are the same.

## Script tree

| Node | Meaning |
|---|---|
| `BistSuite` | Children are independent: a failing child doesn't stop the others. `pre` / `after` run before / after **each** child. A script file is one root suite whose `id` equals the file name. |
| `BistSequence` | Children run in order (they share `{{now}}` and variables); after a failure the rest is skipped. Running one child alone runs the children before it first. `pre` / `after` run once. |
| `BistCase` | One test: `steps`, plus its own `pre` / `after`. |

Every node (`BistUnit`, the base of the three): `name`, `id` (unique, `[A-Za-z0-9._-]`, for `runTest` and `BIST_RUN_IDS`), `minVersion` / `maxVersion`
(`1.0.0+10`, outside the range → "Not for this version"), `manual` (reason it can't be automated → "Needs a tester",
not a failure), `writes` (creates / changes data → refused on production servers), `tags` (ids of the cases it covers in a
case store, or groups such as `smoke`; inherited by the children; `--dart-define=BIST_RUN_TAGS=smoke` runs every test with one
of them; written to `junit.xml`).

## Finding widgets

Every finding command accepts these properties; the widget must match **all** of them:

| Property | |
|---|---|
| `text` | Visible text, input label / hint, tooltip, Semantics label (plus what `BistProvider.textsOf` returns) |
| `match` | How `text` / `value` compare: `exact` (default), `contains`, `regex` |
| `id` | `ValueKey` of the widget (or an ancestor close to the text) |
| `type` | `button`, `input`, `text`, `image`, `checkbox` (also switches), `radio`, `dropdown` |
| `icon` | Icon of icon-only buttons: Material icon name (`add`, `close`, `delete`, `edit`, `logout`, `menu`, `more_vert`, `search`, `send`, `settings`, …) or image / SVG icon file name without folder, extension and `ic_` prefix (`assets/icons/ic_save.svg` → `save`; SVG needs the app's provider: `BistProvider.iconOf`) |
| `route` | Only inside the screen with this route |
| `inside` | Only inside a block (card, list row, dialog) that contains this exact text |

The runner waits up to `timeout` (default 5000 ms), scrolls the largest list when the widget isn't on screen, and
closes the keyboard when it covers the widget.

Options of every step: `timeout` (ms), `note` (shown in Test results and the logs), `shot` (screenshot even when it passes), `onError`
(actions to run when the step fails – if they pass, the step counts as passed; one level only).

## Tap, input

| Command | |
|---|---|
| `tap(find)` / `tapLong(find)` / `tapDouble(find)` | Tap / long press (700 ms) / double tap |
| `input(value, find)` | Replace the text of an input (`''` clears it). `text` = label / hint, or the text right above / before the input. No finding property → the focused input. Dropdowns: picks the item `value`. |
| `inputDate(value, find)` / `inputDateRange(start, end, find)` | Date fields (`dd/MM/yyyy`, or `{{date:+1}}`) – app-specific widgets need `BistProvider.inputDate`; a plain text field gets the text typed |
| `pickFile(url, {name})` | The next file / image picker returns this file (needs provider support) |

## Checks

| Command | |
|---|---|
| `expect(find, state)` | Waits until shown. Only `route` → waits until that screen is open. |
| `notExpect(find, state)` | Waits until gone. With state conditions → the widget is there but doesn't meet them. |

State conditions: `enabled: true`, input `value` (uses `match`), `focused`, `obscured`, `maxLength`, `count` (number of
matching widgets on screen), `checked` (checkbox / switch / radio), `selected` (tab / chip / list item).

## Navigation, waiting

| Command | |
|---|---|
| `back()` | Close the top dialog / screen |
| `swipe(direction, find?)` | `up` = see what's below, `down` = pull down; inside the scrollable of the found widget, else the largest |
| `wait(ms)` | Only when there is nothing to expect |
| `runTest(id)` | Run another node (e.g. login) inline, up to 5 levels deep (test → open profile → login → logout) |
| `nav(path)` | Open a route directly |
| `server(name)` | Switch server (provider) |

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
`{{date:+1}}` (`dd/MM/yyyy`; other formats with `|`: `{{date:+1|d}}` = day number, `{{date|dd-MM-yyyy}}`; tokens `yyyy MM M dd d`; offset from a variable: `randInt('days', 30, 300)` then `{{date:+days}}` – a different day each run, e.g. so forms do not repeat a date), `{{i}}`, `{{env:key}}`, `{{tc:group.field}}` (test data), `{{name}}` (variables). Secret-looking keys and
paths (token, password, cookie, authorization…) are refused.

## Print, ask the tester, developer tools

| Command | |
|---|---|
| `log(message)` | Into the step log and the `BIST|` console line |
| `toast(message)` | Short message on screen |
| `confirm(message, {yes, no})` | Tester answers; "no" fails the step |
| `ask(name, message, {initial, hint})` | Tester types a value (e.g. an OTP) into `{{name}}` |
| `expectLog(tag, {level})` | Waits for a new app log |
| `mockApi(api, {status, body, delay, times, method})` | Fake response for requests whose URL contains `api` |
| `offline({on})` | Every request fails like no network |
| `resetApi()` | Remove mocks; everything is removed anyway when the run ends |
| `perf('start')` … `perf('stop', {budgetMs, maxSlowPercent, maxP90Ms})` | Frame timing of the steps in between (also in a release build): count, build / raster p50 / p90 / p99, slow frames, worst. Into the step log and `{{perf}}`; fails "Too slow" past a limit |
