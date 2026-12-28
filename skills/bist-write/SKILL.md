---
name: bist-write
description: Write, split or tidy the BIST test scripts (`.bist` files) of a Flutter app that has flutter_bist – choose between Components, Screens and Workflows, reuse steps such as signing in, find widgets by Key, export the JSON and check that the script runs. Use when asked to "write a BIST script for …", "add tests for this screen / flow", "turn these test cases into BIST", "tidy the scripts", or when reviewing `.bist` files.
---

# bist-write – write BIST scripts

English · [Tiếng Việt](../../docs/vi/skills/bist-write/SKILL.md)

Reference: `docs/references/scripts.md` of flutter_bist (every command and option), `docs/02_organizing_scripts.md` (the tree of a
project), `docs/examples/project` (a project to copy from). To run scripts and read the screen, use the skill
[bist-mcp](../bist-mcp/SKILL.md). Install: copy this folder to `.claude/skills/` of the project (or your agent's skills folder).

`<flutter_bist>` below is the folder of the package: `rootUri` of `flutter_bist` in the app's `.dart_tool/package_config.json`.

## Before you write
1. Open the project: the folder with `project.bist`. Read `components/`, `data.bist`, `setting.bist`, and one file like the one you
   will write. **Use the functions and tests that are already there.**
2. Learn **what to check** from the issue, the test cases and the code: routes, API calls, limits, what the user must see at the end.
3. Learn **how to find each widget** from the running app (`snapshot` of bist-mcp), not from the code: texts are translated, some widgets
   show only under a condition. Can't run the app? Write from the code, and say which steps have not been run.
4. Check the server (`app_info`). On production, do not run tests that create or change data.

## Where it goes

| Folder | One file is | Checks |
|---|---|---|
| `components/` | What several tests use again: signing in, signing out, a shared input field. Functions many files share are in `common.bist` | The part by itself |
| `screens/` | One screen | Its components, how they work together, going to another screen and back, sending the app to the background |
| `workflows/` | One business flow | The main flow to its goal, then the other flows: refused, canceled, no network, server error |
| `api/` | Functions with `mockApi` | – |

Values the tests share go in `data.bist`, choices before a run in `setting.bist`. Put nothing else beside `project.bist`. `script(…)` is only in
`project.bist`; every other file holds one `suite(…)`, `sequence(…)` or `test(…)`, or only functions. Write `.bist` files only; the JSON is exported.

## Rules for the tree
1. **What is used again is a component.** Signing in, opening a screen, cleaning up: write it once in `components/`, as a function (called by
   name) or as a test with an `id` (called with `runTest`), and call it as a step. Do not make it a test inside each file: no test "The right
   account is signed in" at the top of a group.
2. **Every test prepares itself.** Its first step calls the shared sign-in, which does nothing when the right user is already signed in, so
   any test can be run alone:

   ```dart
   // components/common.bist
   login(userName) => if (env.userName != userName) {
     signIn(userName), // steps of this app: sign out first when needed, fill in the form
   };
   ```

   Adapt the inside to the app: `env.userName` works when the app's provider returns it; otherwise check a widget only that user sees.
   Tests of signing in, signing out and forgotten passwords do not call it.
3. **No group with a single item.** A `suite` or `sequence` has two items or more. With one, take the group away: a file with one test is
   `test(…)` itself, a file whose only item is a sequence is that `sequence(…)`. Do not wrap everything in a suite "Tests" either.
   Keep the clearer name, and the `id` that `runTest`, `needs` or `order` use; move `tags`, `writes`, `locale`, `data`, `pre` and `after` to what stays.
   Only two exceptions: the groups Components, Screens, Workflows that BIST makes, and a ready-made `components.input(…)`, which must be inside a suite.
4. **`suite` when the items do not need each other, `sequence` when each needs the one before.** `pre` / `after` of a suite run around **each**
   item directly in it, those of a sequence run once. So taking a level away can change how often they run: check it.
5. **One test checks one thing**, in about 3 to 8 steps, with a name a tester understands. `id`: `<file>.<what>`, unique in the project.
6. Mark the main flow with `tags: ['main']`; that is what a quick test runs.

## Rules for the steps
1. **Find by Key** (`id`). No Key yet: ask for a `ValueKey('<screen>-<what>')` in the app, or add it if you may change the app. Use a visible text only for what the
   test typed itself, with [`arb.<key>`](../../docs/references/scripts.md#arb), or when `locale` is set.
2. **Every test has an `expect`** for the result the user sees, and `expectLog` for the API call that matters. Wait with `expect(…, timeout: …)`, not `wait(…)`.
3. `nav('/route')` to the closest screen instead of tapping through others; keep one flow that taps its way from the home screen.
4. **Data the test creates** has `{{now}}` in its name, the test has `writes: true`, and `after` deletes exactly that data, also when the test failed halfway.
5. Do not count on what earlier tests left: empty a field before checking that it is empty.
6. Plain values in `data.…`. Passwords, codes and tokens never in a script: `tc('group', 'field')` or `env.<name>`.
7. Server errors and no network: `mockApi(…)`, `offline()`, then `resetApi()`.
8. A check that fails because the app is wrong stays as it is. Report the bug; do not loosen the check to make it pass.

## Example

```dart
// screens/note.bist
import '../components/common.bist'; // login(…), deleteNote(…)

suite('Note', id: 'note', units: [
  test('Save is off while the note is empty', id: 'note.empty', steps: [
    login(data.staff),
    nav('/notes/new'),
    input('', id: 'note-text'),
    expect(id: 'note-save', enabled: false),
  ]),
  test(
    'Save a note',
    id: 'note.save',
    tags: ['main'],
    writes: true,
    steps: [
      login(data.staff),
      nav('/notes/new'),
      input('BIST {{now}}', id: 'note-text'),
      tap(id: 'note-save'),
      expectLog('POST /notes 20', timeout: 10000),
      expect('BIST {{now}}', timeout: 5000),
    ],
    after: deleteNote('BIST {{now}}'),
  ),
]);
```

## Check your work

```bash
node <flutter_bist>/bin/bist.mjs --format <project folder>
node <flutter_bist>/bin/bist.mjs <project folder> <output folder>
```

1. Format, then export the way the app does it (its docs may add `--dart <file.dart>`). Fix every error; read the warnings.
2. With bist-mcp: `check_scripts` on the screen, then `run` the new tests one by one, then the whole file from a clean state (signed out).
3. When you only moved things around: the number of tests, their ids and their steps are the same before and after.
4. Commit the `.bist` files and the exported files together, only when asked to.

Before you hand it over, read the tree once: is a group left with one item, is a shared part copied, does a test need another one to have run?

## Report
Say which files changed, how many tests were added, which ones ran and passed, which failed and why (app bug or script), and which were not run.
