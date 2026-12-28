# Contributing to flutter_bist

Bug reports, ideas, documents and code are all welcome, in English or Vietnamese.

- **A bug**: open an issue with the smallest script that shows it, the `BIST|{...}` lines of the run and the output of `flutter --version`.
- **An idea**: open an issue that says what you want to test and what stops you today, before you write a large change.

## Set up

You need Flutter (the version is in [`ci.yml`](workflows/ci.yml)) and Node 22.

```bash
git clone https://github.com/tatthangnt2/flutter_bist.git
cd flutter_bist && flutter pub get
cd example && flutter pub get && flutter run -d chrome
```

## Before a pull request

```bash
dart format .
flutter analyze && flutter test
(cd example && flutter test)
```

When you change BIST Editor or the command line, edit `tools/editor/`, never `bin/editor.html`, `bin/bist.mjs` or `bin/bist.d.ts`,
which are built from it:

```bash
cd tools/editor && npm ci
npm run build && npm run check && npm test
```

- A new command or option comes with a test, and is described in [`docs/references/scripts.md`](../docs/references/scripts.md)
  and in the Vietnamese page beside it. If you only write one of the two languages, say so and we translate the other.
- No data of real apps or people in scripts, tests, pictures or documents.
- Commit messages follow [Conventional Commits](https://www.conventionalcommits.org).

## Where things are

| Path | |
|---|---|
| `lib/flutter_bist.dart` | The only public library: everything below is exported from it |
| `lib/src/bist.dart` | `Bist` (runner, script sources), `BistSource`, `BistVersion` |
| `lib/src/unit.dart` | Script tree: `BistUnit` / `BistCase` / `BistSuite` / `BistSequence`, validation |
| `lib/src/script.dart` | Script root `BistScript` (apps, publish info, `data`, `settings`, `pre` / `after` units), `BistSetting`, old-format conversion – part of `unit.dart` |
| `lib/src/action.dart` | Script actions: `BistAction`, the `<Command>BistAction` classes and the command names (`tap`, `input`, …) – part of `unit.dart` |
| `lib/src/provider.dart` | `BistProvider`, `BistToggle`, `BistNavigatorObserver` |
| `lib/src/bist_view.dart` | `BistView`, `BistView.overlay`, `BistView.units` / `BistView.results`, `BistView.theme`, `BistSettingItem` |
| `lib/src/localizations.dart` | `BistLocalizations` (texts of `BistView`), `BistLocalizationVi`, `BistLocalizationsDelegate` |
| `lib/src/mcp.dart` | MCP Server inside the app (`BistMcpServer`) |
| `lib/src/testcase.dart`, `lib/src/component.dart` | `Bist.testcase`, `Bist.components`: the test case library as functions |
| `icon/` | BIST logo (680 × 304) and icon (128 × 128); `BistLogo` / `BistIcon` draw the same in Flutter |
| `tools/editor/` | Sources of the editor and the TS library: `editor.html`, `bist.ts`. `npm run build` writes `bin/` |
| `bin/` | Built editor (`editor.html`), command line (`bist.mjs`), types (`bist.d.ts`) – committed, CI checks they match the sources |
| `bin/bist_mcp.dart` | MCP Bridge for agents (stdio → the app's MCP Server) with the `device_*` tools |
| `skills/bist-mcp/`, `skills/bist-write/` | Agent skills: testing an app through the bridge, writing scripts |
| `docs/` | Documents (English); `docs/vi/` the same in Vietnamese; `docs/images/` pictures |
| `example/` | Demo app and script; `example/bist/` tests BIST Editor itself (`npm run test:ui` in `tools/editor`) |

## Branches

`main` holds the released code (apps take it with `ref: main`), `develop` the work for the next release.

- Work: a branch from `develop`, a pull request into `develop`, **Squash and merge**.
- Release: a pull request `develop` → `main`, **Create a merge commit**, then `main` → `develop` the same way.
- Urgent fix: a branch `hotfix/*` from `main`, a pull request into `main`, **Create a merge commit**, then `main` → `develop`.
