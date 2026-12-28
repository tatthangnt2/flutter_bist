import 'dart:io';

import 'package:flutter_bist/flutter_bist.dart' hide expect;
import 'package:flutter_bist/flutter_bist.dart' as b show BistFinder, expect;
import 'package:flutter_bist_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs assets/bist/demo.json against the demo app with the default BistProvider
void main() {
  testWidgets('demo script passes', (tester) async {
    Bist.init();
    Bist.instance.screenshots = false;
    BistTouch.wait = (d) => Future<void>.delayed(d);
    Bist.instance.add(BistScript.decode(File('assets/bist/demo.json').readAsStringSync()));
    await tester.pumpWidget(const DemoApp());

    BistResult? result;
    // settings: like the popup / MCP run – {{data.user}} becomes bob
    Bist.instance.run(Bist.instance.find('demo')!, settings: {'user': 'bob'}).then((r) => result = r).ignore();
    final until = DateTime.now().add(const Duration(seconds: 60));
    while (result == null && DateTime.now().isBefore(until)) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    final failed = result!.cases.where((u) => u.status.isFailure).map((u) => '${u.number} ${u.unit.name}: ${u.error} (${u.dir})');
    expect(result!.status, BistStatus.passed, reason: failed.join('\n'));
    // The 4 tests of screens/ and workflows/, and the script's pre / after units
    expect(result!.cases.length, 6);
    expect(result!.cases.first.unit.name, 'Start on the login screen');
  });

  testWidgets('deep test on the login form', (tester) async {
    Bist.init();
    Bist.instance
      ..clear()
      ..screenshots = false;
    BistTouch.wait = (d) => Future<void>.delayed(d);
    Bist.instance.add(
      BistScript(
        id: 'login',
        name: 'Login',
        units: [
          BistCase(
            id: 'ok',
            name: 'Sign in',
            pre: [nav('/login')],
            steps: [
              input('alice', finder: b.BistFinder(label: 'Username')),
              input('secret', finder: b.BistFinder(label: 'Password')),
              tap(b.BistFinder(label: 'SIGN IN')),
              b.expect(b.BistFinder(label: 'Orders')),
            ],
          ),
        ],
      ),
    );
    await tester.pumpWidget(const DemoApp());
    BistResult? result;
    Bist.instance.run(Bist.instance.find('login')!, mode: BistRunMode.deep).then((r) => result = r).ignore();
    final until = DateTime.now().add(const Duration(seconds: 90));
    while (result == null && DateTime.now().isBefore(until)) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    final by = {for (final c in result!.cases) c.unit.name: c.status};
    expect(by['Sign in – Password: left blank'], BistStatus.passed);
    expect(by['Sign in – Password: 1,000 characters'], BistStatus.passed);
    // The demo app takes a name of spaces: a person has to say whether that is right
    expect(by['Sign in – Username: only spaces'], BistStatus.review);
    expect(by.values.where((s) => s.isFailure || s == BistStatus.blocked), isEmpty, reason: '$by');
  });
}
