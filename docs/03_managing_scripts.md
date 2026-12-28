# Lesson 3. Managing scripts and good habits

*English* · [Tiếng Việt](vi/03_managing_scripts.md)

The last lesson shows how to save a script, put it into the app, share it, split it into several files when it gets long, and the habits that keep a script running across many builds of the app. The example script is [examples/lesson_habits.bist](examples/lesson_habits.bist). Finish [Lesson 2. Organizing scripts](02_organizing_scripts.md) before reading this one.

## 1. Save, put into the app, share

Usually you write a script, try it on the phone right away, fix it until it passes, then hand it to the developer to put into the next build. Everything you need is in the editor's menu:

| To | Choose | Result |
|---|---|---|
| Save the script to keep working on it | **Save** (another copy: **Save as…**) | The file `<id>.bist` |
| Open a script again | **Open project…** | |
| Run it now, without a new build | **View JSON for the app** (or the **JSON** button → **Copy**), then paste it into the app as in [4. Run and read the result](01_getting_started.md#4-run-and-read-the-result) | The app uses the script you pasted |
| Hand it to the developer to put into the app | **Save JSON for the app…** | The file `<id>.json`, which the developer puts in `assets/bist/` |
| Mark the official copy | **Publish…**, type your name | The script records who published it and when; the BIST box shows it under the script name |
| Send a group or a test to another script | **⋮** → **Export to a file…**; the receiver uses **⋮** → **Import from a file, below…** | A `.bist` file with only that item |
| Keep an unfinished test from running | **⋮** → untick **Include in the app's JSON** | The test stays in the file, its row says "not exported", and it is left out of the JSON |

The test **Delete an order (not finished)** in the example script has `export: false`: that is the unticked **Include in the app's JSON**. Remember that **Save** alone does not change the app: copy the JSON again or hand over the new JSON file. Firefox and Safari cannot write straight into a folder and download the files instead, so use Chrome or Edge.

## 2. Several files, find and replace

A long script is better kept as one file per component, screen and workflow, in the folders `components`, `screens` and `workflows` (see [Lesson 2, section 6](02_organizing_scripts.md#6-put-the-whole-project-together)). Click **Open folder…** to open a whole folder and see the whole project as one tree, with a dot on what is not saved. In an item's **⋮** menu, **Move to its own file…** splits the item off into its own file; **Save** writes every changed file.

<img src="images/bist_editor_folder.png" alt="BIST Editor with a project open: its folders and how many tests each item has" width="700">

When the app changes the text of a button, use the search (the magnifying glass beside Undo and Redo, or Ctrl/Cmd + Shift + F) to fix every place at once: type the old text, type the new text in **Replace** to preview each change, then **Replace All**.

<img src="images/bist_editor_search.png" alt="BIST Editor with the search open: Username replaced with Email, each change previewed" width="700">

A project gives one JSON file for the app, `<project id>.json`, with every item in it.

## 3. Good habits

Twelve habits that keep a script running again and again, on many builds of the app, without breaking data. Read them again before you hand a script over:

1. **Build the main flow first**: open the app, sign in, the main job, check the result. Add side cases later.
2. **One test checks one thing**, in 3–8 steps, with a name anyone understands.
3. **Every test has an `expect`**; check with `expect`, don't wait a fixed time with `wait`.
4. **At the start of a test, check the state first and act only when it is wrong** (see the example below).
5. **Give the sign-in test an `id`** so other tests can call it with `runTest`.
6. **Find elements by identifier** when there is one; when you find by text, `project.bist` must have `locale` set to the right language.
7. **Plain values go in `data`; passwords and verification codes come from `tc()`**, and are never written in the script.
8. **Mark `writes: true`** on tests that create or change data: BIST refuses to run them on the production server.
9. **Put wrong sign-in and sign-out tests at the end**: they end the session of the tests after them.
10. **Set `appIds` to the right version and publish with Publish…** so the tester knows which copy is running; on a new build of the app, run **Check scripts** first.
11. **Write what is used again once, in `components`**, and call it as a step; do not repeat it as a test inside each group.
12. **No group with a single item**: write that item directly, without the `suite` or `sequence` around it.

Habit 4 in the example script: the test **View orders** needs a signed-in user, but should not sign in again if someone is signed in already. The first step checks whether the orders screen is showing; if not, it runs the steps in `onError` (calling the sign-in test), and if those pass, the first step counts as passed:

```dart
signIn(user) => [
  nav('/login'),
  input(user, label: 'Username'),
  input('secret', label: 'Password'),
  tap('SIGN IN', type: WidgetType.button),
  expect(route: '/orders', timeout: 3000),
];

script('Good habits', id: 'lesson_habits', locale: 'en',
  appIds: {'android:com.example.flutter_bist_example': '1.0.0', 'ios:com.example.flutterBistExample': '1.0.0'},
  units: [
    test('Sign in', id: 'lesson_habits.sign_in', steps: signIn('alice')),
    test('View orders', id: 'lesson_habits.orders', steps: [
      expect(route: '/orders', timeout: 1000, onError: [runTest('lesson_habits.sign_in')]),
      expect('Order 1'),
    ]),
    test('Delete an order (not finished)', id: 'lesson_habits.delete', export: false, steps: [
      tap('Order 1'),
    ]),
  ],
);
```

`signIn(user) => [ … ];` at the top is a **helper function**: a named group of steps you use many times and call like a command (`signIn('alice')`). This is an advanced part and not required; `runTest` works too. A test that needs a person to do something by hand (for example a fingerprint scan) gets `manual: '<reason>'`: the result shows **Needs a tester** and does not count as a failure.

## 4. Common mistakes, where to learn more

Besides the run failures in [5. When a test fails](01_getting_started.md#5-when-a-test-fails), these are the mistakes you often meet when writing and loading scripts:

| You see | It means | What to do |
|---|---|---|
| The editor underlines in red, the error list gives a line and column | A syntax mistake: a missing comma or bracket, a wrong command name | Go to that line and column; look at the suggestions as you type |
| The editor warns "finds by text but no locale is set" | Finding by text without saying the language | Add `locale: 'en'` (or `'vi'`) at the top of the script |
| The editor warns `data "…" looks secret` | A value in `data` looks like a password | Take it out of `data` and use `tc()` |
| Pasting the JSON into the app shows red text and does not save | The script has a mistake | Fix it in the editor and copy again |
| The script shows "Not applicable" | `appIds` does not have this app | Add the right app id to `appIds` (ask the developer) |
| A warning about another version | The script was written for another version | It still runs; run **Check scripts**, fix the broken steps, update `appIds` |
| Tests are **Blocked** | The script's preparation (`pre`) failed | Fix the preparation first |
| A test is refused on Production | It has `writes: true` | That is intended; run it on a test server |
| `runTest` says there is no such test | A wrong `id`, or the test has **Include in the app's JSON** unticked | Fix the `id`, or tick it again |

Learn more: every command and option (loops, random numbers, asking the tester for an OTP code, simulating a lost connection…) in [Commands](references/scripts.md#5-commands); writing scripts in TypeScript or Dart, the command line and the JSON format in [Writing scripts](references/scripts.md); the optional AI assistant in the editor, which writes or fixes steps for you, and how to turn it on in [4.1. BIST Editor (no installation)](references/scripts.md#41-bist-editor-no-installation).

---

You have finished the lessons. Back to [Documents](../README.md#documents).
