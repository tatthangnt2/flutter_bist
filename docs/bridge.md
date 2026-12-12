# BIST MCP bridge (`bist_mcp`) – what it is and how to use it

English · [Tiếng Việt](vi/bridge.vi.md)

The bridge is a small program the AI agent starts on the computer. It lets an agent such as Claude Code, Cursor or Codex
drive a Flutter app that has BIST: run scripts, run steps it writes on the fly, read what is on the screen, and read
the app's logs. It also does what the app cannot do from the inside: grant system permissions, open deep links, send
push notifications, and read the text of the whole device screen (system dialogs included).

Tool reference: [mcp.md](mcp.md). Agent skill: [skills/bist-mcp/SKILL.md](../skills/bist-mcp/SKILL.md).

## 1. How it works

```text
 agent (Claude Code…)            computer                                device / simulator
 ────────────────────            ────────────────────────────            ─────────────────────────
  MCP over stdio  ─────────────▶  bin/bist_mcp.dart  ── HTTP ──────────▶  app: BistMcpServer :7357
                                  │  forwards app tools                   (run, run_steps, snapshot,
                                  │  runs device_* tools itself:           screen, logs, results…)
                                  │  xcrun simctl / adb / macOS Vision
                                  └─ adb forward (Android)
```

- Tools of the app (`app_info`, `run_steps`, `snapshot`…) are forwarded to the MCP server inside the app.
- Tools whose name starts with `device_` run on the computer and work even before the app starts.
- Only `dart:io` is used; no package to install besides flutter_bist itself.

## 2. Set it up

### 2.1. In the app (once)

The app must call `Bist.init` (dev / tester builds only) and start the MCP server, either in code or with a
`--dart-define`:

```bash
flutter run --dart-define=BIST_MCP_PORT=7357
```

```dart
await Bist.instance.serveMcp(); // port 7357, loopback only
```

Never turn the server on in a store build: whoever reaches the port can drive the app.

### 2.2. In the agent (once per project)

Run in the app project (it depends on flutter_bist, so `dart run flutter_bist:bist_mcp` finds the bridge):

| Agent | Command or config |
|---|---|
| Claude Code, Android | `claude mcp add bist -- dart run flutter_bist:bist_mcp` |
| Claude Code, iOS simulator | `claude mcp add bist -- dart run flutter_bist:bist_mcp --no-adb` |
| Cursor, Codex, others (`.mcp.json`) | `{"mcpServers": {"bist": {"command": "dart", "args": ["run", "flutter_bist:bist_mcp", "--no-adb"]}}}` |

Then restart the agent session so it loads the server. Check with `/mcp` (Claude Code): `bist` should be connected.

### 2.3. Options

| Option | Default | Use it when |
|---|---|---|
| `--port <n>` | `$BIST_MCP_PORT` or 7357 | The app uses another port |
| `--device <id>` | `$ANDROID_SERIAL`, else the only device | Several Android devices are connected |
| `--token <t>` | `$BIST_MCP_TOKEN` | The app's server has a token (`shared`) |
| `--host <h>` | `localhost` | A device on Wi-Fi: its IP (no adb forward then) |
| `--no-adb` | – | iOS simulator, desktop app |
| `--simulator <id>` | `booted` | Several iOS simulators are booted: the one the `device_*` tools use |
| `--out <dir>` | `$BIST_OUT` | Save snapshot files (`<dir>/snapshot/<platform>/<screen>.txt`) and `screenshot` `out` files ([MCP](mcp.md)) |

## 3. Use it

The agent calls the tools itself; you only ask in words, e.g. "open the Diary, add an entry and check it is saved".
A typical session:

1. `app_info`: which server the app uses. Stop if it is production.
2. `device_permission` (before the app starts) when the feature needs photos, location, microphone…
3. `snapshot` with `find` / `only`: only the lines asked for (`e3 button "Save" #save @120,640`), far fewer tokens than a screenshot; the whole screen is in its snapshot file (`--out`).
4. `tap_ref` or `run_steps` for a whole flow (`[{"cmd":"tap","text":"Diary"},{"cmd":"input","text":"Title","value":"Hi"}]`).
5. When a step fails: `logs` with `errors: true`, then `read_file` for the step log.
6. `screenshot` only when someone needs to see the screen; with `out` it is saved to a file and only the path comes back.

### 3.1. Device tools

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

## 4. When something goes wrong

| What you see | Why | Do |
|---|---|---|
| Only `device_*` tools, instructions say "not reachable" | The app is not running, or runs without the MCP server | Start it with `--dart-define=BIST_MCP_PORT=7357`. The other tools appear by themselves (no agent restart) |
| `HTTP 401 (wrong or missing --token)` | The server is `shared` with a token | Pass `--token` or set `BIST_MCP_TOKEN` |
| Android: "no Android device connected" in the bridge log | `adb devices` is empty, or adb not found | Start the emulator; set `ANDROID_HOME` |
| Steps fail with an empty screen | A system dialog covers the app | `device_ocr` to see it; `device_permission` before the next start |
| `device_ocr`: "Could not build the OCR helper" | Xcode command line tools missing | `xcode-select --install` |
| `device_*` on the wrong simulator | Several simulators booted | `--simulator <udid>` (`xcrun simctl list devices booted`) |

The bridge writes its own log to stderr (the agent usually shows it in its MCP log); stdout carries only MCP messages.

## 5. Limits

- One run at a time inside the app; long suites: `run` with `wait: false`, then `results`.
- `device_push` does not reach Android; `device_permission` cannot set camera / notifications on the iOS simulator.
- `device_ocr` needs macOS. On Android it reads `adb exec-out screencap`.
- Two apps at once (chat between two users): start two bridges with different `--port` and names (`bist-a`, `bist-b`).
