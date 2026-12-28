# BIST over MCP – let an AI agent drive the app

*English* · [Tiếng Việt](../vi/references/mcp.md) &emsp;&emsp;&emsp;&emsp; [Overview](../../README.md) &emsp; [Scripts](scripts.md) &emsp; [Install](install.md) &emsp; **MCP**  

An AI agent such as Claude Code, Cursor or Codex can test an app that has BIST the same way a tester does. It can list
the scripts and run them, run steps it writes on the spot, read what is on the screen as text, and read results, logs
and screenshots. This works on a simulator, on a real device and in a release build.

Two small pieces make it possible:

- **MCP Server** runs *inside the app*. You turn it on in the code with `Bist.instance.serveMcp()`, or at build time
  with `--dart-define=BIST_MCP_PORT=7357`. It is an [MCP](https://modelcontextprotocol.io) server that speaks
  Streamable HTTP and answers in JSON. It needs no extra package.
- **MCP Bridge** runs *on the computer*. Its code is `bin/bist_mcp.dart`, and the agent starts it with
  `dart run flutter_bist:bist_mcp`. The bridge passes the agent's messages on to the app and runs `adb forward` for
  Android by itself. It also adds `device_*` tools for what the app cannot do from the inside: grant system
  permissions, open deep links, send push notifications, and read the text of the whole device screen, system dialogs
  included.

```text
 agent (Claude Code…)            computer                                device / simulator
 ────────────────────            ────────────────────────────            ─────────────────────────
  MCP over stdio  ─────────────▶  MCP Bridge                ── HTTP ───▶  app: MCP Server :7357
                                  bin/bist_mcp.dart                       (run, run_steps, snapshot,
                                  │  forwards app tools                    screen, logs, results…)
                                  │  runs device_* tools itself:
                                  │  xcrun simctl / adb / macOS Vision
                                  └─ adb forward (Android)
```

How the work is split:

- The app's own tools (`app_info`, `run_steps`, `snapshot`…) are passed on to the MCP Server inside the app.
- Tools whose name starts with `device_` run on the computer, so they work even before the app starts.
- The bridge uses only `dart:io`. Apart from flutter_bist itself, there is nothing to install.

The agent skill [skills/bist-mcp](../../skills/bist-mcp/SKILL.md) tells an agent how to test well with these tools; [skills/bist-write](../../skills/bist-write/SKILL.md) tells it how to write the scripts.

## 1. MCP Server (in the app)

The server should run only in builds meant for testing. You can start it in the code:

```dart
await Bist.init(scriptAssets: 'assets/bist/');
if (isTestBuild) await Bist.instance.serveMcp(); // port 7357, loopback only
```

Or you can turn it on when you run or build the app, without touching the code. `Bist.init` then starts it for you:

```bash
flutter run --dart-define=BIST_MCP_PORT=7357
flutter build apk --dart-define=BIST_MCP_PORT=7357 --dart-define=BIST_MCP_TOKEN=<token>
```

Each option can be given in the code (as an argument of `serveMcp`) or at build time (as a `--dart-define`):

| Option | In `serveMcp` | With `--dart-define` | What it does |
|---|---|---|---|
| Port | `port:`. The default is 7357; `0` picks any free port. | `BIST_MCP_PORT` | The port the server listens on. With `--dart-define`, a value of `0` or no value at all means no server is started. |
| Every network interface | `shared: true` | `BIST_MCP_SHARED=true` | Listens on every network interface, so a device on Wi-Fi can be reached. Without it, the server listens on loopback only. |
| Token | `token:` | `BIST_MCP_TOKEN` | The agent must send `Authorization: Bearer <token>`. When `shared` is on and you give no token, the server makes one up and prints it. |

When the server starts, the app prints `BIST|{"mcp":"http://localhost:7357/mcp"}`. Call `Bist.instance.stopMcp()` to
stop it.

A browser cannot listen on a port, so on the web the direction is reversed: the app connects to the bridge instead (see
[2.5](#25-flutter-web-the-app-connects-to-the-bridge)).

Never turn the server on in a store build. Whoever can reach the port can drive the app (see [Safety](#6-safety)).

## 2. MCP Bridge (on the computer)

### 2.1. Add it to the agent (once per project)

Run the command in the folder of the app project. The app depends on flutter_bist, so from there
`dart run flutter_bist:bist_mcp` can find the bridge. Pick the line for your agent and platform:

| Agent | Command or config |
|---|---|
| Claude Code, Android | `claude mcp add bist -- dart run flutter_bist:bist_mcp` |
| Claude Code, iOS simulator | `claude mcp add bist -- dart run flutter_bist:bist_mcp --no-adb` |
| Cursor, Codex and other agents (`.mcp.json`) | `{"mcpServers": {"bist": {"command": "dart", "args": ["run", "flutter_bist:bist_mcp", "--no-adb"]}}}` |

Then restart the agent session so it loads the new server; until you do, the agent does not see the tools. In Claude
Code, check with `/mcp`: `bist` should show as connected.

### 2.2. Options

| Option | Default | What it does |
|---|---|---|
| `--port <n>` | `$BIST_MCP_PORT`, otherwise 7357 | The port of the server in the app. Set it when the app uses another port. |
| `--device <id>` | `$ANDROID_SERIAL`; otherwise the only device in `adb devices`, or the first one when there are several | The Android device to forward the port to. |
| `--token <t>` | `$BIST_MCP_TOKEN` | The token of the app's server, needed when the server is `shared`. |
| `--host <h>` | `localhost` | For a device on Wi-Fi, give its IP address. The bridge then does not run adb forward. |
| `--no-adb` | Off | Do not use adb. Use it for the iOS simulator and for desktop apps. |
| `--simulator <id>` | `booted` | When several iOS simulators are booted, this picks the one the `device_*` tools work on. |
| `--ws-port <n>` | `$BIST_MCP_WS_PORT` | For Flutter Web. Instead of calling the app, the bridge waits for the app to connect on `ws://127.0.0.1:<n>/bist-ws` (see [2.5](#25-flutter-web-the-app-connects-to-the-bridge)). adb is not used. |
| `--out <dir>` | `$BIST_OUT` | The folder where the bridge saves files. Snapshot files go to `<dir>/snapshot/<platform>/<screen>.txt`, one per screen, replaced each time. A relative `out` path given to `screenshot` is also placed in this folder. With `--ws-port`, the files of each `run` / `run_steps` (logs, screenshots, `junit.xml`) are saved too, in `<dir>/runs/web/<run>/`, because the browser keeps them in memory only. Without this option, nothing is saved. |

### 2.3. What the bridge handles for you

- **The app is not running yet.** The bridge answers the agent itself, offering only the `device_*` tools, and checks
  for the app every 2 seconds. When the app is up, it sends `notifications/tools/list_changed`, and the app's tools
  appear without restarting the agent.
- **The emulator restarted or the app was reinstalled.** When a request fails, the bridge runs `adb forward` again and
  retries the request once.
- **Finding adb.** The bridge looks for adb in `ANDROID_HOME`, `ANDROID_SDK_ROOT` and `PATH`.
- **Logs.** The bridge writes its log to stderr, which the agent usually shows in its MCP log. stdout carries only MCP
  messages.

### 2.4. Without the bridge: directly over HTTP

The agent can also talk straight to the server in the app. What you need to do depends on where the app runs:

| Where the app runs | What to do |
|---|---|
| iOS simulator, or a macOS, Windows or Linux app | Nothing to set up. Use `http://localhost:7357/mcp`. |
| Android emulator or a device on USB | Run `adb forward tcp:7357 tcp:7357`, then use `http://localhost:7357/mcp`. |
| Device on Wi-Fi | Start the server with `shared: true` and a token, then use `http://<device IP>:7357/mcp`. |

In Claude Code, the first line below is for the local address, the second for a device on Wi-Fi with a token:

```bash
claude mcp add --transport http bist http://localhost:7357/mcp
claude mcp add --transport http bist http://192.168.1.20:7357/mcp --header "Authorization: Bearer <token>"
```

Without the bridge you get no `device_*` tools and no snapshot files.

### 2.5. Flutter Web: the app connects to the bridge

A page in the browser cannot open a port, so the direction is turned around. The bridge listens on the computer, and the
app connects to it over a WebSocket. Everything else, the tools and the results, is the same as on a phone.

There are two steps: the agent starts the bridge, then you run the app in Chrome and point it at the bridge. Both use
the same token.

```bash
# 1. The agent starts the bridge (once per project)
claude mcp add bist -- dart run flutter_bist:bist_mcp --ws-port 7358 --token <token> --out build/bist

# 2. Run the app in Chrome, pointing it at the bridge
flutter run -d chrome --dart-define=BIST_MCP_WS=ws://127.0.0.1:7358/bist-ws --dart-define=BIST_MCP_TOKEN=<token>
```

Instead of the `--dart-define`, you can also connect from the code:
`await Bist.instance.connectMcp(Uri.parse('ws://127.0.0.1:7358/bist-ws'), token: '<token>')`.

When the page reloads or the bridge restarts, the app tries to connect again every 2 seconds, and the bridge tells the
agent that the tools are back.

Things to know on the web:

- `flutter run -d chrome` opens Chrome with an empty profile each time. Whatever the app keeps in `localStorage` (the
  chosen server, the sign-in, BIST script sources) starts over, so set it again with a few steps after each start.
- The bridge listens on `127.0.0.1` only. It refuses a request whose `Origin` is not localhost (403) and a wrong token
  (401).
- The token is built into the JavaScript of the page, so anyone who opens the page can read it. Use it only on the
  developer's machine, never in a build sent to testers or published.
- On the web, BIST keeps the run files in memory, for the last 20 runs. With `--out`, the bridge copies them to
  `<out>/runs/web/<run>/` after each `run` / `run_steps`. A tester without the bridge saves a run with the download
  button on its row in the BIST panel; this gives one HTML file with the logs, screenshots and `junit.xml`.

## 3. Use it

You do not call the tools yourself. The agent calls them; you only ask in words, for example "open the Diary, add an
entry and check it is saved". A typical session goes like this:

1. `app_info` tells which server the app uses. If it is production, stop.
2. When the feature needs photos, location, the microphone and so on, `device_permission` grants it before the app
   starts.
3. `snapshot` with `find` or `only` gives only the lines asked for, such as `e3 button "Save" #save @120,640`. That
   costs far fewer tokens than a screenshot. The whole screen is still in its snapshot file (with `--out`).
4. `tap_ref` taps one element, and `run_steps` runs a whole flow
   (`[{"cmd":"tap","label":"Diary"},{"cmd":"input","label":"Title","value":"Hi"}]`).
5. When a step fails, `logs` with `errors: true` shows what went wrong, then `read_file` opens the log of the step.
6. `screenshot` is only for when someone needs to see the screen. With `out`, the picture is saved to a file and only
   the path comes back.

## 4. Tools

| Tool | Arguments | What it gives |
|---|---|---|
| `app_info` | none | Facts about the app, the device and the server it uses (details below). |
| `list_scripts` | `node?`, `depth?` | An outline of the scripts and their cases (details below). |
| `get_script` | `node` | The JSON of the node: its steps, its `pre` / `after` units and its children. |
| `run` | `node`, `wait?` (true), `skipTester?` (true), `settings?`, `tags?`, `locales?`, `sizes?` | Runs a script or case and gives the result tree (details below). |
| `run_steps` | `steps`, `name?`, `writes?`, `locale?`, `find?`, `only?` | Runs steps written on the spot and gives the screen it ended on (details below). |
| `results` | `run?` | The list of runs so far, where 0 is the newest. With `run`, the result tree of that run. |
| `read_file` | `path` | A `.log` file as text, or a `.jpg` as an image. Only files under `tempDir()/bist` can be read. |
| `screenshot` | `out?` | The screen now, as a JPEG. With `out` (bridge only), the picture is saved to that file, relative to `--out`, and only the path is given, so the picture stays out of the agent's context. |
| `screen` | none | The texts on screen now (at most 40) and the route. |
| `snapshot` | `find?`, `only?`, `max?` (60), `diff?`, `look?` | What is on screen, as short lines, one per element (details below). |
| `check_scripts` | none | Steps of the loaded scripts that would fail on this screen (details below). |
| `tap_ref` | `ref` | Taps the element with this ref from the last `snapshot`, then gives a new snapshot. A ref is valid only until the next snapshot. If the BIST box is open, it is closed first. |
| `logs` | `errors?`, `tag?`, `find?`, `limit?` (30) | The newest app logs, one short line each (details below). |

A value in brackets after an argument is its default.

**`app_info`** tells the agent about the app it is connected to:

- the app, its version, the device and the server, and `production`;
- `locale`, the language the app shows;
- the route, with `page` for a page pushed over it without the router;
- whether a run is in progress;
- `network`: the `offline` and `mockApi` settings kept from earlier runs (`keep: true`);
- `toggles`: the app's test toggles, as `{id, label, on}`, which the `toggle` step turns on and off;
- `appId`, as `<platform>:<package>`, which is matched against the scripts' `appIds`.

**`list_scripts`** gives an outline. A script line looks like
`1 [script] Name (id: …) {apps: …, published …, settings: account=test, old format, …}`, and a case line like
`1.2.3 [case] Name (id: …) – last status {writes, tester, manual}`. The script's `pre` and `after` units are listed with
it.

**`run`** runs the node with its preconditions: the script's `pre` units first and its `after` units last. It then gives
the result tree: for each test its status, `error`, `appErrors` (errors the app threw while it ran; they do not fail it), `dir` and `files`, plus `warnings` such as an old format or another
version. Tests outside the target are left out.

- `settings: {"account": "review"}` sets the script's run settings, which a tester would choose in a popup. Unknown ids
  and wrong values are refused; settings you leave out take their default.
- `locales: ["en"]`, `sizes: ["phone"]` run only these [languages and screen sizes](scripts.md#locales) of the script. Without them it
  runs on all it has; with more than one, the answer is `runs`, one result tree each, with its `variant`.
- `tags: ["DN-001"]` runs only the tests of the node that have one of these tags, and what they need, in one run. No test
  with such a tag is an error.
- `mode` is `quick` (only the main scenarios, flagged `main` in `list_scripts`), `full` (the default) or `deep` (full, then
  tests BIST makes itself from the forms; they create data and never run on production). See
  [Quick, Full and Deep test](scripts.md#run-modes). The status `review` of a made test means a person or the agent must
  read its `note` and decide.
- When a `pre` unit fails, the result is "Blocked". A test whose `needs` did not pass is "Blocked" too, and names the id. A script made for another app gives "Not applicable".

**`run_steps`** runs steps the agent writes now, as one test that is not saved. The steps use the script JSON, with the
command in `cmd`, for example `{"cmd":"tap","label":"Save"}` or `{"cmd":"runTest","script":"login"}`. `steps` may also
be JSON text or a single step.

- When the steps are done, it gives the screen they ended on: `Ended on: screen <name> · route … · N elements`. With
  `find` or `only` it also gives the matching lines, as `snapshot` does. The bridge saves the snapshot file of that
  screen unless the steps failed.
- Agents often use other names for the keys. These are renamed and each change is listed: `command` / `action` → `cmd`,
  `key` → `id`, `text` → `label`, runTest `id` → `script`, nav `route` → `path`, mockApi `url` → `api`…
- Wrong steps are not run at all. The answer has one line per problem, such as
  `step 2 (tap): tap has no parameter "labl" – did you mean "label"?`, and then `Screen now:`.
- `locale` is the language the steps are written for. The app switches to it first and back afterwards. When steps that
  find by text fail and no `locale` was given, the answer adds a line with the app's language.

**`snapshot`** describes what is on screen. The first line is `screen <name> · route … · N elements`. Each element then
gets one line such as `e3 button "Save" #save disabled @x,y`, which gives its ref, kind, text, `Key`, state and centre.

- Which lines you get: with `find`, only elements whose text or `Key` contains that text (case and Vietnamese accents are
  ignored). With `only`, only the kinds listed, e.g. `"button,input"`. With neither, you get buttons, inputs and
  checkboxes, but no plain texts.
- When `find` matches nothing, up to 3 similar lines are suggested. They are compared by label or `Key`, also with
  spaces and dashes removed (`logout` ~ `Log out`).
- A button's text is every text inside it: tooltip, Semantics label and texts. A card, for example, reads
  `Name · @handle · TB`, with the avatar initials last. A button with no text inside takes a tooltip just around it,
  and failing that `icon:<name>`. A smaller button inside a tappable card, such as Like, gets its own line.
- Labels are cut at 60 characters (`…`). The `Key` stays, also one inside the button (such as a card's
  `KeyedSubtree`), and so do the state and the centre.
- Text inside a button that is already listed is not repeated. Password fields show `***`.
- A `tap` step by text also accepts a joined label copied from a snapshot line (`Me · AF`).
- `look: true` adds the colour, background, contrast, font and size of each element to its line, to compare with the
  design or to write a [look condition](scripts.md#look).
- When a dialog, bottom sheet or menu is open, what lies under its barrier is left out, and the first line says
  `(N under the dialog left out)`.
- With the bridge and `--out`, every element is saved to the screen's file (see "Snapshot files" below).
  `diff: true` gives the lines that changed since that file, and `diff: "<path>"` compares with another file.

**`check_scripts`** looks for steps of the loaded scripts that run on this screen but whose element is not on it now,
that is, a script that would fail here. A step runs on this screen when it comes after a `nav` to the screen's route
with no tap in between, or when it has `route:`. The check does not wait and does not scroll. When it finds such steps,
`snapshot` adds a line `scripts: N steps not on this screen`. After those come warnings, at most 20, for steps that
find by text in a suite or case without `locale`. Testers get the same report with ☑ "Check scripts" in the Test script
section of the BIST box.

**`logs`** gives the newest app logs, such as API calls and errors, one short line each, oldest first. Values of keys
that look secret are hidden. `find` keeps only the lines whose tag or data contains that text (case and Vietnamese
accents are ignored). BIST's own lines are included too: `BIST offline GET /path` for each request blocked by
`offline`, and `BIST mockApi 404 GET /path` for each mocked one.

**The BIST box** (`BistView.overlay`) is left out of `snapshot`, and steps never find it. While it is open, `snapshot`
says `BIST panel is open over the app …`. `run`, `run_steps` and `tap_ref` close it before touching the app, and it
stays closed, as after a run started from the box. A step aimed at the BIST button fails with
`… cannot tap the BIST button …`.

**Snapshot files** (bridge with `--out`). `snapshot` and `run_steps` save every element of the screen to
`<out>/snapshot/<platform>/<screen>.txt`. The file has no refs and no positions, so two files can be compared line by
line. Agents read the file only when the filtered answer is not enough.

- The screen name is the route without parameters (`/post/123?x=1` → `post_id`).
- A page pushed with `Navigator.push` over a router route adds `-page-<class>`, because the router still reports the
  route below it: `explore-page-profile-screen`. A named page uses its own name.
- An open dialog or bottom sheet adds `-dialog-<title>`, or the selected tab of a `TabBar` adds `-tab-<tab>`.
- There is one file per screen, replaced each time. Its first lines give the app, device, server, route and time.
- The file is not replaced on a production server, while a progress indicator shows, or after failed steps.

**Nodes and runs.** A node is a number (`1.2.3`) or an id. Only one run can go at a time: a second `run` while one is
going gives an error. For long suites, use `wait: false` and then `results`, because some agents stop waiting after
about a minute.

### 4.1. Device tools (in the bridge)

The bridge adds tools that run on the computer, for what the app cannot do itself. They work even before the app is up,
for example to grant a permission before the first start.

| Tool | Arguments | What it does |
|---|---|---|
| `device_permission` | `app`, `permission`, `action?` (grant / revoke / reset), `platform?` | Sets a permission with `xcrun simctl privacy` or `adb shell pm grant`, so the system dialog does not block a test. |
| `device_open_url` | `url`, `platform?` | Opens a deep link, universal link or web page (`simctl openurl`, `am start -d`). |
| `device_push` | `app`, `payload` | Sends a push notification to the app on the iOS simulator (`simctl push`). |
| `device_ocr` | `find?`, `platform?` | Takes a screenshot of the whole device and reads its text with macOS Vision (Vietnamese and English). Gives one line per text, with its centre in pixels. |

Examples:

| Tool | Example | Notes |
|---|---|---|
| `device_permission` | `{"app":"com.example.app","permission":"photos"}` | iOS uses `simctl privacy`; Android uses `pm grant`, and one name may cover several permissions (e.g. `location` = fine + coarse). `action` is `grant` (the default), `revoke` or `reset`. On iOS the system may restart the app, so grant before it starts. The iOS simulator cannot set `camera` or `notifications` this way; the tool says so, and you tap the dialog or test by hand. |
| `device_open_url` | `{"url":"example://post/12"}` | Opens a deep link, universal link or web page. |
| `device_push` | `{"app":"com.example.app","payload":{"aps":{"alert":{"title":"Hi","body":"New post"}}}}` | Works on the iOS simulator only. A push on Android needs the app's FCM server. |
| `device_ocr` | `{"find":"Allow"}` | Gives one line per text with its centre in pixels, such as `Not Now @382,1533`. Use it for system dialogs, 3D scenes, video and maps. macOS only. The first call builds a small helper with `swiftc` and loads the model, which takes about a minute; later calls take under a second. |

Permission names are `photos`, `photos-add`, `camera`, `microphone`, `location`, `location-always`, `contacts`,
`calendar`, `notifications`, `motion` and `media-library`. `platform` (`ios` or `android`) defaults to `android` when
the bridge forwards to an Android device, and to `ios` otherwise.

The coordinates from `device_ocr` are in screenshot pixels; on a 3x screen there are 3 pixels per point. BIST taps by
text, so use the text, not the coordinates, in later steps.

## 5. When something goes wrong

| What you see | Why | What to do |
|---|---|---|
| Only the `device_*` tools are there, and the instructions say "not reachable". | The app is not running, or it runs without the MCP server. | Start the app with `--dart-define=BIST_MCP_PORT=7357`. The other tools appear by themselves, with no need to restart the agent. |
| `HTTP 401 (wrong or missing --token)` | The server is `shared` and has a token. | Pass `--token` or set `BIST_MCP_TOKEN`. |
| Android: the bridge log says "no Android device connected". | `adb devices` lists nothing, or adb was not found. | Start the emulator, and set `ANDROID_HOME`. |
| Steps fail on an empty screen. | A system dialog covers the app. | Use `device_ocr` to see the dialog, and `device_permission` before the next start. |
| `device_ocr` says "Could not build the OCR helper". | The Xcode command line tools are missing. | Run `xcode-select --install`. |
| `device_*` tools act on the wrong simulator. | Several simulators are booted. | Start the bridge with `--simulator <udid>`; `xcrun simctl list devices booted` shows the ids. |

The bridge writes its own log to stderr, which the agent usually shows in its MCP log. stdout carries only MCP messages.

## 6. Safety

- Anything that reaches the port can drive the app, so turn the server on only in test builds. Keep it on loopback (the
  default), or use a token when it is `shared`.
- Requests whose `Origin` header is not localhost are refused, so a web page open on the same machine cannot reach the
  server.
- Flutter Web (`BIST_MCP_WS`): the token is in the page's JavaScript. Turn it on only when running on the developer's
  machine, never in a build for testers.
- On a production server (`BistProvider.isProduction`), tests and steps marked `writes` are refused, the same as when a
  tester runs them. `app_info` tells the agent which server the app uses, and the server's instructions ask the agent to
  check this first and only read on production.
- `read_file` reads only the files BIST wrote.
- What a test types into a password field (`obscureText`) is shown as `***` in step logs, `BIST|` lines, errors,
  `snapshot` and `screen`.

## 7. Limits

- Only one run at a time inside the app. For long suites, call `run` with `wait: false`, then `results`.
- `device_push` does not reach Android, and `device_permission` cannot set camera or notifications on the iOS
  simulator.
- `device_ocr` needs macOS. On Android it reads the screen with `adb exec-out screencap`.
- To drive two apps at once, for example a chat between two users, start two bridges with different `--port` values and
  different names (`bist-a`, `bist-b`).
