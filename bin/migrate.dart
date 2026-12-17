/// Converts BIST script files of the older formats to the current one (root `BistScript`, `"bist": "1.0"`), in place. The
/// older ones: root `BistSuite` / `BistSequence` (schema 4), and root `BistScript` with `"schema": 5`. They still load
/// without it; an app with a flutter_bist from before `"bist"` can not read a converted file.
///
/// ```sh
/// dart run flutter_bist:migrate assets/bist            # every *.json / *.bist in the folder
/// dart run flutter_bist:migrate assets/bist/login.json --dry-run
/// ```
///
/// Schema 5: only `schema` is replaced by `bist`. Schema 4: the root becomes `"type": "script"` with the same id and name; `minVersion` / `maxVersion` are removed
/// (put the app version in `appIds`, a condition in a `pre` unit). A root with `pre` / `after` actions, `manual`, or a
/// root sequence becomes the one unit of the script, so its tests are numbered `1.x` (ids stay the same). Files already
/// in the new format are left alone. Pretty files stay pretty, one-line files (`.bist`) stay on one line.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_bist/src/unit.dart';

void main(List<String> args) {
  final dry = args.contains('--dry-run');
  final paths = args.where((a) => !a.startsWith('--')).toList();
  if (paths.isEmpty || args.contains('--help') || args.contains('-h')) {
    stdout.writeln('Usage: dart run flutter_bist:migrate <file or folder>... [--dry-run]');
    stdout.writeln(
      'Converts BIST scripts of the old format (root BistSuite, schema $kOldScriptSchema; BistScript, schema $kTestScriptSchema) to BIST format $kBistFormat.',
    );
    exitCode = paths.isEmpty && !args.contains('--help') && !args.contains('-h') ? 64 : 0;
    return;
  }
  final files = <File>[];
  for (final p in paths) {
    if (FileSystemEntity.isDirectorySync(p)) {
      files.addAll(
        Directory(p).listSync().whereType<File>().where((f) => f.path.endsWith('.json') || f.path.endsWith('.bist')).toList()
          ..sort((a, b) => a.path.compareTo(b.path)),
      );
    } else if (File(p).existsSync()) {
      files.add(File(p));
    } else {
      stderr.writeln('$p: not found');
      exitCode = 66;
    }
  }
  var changed = 0, failed = 0;
  for (final f in files) {
    final (line, ok, didChange) = migrateFile(f, write: !dry);
    stdout.writeln(line);
    if (!ok) failed++;
    if (didChange) changed++;
  }
  stdout.writeln('${dry ? 'Would convert' : 'Converted'} $changed of ${files.length} file(s)${failed > 0 ? ', $failed with errors (not changed)' : ''}');
  if (failed > 0) exitCode = 1;
}

/// Converts one file; returns (report line, no errors, converted)
(String, bool, bool) migrateFile(File f, {bool write = true}) {
  final Object? json;
  final text = f.readAsStringSync();
  try {
    json = jsonDecode(text);
  } on FormatException catch (e) {
    return ('${f.path}: not JSON (${e.message})', false, false);
  }
  if (json is! Map) return ('${f.path}: not a script (a JSON object)', false, false);
  final map = Map<String, Object?>.from(json);
  if (map['type'] == 'script' && map['bist'] != null) return ('${f.path}: already the new format', true, false);
  final errors = BistScript.validate(map);
  if (errors.isNotEmpty) return ('${f.path}: has errors, not changed:\n  ${errors.take(10).join('\n  ')}', false, false);
  final warnings = formatWarnings(map).skip(map['type'] == 'script' ? 0 : 1).toList();
  final out = migrateScriptJson(map);
  bool any(Object? v) => v is List && v.isNotEmpty;
  final wrapped = map['type'] != 'script' && (map['type'] == 'sequence' || any(map['pre']) || any(map['after']) || map['manual'] != null);
  final pretty = text.contains('\n  ');
  final encoded = pretty ? '${const JsonEncoder.withIndent('  ').convert(out)}\n' : jsonEncode(out);
  if (write) f.writeAsStringSync(encoded);
  return (
    [
      '${f.path}: converted${write ? '' : ' (dry run)'}',
      if (wrapped) '  the root had pre / after actions, manual or was a sequence: it is now the one unit of the script (tests numbered 1.x, ids unchanged)',
      for (final w in warnings) '  $w',
    ].join('\n'),
    true,
    true,
  );
}
