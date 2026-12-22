# Lesson 2. Organizing scripts

*English* · [Tiếng Việt](vi/02_organizing_scripts.md)

A script usually has pre-conditions and many actions that repeat. To keep it short and easy to change, you can group the tests of one feature, run tests that depend on each other in the right order, call an existing test again instead of copying it, share data, prepare before and clean up after.

This lesson takes the login script of [Lesson 1. Getting started](01_getting_started.md) and adds to it, one part per section, until it covers the whole login screen of the demo app: wrong sign-in, correct sign-in, sign out, switch account. The complete script is [examples/lesson_organize.bist](examples/lesson_organize.bist); copy it in and it runs.

Every piece of code below keeps the outer `script(…)` so you can see where the new part goes. The comment `// new` marks what was just added, and `// …` marks a part that stays the same and is left out.

## 1. Groups and groups in order

Lesson 1 has a single test, **Empty password**. Now add the test **Wrong password**. The two have nothing to do with each other, and when one fails the other should still run, so put them in a **group** (suite).

Next comes signing out. You can only sign out after signing in, so the tests **Sign in as admin** and **Sign out** go in a **group in order** (sequence): BIST runs them from top to bottom, and when one fails the rest are skipped.

```dart
main() => script(
  'Login screen',
  id: 'lesson_organize',
  locale: 'en',
  appIds: {
    'android:com.example.flutter_bist_example': '1.0.0',
    'ios:com.example.flutterBistExample': '1.0.0',
  },
  units: [
    suite( // new: a group of independent tests
      'Wrong sign-in',
      id: 'lesson_organize.wrong',
      units: [
        test( // the test from Lesson 1
          'Empty password',
          id: 'lesson_organize.wrong.empty_password',
          steps: [
            nav('/login'),
            input('alice', text: 'Username'),
            input('', text: 'Password'),
            tap('SIGN IN', type: WidgetType.button),
            expect('Please enter your username and password.'),
          ],
        ),
        test( // new: runs even if the test above fails
          'Wrong password',
          id: 'lesson_organize.wrong.password',
          steps: [
            nav('/login'),
            input('alice', text: 'Username'),
            input('x', text: 'Password'),
            tap('SIGN IN', type: WidgetType.button),
            expect('Wrong password.'),
          ],
        ),
      ],
    ),
    sequence( // new: a group of tests that must run in order
      'Sign out, switch account',
      id: 'lesson_organize.sign_out',
      units: [
        test(
          'Sign in as admin',
          id: 'lesson_organize.sign_in.admin',
          steps: [
            nav('/login'),
            input('bob', text: 'Username'), // demo app: bob is an admin, any other name is staff
            input('secret', text: 'Password'), // the demo app accepts this password
            tap('SIGN IN', type: WidgetType.button),
            expect('(Admin)', match: TextMatch.contains), // a line that contains (Admin) shows
          ],
        ),
        test( // skipped if the test above fails
          'Sign out',
          id: 'lesson_organize.sign_out.logout',
          steps: [
            tap(icon: 'logout'),
            expect('SIGN IN'),
          ],
        ),
      ],
    ),
  ],
);
```

After signing in, the demo app shows the line **Signed in as bob (Admin)**. `match: TextMatch.contains` lets the step compare only part of a line.

In the editor, select a test in the tree and click **⋯** → **Add suite below** to add a group right below it; when a group is selected, this item is **Add suite inside** (adds it inside the group). Add tests with **Add test below** or **Add test inside** the same way. For a group in order, change `suite(` to `sequence(` in the code. When you select a group, the code on the right shows only that group:

<img src="images/bist_editor_suite.png" alt="BIST Editor with a group selected: the code on the right shows only that group" width="700">

In the BIST box, each group is a row with its own **▶**. If you run only the test **Sign out**, BIST first runs **Sign in as admin**, which comes before it.

## 2. Calling a test again

Now add the test **Sign in with another account**: after signing the admin out, sign in as staff and check that admin rights are gone. The sign-in steps start to repeat in many tests. Instead of copying them, put them in a group **Correct sign-in**, give each test an `id`, and call `runTest('<test id>')` wherever you need it. When the login screen changes, you fix only one place.

```dart
main() => script(
  'Login screen',
  id: 'lesson_organize',
  // … locale, appIds as in section 1
  units: [
    // … the Wrong sign-in group as in section 1
    suite( // new: sign-in tests for other tests to call
      'Correct sign-in',
      id: 'lesson_organize.sign_in',
      units: [
        test( // moved here from the group in order
          'Sign in as admin',
          id: 'lesson_organize.sign_in.admin',
          steps: [
            nav('/login'),
            input('bob', text: 'Username'),
            input('secret', text: 'Password'),
            tap('SIGN IN', type: WidgetType.button),
            expect('(Admin)', match: TextMatch.contains),
          ],
        ),
        test( // new
          'Sign in as staff',
          id: 'lesson_organize.sign_in.staff',
          steps: [
            nav('/login'),
            input('alice', text: 'Username'),
            input('secret', text: 'Password'),
            tap('SIGN IN', type: WidgetType.button),
            expect('(Staff)', match: TextMatch.contains),
          ],
        ),
      ],
    ),
    sequence(
      'Sign out, switch account',
      id: 'lesson_organize.sign_out',
      units: [
        test(
          'Sign out',
          id: 'lesson_organize.sign_out.logout',
          steps: [
            runTest('lesson_organize.sign_in.admin'), // new: call the test Sign in as admin
            tap(icon: 'logout'),
            expect('SIGN IN'),
          ],
        ),
        test( // new
          'Sign in with another account',
          id: 'lesson_organize.sign_out.switch',
          steps: [
            runTest('lesson_organize.sign_in.staff'), // call the test Sign in as staff
            notExpect('(Admin)', match: TextMatch.contains), // admin rights are gone
          ],
        ),
      ],
    ),
  ],
);
```

You can give an `id` to a test or to a whole group (suite, sequence); calling a group's `id` runs every test in it. An `id` must be unique and use only letters without accents, digits, dots, dashes and underscores; name it `<script>.<group>.<test>` so it is easy to find.

When the called test fails, the `runTest` step fails too. A called test can call another one, up to 5 levels deep. In the editor, hold Cmd (macOS) or Ctrl (Windows) and click the id in `runTest('…')` to go to that test.

## 3. Shared data

The names `alice` and `bob` are spread over many tests. Write them once in the `data` of `script(…)`, then read them in a step with `dataValue('<key>')`. To let the tester choose a value before each run, add `settings` with the same key as in `data`:

```dart
main() => script(
  'Login screen',
  id: 'lesson_organize',
  // … locale, appIds as in section 1
  data: { // new: data shared by every test
    'admin': 'bob', // admin account
    'staff': 'alice', // staff account
  },
  settings: [ // new: asked before every run
    BistSetting.choice(
      'staff', // the data key it replaces
      'Staff account', // label in the run popup
      ['alice', 'carol'], // the values to choose from
      'alice', // default value
    ),
  ],
  units: [
    // … the Wrong sign-in group: 'alice' becomes dataValue('staff')
    suite(
      'Correct sign-in',
      id: 'lesson_organize.sign_in',
      units: [
        test(
          'Sign in as admin',
          id: 'lesson_organize.sign_in.admin',
          steps: [
            nav('/login'),
            input(dataValue('admin'), text: 'Username'), // new: instead of 'bob'
            input('secret', text: 'Password'),
            tap('SIGN IN', type: WidgetType.button),
            expect('(Admin)', match: TextMatch.contains),
          ],
        ),
        test(
          'Sign in as staff',
          id: 'lesson_organize.sign_in.staff',
          steps: [
            nav('/login'),
            input(dataValue('staff'), text: 'Username'), // new: instead of 'alice'
            input('secret', text: 'Password'),
            tap('SIGN IN', type: WidgetType.button),
            expect('(Staff)', match: TextMatch.contains),
          ],
        ),
      ],
    ),
    // … the Sign out, switch account group as in section 2
  ],
);
```

When you tap **▶**, the run popup has a new field, **Staff account**; choose **carol** and tap **Run**, and every `dataValue('staff')` gets `carol`. Besides a list of choices there is a text field, `BistSetting.text(…)`, and a switch, `BistSetting.toggle(…)`, also written in `settings`.

**Never write passwords or verification codes in a script**, because anyone who opens the file can read them. The demo app accepts the password `secret`, so the example writes it as is. A real app has its own test data, read with `tc('<group>', '<field>')`, for example `input(tc('Admin', 'password'), text: 'Password')`; ask the developer for the group and field names.

## 4. Check and prepare before testing (pre-condition)

A test is only right when it starts from the right place: the right account, the right rights, the right screen. That checking and preparing goes in `pre`, apart from `steps`, so that when it fails you know at once the test could not start, not that the feature is broken. A `pre` inside `script(…)`, `suite(…)` or `sequence(…)` runs the way that place works:

| `pre` inside | Holds | Runs | When `pre` fails |
|---|---|---|---|
| `script(…)` | Tests, `test(…)` | Once, before all tests | No test runs, all are marked **Blocked** |
| `suite(…)` | Steps | Before **each** test in the group | The test about to run is marked **Precondition failed**, and BIST moves on to the next test |
| `sequence(…)` | Steps | Once, before the first test of the group | Every test in the group is marked **Precondition failed** |

A `test(…)` can also have its own `pre`, which runs just before its steps. When you tap **▶** to run a single test, BIST still runs the `pre` of the script and of the group that holds it.

**`pre` in `script(…)` and `suite(…)`.** The whole script has to start on the login screen, so the `pre` of `script(…)` opens that screen once and checks that the **SIGN IN** button shows. Both wrong sign-in tests start with `nav('/login')`; move that line up into the `pre` of `suite(…)` and no test has to write it again:

```dart
main() => script(
  'Login screen',
  id: 'lesson_organize',
  // … locale, appIds, data, settings as in section 3
  pre: [ // new: runs once, before all tests
    test(
      'Open the login screen',
      id: 'lesson_organize.start',
      steps: [
        nav('/login'),
        expect('SIGN IN'),
      ],
    ),
  ],
  units: [
    suite(
      'Wrong sign-in',
      id: 'lesson_organize.wrong',
      pre: [ // new: runs before each test of the group
        nav('/login'),
      ],
      units: [
        test(
          'Empty password',
          id: 'lesson_organize.wrong.empty_password',
          steps: [ // no nav('/login') needed any more
            input(dataValue('staff'), text: 'Username'),
            input('', text: 'Password'),
            tap('SIGN IN', type: WidgetType.button),
            expect('Please enter your username and password.'),
          ],
        ),
        // … the test Wrong password: also without nav('/login')
      ],
    ),
    // … the Correct sign-in group; the Sign out, switch account group
  ],
);
```

The tests of the group **Correct sign-in** keep `nav('/login')` in their `steps`, because `runTest` runs only the test it calls, not the `pre` of the group that holds it.

The script's `pre` is not shown in the editor's tree: select the script (the top row) and click **⋯** → **Add pre unit to the script code…** to add one.

**`pre` in `sequence(…)`.** The group **Sign out, switch account** has to start with the admin account signed in. In section 2, the test **Sign out** signs in from the start every time. Written in `pre`, the group checks first and only does what is missing:

1. Signed in? If not, call the sign-in test.
2. Is the signed-in account the right one? If not, sign out, then sign in with the account you need.
3. On the right start screen? If not, open it.

"If it is not right, do…" is written as `expect` with `onError`: when `expect` passes, `onError` is skipped; when it does not, BIST runs the steps in `onError`, and if those pass the preparing counts as done and the run goes on.

```dart
main() => script(
  'Login screen',
  id: 'lesson_organize',
  // … locale, appIds, data, settings, pre as above
  units: [
    // … the Wrong sign-in group, the Correct sign-in group
    sequence(
      'Sign out, switch account',
      id: 'lesson_organize.sign_out',
      pre: [ // new: runs once, before the first test of the group
        // 1. Signed in? If not, sign in
        expect(
          'Signed in as',
          match: TextMatch.contains,
          timeout: 2000, // wait only 2 seconds before deciding it is not
          onError: [
            runTest('lesson_organize.sign_in.admin'),
          ],
        ),
        // 2. The admin account? If not, sign out and sign in again
        expect(
          '(Admin)',
          match: TextMatch.contains,
          timeout: 2000,
          onError: [
            tap(icon: 'logout'),
            runTest('lesson_organize.sign_in.admin'),
          ],
        ),
        // 3. On the start screen? If not, open it
        expect(
          route: '/orders',
          timeout: 2000,
          onError: [
            nav('/orders'),
          ],
        ),
      ],
      units: [
        test(
          'Sign out',
          id: 'lesson_organize.sign_out.logout',
          steps: [ // no sign-in runTest needed any more
            tap(icon: 'logout'),
            expect('SIGN IN'),
          ],
        ),
        // … the test Sign in with another account as in section 2
      ],
    ),
  ],
);
```

This needs a screen with text that tells the account and its rights. If your app shows them on another screen, for example the profile page, add a `nav(…)` to that screen at the start of `pre`. If no screen shows them, ask the developer to let BIST read the signed-in account, then check it with the command `getEnv` (see [Commands](references/scripts.md#5-commands)).

## 5. Clean up after testing

After a run, put the app back the way it was (sign out, delete the data you made, go back to the first screen) so the next run is not affected. Cleaning up goes in `after`, in the same places as `pre`: in `script(…)` it runs once after all tests, in `suite(…)` after each test, in `sequence(…)` once after the last test.

The test **Sign in with another account** leaves the staff account signed in, so this group has to sign out when it is done; the whole script ends on the login screen:

```dart
main() => script(
  'Login screen',
  id: 'lesson_organize',
  // … locale, appIds, data, settings, pre as in section 4
  units: [
    // … the Wrong sign-in group, the Correct sign-in group
    sequence(
      'Sign out, switch account',
      id: 'lesson_organize.sign_out',
      // … pre as in section 4
      after: [ // new: runs once, after the last test of the group
        tap(icon: 'logout'),
      ],
      units: [
        // … the test Sign out, the test Sign in with another account
      ],
    ),
  ],
  after: [ // new: runs once, after all tests
    test(
      'Back to the login screen',
      id: 'lesson_organize.end',
      steps: [
        nav('/login'),
      ],
    ),
  ],
);
```

`after` always runs, even when a test or a `pre` fails. In the editor, add an `after` to the script with **⋯** → **Add after unit to the script code…**.

The login script is now complete: two wrong sign-ins, two correct sign-ins, sign out and switch account, preparing itself before and cleaning up after. Open [examples/lesson_organize.bist](examples/lesson_organize.bist) to see it all and run it.

---

Next: [Lesson 3. Managing scripts and good habits](03_managing_scripts.md). Technical details: [Writing scripts](references/scripts.md).
