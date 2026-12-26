import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bist/flutter_bist.dart' hide expect;
import 'package:flutter_bist/flutter_bist.dart' as b;
import 'package:flutter_test/flutter_test.dart';

/// Keeps every lifecycle state it is told, and shows how many times the app came back
class _Home extends StatefulWidget {
  const _Home(this.states);

  final List<AppLifecycleState> states;

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> with WidgetsBindingObserver {
  int resumed = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    widget.states.add(state);
    if (state == AppLifecycleState.resumed) setState(() => resumed++);
  }

  @override
  Widget build(BuildContext context) => Text('Back $resumed');
}

void main() {
  testWidgets('background: the states of leaving the app and coming back, then the run goes on', (tester) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final states = <AppLifecycleState>[];
    await tester.pumpWidget(
      MaterialApp(
        builder: BistView.overlay,
        home: Scaffold(body: _Home(states)),
      ),
    );
    final script = BistScript(
      id: 'bg',
      name: 'Background',
      units: [
        BistCase(
          name: 'Leave and return',
          steps: [
            b.toBackground(500),
            b.expect(b.BistFinder(label: 'Back 1')),
          ],
        ),
      ],
    );
    BistResult? result;
    unawaited(Bist.instance.run(script).then((r) => result = r));
    for (var i = 0; i < 100 && result == null; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(result?.status, BistStatus.passed);
    expect(states, [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
    expect(tester.binding.lifecycleState, AppLifecycleState.resumed);
  });

  test('background: written as format 1.1, needs a number of ms', () {
    Map<String, dynamic> json(int ms) => BistScript(
      id: 'bg',
      name: 'Background',
      units: [
        BistCase(name: 'a', steps: [b.toBackground(ms)]),
      ],
    ).toRootJson();
    expect(json(1000)['bist'], '1.1');
    expect(b.toBackground(1000).toJson(), {'cmd': 'toBackground', 'ms': 1000});
  });
}
