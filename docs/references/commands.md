# Commands

*English* · [Tiếng Việt](../vi/references/commands.md) &emsp;&emsp;&emsp;&emsp; [Overview](../../README.md) &emsp; [Scripts](scripts.md) &emsp; **Commands** &emsp; [Install](install.md) &emsp; [MCP](mcp.md)  

This page lists every command a script can use, together with its options. To learn what a script is made of and how to write one, read [Scripts](scripts.md) first.

The app reads scripts as JSON with `"bist": "1.0"` at the root: the version of the BIST JSON format ([three versions](scripts.md#versions)). Older files still load: `"schema": 5` is the same format, `"schema": 4` (where the root is a `BistSuite`) shows an "old format" warning.

You can also build scripts in code. The builder functions have the same names as the commands. In TypeScript you import them with `import … from 'flutter_bist'` and pass the options in an object: `tap({ text: 'Send' })`. In Dart you import `package:flutter_bist/flutter_bist.dart` and pass named parameters: `tap(text: 'Send')`. In a `.bist` script file (short Dart, [Scripts](scripts.md#41-bist-editor-no-installation)) the main value comes first and the rest are named: `tap('Send', type: WidgetType.button)`.

In Dart, each command is a class that extends `BistAction`, named `<Command>BistAction` (`TapBistAction`, `InputBistAction`, …). The command name is simply that class's constructor: `final tap = TapBistAction.new;`, so writing `tap(...)` and writing `TapBistAction(...)` do exactly the same thing.

## Script tree

| Node | Meaning |
|---|---|
| <a id="script"></a>`BistScript` | The root of every script file. Its `id` is the same as the file name. It can hold: `appIds`, which says which app and version the script was written for, as `<platform>:<package>` mapped to a version name (`{"android:com.example.app": "1.107.0"}`); on a different app the whole script is marked "Not applicable", and on a different version of the same app it still runs but with a warning. `publish` / `publishDate` / `createDate` / `lastModify` record who published the script and when, and are shown in the BIST box. It also holds `data`, `settings` (described below), and `pre` / `after`, which are **units** that run once before and once after all the `units`. The `after` units always run. If a `pre` unit fails, the tests are marked "Blocked". |
| <a id="suite"></a>`BistSuite` | A group of independent children: when one child fails, the others still run. Its `pre` / `after` hold steps that run before and after **each** child. |
| <a id="sequence"></a>`BistSequence` | A group of children that run in order and share `{{now}}` and variables. When one child fails, the rest are skipped. If you run one child on its own, the children before it run first. Its `pre` / `after` run only once. |
| <a id="test"></a>`BistCase` | A single test. It holds its `steps` and its own `pre` / `after`. |

Every node (`BistUnit` is the common base of the three group types above) supports these properties:

| Property | Meaning |
|---|---|
| `name` | The name shown on screen. |
| `id` | A unique identifier, using only the characters `[A-Za-z0-9._-]`. It is what `runTest` and `BIST_RUN_IDS` refer to. |
| `data` | Values that steps read as `{{data.key}}`. Values are merged from the script down to the suite and the case, and the nearest one wins. Never put secrets here; use `tc()` instead. |
| `manual` | The reason this test cannot be automated. The result shows "Needs a tester" and is not counted as a failure. |
| `writes` | Marks a test that creates or changes data. Such tests are refused on production servers. |
| `locale` | The language the steps are written for, such as `vi` or `en-US`. Before the first step (even before a suite's `pre`), the app is switched to this language with `BistProvider.switchLocale`, and it is switched back once the node finishes. Child nodes inherit it. If the app has no `switchLocale` but is already in that language, the node runs normally; if it is in another language, the node fails before its first step and no step runs. |
| `tags` | A list of labels, for example the ids of the cases it covers in a case store (`DN-001`) or a group such as `smoke`. Child nodes inherit their parent's tags. `--dart-define=BIST_RUN_TAGS=smoke` runs every test that has one of the given tags. Tags are written to `junit.xml`. A tag must not contain spaces or commas. |

`minVersion` / `maxVersion` were removed after schema 4. In old files they are ignored with a warning; check such conditions in `pre` instead.

<a id="bistsetting"></a>**Run settings** (`BistSetting`, listed in the script's `settings`) are questions asked before a run. Each one is written as `{ id, label, type: 'text' | 'bool' | 'choice', default, options (choice), hint }`, where `options` is only needed for the `choice` type. The builders are `BistSetting.text(id, label, default)`, `BistSetting.toggle(id, label, default)` and `BistSetting.choice(id, label, options, default)`. The BIST box asks for them in the popup that opens before every run. Through MCP, `run` takes them as `settings: {"id": value}`; in CI you pass `--dart-define=BIST_SETTINGS={"id":value}`. When no value is given, the default is used. The chosen values are put into `data` under the same key and take priority over what `data` already holds.

## Finding widgets

Every command that looks for a widget accepts the properties below. The widget must match **all** of the properties you give.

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

**Options every step accepts:**

| Option | Meaning |
|---|---|
| `timeout` | The longest time to wait, in milliseconds. |
| `note` | A note shown in Test results and in the logs. |
| `shot` | Take a screenshot even when the step passes. |
| `onError` | Actions to run when the step fails. If these actions pass, the step counts as passed. Only one level is allowed (no `onError` inside `onError`). `onError: []` means no actions. |

Prefer finding by `id` (a `Key`) over `text`, because texts change with the language of the device or the app. A suite or case that has steps finding by `text` only (no `id`) and sets no `locale` gets a warning, not an error. The warning appears when the app loads the script, in MCP `check_scripts`, and from `bin/bist.mjs` or the editor, for example: `1 "Wrong code" step 2: finds by text but no locale is set – add id or locale`. When a text step fails while the app shows a different language from the script's `locale`, the error message says so.

## Tap, input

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

## Checks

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

## Navigation, waiting

| Command | Meaning |
|---|---|
| <a id="back"></a>`back()` | Close the top dialog or screen. |
| <a id="swipe"></a>`swipe(direction, find?)` | Swipe in the given direction: `up` shows what is further down, `down` pulls the content down. If a widget is given, the swipe happens in the scrollable area that holds it; otherwise in the largest scrollable area. |
| <a id="wait"></a>`wait(ms)` | Wait for a fixed time. Use it only when there is nothing you could `expect` instead. |
| <a id="runtest"></a>`runTest(id)` | Run another node (for example a login test) inside the current one, up to 5 levels deep (for example test → open profile → login → logout). The id may contain `{{data.…}}`: `runTest('login.{{data.account}}')` runs the login case that matches the chosen run setting ([Scripts, section 3](scripts.md#3-data-and-run-settings)). The id is looked up in the running script first, then in the other loaded ones. |
| <a id="nav"></a>`nav(path)` | Open a route directly. If the app redirects the route (`/m/12` → `/sounds/12`), the step still passes as long as the app ends on a route different from the one before and it is not an error page; the log then says `redirected to …`. |
| <a id="server"></a>`server(name)` | Switch to another server (through the provider). |
| <a id="locale"></a>`locale(code)` | Switch the app language (`vi`, `en-US`) with `BistProvider.switchLocale` and wait for the screen to rebuild. Unlike the `locale` of a suite or case, it is not switched back afterwards. |
| <a id="toggle"></a>`toggle(id, on)` | Turn one of the app's test toggles on or off (`BistProvider.toggles`; testers can also switch them in BIST ⚙ Settings): `{"cmd":"toggle","id":"new-checkout","on":true}`. It is not turned back afterwards. An unknown id makes the step fail, and the error lists the available toggles. |

## Loops, data, variables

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

## Print, ask the tester, developer tools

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
