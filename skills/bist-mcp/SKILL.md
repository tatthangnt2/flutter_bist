---
name: bist-mcp
description: Test a feature or a multi-step flow of a Flutter app that has flutter_bist, through the `bist` MCP server (bridge bin/bist_mcp.dart) – read the screen as text, run steps in one call, read app errors, time frames, grant system permissions, open deep links, read system dialogs by OCR – then report pass / fail with evidence. Use when asked to "check this feature on the simulator", "run the BIST script …", "test the flow …", or when debugging a screen of an app with BIST.
---

# bist-mcp – test a Flutter app through the BIST bridge

English · [Tiếng Việt](../../docs/vi/skills/bist-mcp/SKILL.md)

Guide and tool reference: `docs/references/mcp.md` of flutter_bist (MCP Server in the app, MCP Bridge on the computer). Install: copy this folder to `.claude/skills/`
of the project (or your agent's skills folder).

## Before you start
1. The `bist` MCP server must be connected. If it is missing, tell the user to run in the app project
   `claude mcp add bist -- dart run flutter_bist:bist_mcp` (iOS simulator: add `--no-adb`) and restart the session.
2. If only `device_*` tools are listed, the app is not up: ask the user to start it with
   `--dart-define=BIST_MCP_PORT=7357` (or start it yourself if allowed). The other tools then appear by themselves.
3. Call `app_info`. If `production` is true: do not run steps that create or change data; tell the user.
4. If the feature needs a system permission (photos, location, microphone, contacts…), call `device_permission`
   **before** the app starts – BIST cannot tap system dialogs. On the iOS simulator camera / notifications cannot be set
   this way: read the dialog with `device_ocr`, ask the user to answer it, or mark that part "tested by hand".

## Steps
1. **Existing script**: `list_scripts` → `run` (long suite: `wait: false`, then `results`). Report each test's status and error.
   A script with `settings` (the outline shows them with their defaults): pass the values the user wants, e.g.
   `run` with `settings: {"account": "review"}`. "Blocked" = a `pre` unit, or a test
   named in `needs`, did not pass (report that one's error, once); `tags: ["DN-001"]` = only the tests with these tags;
   `mode: "quick"` = only the main scenarios (a new build, a first look), `"deep"` = also tests BIST makes from the forms:
   ask first, they create data; judge each `review` result from its note; "Not applicable" = the script is for another app (`app_info` → `appId`). Mention `warnings` (old format,
   another version).
2. **A flow described in words**:
   - `snapshot` – the screen as lines with refs, e.g. `e3 button "Save" #save @120,640`. Ask with `find` (what the code
     says should be there) or `only: "button,input"`; without them it gives buttons and inputs only. The whole screen is
     in the file it names (bridge `--out`): read it only when needed. `diff: true` for data that changed. A card line
     `button "Name · Admin · …" #me-card`: find it by `id`, with `label` + `match: "contains"`, or `inside: "me-card"`.
     A Key with a data id (`#lab-job-482`): `{"id":"lab-job-","match":"contains"}` (or `regex`), not the number.
     `inside: "<text>"` means the closest card / list row around that text.
   - Write a script screen by screen: `nav` to the closest route, one `snapshot`, the steps of that screen in one
     `run_steps` (it ends with the screen it reached), then the next screen; at the end `run` the whole script once.
   - `check_scripts` (or the `scripts:` line of `snapshot`): steps of saved scripts that would fail on this screen.
   - Act: `tap_ref` (returns the new snapshot) or `run_steps` with several steps at once, e.g.
     `[{"cmd":"tap","label":"Diary"},{"cmd":"input","label":"Title","value":"Hi"},{"cmd":"tap","label":"Save"},{"cmd":"expect","label":"Saved"}]`.
     Find by `id` (the `Key` in the snapshot line, `#save`) first; texts change with the language. Use `label` only when
     the suite / case sets `locale` (`run_steps` takes `locale: "vi"`; `app_info` shows the app's). A text step that fails
     in another language says so. Steps that create / change data: `writes: true`. Keys: the command in `cmd`; `input` types `value` into the field
     found by `label` / `id`; `runTest` takes `script`; `nav` takes `path`. A wrong step is not run: the answer names the
     step and the right key – fix and call again.
   - Network: `offline` / `mockApi` end with the `run_steps` call; to keep them across calls add `"keep": true` and end
     with `{"cmd":"resetApi"}` (`app_info` shows what is kept under `network`). Blocked / mocked requests show in `logs`.
     `mockApi` `body` may be a JSON object.
   - `expectLog` after an optional step (a dialog that may show): `"since": "case"` or the step number of the action.
   - Check every expected result with `expect` (or a new `snapshot`).
   - On a failure: `logs` with `errors: true` (API errors, exceptions; `find: "<text>"` to filter), then `read_file` on
     the step log. Stop the flow.
   - App test toggles (`app_info` → `toggles`): `{"cmd":"toggle","id":"<id>","on":true}`. `{"cmd":"snapshot"}` in a
     saved script stores the screen's elements next to its screenshots (for testers' bug reports).
3. **Outside the app**:
   - System dialog, 3D scene, video, map: `device_ocr` (optionally `find`) reads the text of the whole device screen.
   - Deep link: `device_open_url`. Push on the iOS simulator: `device_push`.
4. **Smoothness**: `run_steps` with `{"cmd":"perf","mode":"start"}`, the scroll / open steps, then
   `{"cmd":"perf","mode":"stop","maxP90Ms":16}`. Numbers from a simulator or a debug build only compare before / after.
5. **Screenshot** (`screenshot`) only as evidence of a visual bug or when the user wants to see the screen (~2,600 tokens each); `out` saves it to a file and returns only the path.

## Report
One row per check; no logs or trees pasted:

| Check | Result | Notes (failed step, error, numbers) |
|---|---|---|

Add: the server from `app_info`, the BIST run folder (`results`), and screenshots as files if any. A flow that passed
and will be reused: suggest saving its steps as a BIST script, with the case ids in `tags`.

## Saving a flow as a script
The root is a `BistScript` (`"bist": "1.0"`) with `appIds` (`{"android:<package>": "<version>"}`), `data`, `settings`, `pre` /
`after` units and `units`. Habits:
- Build the tree along the main flow; side cases next to the step they start from.
- Give the main login case an `id` (`login.main`) so others call it with `runTest`; put it in the script's `pre` when all
  tests need a signed-in user.
- Wrong-login and log-out cases at the end of the script (they lose the session; each new login asks for a code again).
- At the start (in `pre`) check the state – account, language, server – and fix it only when wrong
  (`expect` … `onError: [runTest('login.main')]`).
- Find by Key; plain values in `data` (`{{data.key}}`), passwords / codes only with `tc()`.
- 3–8 steps per case. Old files (root `BistSuite`): `dart run flutter_bist:migrate <file or folder>`.

## Rules
- Text before images: `snapshot` / `screen` / `device_ocr` first.
- Never type real passwords or tokens; use the app's test data (`{{tc:…}}`) or what the user gives for test accounts.
- Do not change app code, open issues or commit unless asked.
- Long sessions: run the testing in a subagent so screenshots and logs stay out of the main context; it returns only the report table.
