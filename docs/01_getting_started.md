# Lesson 1. Getting started

*English* · [Tiếng Việt](vi/01_getting_started.md)

This lesson takes you from knowing nothing about BIST to writing, running and reading the result of your first test, in about 20–30 minutes. You practise on the demo app in the `example/` folder of flutter_bist: a login screen (a **Username** field, a **Password** field and a **SIGN IN** button) and a list of orders. Words in bold in this lesson are exactly what the screen shows.

## 1. What a test script is

Say you test the login by hand in four steps:

| Step | Action | Expected result |
|---|---|---|
| 1 | Open the login screen | The login screen shows |
| 2 | Type `alice` into the **Username** field | The field shows what you typed |
| 3 | Leave the **Password** field empty | The password field is empty |
| 4 | Tap **SIGN IN** | The message **Please enter your username and password.** shows |

A test script is this table, written again as lines of commands so that BIST does the work for you on the real app. Each row of the table becomes a **step**; a group of steps that checks one thing is a **test**; tests are put in **groups** (suites) by component, screen and business flow, and together they make the **script** of the app. You write it once, and after that you only tap run: BIST tells you which tests passed, which failed and at which step, with a screenshot taken at the moment of the failure.

You don't need to know how to program. You only need to know what you want to check, how to do it and what the right result looks like. Write the table of actions first, as above, then turn it into a script.

## 2. Open BIST Editor and an app with BIST

You need two things: BIST Editor to write the script, and an app with BIST to run it. The flutter_bist folder you get from the developer (or download yourself as in [Step 1. Install](../README.md#step-1-install)) has both.

1. In the flutter_bist folder, double-click `bin/editor.html` to open it in Chrome or Edge. That is BIST Editor; there is nothing else to install.
2. Click **New project…** and type the app's name when asked **Project name (e.g. My App):**, for example `Demo`. The editor makes a project with three groups of tests: **Components** (what other tests use again), **Screens** (each screen) and **Workflows** (each business flow). Each group has one sample item with a test, **Test 1**. On the left is the tree of tests (the **Testcase** tab), on the right the code of the selected item, and below it the list of errors:

   <img src="images/bist_editor.png" alt="BIST Editor: the tree of tests on the left, the code on the right, the errors below" width="700">

3. Ask a developer to install the demo app on a simulator or a phone (they run `cd example && flutter run`). An app with BIST has a floating **BIST** button in a corner of the screen.
4. Tap the **BIST** button: the BIST box opens with three parts, **Test script**, **Test result** and **Test data**. Tap **‹** to close it.

   <img src="images/bist_board.png" alt="The BIST box in the app: Test data, Test script, Test result" width="220">

A real project app only has the **BIST** button in builds made for testing; if you don't see it, ask a developer.

## 3. Write your first test

Now turn the table of section 1 into a test. It checks the login screen, so it belongs in **Screens**. In the tree on the left, select **Screen 1**, click **⋮**, then **Rename**, and name it `Login`; select the test **Test 1** inside it and rename it `Empty password` in the same way. In the code on the right, delete the line `expect('Hello')` that is there already and write the steps from the table, one command per line, each ending with a comma. The editor suggests commands as you type, and underlines mistakes in red and says what is wrong:

<img src="images/bist_editor_errors.png" alt="BIST Editor underlines mistakes in red, lists the errors with their lines, and suggests commands while you type a command name" width="700">

When the list of errors has no red line left, click **Save** and choose an empty folder for the project; the editor puts all its files there, and the screen you just wrote is in `screens/screen_1.bist`. The file now looks like this:

```dart
suite(
  'Login', // name of the screen, shown in the BIST box
  id: 'screen_1', // screen id, not used by anything else
  units: [ // the tests of this screen
    test(
      'Empty password', // test name
      id: 'screen_1.1', // test id, not used by any other test
      steps: [ // the steps, run from top to bottom
        nav('/login'), // open the login screen
        input('alice', label: 'Username'), // type alice into the Username field
        input('', label: 'Password'), // leave the Password field empty
        tap('SIGN IN', type: WidgetType.button), // tap the SIGN IN button
        expect('Please enter your username and password.'), // this message must show
      ],
    ),
  ],
);
```

What is true for the whole project is in one place, the file `project.bist`. Click the project name, the top row of the tree, and add the lines `locale` and `appIds`:

```dart
script(
  'Demo', // project name
  id: 'project',
  locale: 'en', // language of the screen texts the steps look for
  appIds: { // which app and version the tests are written for
    'android:com.example.flutter_bist_example': '1.0.0', // Android build
    'ios:com.example.flutterBistExample': '1.0.0', // iOS build
  },
);
```

The text after `//` is a comment for the reader, and BIST ignores it; you don't need to type it. The editor writes everything around it for you; you only write what goes inside `steps: [ … ]`. The example [examples/lesson_login.bist](examples/lesson_login.bist) has all of this in a single file, so it can be tried on its own. [Lesson 2](02_organizing_scripts.md) tells what the other groups and folders of the project are for. Sample items you don't use yet can stay or be deleted; if they stay, running the whole project reports a failure there.

In this example you make a script that tests the Android app whose app id is `com.example.flutter_bist_example` and the iOS app whose id is `com.example.flutterBistExample`, both written for version 1.0.0. On an app with another id, BIST does not run the script and shows **Not applicable**. On the right app with another version, even a newer one, BIST still runs it and shows a warning, because the screens may have changed since the script was written.

The steps of the test **Empty password**:

1. **Open the login screen** with `nav('<route>')`. A route is the path to a screen, set by the design or by the developer; here it is `'/login'`.
2. **Type into a field** with `input(<value>, <how to find the field>)`. Here BIST types `'alice'` into the field labelled `'Username'`, then types `''` (nothing) so that the `'Password'` field is empty. What was in the field before is always replaced.
3. **Tap the SIGN IN button** with `tap(<label>, type: <kind of element>)`. `type: WidgetType.button` tells BIST to look for a button; you need it when the same text also shows somewhere else, otherwise you can leave it out.
4. **Check the expected result** with `expect(<text that must show>)`. BIST waits until the screen shows `'Please enter your username and password.'`; if it does not, the step fails and so does the test.

The text in a command must be **exactly** the text on the screen, including capital letters and the full stop at the end. If the developer gave the element an **identifier** (a Key), find it by that instead, for example `tap(id: 'login-submit')`, because a Key does not change when the wording or the language changes. A button with only an icon is found by the icon's name, for example `tap(icon: 'add')`. Every command waits up to 5 seconds for its element; for a slower app add `timeout:` (in milliseconds), for example `expect(route: '/orders', timeout: 15000)` waits up to 15 seconds for the orders screen.

Other commands (go back, long-press, swipe, check that something is gone…) and every option: [Commands](references/scripts.md#5-commands).

## 4. Run and read the result

To run the script right away, without waiting for the developer to make a new build, copy it from the editor and paste it into the app:

1. In the editor, click **JSON** at the top right, then **Copy**.
2. In the app, tap the **BIST** button, tap **⚙** at the top right of the box, then tap the first row, **BIST v…**. The list of script sources opens; at first it only has **In the app (default)** (the scripts built into the app):

   <img src="images/bist_sources.png" alt="The list of script sources in Settings" width="220">

3. Tap **+ Add**. Fill in **Name** (for example `Lessons`), paste into **URL or script JSON**, leave **Use it now** ticked and tap **Save**. If the script has a mistake, the box shows it in red and does not save:

   <img src="images/bist_add.png" alt="Adding a script source: Name, URL or script JSON, Use it now" width="220">

4. Tap **‹** twice to go back to the BIST box. Under **Test script**, open **Demo** → **Screens** → **Login**, then tap **▶** on the row **Empty password**.
5. A popup shows the test that will run. Keep **Screenshot on failure** ticked and tap **Run**:

   <img src="images/bist_run.png" alt="The run popup: Screenshot on failure, Cancel, Run" width="220">

6. The BIST box closes, and the app types and taps by itself; don't touch the screen while it runs. When it is done, tap the **BIST** button again: under **Test result** there is a row for this run with the number of tests passed, failed and skipped, and the time. Tap the row to see each test, and a test to see each step.

This run has 1 test passed. Now change the last line to `expect('Wrong password.'),`, copy and run again: the test fails at the last step, with a screenshot that shows **Please enter your username and password.** You have now seen both a pass and a failure; remember to change the line back.

After changing a script, copy the JSON and **Save** the source again, or the app keeps running the old version. Once the developer has built the script into the app (**In the app (default)**), you skip steps 1–3.

## 5. When a test fails

A failed test does not always mean the app has a bug. Open the failed test under **Test result**, read the failed step, the error message and the screenshot, then compare:

| Message, what you see | Usually because | How to fix it |
|---|---|---|
| Element not found | The text in the command differs from the screen (capitals, full stop, language) | Make the text exactly the same, or find by identifier |
| Several elements found | The text shows in several places | Add `type:`, or `inside: '<text of the row that holds it>'` |
| Timed out | The app or the server is slow | Raise `timeout:` |
| The screenshot shows another screen | The test before left another screen open | Add `nav(…)` at the start of the test |
| Right screen, wrong result | **Maybe a bug in the app** | Do it again by hand to be sure, then report it with the test name, the failed step, the screenshot and the app version (in the title bar of the BIST box) |

When there is a new build of the app, before running the whole script, open the screen you test, open the BIST box and tap **Check scripts** to see which steps no longer find their element on that screen.

---

Next: [Lesson 2. Organizing scripts](02_organizing_scripts.md).
