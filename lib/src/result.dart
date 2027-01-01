part of '../flutter_bist.dart';

/// Prefix of every result line in the console – agents read them with `adb logcat -d | grep "BIST|"` or `flutter run` output
const kBistLogPrefix = 'BIST|';

/// File in a run folder while the run is in progress (see [Bist.reportInterrupted])
const kBistRunningMarker = 'running';

/// Version of the flutter_bist package (same as `version:` in its pubspec.yaml – a test checks it)
const kBistVersion = '0.9.0';

/// Status of a test in a run
enum BistStatus {
  none('Not run', Colors.grey),
  running('Running', Colors.blue),
  passed('Passed', Colors.green),
  failed('Failed', Colors.red),
  skipped('Skipped', Colors.grey),
  preFailed('Precondition failed', Colors.orange),
  manual('Needs a tester', Colors.purple),
  notApplicable('Not applicable', Colors.grey),

  /// Not run: a `pre` unit of the script failed (the failure is reported on that unit, not on each test)
  blocked('Blocked', Colors.deepOrange),

  /// A person has to judge the result: a generated test ([BistRunMode.deep]), BIST does not know the rules of the app; or a test
  /// that passed in another language, screen size, where something looks wrong ([BistVariant])
  review('Needs review', Colors.amber);

  final String label;
  final Color color;

  const BistStatus(this.label, this.color);

  bool get isFailure => this == failed || this == preFailed;

  IconData get icon => switch (this) {
    none => Icons.radio_button_unchecked,
    running => Icons.timelapse,
    passed => Icons.check_circle,
    failed => Icons.cancel,
    skipped => Icons.remove_circle_outline,
    preFailed => Icons.warning_amber_rounded,
    manual => Icons.pan_tool_alt_outlined,
    notApplicable => Icons.block,
    blocked => Icons.lock_clock_outlined,
    review => Icons.visibility_outlined,
  };
}

/// Result of one node of the script tree in a run: a test ([unit] is a [BistCase], no [children]) or a suite (results
/// of its children, in script order). A run is the root: the top suite of the node that was run ([target]), with the
/// suites on the way to it, everything inside it (not run yet: [BistStatus.none]) and the tests run before it (earlier
/// items of a `BistSequence`).
///
/// Files: [dir] of the root is the run folder `BistProvider.tempDir()/bist/<yyyy-MM-dd HH-mm-ss>`; [dir] of a test is
/// `<run folder>/<number>` with `pre.log` / `step.log` / `after.log` (one line per action), `error.log` (only the error),
/// `shot_<pre | step | after>_<step>.jpg` (screenshots).
class BistResult extends ChangeNotifier {
  final BistUnit unit;
  final String number;
  final BistResult? parent;
  final children = <BistResult>[];

  /// The node that was run (▶ / `BIST_RUN_IDS`) – set on the root, [unit] elsewhere
  final BistUnit target;

  /// When the result was made (the root: start of the run)
  final DateTime time = DateTime.now();
  BistStatus _status;
  String? error;

  /// Test: errors of the app while it ran that no step saw (exceptions, a screen that overflows…). They do not change
  /// [status]: a test whose steps all passed stays passed.
  List<String> appErrors = const [];
  Duration duration = Duration.zero;

  /// Root: run folder; test: its folder (`null` when nothing was written, e.g. a test that did not run)
  String? dir;

  /// The run has ended (root)
  bool done = false;

  /// The run was ended by [Bist.stop] before it went through everything (root)
  bool stopped = false;

  /// Root: how much of the scripts the run covers
  BistRunMode mode = BistRunMode.full;

  /// Root: the language, screen size of the run
  BistVariant? variant;

  /// Root: warnings of the run that did not stop it (old script format, written for another app version)
  final warnings = <String>[];

  BistResult(this.unit, this.number, {this.parent, BistUnit? target, BistStatus status = BistStatus.none}) : target = target ?? unit, _status = status;

  bool get isCase => unit is BistCase;

  BistResult get root => parent?.root ?? this;

  /// Results of every test in this node (itself for a test)
  Iterable<BistResult> get cases sync* {
    if (isCase) yield this;
    for (final c in children) {
      yield* c.cases;
    }
  }

  int count(BistStatus s) => cases.where((e) => e.status == s).length;

  /// Result of [u] inside this node (`null` when not in the tree)
  BistResult? find(BistUnit u) {
    if (identical(unit, u)) return this;
    for (final c in children) {
      final r = c.find(u);
      if (r != null) return r;
    }
    return null;
  }

  /// Share of the tests of [target] that have finished, 0..1 (1 once the run is done) – the progress ring of the BIST button
  double get progress => root.done
      ? 1
      : total == 0
      ? 0
      : ended / total;

  Set<BistResult> get _asked => {...(find(target) ?? this).cases, ...cases.where((r) => r.unit is BistGeneratedCase)};

  /// Tests of [target], and how many of them have finished
  int get total => _asked.length;
  int get ended => _asked.where((r) => r._status != BistStatus.none && r._status != BistStatus.running).length;

  /// A test: its own status; a suite: from its tests (failed if one failed); the root: running until the run ends
  BistStatus get status {
    if (parent == null && !done) return BistStatus.running;
    if (isCase) return _status;
    final ran = cases.map((e) => e._status).where((e) => e != BistStatus.none).toList();
    if (ran.isEmpty) return BistStatus.none;
    if (ran.contains(BistStatus.running)) return BistStatus.running;
    if (ran.any((e) => e.isFailure)) return ran.contains(BistStatus.failed) ? BistStatus.failed : BistStatus.preFailed;
    if (ran.contains(BistStatus.blocked)) return BistStatus.blocked;
    if (ran.contains(BistStatus.review)) return BistStatus.review;
    if (ran.every((e) => e == BistStatus.manual)) return BistStatus.manual;
    if (ran.every((e) => e == BistStatus.notApplicable)) return BistStatus.notApplicable;
    return BistStatus.passed;
  }

  set status(BistStatus v) {
    _status = v;
    changed();
  }

  /// Notifies this node and its parents (the run row listens to the root)
  void changed() {
    notifyListeners();
    parent?.changed();
  }

  /// Result of [u] in this run tree (made, with the suites above it, when missing – children kept in script order)
  BistResult node(BistUnit u, String Function(BistUnit) numberOf) {
    var r = root;
    for (final x in u.path.skip(1)) {
      final suite = r.unit as BistSuite;
      var child = r.children.where((c) => identical(c.unit, x)).firstOrNull;
      if (child == null) {
        child = BistResult(x, numberOf(x), parent: r);
        final all = suite is BistScript ? [...suite.preUnits, ...suite.runOrder, ...suite.afterUnits] : suite.runOrder;
        // A generated test: right after the one it comes from
        (int, int) order(BistUnit u) => u is BistGeneratedCase ? (all.indexOf(u.source), u.index) : (all.indexOf(u), 0);
        final (i, g) = order(x);
        final at = r.children.indexWhere((c) {
          final (j, h) = order(c.unit);
          return j > i || (j == i && h > g);
        });
        r.children.insert(at < 0 ? r.children.length : at, child);
      }
      r = child;
    }
    return r;
  }

  /// Makes the results of every node inside this one (not run yet)
  void fill(String Function(BistUnit) numberOf) {
    final u = unit;
    if (u is! BistSuite) return;
    for (final x in u.allUnits) {
      (children.where((c) => identical(c.unit, x)).firstOrNull ?? node(x, numberOf)).fill(numberOf);
    }
  }
}

/// JUnit XML of a run, for CI (Jenkins, GitLab, GitHub Actions read it): one `<testcase>` per test of the run
extension BistJUnit on BistResult {
  String toJUnit() {
    String esc(String s) => s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');
    String secs(Duration d) => (d.inMilliseconds / 1000).toStringAsFixed(3);
    final all = cases.where((c) => c.status != BistStatus.none).toList();
    final failures = all.where((c) => c.status.isFailure).length;
    final skipped = all.where((c) => !c.status.isFailure && c.status != BistStatus.passed).length;
    final b = StringBuffer('<?xml version="1.0" encoding="UTF-8"?>\n')
      ..writeln('<testsuites name="BIST" tests="${all.length}" failures="$failures" skipped="$skipped" time="${secs(duration)}">')
      ..writeln(
        '  <testsuite name="${esc('$number ${unit.name}${(root.variant?.label ?? '').isEmpty ? '' : ' (${root.variant!.label})'}')}" tests="${all.length}" failures="$failures" skipped="$skipped" '
        'time="${secs(duration)}" timestamp="${time.toIso8601String()}">',
      )
      ..writeln(
        '    <properties><property name="mode" value="${root.mode.name}"/>'
        '${root.variant?.locale == null ? '' : '<property name="locale" value="${esc(root.variant!.locale!)}"/>'}'
        '${root.variant?.size == null ? '' : '<property name="size" value="${esc('${root.variant!.size}')}"/>'}</properties>',
      );
    for (final c in all) {
      final path = <String>[];
      for (var p = c.parent; p != null; p = p.parent) {
        path.insert(0, p.unit.name);
      }
      final u = c.unit;
      b.write('    <testcase classname="${esc(path.join(' / '))}" name="${esc('${c.number} ${u.name}')}" time="${secs(c.duration)}">');
      b.write(
        '<properties><property name="id" value="${esc(u.id ?? '')}"/>'
        '<property name="writes" value="${u.writes}"/>'
        '${u.allTags.isEmpty ? '' : '<property name="tags" value="${esc(u.allTags.join(','))}"/>'}'
        '${c.dir == null ? '' : '<property name="dir" value="${esc(c.dir!)}"/>'}</properties>',
      );
      if (c.status.isFailure) {
        b.write('<failure message="${esc(c.error ?? c.status.label)}" type="${c.status.name}"/>');
      } else if (c.status != BistStatus.passed) {
        b.write('<skipped message="${esc([c.status.label, if (c.status == BistStatus.review) ?c.error].join(': '))}"/>');
      }
      if (c.appErrors.isNotEmpty) b.write('<system-err>${esc('App errors:\n${c.appErrors.join('\n')}')}</system-err>');
      b.writeln('</testcase>');
    }
    b
      ..writeln('  </testsuite>')
      ..writeln('</testsuites>');
    return b.toString();
  }
}
