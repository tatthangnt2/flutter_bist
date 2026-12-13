/// Ready-made UI for BIST: [BistView] (scripts + results) and [BistView.overlay] (the app plus a floating "BIST" button that
/// opens [BistView] in a dialog). [BistView.units] / [BistView.results] are the two sections, for embedding in your own
/// debug screen. Plain Material, works in any app; texts come from [BistLocalizations] (English by default).
library;

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../flutter_bist.dart';

export 'localizations.dart';
export 'logo.dart' show BistLogo, BistIcon;

const _rowText = TextStyle(fontSize: 13, color: Color(0xFF222222));
const _subText = TextStyle(fontSize: 11, color: Color(0xFF777777));

/// Scripts and run results of [Bist.instance], laid out like the TLT test popup:
///
/// - Title bar: ‹ (close; back to the list from Settings), "BIST v…" with the script source and server under it, ⚙ Settings.
/// - Scripts: the script tree (name, tags). Tap a suite to open / close it, **long-press** a node for the run dialog
///   (what it is, "Screenshot on failure", Run); ▶ runs everything, ☑ checks the scripts against the screen now.
/// - Results: one row per run (time · duration · counts, red when something failed); open it for the tree of what
///   ran – "name ✓ 1.2s" for passed tests, the error in red under failed ones, tap a test for its result folder and logs.
/// - ⚙ Settings (in the same box): script source (in the app, a URL, pasted JSON – one at a time, remembered) and the
///   app's test toggles ([BistProvider.toggles]).
///
/// Scrollable; use [units] / [results] to put the sections into your own list.
class BistView extends StatefulWidget {
  /// Called before a run starts (e.g. close / minimize this view so the app screen is visible)
  final VoidCallback? onRun;

  /// Shown as the ‹ close button in the title bar
  final VoidCallback? onClose;

  /// Texts; `null` = [BistLocalizations.of] (from [BistLocalizationsDelegate], English when the app has none)
  final BistLocalizations? localizations;

  const BistView({super.key, this.onRun, this.onClose, this.localizations});

  /// Scripts section (not scrollable)
  static Widget units({VoidCallback? onRun, BistLocalizations? localizations}) => _UnitsSection(onRun: onRun, localizations: localizations);

  /// Results section (not scrollable)
  static Widget results({BistLocalizations? localizations}) => _ResultsSection(localizations: localizations);

  /// For `MaterialApp.builder`: the app plus a draggable "BIST" button; tapping it opens [BistView] in a box over the app
  /// (like the TLT popup), running a script closes it. Shown when [enabled]; default: [Bist.showOverlay] (debug / profile
  /// builds, or every build with `Bist.init(showBistOverlay: true)` / `--dart-define=SHOW_BIST_OVERLAY=true`).
  static Widget overlay(BuildContext context, Widget? child, {bool? enabled, BistLocalizations? localizations}) =>
      _BistOverlay(enabled: enabled ?? Bist.instance.showOverlay, text: localizations, child: child);

  @override
  State<BistView> createState() => _BistViewState();
}

class _BistViewState extends State<BistView> {
  bool _settings = false;

  @override
  Widget build(BuildContext context) {
    final text = widget.localizations ?? BistLocalizations.of(context);
    return Material(
      color: Colors.white,
      child: Column(
        children: [
          _Header(
            text: text,
            settings: _settings,
            onBack: _settings ? () => setState(() => _settings = false) : widget.onClose,
            onSettings: () => setState(() => _settings = !_settings),
          ),
          Expanded(
            child: _settings
                ? _SettingsPage(text: text)
                : ListView(
                    padding: const EdgeInsets.only(bottom: 16),
                    children: [
                      BistView.units(onRun: widget.onRun, localizations: text),
                      BistView.results(localizations: text),
                      _DataSection(text: text),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// Title bar like the TLT popup: ‹, "BIST v…" over `<script source> · <server>`, ⚙ (blue while Settings is open)
class _Header extends StatelessWidget {
  final BistLocalizations text;
  final bool settings;
  final VoidCallback? onBack;
  final VoidCallback onSettings;

  const _Header({required this.text, required this.settings, required this.onBack, required this.onSettings});

  static String _os() {
    if (kIsWeb) return 'Web';
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'Android',
      TargetPlatform.iOS => 'iOS',
      TargetPlatform.macOS => 'macOS',
      TargetPlatform.windows => 'Windows',
      TargetPlatform.linux => 'Linux',
      TargetPlatform.fuchsia => 'Fuchsia',
    };
  }

  @override
  Widget build(BuildContext context) {
    final p = Bist.instance.provider;
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.black12)),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: settings ? text.back : text.close,
            onPressed: onBack,
            padding: EdgeInsets.zero,
            icon: const Icon(Icons.arrow_back_ios_new, size: 16),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: Bist.instance,
              builder: (context, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${text.title} v$kBistVersion',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF333333)),
                  ),
                  Text(
                    [text.sourceLine(Bist.instance.source), p.serverName ?? p.deviceName ?? _os()].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w400, fontSize: 12, color: Color(0xFF555555)),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: text.settings,
            onPressed: onSettings,
            icon: Icon(Icons.settings, size: 30, color: settings ? Colors.blueAccent : Colors.grey),
          ),
        ],
      ),
    );
  }
}

/// Test data: data and files that come with the scripts (coming soon)
class _DataSection extends StatelessWidget {
  final BistLocalizations text;

  const _DataSection({required this.text});

  @override
  Widget build(BuildContext context) => _Section(
    title: text.data,
    count: 0,
    initiallyOpen: false,
    builder: (_) => Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 16, 8),
      child: Text(text.noData, style: _subText),
    ),
  );
}

/// Section header like an ExpansionTile: "Title (n)", optional actions, then the expand arrow on the right
class _Section extends StatefulWidget {
  final String title;
  final int count;
  final List<Widget> actions;
  final WidgetBuilder builder;

  final bool initiallyOpen;

  const _Section({required this.title, required this.count, required this.builder, this.actions = const [], this.initiallyOpen = true});

  @override
  State<_Section> createState() => _SectionState();
}

class _SectionState extends State<_Section> {
  late bool _open = widget.initiallyOpen;

  @override
  Widget build(BuildContext context) {
    // Title like a TLT tab: blue and bold while open, black when closed; grey line under it
    final color = _open ? Colors.blueAccent : Colors.black;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => setState(() => _open = !_open),
          child: Container(
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFFDDDDDD))),
            ),
            padding: const EdgeInsets.fromLTRB(12, 4, 8, 4),
            constraints: const BoxConstraints(minHeight: 40),
            child: Row(
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: widget.title,
                          style: TextStyle(fontSize: 16, color: color, fontWeight: _open ? FontWeight.bold : FontWeight.normal),
                        ),
                        TextSpan(
                          text: ' (${widget.count})',
                          style: const TextStyle(fontSize: 13, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
                ...widget.actions,
                const SizedBox(width: 4),
                AnimatedRotation(
                  turns: _open ? .5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(Icons.expand_more, size: 24, color: _open ? Colors.blueAccent : Colors.grey),
                ),
              ],
            ),
          ),
        ),
        if (_open) widget.builder(context),
      ],
    );
  }
}

class _UnitsSection extends StatelessWidget {
  final VoidCallback? onRun;
  final BistLocalizations? localizations;

  const _UnitsSection({required this.onRun, required this.localizations});

  Future<void> _runAll(List<BistSuite> roots) async {
    onRun?.call();
    for (final r in roots) {
      await Bist.instance.run(r);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = localizations ?? BistLocalizations.of(context);
    final bist = Bist.instance;
    return ListenableBuilder(
      listenable: bist,
      builder: (context, _) {
        final roots = bist.scripts;
        return _Section(
          title: text.units,
          count: roots.length,
          actions: [
            IconButton(
              tooltip: text.checkScripts,
              visualDensity: VisualDensity.compact,
              onPressed: roots.isEmpty ? null : () => _CheckDialog.show(context, text),
              icon: const Icon(Icons.fact_check_outlined, color: Colors.blueGrey, size: 22),
            ),
            IconButton(
              tooltip: text.runAll,
              visualDensity: VisualDensity.compact,
              onPressed: bist.isRunning || roots.isEmpty ? null : () => _runAll(roots),
              icon: Icon(Icons.play_arrow_rounded, color: bist.isRunning ? Colors.grey : Colors.green, size: 24),
            ),
          ],
          builder: (_) => roots.isEmpty
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 16, 8),
                  child: Text(text.noScripts, style: _subText),
                )
              : Padding(
                  padding: const EdgeInsets.only(left: 8, right: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [for (final r in roots) _UnitRow(c: r, level: 0, onRun: onRun, text: text)],
                  ),
                ),
        );
      },
    );
  }
}

class _UnitRow extends StatefulWidget {
  final BistUnit c;
  final int level;
  final VoidCallback? onRun;
  final BistLocalizations text;

  const _UnitRow({required this.c, required this.level, required this.onRun, required this.text});

  @override
  State<_UnitRow> createState() => _UnitRowState();
}

class _UnitRowState extends State<_UnitRow> {
  late bool _expanded = widget.level == 0;

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final text = widget.text;
    final bist = Bist.instance;
    final version = bist.appVersion;
    final applies = version == null || c.appliesTo(version);
    final suite = c is BistSuite ? c : null;
    final tags = [if (c is BistSequence) text.sequential, if (c.writes) text.writes, if (c.manual != null) text.needsTester, if (!applies) text.notApplicable];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: suite == null ? null : () => setState(() => _expanded = !_expanded),
          onLongPress: () => _RunDialog.show(context, c, onRun: widget.onRun, text: text),
          child: Padding(
            padding: EdgeInsets.only(left: 12.0 * widget.level, top: 6, bottom: 6, right: 8),
            child: Row(
              children: [
                SizedBox(
                  width: _Fold.chevron,
                  child: suite == null ? null : Icon(_expanded ? Icons.expand_more : Icons.chevron_right, size: 18, color: Colors.grey),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${bist.numberOf(c)}. ${c.name}',
                          style: _rowText.copyWith(color: applies ? null : Colors.grey),
                        ),
                        if (tags.isNotEmpty) TextSpan(text: '  ${tags.join(' · ')}', style: _subText),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (suite != null && _expanded)
          for (final child in suite.units) _UnitRow(c: child, level: widget.level + 1, onRun: widget.onRun, text: text),
      ],
    );
  }
}

class _ResultsSection extends StatelessWidget {
  final BistLocalizations? localizations;

  const _ResultsSection({required this.localizations});

  @override
  Widget build(BuildContext context) {
    final text = localizations ?? BistLocalizations.of(context);
    final bist = Bist.instance;
    return ListenableBuilder(
      listenable: bist,
      builder: (context, _) => _Section(
        title: text.results,
        count: bist.results.length,
        builder: (_) => bist.results.isEmpty
            ? Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 16, 8),
                child: Text(text.noResults, style: _subText),
              )
            : Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [for (final r in bist.results) _ResultTile(result: r, text: text)],
                ),
              ),
      ),
    );
  }
}

/// One run: name; second line "status icon time · duration · counts" (red when a test failed); opens to the tree of the
/// node that was run.
class _ResultTile extends StatelessWidget {
  final BistResult result;
  final BistLocalizations text;

  const _ResultTile({required this.result, required this.text});

  String _time(DateTime t) {
    String two(int n) => n.toString().padLeft(2, '0');
    final now = DateTime.now();
    final day = t.year == now.year && t.month == now.month && t.day == now.day ? text.today : '${two(t.day)}/${two(t.month)}/${t.year}';
    return '$day, ${two(t.hour)}:${two(t.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: result,
      builder: (context, _) {
        final counts = [
          for (final x in BistStatus.values)
            if (x != BistStatus.running && x != BistStatus.none && result.count(x) > 0) '${text.status(x)} ${result.count(x)}',
        ].join(' · ');
        final line = [_time(result.time), result.done ? _duration(result.duration) : text.inProgress, if (counts.isNotEmpty) counts].join(' · ');
        final failed = result.cases.any((u) => u.status.isFailure);
        return _Fold(
          padding: const EdgeInsets.only(left: 4, right: 8, top: 4, bottom: 4),
          initiallyOpen: !result.done,
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${Bist.instance.numberOf(result.target)}. ${result.target.name}',
                style: _rowText.copyWith(fontWeight: failed ? FontWeight.w600 : null, color: failed ? Colors.red : null),
              ),
              _statusLine(result.status, line, failed ? _subText.copyWith(color: Colors.red) : _subText),
            ],
          ),
          children: [for (final r in result.children) ..._ResultTree(result, text).node(r, 1), const SizedBox(height: 6)],
        );
      },
    );
  }
}

/// `0.4s`, `12s`, `1m 05s`
String _duration(Duration d) {
  final ms = d.inMilliseconds;
  if (ms < 10000) return '${(ms / 1000).toStringAsFixed(1)}s';
  if (ms < 60000) return '${(ms / 1000).round()}s';
  return '${d.inMinutes}m ${(d.inSeconds % 60).toString().padLeft(2, '0')}s';
}

/// Result tree of one run ([BistResult] children of the root: suites on the way to the node that was run, everything in it)
class _ResultTree {
  final BistResult result;
  final BistLocalizations text;

  _ResultTree(this.result, this.text);

  List<Widget> node(BistResult r, int level) {
    if (r.isCase) return [_case(r, level)];
    final hasError = r.status.isFailure;
    return [
      _Fold(
        padding: EdgeInsets.only(left: 4 + 14.0 * level, right: 8, top: 3, bottom: 3),
        initiallyOpen: true,
        header: Text(
          '${r.number}. ${r.unit.name}',
          style: _rowText.copyWith(fontWeight: hasError ? FontWeight.w600 : null, color: hasError ? Colors.red : null),
        ),
        children: [for (final x in r.children) ...node(x, level + 1)],
      ),
    ];
  }

  Widget _case(BistResult r, int level) {
    final pad = EdgeInsets.only(left: 4 + 14.0 * level, right: 8);
    if (r.status == BistStatus.none) {
      return Padding(
        padding: pad.add(const EdgeInsets.only(left: _Fold.chevron, top: 3, bottom: 3)),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '${r.number}. ${r.unit.name}',
                style: _rowText.copyWith(color: Colors.grey),
              ),
              TextSpan(text: '  · ${result.done ? text.notReached : text.waiting}', style: _subText),
            ],
          ),
        ),
      );
    }
    return _CaseTile(result: r, padding: pad, text: text);
  }
}

/// A test in the result tree: "name ✓ 1.2s"; running / failed / needs a tester get a second line. Tap for its result folder and logs.
class _CaseTile extends StatelessWidget {
  final BistResult result;
  final EdgeInsets padding;
  final BistLocalizations text;

  const _CaseTile({required this.result, required this.padding, required this.text});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: result,
      builder: (context, _) {
        final r = result;
        final s = r.status;
        final done = s != BistStatus.running;
        final sub = switch (s) {
          BistStatus.running => _statusLine(s, text.runningUnit, _subText),
          _ when s.isFailure => _statusLine(s, r.error ?? text.status(s), _subText.copyWith(color: Colors.red)),
          BistStatus.manual || BistStatus.skipped || BistStatus.notApplicable => _statusLine(s, r.error ?? text.status(s), _subText),
          _ => null,
        };
        return _Fold(
          padding: padding.add(const EdgeInsets.symmetric(vertical: 3)),
          canExpand: done && r.dir != null,
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '${r.number}. ${r.unit.name}',
                      style: _rowText.copyWith(fontWeight: s.isFailure ? FontWeight.w600 : null, color: s.isFailure ? Colors.red : null),
                    ),
                    if (s == BistStatus.passed)
                      const WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Padding(
                          padding: EdgeInsets.only(left: 6),
                          child: Icon(Icons.check_circle, size: 13, color: Colors.green),
                        ),
                      ),
                    if (done && r.duration > Duration.zero) TextSpan(text: '  ${_duration(r.duration)}', style: _subText),
                  ],
                ),
              ),
              ?sub,
            ],
          ),
          children: [
            if (r.dir != null)
              Padding(
                padding: padding.add(const EdgeInsets.only(left: _Fold.chevron + 4, bottom: 4)),
                child: _CaseFiles(dir: r.dir!, text: text),
              ),
          ],
        );
      },
    );
  }
}

/// Files of a test's result folder: the folder path, then `pre.log` / `step.log` / `after.log`
class _CaseFiles extends StatelessWidget {
  final String dir;
  final BistLocalizations text;

  const _CaseFiles({required this.dir, required this.text});

  Future<String> _read() async {
    final parts = <String>[];
    for (final phase in const ['pre', 'step', 'after']) {
      final f = File('$dir/$phase.log');
      if (await f.exists()) parts.add('[$phase]\n${(await f.readAsString()).trimRight()}');
    }
    return parts.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _read(),
      builder: (context, snap) => SelectableText(['${text.folder}: $dir', if (snap.data?.isNotEmpty ?? false) snap.data!].join('\n'), style: _subText),
    );
  }
}

/// Row that opens / closes: › / ⌄ on the left, nothing on the right; tap the whole row
class _Fold extends StatefulWidget {
  /// Width of the chevron column (rows that can't open keep it, so names line up)
  static const chevron = 18.0;

  final Widget header;
  final List<Widget> children;
  final EdgeInsetsGeometry padding;
  final bool initiallyOpen;
  final bool canExpand;

  const _Fold({required this.header, required this.children, required this.padding, this.initiallyOpen = false, this.canExpand = true});

  @override
  State<_Fold> createState() => _FoldState();
}

class _FoldState extends State<_Fold> {
  late bool _open = widget.initiallyOpen;

  @override
  Widget build(BuildContext context) {
    final can = widget.canExpand && widget.children.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: can ? () => setState(() => _open = !_open) : null,
          child: Padding(
            padding: widget.padding,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: _Fold.chevron,
                  child: can ? Icon(_open ? Icons.expand_more : Icons.chevron_right, size: 18, color: Colors.grey) : null,
                ),
                Expanded(child: widget.header),
              ],
            ),
          ),
        ),
        if (can && _open) ...widget.children,
      ],
    );
  }
}

/// Run dialog (long-press in Scripts): what the node is, run options, Run. Inserted into the nearest [Overlay], so it
/// also works above the app's Navigator (debug panels, [BistView.overlay]).
class _RunDialog extends StatefulWidget {
  final BistUnit c;
  final VoidCallback onClose;
  final VoidCallback? onRun;
  final BistLocalizations text;

  const _RunDialog({required this.c, required this.onClose, required this.onRun, required this.text});

  static void show(BuildContext context, BistUnit c, {VoidCallback? onRun, required BistLocalizations text}) {
    OverlayEntry? e;
    e = OverlayEntry(
      builder: (_) => _RunDialog(c: c, onClose: () => e?.remove(), onRun: onRun, text: text),
    );
    Overlay.maybeOf(context)?.insert(e);
  }

  @override
  State<_RunDialog> createState() => _RunDialogState();
}

class _RunDialogState extends State<_RunDialog> {
  BistUnit get c => widget.c;

  /// Compact checkbox, ~10 dp to its label (CheckboxListTile leaves a wide gap)
  Widget _check(String label, bool value, void Function(bool v) set) => InkWell(
    onTap: () => setState(() => set(!value)),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Checkbox(
            value: value,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
            onChanged: (v) => setState(() => set(v ?? false)),
          ),
          const SizedBox(width: 6),
          Expanded(child: Text(label, style: _rowText)),
        ],
      ),
    ),
  );

  void _run() {
    widget.onClose();
    widget.onRun?.call();
    Bist.instance.run(c);
  }

  @override
  Widget build(BuildContext context) {
    final bist = Bist.instance;
    final text = widget.text;
    final c = this.c;
    final units = c is BistSuite ? c.cases : [c as BistCase];
    final version = bist.appVersion;
    final tester = units.where((u) => u.needsTester).length;
    final info = [
      switch (c) {
        BistSequence() => text.sequence,
        BistSuite() => text.suite,
        _ => text.test,
      },
      if (c.id != null) 'id: ${c.id}',
      if (c.isWrites) text.writesInfo,
      if (c.manual != null) text.needsTesterInfo(c.manual!),
      if (c.minVersion != null || c.maxVersion != null) text.versions(c.minVersion, c.maxVersion),
      if (version != null && !c.appliesTo(version)) text.notForVersion('$version'),
    ];
    return GestureDetector(
      onTap: widget.onClose,
      child: Container(
        color: Colors.black26,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(24),
        child: GestureDetector(
          onTap: () {}, // taps inside the dialog don't close it
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Material(
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${bist.numberOf(c)}. ${c.name}', style: _rowText.copyWith(fontSize: 15, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(info.join(' · '), style: _subText),
                    const SizedBox(height: 2),
                    // Statistics: tests in this node, how many need a tester (manual / confirm / ask)
                    Text(text.stats(units.length, tester), style: _subText.copyWith(color: const Color(0xFF444444))),
                    const SizedBox(height: 8),
                    _check(text.screenshotOnFailure, bist.screenshots, (v) => bist.screenshots = v),
                    if (tester > 0) _check(text.skipTester, bist.skipTester, (v) => bist.skipTester = v),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(onPressed: widget.onClose, child: Text(text.cancel)),
                        FilledButton.icon(
                          onPressed: bist.isRunning ? null : _run,
                          icon: const Icon(Icons.play_arrow_rounded, size: 20),
                          label: Text(bist.isRunning ? text.busy : text.run),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Second line with the status icon first: a spinner while running, the icon of [s] otherwise
Widget _statusLine(BistStatus s, String text, TextStyle style) => Row(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Padding(
      padding: const EdgeInsets.only(top: 1, right: 4),
      child: s == BistStatus.running
          ? const SizedBox.square(dimension: 12, child: CircularProgressIndicator(strokeWidth: 1.5))
          : Icon(s.icon, color: s.color, size: 13),
    ),
    Expanded(child: Text(text, style: style)),
  ],
);

class _BistOverlay extends StatefulWidget {
  final bool enabled;
  final BistLocalizations? text;
  final Widget? child;

  const _BistOverlay({required this.enabled, required this.text, required this.child});

  @override
  State<_BistOverlay> createState() => _BistOverlayState();
}

/// Like the TLT popup: a draggable "BIST" button; open, a box 95 % × 85 % of the screen over a dimmed app – a tap on the
/// dimmed band at the top (10 %) or bottom (20 %) puts it back as the button.
class _BistOverlayState extends State<_BistOverlay> {
  bool _open = false;
  Offset? _pos;
  late final _entry = OverlayEntry(builder: (context) => _layer(context));

  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    _entry.markNeedsBuild();
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.child ?? const SizedBox.shrink();
    if (!widget.enabled) return child;
    // MaterialApp.builder sits above the Navigator: give BIST its own Overlay (the run dialog, tooltips, dragging need one)
    return Stack(
      children: [
        child,
        Positioned.fill(child: Overlay(initialEntries: [_entry])),
      ],
    );
  }

  Widget _layer(BuildContext context) {
    void close() => setState(() => _open = false);
    final size = MediaQuery.sizeOf(context);
    if (_open) {
      return Positioned.fill(
        child: GestureDetector(
          onTapUp: (e) {
            final y = e.globalPosition.dy;
            if (y < .1 * size.height || y > .8 * size.height) close();
          },
          child: Container(
            alignment: Alignment.center,
            color: const Color(0x40000000),
            child: Container(
              width: .95 * size.width,
              height: .85 * size.height,
              clipBehavior: Clip.antiAlias,
              decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.all(Radius.circular(12))),
              // taps inside the box never close it
              child: GestureDetector(
                onTapUp: (_) {},
                child: BistView(onClose: close, onRun: close, localizations: widget.text),
              ),
            ),
          ),
        ),
      );
    }
    final pos = _pos ?? Offset(size.width - 72, size.height * .5);
    final text = widget.text ?? BistLocalizations.of(context);
    Widget button() => ListenableBuilder(
      listenable: Bist.instance,
      // While running the button lets touches through, so it never covers what the script taps
      builder: (context, _) => IgnorePointer(
        ignoring: Bist.instance.isRunning,
        child: _BistButton(title: text.title, running: Bist.instance.isRunning, onTap: () => setState(() => _open = true)),
      ),
    );
    return Positioned(
      left: pos.dx,
      top: pos.dy,
      child: Draggable<Object>(
        data: Object(),
        feedback: Material(type: MaterialType.transparency, child: button()),
        childWhenDragging: const SizedBox.shrink(),
        onDragEnd: (d) => setState(() {
          // Keep at least half of the button on screen
          _pos = Offset(d.offset.dx.clamp(-28, size.width - 28), d.offset.dy.clamp(0, size.height - 28));
        }),
        child: button(),
      ),
    );
  }
}

/// Floating button like the TLT one: "BIST" in white bold on a 60 % blue FloatingActionButton; a progress ring around it
/// while a script runs (share of the tests already run)
class _BistButton extends StatelessWidget {
  final String title;
  final bool running;
  final VoidCallback onTap;

  const _BistButton({required this.title, required this.running, required this.onTap});

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 60,
    child: Stack(
      alignment: Alignment.center,
      children: [
        FloatingActionButton(
          heroTag: null,
          onPressed: onTap,
          tooltip: title,
          backgroundColor: Colors.blue.withValues(alpha: .6),
          child: Text(
            title,
            style: const TextStyle(color: Colors.white, fontSize: 16, decoration: TextDecoration.none, fontWeight: FontWeight.bold),
          ),
        ),
        if (running && Bist.instance.results.isNotEmpty)
          IgnorePointer(
            child: ListenableBuilder(
              listenable: Bist.instance.results.first,
              builder: (context, _) => SizedBox.square(
                dimension: 60,
                child: CircularProgressIndicator(
                  value: Bist.instance.results.first.progress,
                  strokeWidth: 3,
                  color: const Color(0xFF2EB84F),
                  backgroundColor: const Color(0x332EB84F),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// "Check scripts" (☑ in Scripts): the report of [Bist.checkScripts] for the screen under the box, like MCP `check_scripts`
class _CheckDialog extends StatelessWidget {
  final List<String> lines;
  final VoidCallback onClose;
  final BistLocalizations text;

  const _CheckDialog({required this.lines, required this.onClose, required this.text});

  static void show(BuildContext context, BistLocalizations text) {
    final lines = Bist.instance.checkScripts();
    OverlayEntry? e;
    e = OverlayEntry(
      builder: (_) => _CheckDialog(lines: lines, onClose: () => e?.remove(), text: text),
    );
    Overlay.maybeOf(context)?.insert(e);
  }

  @override
  Widget build(BuildContext context) {
    final ok = lines.length == 1 && lines.first.contains('every script step');
    return GestureDetector(
      onTap: onClose,
      child: Container(
        color: Colors.black26,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(24),
        child: GestureDetector(
          onTap: () {},
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 480, maxHeight: MediaQuery.sizeOf(context).height * .7),
            child: Material(
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(ok ? Icons.check_circle : Icons.warning_amber_rounded, size: 18, color: ok ? Colors.green : Colors.orange),
                        const SizedBox(width: 6),
                        Text(text.checkScripts, style: _rowText.copyWith(fontSize: 15, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Flexible(
                      child: SingleChildScrollView(
                        child: SelectableText(lines.join('\n'), style: _subText.copyWith(fontSize: 12, color: const Color(0xFF333333))),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(onPressed: onClose, child: Text(text.close)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ⚙ Settings, inside the same box: script source (one at a time) and the app's test toggles
class _SettingsPage extends StatefulWidget {
  final BistLocalizations text;

  const _SettingsPage({required this.text});

  @override
  State<_SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<_SettingsPage> {
  late BistSourceKind _kind = Bist.instance.source.kind;
  late final _url = TextEditingController(text: Bist.instance.source.url ?? '');
  final _paste = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _url.dispose();
    _paste.dispose();
    super.dispose();
  }

  Future<void> _load(Future<String?> Function() f) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await f();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = err;
    });
  }

  void _pick(BistSourceKind k) {
    setState(() {
      _kind = k;
      _error = null;
    });
    // In the app: nothing to type, switch now; URL / paste switch on Load
    if (k == BistSourceKind.app && Bist.instance.source.kind != BistSourceKind.app) _load(Bist.instance.useAppScripts);
  }

  Widget _title(String s) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Color(0xFFDDDDDD))),
    ),
    child: Text(
      s,
      style: const TextStyle(fontSize: 16, color: Colors.blueAccent, fontWeight: FontWeight.bold),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final text = widget.text;
    final bist = Bist.instance;
    final toggles = bist.provider.toggles;
    final kinds = [BistSourceKind.app, if (!kIsWeb) BistSourceKind.url, BistSourceKind.paste];
    final loadButton = FilledButton(
      onPressed: _busy || bist.isRunning ? null : () => _load(() => _kind == BistSourceKind.url ? bist.loadUrl(_url.text) : bist.loadPasted(_paste.text)),
      child: _busy ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2)) : Text(text.load),
    );
    return ListenableBuilder(
      listenable: bist,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          _title(text.sourceTitle),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: SegmentedButton<BistSourceKind>(
              showSelectedIcon: false,
              segments: [for (final k in kinds) ButtonSegment(value: k, label: Text(text.sourceKind(k)))],
              selected: {_kind},
              onSelectionChanged: _busy ? null : (v) => _pick(v.first),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
            child: Text('${text.sourceNow}: ${text.sourceLine(bist.source)}', style: _subText),
          ),
          if (_kind == BistSourceKind.url)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('bist-source-url'),
                      controller: _url,
                      keyboardType: TextInputType.url,
                      autocorrect: false,
                      style: _rowText,
                      decoration: InputDecoration(isDense: true, hintText: text.urlHint, border: const OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 8),
                  loadButton,
                ],
              ),
            ),
          if (_kind == BistSourceKind.paste) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: TextField(
                key: const ValueKey('bist-source-paste'),
                controller: _paste,
                minLines: 4,
                maxLines: 8,
                autocorrect: false,
                style: _rowText.copyWith(fontFamily: 'monospace', fontSize: 12),
                decoration: InputDecoration(isDense: true, hintText: text.pasteHint, border: const OutlineInputBorder()),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
              child: Align(alignment: Alignment.centerRight, child: loadButton),
            ),
          ],
          if (_error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
              child: SelectableText('${text.loadFailed}: $_error', style: _subText.copyWith(color: Colors.red)),
            ),
          const SizedBox(height: 12),
          _title(text.togglesTitle),
          if (toggles.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Text(text.noToggles, style: _subText),
            ),
          for (final t in toggles)
            SwitchListTile(
              key: ValueKey('bist-toggle-${t.id}'),
              dense: true,
              title: Text(t.label, style: _rowText),
              subtitle: Text(t.id, style: _subText),
              value: t.read(),
              onChanged: bist.isRunning
                  ? null
                  : (v) async {
                      await t.write(v);
                      if (mounted) setState(() {});
                    },
            ),
        ],
      ),
    );
  }
}
