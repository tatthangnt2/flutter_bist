import 'package:flutter_bist/flutter_bist.dart';
import 'package:flutter_test/flutter_test.dart' as t;

List<BistAction> login(String user, String pass) => [
  input(user, finder: BistFinder(label: 'Username')),
  input(pass, finder: BistFinder(label: 'Password')),
  tap(BistFinder(label: 'SIGN IN', type: WidgetType.button)),
];

void main() {
  final script = BistScript(
    id: 'app',
    name: 'App',
    appIds: {'android:com.example.app': '1.0.21', 'ios:com.example.app': '1.0.21'},
    publish: 'An',
    publishDate: '2026-12-14',
    createDate: '2026-12-01',
    lastModify: '2026-12-14T09:30:00',
    data: {'customer': 'BIST shop'},
    settings: [
      BistSetting.choice('server', 'Server', ['DEV', 'STAGING'], 'DEV'),
    ],
    pre: [
      BistCase(id: 'server', name: 'Server', steps: [server('{{data.server}}')]),
    ],
    units: [
      BistSuite(
        id: 'login',
        name: 'Login',
        pre: [
          expect(BistFinder(label: 'SIGN IN'), timeout: 500, onError: [runTest('logout')]),
        ],
        units: [
          BistCase(
            name: 'Missing fields',
            steps: [
              ...login('', ''),
              expect(BistFinder(label: 'Please enter username and password.')),
            ],
          ),
          BistCase(
            id: 'login.admin',
            name: 'Admin',
            steps: [
              ...login(tc('Admin', 'userName'), 'x'),
              notExpect(BistFinder(label: 'SIGN IN')),
            ],
          ),
          BistCase(name: 'Google', manual: 'OS account picker'),
        ],
      ),
      BistSequence(
        name: 'Leave request',
        writes: true,
        units: [
          BistCase(
            name: 'Create',
            steps: [
              tapDouble(BistFinder(icon: 'add', route: '/leave')),
              wait(100),
            ],
          ),
          BistCase(
            name: 'Detail',
            steps: [
              swipe(SwipeDirection.up),
              expectLog('Detail', level: LogLevel.success),
            ],
          ),
        ],
      ),
      BistCase(
        id: 'logout',
        name: 'Logout',
        steps: [
          tapLong(BistFinder(id: 'logout')),
          back(),
        ],
      ),
    ],
  );

  t.group('Script tree', () {
    t.test('numbers, parent, writes', () {
      final seq = script.units[1] as BistSequence;
      t.expect(seq.units[1].number, '2.2');
      t.expect(seq.units[1].isWrites, true);
      t.expect(script.findId('login.admin')!.number, '1.2');
      t.expect(script.findNumber('2.1')!.name, 'Create');
      t.expect(script.cases.length, 6);
      t.expect(script.runTests, {'logout'});
    });

    t.test('JSON round trip', () {
      final back = BistSuite.decode(script.encode());
      t.expect(back.toRootJson(), script.toRootJson());
      t.expect(back.units[1], t.isA<BistSequence>());
      t.expect((back.units[0] as BistSuite).units[2].manual, t.isA<String>());
      t.expect(BistSuite.validate(script.toRootJson(), fileName: 'scripts/app.bist'), t.isEmpty);
      t.expect(BistSuite.validate(script.toRootJson(), fileName: 'other.json'), t.isNotEmpty);
    });

    t.test('version 1.0.0+10', () {
      t.expect(BistVersion.parse('1.0.21+146').compareTo(BistVersion.parse('1.0.21+140')), 1);
      t.expect(BistVersion.parse('1.0.21').compareTo(BistVersion.parse('1.0.21+1')), 0);
      t.expect(() => BistVersion.parse('1.0'), t.throwsFormatException);
      t.expect(BistVersion.tryFrom('1.2.0-beta', 15).toString(), '1.2.0+15');
    });

    t.test('invalid scripts are reported', () {
      t.expect(() => tap(BistFinder()), t.throwsArgumentError);
      t.expect(() => expect(BistFinder()), t.throwsArgumentError);
      t.expect(
        () => expect(
          BistFinder(label: 'A'),
          onError: [
            expect(BistFinder(label: 'B'), onError: [back()]),
          ],
        ),
        t.throwsArgumentError,
      );
      final errors = BistSuite.validate({
        'bist': kBistFormat,
        'type': 'suite',
        'id': 'a',
        'name': 'a',
        'units': [
          {
            'type': 'case',
            'id': 'x',
            'name': 'u',
            'steps': [
              {'cmd': 'see', 'label': 'A'},
            ],
          },
          {'type': 'case', 'id': 'x', 'name': 'v', 'minVersion': '1.0', 'steps': []},
        ],
      });
      // minVersion of the old format: ignored (a warning, formatWarnings), not an error
      t.expect(errors, t.hasLength(t.greaterThanOrEqualTo(3)));
      t.expect(errors.join('\n'), t.contains('unknown command'));
      t.expect(errors.join('\n'), t.contains('is duplicated'));
      t.expect(() => BistSuite.fromJson({'schema': kTestScriptSchema + 1, 'type': 'suite', 'id': 'a', 'name': 'a', 'units': []}), t.throwsUnsupportedError);
    });

    t.test('input checks, loops, generated data, dates', () {
      final steps = [
        expect(
          BistFinder(label: 'Code', type: WidgetType.input),
          value: 'AB',
          focused: false,
          obscured: true,
          maxLength: 10,
        ),
        notExpect(BistFinder(label: 'Code'), focused: true),
        inputDate('{{date:+1}}', finder: BistFinder(label: 'Leave date')),
        inputDateRange('01/11/2026', '05/11/2026', finder: BistFinder(label: 'From')),
        randInt('no', 1, 99, format: 'Order {value}'),
        randText('code', 3, 8, chars: 'ABC', format: 'BIST-{value}'),
        loop(1, 3, [input('Line {{i}}', finder: BistFinder(label: 'Note')), runTest('logout')]),
        loopWhile(expect(BistFinder(label: 'Load more'), timeout: 500), [swipe(SwipeDirection.up)], max: 5),
      ];
      final g = BistSuite(
        id: 'g',
        name: 'g',
        units: [
          BistCase(id: 'logout', name: 'x', steps: [back()]),
          BistCase(name: 'u', steps: steps),
        ],
      );
      t.expect(BistSuite.validate(g.toRootJson()), t.isEmpty);
      final back2 = BistSuite.decode(g.encode());
      t.expect(back2.toRootJson(), g.toRootJson());
      t.expect(g.runTests, {'logout'});
      final st = (back2.units[1] as BistCase).steps;
      t.expect(st[0].fieldValue, 'AB');
      t.expect(st[0].focused, false);
      t.expect(st[1].focused, true);
      t.expect(st[6].steps.length, 2);
      t.expect(st[7].condition!.cmd, 'expect');
      t.expect(st[4].describe(), 'randInt {{no}} = 1..99 "Order {value}"');
      t.expect(kTestValuePattern.allMatches('{{no}} {{i}}').map((m) => m[1]).toList(), ['no', 'i']);
    });

    t.test('if, compare: JSON, checks, 1.1', () {
      final step = ifThen(compare(env('user.name'), '==', ''), [runTest('login')], orElse: [back()]);
      t.expect(step.toJson(), {
        'cmd': 'if',
        'condition': {'cmd': 'compare', 'left': '{{env:user.name}}', 'op': '==', 'right': ''},
        'steps': [
          {'cmd': 'runTest', 'script': 'login'},
        ],
        'else': [
          {'cmd': 'back'},
        ],
      });
      t.expect(step.describe(), 'if "{{env:user.name}}" == "" (1 actions, else 1)');
      final g = BistSuite(
        id: 'g',
        name: 'g',
        units: [
          BistCase(
            name: 'u',
            steps: [
              ifThen(compare('a', '==', 'b'), [back()], orElse: [runTest('logout')]),
            ],
          ),
        ],
      );
      t.expect(BistSuite.validate(g.toRootJson()), t.isEmpty);
      t.expect(g.toRootJson()['bist'], '1.1');
      t.expect(BistSuite.decode(g.encode()).toRootJson(), g.toRootJson());
      t.expect(g.runTests, {'logout'});
      t.expect(() => compare('a', '~', 'b'), t.throwsArgumentError);
      t.expect(() => compare('{{n}}', '>', 'abc'), t.throwsArgumentError);
      t.expect(() => ifThen(tap(BistFinder(label: 'A')), [back()]), t.throwsArgumentError);
      t.expect(() => ifThen(compare(1, '==', 1), []), t.throwsArgumentError);
      t.expect(() => ifThen(compare(1, '==', 1), [back()], orElse: []), t.throwsArgumentError);
      final both = and([
        compare('a', '==', 'b'),
        or([compare(1, '<', 2), expect(BistFinder(label: 'A'))]),
      ]);
      t.expect(ifThen(both, [back()]).condition!.conditions[1].conditions.length, 2);
      t.expect(both.describe(), t.startsWith('"a" == "b" && (1 < 2 || '));
      t.expect(() => and([compare(1, '==', 1)]), t.throwsArgumentError);
      t.expect(() => or([compare(1, '==', 1), back()]), t.throwsArgumentError);
      t.expect(loopWhile(compare('{{n}}', '<', 3), [back()]).condition!.cmd, 'compare');
    });

    t.test('compareValues: texts as they are, numbers as numbers', () {
      bool ok(Object a, String op, Object b) => compareValues(a, op, b).ok;
      t.expect(ok('Admin', '==', 'admin'), false);
      t.expect(ok('3.0', '==', 3), true);
      t.expect(ok('3.0', '==', '3'), false);
      t.expect(ok('10', '>', '9'), true);
      t.expect(ok('2', '<=', 2), true);
      t.expect(ok('true', '==', true), true);
      t.expect(compareValues('abc', '>', 1).error, t.isNotNull);
      t.expect(ok('True', '==', true), true);
      t.expect(ok('', '==', true), false);
      t.expect(ok('', '!=', true), true);
      t.expect(ok('false', '==', false), true);
      t.expect(compareValues('Alice', '==', true).error, t.contains('not true or false'));
      t.expect(not(compare('{{a}}', '==', true)).describe(), '!("{{a}}" == true)');
      t.expect(() => not(back()), t.throwsArgumentError);
      t.expect(() => compare('abc', '==', true), t.throwsArgumentError);
    });

    t.test('invalid new commands are reported', () {
      t.expect(() => expect(BistFinder(), value: 'A'), t.throwsArgumentError);
      t.expect(() => randInt('now', 1, 2), t.throwsArgumentError);
      t.expect(() => randInt('x', 5, 2), t.throwsArgumentError);
      t.expect(() => randText('x', 5, 2), t.throwsArgumentError);
      t.expect(() => loop(1, 2, []), t.throwsArgumentError);
      t.expect(() => loopWhile(tap(BistFinder(label: 'A')), [back()]), t.throwsArgumentError);
      t.expect(() => loopWhile(expect(BistFinder(label: 'A')), [back()], max: 0), t.throwsArgumentError);
      t.expect(() => pickFile('http://a.com/x.pdf'), t.throwsArgumentError);
      t.expect(pickFile('https://a.com/files/sample.pdf', name: 'sample.pdf').describe(), 'pickFile https://a.com/files/sample.pdf → "sample.pdf"');
    });

    t.test('read values: getText, getLog, getEnv, env()', () {
      final steps = [
        getText('fullName', BistFinder(label: 'Full name', type: WidgetType.input)),
        getLog('uid', 'login', path: 'responseBody.data.userId', level: LogLevel.success, timeout: 8000),
        getEnv('ver', 'app.version'),
        expect(BistFinder(label: env('user.name'))),
        input('{{uid}} - {{fullName}}', finder: BistFinder(label: 'Note')),
      ];
      final g = BistSuite(
        id: 'g',
        name: 'g',
        units: [BistCase(name: 'u', steps: steps)],
      );
      t.expect(BistSuite.validate(g.toRootJson()), t.isEmpty);
      t.expect(BistSuite.decode(g.encode()).toRootJson(), g.toRootJson());
      t.expect(steps[1].describe(), 'getLog {{uid}} ← log "login" responseBody.data.userId (success)');
      t.expect(steps[2].describe(), 'getEnv {{ver}} ← app.version');
      t.expect(kTestValuePattern.allMatches('{{env:user.name}} {{uid}}').map((m) => m[1]).toList(), ['env:user.name', 'uid']);
      // no secrets
      t.expect(() => getEnv('x', 'user.accessToken'), t.throwsArgumentError);
      t.expect(() => getLog('x', 'login', path: 'requestHeaders.Authorization'), t.throwsArgumentError);
      t.expect(() => getLog('x', 'login', path: 'requestBody.password'), t.throwsArgumentError);
      t.expect(() => getText('date', BistFinder(label: 'A')), t.throwsArgumentError);
    });

    t.test('print, notify, ask the tester', () {
      final steps = [
        log('userId = {{uid}}'),
        toast('Creating the order'),
        confirm('Is the "Send" button color right?', yes: 'Right', no: 'Wrong', timeout: 60000),
        ask('otp', 'Type the OTP sent to the phone', hint: '6 digits'),
        input('{{otp}}', finder: BistFinder(label: 'OTP')),
      ];
      final g = BistSuite(
        id: 'g',
        name: 'g',
        units: [BistCase(name: 'u', steps: steps)],
      );
      t.expect(BistSuite.validate(g.toRootJson()), t.isEmpty);
      t.expect(BistSuite.decode(g.encode()).toRootJson(), g.toRootJson());
      t.expect(steps[2].describe(), 'confirm "Is the "Send" button color right?"');
      t.expect(steps[3].describe(), 'ask {{otp}} ← "Type the OTP sent to the phone"');
      t.expect(() => ask('now', 'x'), t.throwsArgumentError);
      t.expect(() => log(''), t.throwsArgumentError);
    });

    t.test('placeholders', () {
      t.expect(kTestValuePattern.allMatches('BIST {{now}} {{date:+1}} {{tc:A.b}} {{x-1}}').map((m) => m[1]).toList(), ['now', 'date:+1', 'tc:A.b']);
    });
  });

  t.test('each command is a BistAction subclass, the command name is its constructor', () {
    final a = tap(BistFinder(label: 'Send', type: WidgetType.button));
    t.expect(a, t.isA<TapBistAction>());
    t.expect(a.toJson(), TapBistAction(BistFinder(label: 'Send', type: WidgetType.button)).toJson());
    t.expect(a.toJson(), {'cmd': 'tap', 'label': 'Send', 'type': 'button'});
    t.expect(input('abc', finder: BistFinder(label: 'User')), t.isA<InputBistAction>());
    t.expect(loop(1, 2, [wait(10)]), t.isA<LoopBistAction>());
    t.expect(BistAction.fromJson({'cmd': 'tap', 'label': 'Send'}).toJson(), tap(BistFinder(label: 'Send')).toJson());
    t.expect(() => TapBistAction(BistFinder()), t.throwsArgumentError);
  });

  t.test('command classes: own parameters in args, shared ones through super parameters – same JSON as before', () {
    t.expect(input('abc', finder: BistFinder(label: 'User'), shot: true).toJson(), {'cmd': 'input', 'value': 'abc', 'label': 'User', 'shot': true});
    t.expect(
      expect(
        BistFinder(label: 'User', type: WidgetType.input),
        value: 'abc',
        focused: false,
      ).toJson(),
      {'cmd': 'expect', 'label': 'User', 'type': 'input', 'value': 'abc', 'focused': false},
    );
    t.expect(offline().toJson(), {'cmd': 'offline', 'on': true});
    t.expect(getLog('uid', 'login', timeout: 8000).toJson(), {'cmd': 'getLog', 'name': 'uid', 'tag': 'login', 'timeout': 8000});
    t.expect(swipe(SwipeDirection.up, finder: BistFinder(label: 'List')).toJson(), {'cmd': 'swipe', 'direction': 'up', 'label': 'List'});
    t.expect(wait(100).toJson(), {'cmd': 'wait', 'ms': 100});
    t.expect(tap(BistFinder(label: 'A'), onError: [back()]).toJson(), {
      'cmd': 'tap',
      'label': 'A',
      'onError': [
        {'cmd': 'back'},
      ],
    });
  });

  t.test('BistAction.custom(cmd, json) builds a raw action (custom actions), cmd stays first and wins', () {
    final a = BistAction.custom('myCommand', {'cmd': 'other', 'label': 'A', 'level': 3});
    t.expect(a.cmd, 'myCommand');
    t.expect(a.toJson(), {'cmd': 'myCommand', 'label': 'A', 'level': 3});
    t.expect(a.toJson().keys.first, 'cmd');
    t.expect(a.label, 'A');
    t.expect(BistAction.custom('back').toJson(), {'cmd': 'back'});
  });
}
