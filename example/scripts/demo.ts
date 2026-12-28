// The tests of the demo app in one TypeScript file; the app itself reads the project example/demo/.
// Export it with `node bin/bist.mjs example/scripts <output folder>` (needs `npm install` in tools/editor once).
import { BistScript, BistSetting, BistSuite, BistSequence, BistCase, WidgetType, dataValue, expect, input, nav, notExpect, tap, printJson } from 'flutter_bist';

const login = (user: string, pass: string) => [
  input(user, { label: 'Username' }),
  input(pass, { label: 'Password' }),
  tap({ label: 'SIGN IN', type: WidgetType.button }),
];

printJson(
  BistScript({
    id: 'demo',
    name: 'Demo app',
    // The apps (platform:package) and the version this script is written for: another app → "Not applicable",
    // another version → a warning
    appIds: { 'android:com.example.flutter_bist_example': '1.0.0', 'ios:com.example.flutterBistExample': '1.0.0' },
    publish: 'BIST team',
    publishDate: '2026-12-14',
    createDate: '2026-11-18',
    lastModify: '2026-12-14T10:00:00',
    // The texts below are English: the app is switched to English first (or the run stops when it can't switch)
    locale: 'en',
    // {{data.user}}: plain values only – passwords come from tc() (BistProvider.testData)
    data: { newOrder: 'Order 3' },
    // Asked in a popup before a run from the BIST box; MCP run settings / --dart-define=BIST_SETTINGS for the others
    settings: [BistSetting.choice('user', 'Sign in as', ['alice', 'bob'], 'alice', { hint: 'Any name works in the demo' })],
    // Runs once before all the units (a failing pre unit blocks them), and once after (always)
    pre: [BistCase({ id: 'demo.start', name: 'Start on the login screen', steps: [nav('/login'), expect({ label: 'SIGN IN' })] })],
    after: [BistCase({ id: 'demo.end', name: 'Back to the login screen', steps: [nav('/login')] })],
    units: [
      BistSuite({
        id: 'login',
        name: 'Login',
        pre: [nav('/login')],
        units: [
          BistCase({ id: 'login.empty', name: 'Missing fields', steps: [...login('', ''), expect({ label: 'Please enter your username and password.' })] }),
          BistCase({ id: 'login.wrong', name: 'Wrong password', steps: [...login(dataValue('user'), 'x'), expect({ label: 'Wrong password.' })] }),
        ],
      }),
      BistSequence({
        id: 'orders',
        name: 'Orders',
        units: [
          BistCase({ id: 'orders.open', name: 'Sign in', steps: [nav('/login'), ...login(dataValue('user'), 'secret'), expect({ route: '/orders', timeout: 3000 })] }),
          BistCase({
            id: 'orders.add',
            name: 'Add an order',
            steps: [
              expect({ label: '^Order \\d+$', match: 'regex', count: 2 }),
              tap({ icon: 'add' }),
              expect({ label: dataValue('newOrder') }),
              notExpect({ label: 'Order 4' }),
            ],
          }),
        ],
      }),
    ],
  }),
);
