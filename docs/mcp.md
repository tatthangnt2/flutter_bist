# BIST over MCP – let an AI agent drive the app

English · [Tiếng Việt](vi/mcp.vi.md)

The app can run an [MCP](https://modelcontextprotocol.io) server (Streamable HTTP, JSON answers, no extra package).
Through it, an agent such as Claude Code, Cursor or Codex can list the scripts, run them, run steps it writes on the fly,
read results / logs / screenshots and look at the screen. It works on a real device and in a release build.

## Start the server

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

When it starts, the app prints `BIST|{"mcp":"http://localhost:7357/mcp"}`. `Bist.instance.stopMcp()` stops it. It does not
run on the web.

## Connect the agent

### With the bridge (recommended)

`bin/bist_mcp.dart` is a small stdio MCP server that the agent starts itself. It forwards every message to the server
inside the app and, for Android, runs `adb forward` on its own. It also adds `device_*` tools that run on the computer.
Full guide: [bridge.md](bridge.md); agent skill: [skills/bist-mcp](../skills/bist-mcp/SKILL.md). Run this once in the app
project (it depends on flutter_bist):

```bash
claude mcp add bist -- dart run flutter_bist:bist_mcp
```

Other agents: `.mcp.json` → `{"mcpServers": {"bist": {"command": "dart", "args": ["run", "flutter_bist:bist_mcp"]}}}`.

| Option | Default | Meaning |
|---|---|---|
| `--port <n>` | `$BIST_MCP_PORT` or 7357 | Port of the app's server |
| `--device <id>` | `$ANDROID_SERIAL`, else the only device in `adb devices` (the first one when there are several) | Android device to forward to |
| `--token <t>` | `$BIST_MCP_TOKEN` | Token of the app's server |
| `--host <h>` | `localhost` | Device on Wi-Fi: its IP (then no adb forward) |
| `--no-adb` | – | iOS simulator, desktop app |
| `--simulator <id>` | `booted` | iOS simulator for the `device_*` tools |
| `--out <dir>` | `$BIST_OUT` | Folder for snapshot files (`<dir>/snapshot/<platform>/<screen>.txt`, one per screen, replaced each time) and relative `screenshot` `out` paths. None: nothing saved |

What the bridge handles for you:
- **The app is not running yet**: it answers the agent itself (only the `device_*` tools), checks every 2 s, and when the app is up it
  sends `notifications/tools/list_changed`. The tools then appear without restarting the agent.
- **The emulator restarted or the app was reinstalled**: a failed request runs `adb forward` again and is retried once.
- adb is found in `ANDROID_HOME` / `ANDROID_SDK_ROOT` / `PATH`. Logs go to stderr; stdout carries only MCP messages.

### Directly over HTTP

| Where the app runs | What to do |
|---|---|
| iOS simulator, macOS / Windows / Linux app | Nothing: `http://localhost:7357/mcp` |
| Android emulator or USB device | `adb forward tcp:7357 tcp:7357`, then `http://localhost:7357/mcp` |
| Device on Wi-Fi | `shared: true` + token, then `http://<device IP>:7357/mcp` |

```bash
claude mcp add --transport http bist http://localhost:7357/mcp
claude mcp add --transport http bist http://192.168.1.20:7357/mcp --header "Authorization: Bearer <token>"
```

## Tools

| Tool | Arguments | Gives |
|---|---|---|
| `app_info` | – | App, version, device, server, `production`, `locale` (language the app shows), route (`page`: a page pushed over it without the router), whether a run is in progress, `network`: `offline` / `mockApi` kept from earlier runs (`keep: true`), `toggles`: the app's test toggles (`{id, label, on}`, turn with the `toggle` step) |
| `list_scripts` | `node?`, `depth?` | Outline: `1.2.3 [case] Name (id: …) – last status {writes, tester, manual}` |
| `get_script` | `node` | JSON of the node (steps, `pre` / `after`, children) |
| `run` | `node`, `wait?` (true), `skipTester?` (true) | Runs the node with its preconditions, then gives the result tree: status, `error`, `dir` and `files` of each test. Tests outside the target are left out |
| `run_steps` | `steps`, `name?`, `writes?`, `locale?`, `find?`, `only?` | Runs steps written now (script JSON, the command in `cmd`, e.g. `{"cmd":"tap","text":"Save"}`, `{"cmd":"runTest","script":"login"}`) as one test that is not saved, then gives the screen it ended on (`Ended on: screen <name> · route … · N elements`; with `find` / `only` also its matching lines, as `snapshot`). The bridge saves its snapshot file unless the steps failed. Names agents often write are renamed and listed (`command` / `action` → `cmd`, `key` → `id`, `label` → `text`, runTest `id` → `script`, nav `route` → `path`, mockApi `url` → `api`…); `steps` may also be JSON text or one step. Wrong steps are not run: the answer has one line per problem, `step 2 (tap): tap has no parameter "txt" – did you mean "text"?`, then `Screen now:`. `locale`: the language the steps are written for (switched first, back after); failed text steps without it add a line with the app's language |
| `results` | `run?` | Runs so far (0 = newest), or the tree of one run |
| `read_file` | `path` | A `.log` as text, a `.jpg` as an image. Only files under `tempDir()/bist` |
| `screenshot` | `out?` | The screen now (JPEG). With `out` (bridge only): saved to that file (relative to `--out`), only the path is given, so the picture stays out of the agent's context |
| `screen` | – | Texts on screen now (at most 40) and the route |
| `snapshot` | `find?`, `only?`, `max?` (60), `diff?` | What is on screen as short lines, one per element: `e3 button "Save" #save disabled @x,y` (ref, kind, text, `Key`, state, centre), after a first line `screen <name> · route … · N elements`. A button's text is every text inside it (tooltip, Semantics label, texts – a card: `Name · @handle · TB`, avatar initials last), else a tooltip just around it, else `icon:<name>`; a smaller button inside a tappable card (Like) has its own line. Labels are cut at 60 characters (`…`); the `Key` – also one inside the button (a card's `KeyedSubtree`) – the state and the centre stay. Only the lines kept by `find` (text or `Key` contains it, case and Vietnamese accents ignored) and `only` (kinds, e.g. `"button,input"`); neither: buttons, inputs, checkboxes, no plain texts. A `find` with no match lists up to 3 similar lines (label or `Key`, also without spaces / dashes: `logout` ~ `Log out`). Text inside a listed button is not repeated, password fields show `***`. With the bridge and `--out`, every element is saved to the screen's file (see below); `diff: true` gives the lines that changed since that file, `diff: "<path>"` since another file |
| `check_scripts` | – | Steps of the loaded scripts that run on this screen (after a `nav` to its route with no tap in between, or with `route:`) and whose element is not on it now – a script that would fail here. No waiting, no scrolling. `snapshot` adds a line `scripts: N steps not on this screen` when there are some. Then the warnings for steps that find by text in a suite / case without `locale` (at most 20). The same report: ☑ "Check scripts" in the Scripts section of the BIST box |
| `tap_ref` | `ref` | Taps the element with this ref from the last `snapshot`, then gives a new snapshot. Refs are only valid until the next snapshot |
| `logs` | `errors?`, `tag?`, `find?`, `limit?` (30) | `find`: only lines whose tag or data contains this text (case and Vietnamese accents ignored). Newest app logs (API calls, errors), one short line each, oldest first; values of secret-looking keys hidden. Also BIST's own lines: `BIST offline GET /path` for each request blocked by `offline`, `BIST mockApi 404 GET /path` for each mocked one |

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

### Device tools (in the bridge)

The bridge adds tools that run on the computer, for what the app cannot do itself. They work even before the app is up,
e.g. to grant a permission before the first start.

| Tool | Arguments | Does |
|---|---|---|
| `device_permission` | `app`, `permission`, `action?` (grant / revoke / reset), `platform?` | `xcrun simctl privacy` / `adb shell pm grant`, so the system dialog does not block a test. On iOS the system may restart the app: grant before it starts. The iOS simulator has no camera / notifications permission there: tap the dialog or test by hand |
| `device_open_url` | `url`, `platform?` | Opens a deep link / universal link / web page (`simctl openurl`, `am start -d`) |
| `device_push` | `app`, `payload` | Push notification to the app on the iOS simulator (`simctl push`) |
| `device_ocr` | `find?`, `platform?` | Screenshot of the whole device, text read by macOS Vision (Vietnamese + English), one line per text with its centre in pixels. For system dialogs, 3D scenes, video, maps. macOS only; the first call compiles a small helper and loads the model (about a minute) |

`platform` defaults to `android` when the bridge forwards to an Android device, else `ios`. Examples and limits:
[bridge.md](bridge.md#31-device-tools).

## Safety

- Anything that reaches the port can drive the app, so only turn the server on in test builds. Keep it on loopback
  (the default), or use a token when it is `shared`.
- Requests whose `Origin` header is not localhost are refused, so a web page open on the same machine cannot reach it.
- On a production server (`BistProvider.isProduction`), tests and steps marked `writes` are refused, the same as when a
  tester runs them. `app_info` tells the agent which server the app uses. The server's instructions ask the agent to
  check it first and only read on production.
- `read_file` reads only the files BIST wrote.
- What a test types into a password field (`obscureText`) is shown as `***` in step logs, `BIST|` lines, errors,
  `snapshot` and `screen`.
