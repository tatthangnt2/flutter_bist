# BIST over MCP – let an AI agent drive the app

*English* · [Tiếng Việt](vi/mcp.md) &emsp;&emsp;&emsp;&emsp; [Overview](../README.md) &emsp; [Scripts](scripts.md) &emsp; [Commands](commands.md) &emsp; [Install](install.md) &emsp; **MCP**  

An AI agent such as Claude Code, Cursor or Codex can test an app that has BIST the way a tester would: list and run the
scripts, run steps it writes on the fly, read what is on the screen as text, read results, logs and screenshots. It
works on a simulator, on a real device and in a release build. Two small pieces make this possible:

- **MCP Server** – runs *inside the app* (`Bist.instance.serveMcp()` or `--dart-define=BIST_MCP_PORT=7357`). It is
  an [MCP](https://modelcontextprotocol.io) server over Streamable HTTP with JSON answers; no extra package.
- **MCP Bridge** – runs *on the computer* (`bin/bist_mcp.dart`, started by the agent with
  `dart run flutter_bist:bist_mcp`). It forwards the agent's messages to the app, runs `adb forward` for Android by
  itself, and adds `device_*` tools for what the app cannot do from the inside: grant system permissions, open deep
  links, send push notifications, read the text of the whole device screen (system dialogs included).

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

- Tools of the app (`app_info`, `run_steps`, `snapshot`…) are forwarded to the MCP Server inside the app.
- Tools whose name starts with `device_` run on the computer and work even before the app starts.
- The bridge only uses `dart:io`; nothing to install besides flutter_bist itself.

Agent skill (how an agent should test with these tools): [skills/bist-mcp](../skills/bist-mcp/SKILL.md).

## 1. MCP Server (in the app)

Start it in the code (only in builds for testing):

```dart
await Bist.init(scriptAssets: 'assets/bist/');
if (isTestBuild) await Bist.instance.serveMcp(); // port 7357, loopback only
```

Or start it at build time, without touching the code (`Bist.init` starts it):

```bash
flutter run --dart-define=BIST_MCP_PORT=7357
flutter build apk --dart-define=BIST_MCP_PORT=7357 --dart-define=BIST_MCP_TOKEN=<token>
```

| Option | `serveMcp` | `--dart-define` | Meaning |
|---|---|---|---|
| Port | `port:` (default 7357, `0` = any free) | `BIST_MCP_PORT` | `0` / missing = no server |
| Every network interface | `shared: true` | `BIST_MCP_SHARED=true` | For a device on Wi-Fi. Without it the server listens on loopback only |
| Token | `token:` | `BIST_MCP_TOKEN` | The agent sends `Authorization: Bearer <token>`. When `shared` is on and no token is given, one is made up and printed |

When it starts, the app prints `BIST|{"mcp":"http://localhost:7357/mcp"}`. `Bist.instance.stopMcp()` stops it. A browser
cannot listen on a port: on the web the app connects to the bridge instead ([2.5](#25-flutter-web-the-app-connects-to-the-bridge)).

Never turn the server on in a store build: whoever reaches the port can drive the app (see [Safety](#6-safety)).

## 2. MCP Bridge (on the computer)

### 2.1. Add it to the agent (once per project)

Run in the app project (it depends on flutter_bist, so `dart run flutter_bist:bist_mcp` finds the bridge):

| Agent | Command or config |
|---|---|
| Claude Code, Android | `claude mcp add bist -- dart run flutter_bist:bist_mcp` |
| Claude Code, iOS simulator | `claude mcp add bist -- dart run flutter_bist:bist_mcp --no-adb` |
| Cursor, Codex, others (`.mcp.json`) | `{"mcpServers": {"bist": {"command": "dart", "args": ["run", "flutter_bist:bist_mcp", "--no-adb"]}}}` |

Then restart the agent session so it loads the server. Check with `/mcp` (Claude Code): `bist` should be connected.

### 2.2. Options

| Option | Default | Meaning |
|---|---|---|
| `--port <n>` | `$BIST_MCP_PORT` or 7357 | Port of the app's server, when the app uses another one |
| `--device <id>` | `$ANDROID_SERIAL`, else the only device in `adb devices` (the first one when there are several) | Android device to forward to |
| `--token <t>` | `$BIST_MCP_TOKEN` | Token of the app's server (`shared`) |
| `--host <h>` | `localhost` | Device on Wi-Fi: its IP (then no adb forward) |
| `--no-adb` | – | iOS simulator, desktop app |
| `--simulator <id>` | `booted` | Several iOS simulators are booted: the one the `device_*` tools use |
| `--ws-port <n>` | `$BIST_MCP_WS_PORT` | Flutter Web: wait for the app to connect on `ws://127.0.0.1:<n>/bist-ws` instead of calling it ([2.5](#25-flutter-web-the-app-connects-to-the-bridge)); no adb |
| `--out <dir>` | `$BIST_OUT` | Folder for snapshot files (`<dir>/snapshot/<platform>/<screen>.txt`, one per screen, replaced each time) and relative `screenshot` `out` paths. With `--ws-port`, also the files of each `run` / `run_steps` (logs, screenshots, `junit.xml`) in `<dir>/runs/web/<run>/`, since the browser keeps them in memory only. None: nothing saved |

### 2.3. What the bridge handles for you

- **The app is not running yet**: it answers the agent itself (only the `device_*` tools), checks every 2 s, and when the app is up it
  sends `notifications/tools/list_changed`. The tools then appear without restarting the agent.
- **The emulator restarted or the app was reinstalled**: a failed request runs `adb forward` again and is retried once.
- adb is found in `ANDROID_HOME` / `ANDROID_SDK_ROOT` / `PATH`. Logs go to stderr (the agent usually shows them in its
  MCP log); stdout carries only MCP messages.

### 2.4. Without the bridge: directly over HTTP

| Where the app runs | What to do |
|---|---|
| iOS simulator, macOS / Windows / Linux app | Nothing: `http://localhost:7357/mcp` |
| Android emulator or USB device | `adb forward tcp:7357 tcp:7357`, then `http://localhost:7357/mcp` |
| Device on Wi-Fi | `shared: true` + token, then `http://<device IP>:7357/mcp` |

```bash
claude mcp add --transport http bist http://localhost:7357/mcp
claude mcp add --transport http bist http://192.168.1.20:7357/mcp --header "Authorization: Bearer <token>"
```

Without the bridge there are no `device_*` tools and no snapshot files.

### 2.5. Flutter Web: the app connects to the bridge

A page in the browser cannot open a port, so the direction is turned around: the bridge listens on the computer, and the app
connects to it over a WebSocket. Everything else (tools, results) is the same as on a phone.

```bash
# 1. The agent starts the bridge (once per project)
claude mcp add bist -- dart run flutter_bist:bist_mcp --ws-port 7358 --token <token> --out build/bist

# 2. Run the app in Chrome, pointing it at the bridge
flutter run -d chrome --dart-define=BIST_MCP_WS=ws://127.0.0.1:7358/bist-ws --dart-define=BIST_MCP_TOKEN=<token>
```

Or connect from the code: `await Bist.instance.connectMcp(Uri.parse('ws://127.0.0.1:7358/bist-ws'), token: '<token>')`.
When the page reloads or the bridge restarts, the app connects again every 2 s; the bridge tells the agent the tools are back.

- `flutter run -d chrome` opens Chrome with an empty profile each time: what the app keeps in `localStorage` (the
  chosen server, the sign-in, BIST script sources) starts over; set it again with a few steps after each start.
- The bridge listens on `127.0.0.1` only, refuses an `Origin` that is not localhost (403) and a wrong token (401).
- The token is built into the JavaScript of the page: anyone who opens the page can read it. Use it only on the developer's
  machine, never in a build sent to testers or published.
- On the web, BIST keeps the run files in memory (the last 20 runs). With `--out`, the bridge copies them to
  `<out>/runs/web/<run>/` after each `run` / `run_steps`. A tester without the bridge saves a run with the download button
  on its row in the BIST panel (one HTML file: logs, screenshots, `junit.xml`).

## 3. Use it

The agent calls the tools itself; you only ask in words, e.g. "open the Diary, add an entry and check it is saved".
A typical session:

1. `app_info`: which server the app uses. Stop if it is production.
2. `device_permission` (before the app starts) when the feature needs photos, location, microphone…
3. `snapshot` with `find` / `only`: only the lines asked for (`e3 button "Save" #save @120,640`), far fewer tokens than a screenshot; the whole screen is in its snapshot file (`--out`).
4. `tap_ref` or `run_steps` for a whole flow (`[{"cmd":"tap","text":"Diary"},{"cmd":"input","text":"Title","value":"Hi"}]`).
5. When a step fails: `logs` with `errors: true`, then `read_file` for the step log.
6. `screenshot` only when someone needs to see the screen; with `out` it is saved to a file and only the path comes back.

## 4. Tools

| Tool | Arguments | Gives |
|---|---|---|
| `app_info` | – | App, version, device, server, `production`, `locale` (language the app shows), route (`page`: a page pushed over it without the router), whether a run is in progress, `network`: `offline` / `mockApi` kept from earlier runs (`keep: true`), `toggles`: the app's test toggles (`{id, label, on}`, turn with the `toggle` step), `appId` (`<platform>:<package>`, matched against the scripts' `appIds`) |
| `list_scripts` | `node?`, `depth?` | Outline: `1 [script] Name (id: …) {apps: …, published …, settings: account=test, old format, …}`, then `1.2.3 [case] Name (id: …) – last status {writes, tester, manual}`; the script's `pre` / `after` units are listed with it |
| `get_script` | `node` | JSON of the node (steps, `pre` / `after`, children) |
| `run` | `node`, `wait?` (true), `skipTester?` (true), `settings?` | Runs the node with its preconditions (the script's `pre` units first, its `after` units last), then gives the result tree: status, `error`, `dir` and `files` of each test, and `warnings` (old format, another version). Tests outside the target are left out. `settings: {"account": "review"}` sets the script's run settings (the tester's popup); unknown ids or wrong values are refused; missing ones take their default. A failing `pre` unit gives "Blocked"; a script for another app "Not applicable" |
| `run_steps` | `steps`, `name?`, `writes?`, `locale?`, `find?`, `only?` | Runs steps written now (script JSON, the command in `cmd`, e.g. `{"cmd":"tap","text":"Save"}`, `{"cmd":"runTest","script":"login"}`) as one test that is not saved, then gives the screen it ended on (`Ended on: screen <name> · route … · N elements`; with `find` / `only` also its matching lines, as `snapshot`). The bridge saves its snapshot file unless the steps failed. Names agents often write are renamed and listed (`command` / `action` → `cmd`, `key` → `id`, `label` → `text`, runTest `id` → `script`, nav `route` → `path`, mockApi `url` → `api`…); `steps` may also be JSON text or one step. Wrong steps are not run: the answer has one line per problem, `step 2 (tap): tap has no parameter "txt" – did you mean "text"?`, then `Screen now:`. `locale`: the language the steps are written for (switched first, back after); failed text steps without it add a line with the app's language |
| `results` | `run?` | Runs so far (0 = newest), or the tree of one run |
| `read_file` | `path` | A `.log` as text, a `.jpg` as an image. Only files under `tempDir()/bist` |
| `screenshot` | `out?` | The screen now (JPEG). With `out` (bridge only): saved to that file (relative to `--out`), only the path is given, so the picture stays out of the agent's context |
| `screen` | – | Texts on screen now (at most 40) and the route |
| `snapshot` | `find?`, `only?`, `max?` (60), `diff?` | What is on screen as short lines, one per element: `e3 button "Save" #save disabled @x,y` (ref, kind, text, `Key`, state, centre), after a first line `screen <name> · route … · N elements`. A button's text is every text inside it (tooltip, Semantics label, texts – a card: `Name · @handle · TB`, avatar initials last), else a tooltip just around it, else `icon:<name>`; a smaller button inside a tappable card (Like) has its own line. Labels are cut at 60 characters (`…`); the `Key` – also one inside the button (a card's `KeyedSubtree`) – the state and the centre stay. Only the lines kept by `find` (text or `Key` contains it, case and Vietnamese accents ignored) and `only` (kinds, e.g. `"button,input"`); neither: buttons, inputs, checkboxes, no plain texts. A `find` with no match lists up to 3 similar lines (label or `Key`, also without spaces / dashes: `logout` ~ `Log out`). Text inside a listed button is not repeated, password fields show `***`. A `tap` by text also takes a joined label copied from a snapshot line (`Me · AF`). With a dialog, bottom sheet or menu open, what lies under its barrier is left out and the first line says `(N under the dialog left out)`. With the bridge and `--out`, every element is saved to the screen's file (see below); `diff: true` gives the lines that changed since that file, `diff: "<path>"` since another file |
| `check_scripts` | – | Steps of the loaded scripts that run on this screen (after a `nav` to its route with no tap in between, or with `route:`) and whose element is not on it now – a script that would fail here. No waiting, no scrolling. `snapshot` adds a line `scripts: N steps not on this screen` when there are some. Then the warnings for steps that find by text in a suite / case without `locale` (at most 20). The same report: ☑ "Check scripts" in the Test script section of the BIST box |
| `tap_ref` | `ref` | Taps the element with this ref from the last `snapshot`, then gives a new snapshot. Refs are only valid until the next snapshot. An open BIST box is closed first |
| `logs` | `errors?`, `tag?`, `find?`, `limit?` (30) | `find`: only lines whose tag or data contains this text (case and Vietnamese accents ignored). Newest app logs (API calls, errors), one short line each, oldest first; values of secret-looking keys hidden. Also BIST's own lines: `BIST offline GET /path` for each request blocked by `offline`, `BIST mockApi 404 GET /path` for each mocked one |

**The BIST box** (`BistView.overlay`) is left out of `snapshot` and never found by steps: while it is open, `snapshot`
says `BIST panel is open over the app …`, and `run`, `run_steps` and `tap_ref` close it before touching the app (it stays
closed, as after a run started from the box). A step aimed at the BIST button fails with `… cannot tap the BIST button …`.

**Snapshot files** (bridge with `--out`): `snapshot` and `run_steps` save every element of the screen to
`<out>/snapshot/<platform>/<screen>.txt` – no refs, no positions, so two files compare line by line. The screen name is
the route without parameters (`/post/123?x=1` → `post_id`), then `-page-<class>` for a page pushed with
`Navigator.push` over a router route (the router still reports the route below: `explore-page-profile-screen`; a named
page uses its own name), `-dialog-<title>` when a dialog or bottom sheet is open, or `-tab-<tab>` for the selected tab of
a `TabBar`. One file per screen, replaced each time; the first lines give the
app, device, server, route and time. Not replaced on a production server, while a progress indicator shows, or after
failed steps. Agents read the file only when the filtered answer is not enough.

A node is a number (`1.2.3`) or an id. Only one run at a time: a second `run` while one is going gives an error. Use
`wait: false` and then `results` for long suites, because some agents stop waiting after about a minute.

### 4.1. Device tools (in the bridge)

The bridge adds tools that run on the computer, for what the app cannot do itself. They work even before the app is up,
e.g. to grant a permission before the first start.

| Tool | Arguments | Does |
|---|---|---|
| `device_permission` | `app`, `permission`, `action?` (grant / revoke / reset), `platform?` | `xcrun simctl privacy` / `adb shell pm grant`, so the system dialog does not block a test |
| `device_open_url` | `url`, `platform?` | Opens a deep link / universal link / web page (`simctl openurl`, `am start -d`) |
| `device_push` | `app`, `payload` | Push notification to the app on the iOS simulator (`simctl push`) |
| `device_ocr` | `find?`, `platform?` | Screenshot of the whole device, text read by macOS Vision (Vietnamese + English), one line per text with its centre in pixels |

Examples:

| Tool | Example | Notes |
|---|---|---|
| `device_permission` | `{"app":"vn.butta.app","permission":"photos"}` | iOS: `simctl privacy`; Android: `pm grant` (several permissions for one name, e.g. `location` = fine + coarse). `action`: `grant` (default), `revoke`, `reset`. On iOS the system may restart the app, so grant before it starts. The iOS simulator cannot set `camera` or `notifications` this way: the tool says so; tap the dialog or test by hand |
| `device_open_url` | `{"url":"butta://post/12"}` | Deep link, universal link or web page |
| `device_push` | `{"app":"vn.butta.app","payload":{"aps":{"alert":{"title":"Hi","body":"New post"}}}}` | iOS simulator only. Android push needs the app's FCM server |
| `device_ocr` | `{"find":"Allow"}` | Screenshot of the whole device, text read by macOS Vision (Vietnamese and English), one line per text with its centre in pixels: `Not Now @382,1533`. For system dialogs, 3D scenes, video, maps. macOS only. The first call builds a small helper with `swiftc` and loads the model: about a minute; later calls take under a second |

Permission names: `photos`, `photos-add`, `camera`, `microphone`, `location`, `location-always`, `contacts`, `calendar`,
`notifications`, `motion`, `media-library`. `platform` (`ios` / `android`) defaults to `android` when the bridge forwards
to an Android device, else `ios`.

Pixel coordinates from `device_ocr` are in screenshot pixels (a 3x screen: 3 pixels per point). BIST taps by text, so
use the text, not the coordinates, in later steps.

## 5. When something goes wrong

| What you see | Why | Do |
|---|---|---|
| Only `device_*` tools, instructions say "not reachable" | The app is not running, or runs without the MCP server | Start it with `--dart-define=BIST_MCP_PORT=7357`. The other tools appear by themselves (no agent restart) |
| `HTTP 401 (wrong or missing --token)` | The server is `shared` with a token | Pass `--token` or set `BIST_MCP_TOKEN` |
| Android: "no Android device connected" in the bridge log | `adb devices` is empty, or adb not found | Start the emulator; set `ANDROID_HOME` |
| Steps fail with an empty screen | A system dialog covers the app | `device_ocr` to see it; `device_permission` before the next start |
| `device_ocr`: "Could not build the OCR helper" | Xcode command line tools missing | `xcode-select --install` |
| `device_*` on the wrong simulator | Several simulators booted | `--simulator <udid>` (`xcrun simctl list devices booted`) |

The bridge writes its own log to stderr (the agent usually shows it in its MCP log); stdout carries only MCP messages.

## 6. Safety

- Anything that reaches the port can drive the app, so only turn the server on in test builds. Keep it on loopback
  (the default), or use a token when it is `shared`.
- Requests whose `Origin` header is not localhost are refused, so a web page open on the same machine cannot reach it.
- Flutter Web (`BIST_MCP_WS`): the token is in the page's JavaScript. Turn it on only when running on the developer's
  machine, never in a build for testers.
- On a production server (`BistProvider.isProduction`), tests and steps marked `writes` are refused, the same as when a
  tester runs them. `app_info` tells the agent which server the app uses. The server's instructions ask the agent to
  check it first and only read on production.
- `read_file` reads only the files BIST wrote.
- What a test types into a password field (`obscureText`) is shown as `***` in step logs, `BIST|` lines, errors,
  `snapshot` and `screen`.

## 7. Limits

- One run at a time inside the app; long suites: `run` with `wait: false`, then `results`.
- `device_push` does not reach Android; `device_permission` cannot set camera / notifications on the iOS simulator.
- `device_ocr` needs macOS. On Android it reads `adb exec-out screencap`.
- Two apps at once (chat between two users): start two bridges with different `--port` and names (`bist-a`, `bist-b`).
