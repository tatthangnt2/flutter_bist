import 'dart:io';

import 'package:flutter_bist/flutter_bist.dart' hide expect;
import 'package:flutter_bist_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs every lesson example (docs/vi/lessons/examples/*.bist) against the demo app.
/// Export them first: node bin/bist.mjs docs/vi/lessons/examples example/build/lessons
void main() {
  final dir = Directory('build/lessons');
  final files = dir.existsSync()
      ? (dir.listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList()..sort((a, b) => a.path.compareTo(b.path)))
      : <File>[];
  if (files.isEmpty) {
    test('lesson examples', () {}, skip: 'no exported lessons in build/lessons');
    return;
  }
  for (final f in files) {
    testWidgets('lesson ${f.uri.pathSegments.last} passes', (tester) async {
      Bist.init();
      Bist.instance.screenshots = false;
      BistTouch.wait = (d) => Future<void>.delayed(d);
      final script = BistScript.decode(f.readAsStringSync());
      Bist.instance.add(script);
      await tester.pumpWidget(const DemoApp());

      BistResult? result;
      Bist.instance.run(Bist.instance.find(script.id!)!).then((r) => result = r).ignore();
      final until = DateTime.now().add(const Duration(seconds: 60));
      while (result == null && DateTime.now().isBefore(until)) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      final failed = result!.cases.where((u) => u.status.isFailure).map((u) => '${u.number} ${u.unit.name}: ${u.error}');
      expect(result!.status, BistStatus.passed, reason: failed.join('\n'));
    });
  }
}
