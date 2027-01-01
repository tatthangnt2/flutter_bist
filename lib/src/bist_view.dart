/// Ready-made UI for BIST: [BistView] (scripts + results) and [BistView.overlay] (the app plus a floating "BIST" button that
/// opens [BistView] in a dialog). [BistView.units] / [BistView.results] are the two sections, for embedding in your own
/// debug screen. Plain Material with its own light theme ([BistView.theme], not the app's), works in any app; texts come from [BistLocalizations] (English by default).
library;

import 'dart:async';
import 'dart:convert';

import 'platform/platform.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/cupertino.dart' show CupertinoSwitch;
import 'package:flutter/material.dart';

import '../flutter_bist.dart';

export 'localizations.dart';
export 'logo.dart' show BistLogo, BistIcon;

const _rowText = TextStyle(fontSize: 13, color: Color(0xFF222222));

/// BIST's own look, whatever the app's theme (dark, another colour): light, white, accent [Colors.blueAccent], text black
/// 80 % like TLT, grey input borders (blue when focused), blue checkboxes / switches / buttons, grey text buttons (Cancel).
/// Every BIST screen and popup is wrapped in it ([_themed]); [BistView.theme].
final ThemeData _theme = _buildTheme();

ThemeData _buildTheme() {
  const accent = Colors.blueAccent;
  final ink = Colors.black.withValues(alpha: .8);
  final scheme = ColorScheme.fromSeed(seedColor: accent, brightness: Brightness.light).copyWith(
    primary: accent,
    onPrimary: Colors.white,
    secondary: accent,
    surface: Colors.white,
    onSurface: ink,
    surfaceTint: Colors.transparent,
    error: Colors.red,
    // selected chips / tonal widgets: light blue, not the seed's lavender
    secondaryContainer: _selectedFill,
    onSecondaryContainer: ink,
  );
  const grey = OutlineInputBorder(borderSide: BorderSide(color: Color(0xFFDDDDDD)));
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, brightness: Brightness.light);
  return base.copyWith(
    scaffoldBackgroundColor: Colors.white,
    canvasColor: Colors.white,
    dialogTheme: const DialogThemeData(backgroundColor: Colors.white, surfaceTintColor: Colors.transparent),
    textTheme: base.textTheme.apply(bodyColor: ink, displayColor: ink),
    iconTheme: IconThemeData(color: ink),
    inputDecorationTheme: InputDecorationThemeData(
      isDense: true,
      border: grey,
      enabledBorder: grey,
      focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: accent, width: 1.5)),
      labelStyle: const TextStyle(color: Colors.grey),
      floatingLabelStyle: WidgetStateTextStyle.resolveWith((s) => TextStyle(color: s.contains(WidgetState.focused) ? accent : Colors.grey)),
      hintStyle: const TextStyle(color: Colors.grey),
    ),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: accent, selectionHandleColor: accent),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? accent : null),
      checkColor: const WidgetStatePropertyAll(Colors.white),
    ),
    switchTheme: SwitchThemeData(trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? accent : null)),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(backgroundColor: accent, foregroundColor: Colors.white),
    ),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: Colors.grey.shade700)),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: accent),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: _selectedFill,
      checkmarkColor: accent,
      side: WidgetStateBorderSide.resolveWith((s) => BorderSide(color: s.contains(WidgetState.selected) ? accent : const Color(0xFFDDDDDD))),
      labelStyle: TextStyle(color: ink),
    ),
  );
}

/// Fill of a selected chip in [BistView.theme]: light blue
const _selectedFill = Color(0xFFE3EDFF);

/// [child] in [BistView.theme] (BIST never takes the app's colours)
Widget _themed(Widget child) => Theme(data: _theme, child: child);

/// Puts a popup over the nearest Overlay, in [BistView.theme]; [builder] gets the function that removes it
void _showPopup(BuildContext context, Widget Function(VoidCallback close) builder) {
  OverlayEntry? e;
  var removed = false;
  void close() {
    if (removed || e == null) return;
    removed = true;
    e.remove();
  }

  // A run closes it too: it never covers the app ([BistOwnUi])
  e = OverlayEntry(
    builder: (_) => BistOwnUi(onClose: close, child: _themed(builder(close))),
  );
  Overlay.maybeOf(context)?.insert(e);
}

const _subText = TextStyle(fontSize: 11, color: Color(0xFF777777));

/// Scripts and run results of [Bist.instance], laid out like the TLT test popup:
///
/// - Title bar: ‹ (close; back to the list from Settings), "BIST v…" with the script source and server under it, ⚙ Settings.
/// - Test data (closed at first): the `data` of the scripts.
/// - Test script: the script tree (name, tags) without the script's `pre` / `after`. Tap a suite to open / close it, **long-press** a node for the run dialog
///   (what it is, "Screenshot on failure", "Check scripts" against the screen now, Run); ▶ runs everything.
/// - Test result: one row per run (time · duration · counts, red when something failed); open it for the tree of what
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

  /// BIST's own theme (light, white, accent `Colors.blueAccent`, like TLT): the view, the button and every popup use it,
  /// whatever the app's theme is
  static ThemeData get theme => _theme;

  /// Test script section (not scrollable); [style] gives its title row the look of your screen
  static Widget units({VoidCallback? onRun, BistLocalizations? localizations, BistSectionStyle style = const BistSectionStyle()}) =>
      _themed(_UnitsSection(onRun: onRun, localizations: localizations, style: style));

  /// Test result section (not scrollable); [style] as in [units]
  static Widget results({BistLocalizations? localizations, BistSectionStyle style = const BistSectionStyle()}) =>
      _themed(_ResultsSection(localizations: localizations, style: style));

  /// The paused run, for the foot of your own box (under the list, not in it): its name and how many tests have ended, Cancel
  /// (ends it, cleanup still runs) and Continue. Takes no room while no run is paused. [BistView] has it already.
  static Widget pausedBar({VoidCallback? onRun, BistLocalizations? localizations}) => _themed(_PausedBar(onRun: onRun, localizations: localizations));

  /// Opens [page] inside the nearest [BistView] (over ⚙ Settings or one of its screens); ‹ in the title bar goes back.
  /// For rows of the Settings screen ([BistSettingItem]) that lead to a screen of their own.
  static void open(BuildContext context, WidgetBuilder page) => _BistPages._of(context)?.state._push(page);

  /// Closes the screen opened last with [open] (or ⚙ Settings)
  static void back(BuildContext context) {
    final s = _BistPages._of(context)?.state;
    if (s != null && s._pages.isNotEmpty) s._pop();
  }

  /// For `MaterialApp.builder`: the app plus a draggable "BIST" button; tapping it opens [BistView] in a box over the app
  /// (like the TLT popup), running a script closes it. Shown when [enabled]; default: [Bist.showOverlay] (debug / profile
  /// builds, or every build with `Bist.init(showBistOverlay: true)` / `--dart-define=SHOW_BIST_OVERLAY=true`), followed
  /// while the app runs: setting it shows / hides the button without rebuilding the app under it.
  static Widget overlay(BuildContext context, Widget? child, {bool? enabled, BistLocalizations? localizations}) =>
      _BistOverlay(enabled: enabled, text: localizations, child: child);

  @override
  State<BistView> createState() => _BistViewState();
}

class _BistViewState extends State<BistView> {
  /// Screens opened over the list, top last: ⚙ Settings, then its sub-screens ([BistView.open]); ‹ closes the top one
  final _pages = <WidgetBuilder>[];

  bool get _settings => _pages.isNotEmpty;

  void _push(WidgetBuilder page) => setState(() => _pages.add(page));

  void _pop() => setState(() => _pages.removeLast());

  @override
  Widget build(BuildContext context) {
    final text = widget.localizations ?? BistLocalizations.of(context);
    return _BistPages(
      state: this,
      text: text,
      // Scripts never find / tap BIST's own texts and buttons ([BistOwnUi])
      child: BistOwnUi(
        child: _themed(
          Material(
            color: Colors.white,
            child: Column(
              children: [
                _Header(
                  text: text,
                  settings: _settings,
                  onBack: _settings ? _pop : widget.onClose,
                  onSettings: () => setState(() => _pages.isEmpty ? _pages.add((_) => const _SettingsPage()) : _pages.clear()),
                ),
                Expanded(
                  child: _settings
                      ? KeyedSubtree(
                          key: ValueKey(_pages.length),
                          child: Builder(builder: _pages.last),
                        )
                      : ListView(
                          padding: const EdgeInsets.only(bottom: 16),
                          children: [
                            _DataSection(text: text),
                            BistView.units(onRun: widget.onRun, localizations: text),
                            BistView.results(localizations: text),
                          ],
                        ),
                ),
                BistView.pausedBar(onRun: widget.onRun, localizations: text),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Warning yellow behind what tells of a paused run (it waits for the tester), and its edge
const _pausedColor = Color(0xFFFFF3CD), _pausedEdge = Color(0xFFFFE08A);

/// Continue of a paused run: orange like the BIST button meanwhile, dark enough for its white text
final _resumeStyle = FilledButton.styleFrom(backgroundColor: Colors.orange.shade800, foregroundColor: Colors.white);

/// Ends the run in progress: its cleanup runs, the tests that ended keep their result
Future<void> _endRun() async {
  final bist = Bist.instance;
  // The box is off the screen before the cleanup touches the app
  BistOwnUi.closeAll();
  await BistTouch.wait(BistTouch.settle);
  bist.stop();
  while (bist.isRunning) {
    await BistTouch.wait(const Duration(milliseconds: 50));
  }
}

/// The paused run, at the foot of the box: "name (ended/total)", Cancel (ends it), Continue; nothing while no run is paused
class _PausedBar extends StatelessWidget {
  final VoidCallback? onRun;
  final BistLocalizations? localizations;

  const _PausedBar({this.onRun, this.localizations});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Bist.instance,
    builder: (context, _) {
      final bist = Bist.instance;
      final run = bist.isPaused ? bist.results.firstOrNull : null;
      if (run == null) return const SizedBox.shrink();
      final text = localizations ?? BistLocalizations.of(context);
      final style = _rowText.copyWith(fontSize: 14, fontWeight: FontWeight.w500);
      return Material(
        color: _pausedColor,
        child: Container(
          key: const ValueKey('bist-paused-bar'),
          padding: const EdgeInsets.fromLTRB(16, 10, 12, 8),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: _pausedEdge)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  // A long name is cut, the count never
                  Flexible(
                    child: Text(run.target.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: style),
                  ),
                  Text(' (${run.ended}/${run.total})', style: style),
                ],
              ),
              const SizedBox(height: 4),
              // One line in a narrow box too: smaller instead
              Align(
                alignment: Alignment.centerRight,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    spacing: 8,
                    children: [
                      TextButton(
                        key: const ValueKey('bist-paused-cancel'),
                        // The grey of the other Cancel buttons is too faint on yellow
                        style: TextButton.styleFrom(foregroundColor: const Color(0xFF444444)),
                        onPressed: () {
                          onRun?.call();
                          unawaited(_endRun());
                        },
                        child: Text(text.cancel),
                      ),
                      FilledButton.icon(
                        key: const ValueKey('bist-paused-resume'),
                        style: _resumeStyle,
                        onPressed: () {
                          onRun?.call();
                          bist.resume();
                        },
                        icon: const Icon(Icons.play_arrow_rounded, size: 20),
                        label: Text(text.resume),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Lets the screens inside a [BistView] open sub-screens ([BistView.open]) and read its texts
class _BistPages extends InheritedWidget {
  final _BistViewState state;
  final BistLocalizations text;

  const _BistPages({required this.state, required this.text, required super.child});

  static _BistPages? _of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_BistPages>();

  @override
  bool updateShouldNotify(_BistPages old) => text != old.text;
}

/// One row of the BIST ⚙ Settings, styled like the TLT settings: title (16, w500), subtitle (12, grey) under it, an
/// optional [trailing] widget (a switch), a grey line under the row; tappable when [onPressed] is set (e.g. to open a
/// sub-screen with [BistView.open]).
class BistSettingItem extends StatelessWidget {
  static final titleStyle = TextStyle(fontWeight: FontWeight.w500, color: Colors.black.withValues(alpha: .8), fontSize: 16);
  static final subtitleStyle = titleStyle.copyWith(fontWeight: FontWeight.normal, color: Colors.black.withValues(alpha: .5), fontSize: 12, height: 1.5);

  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;

  /// Extra content under the subtitle
  final Widget? child;

  const BistSettingItem(this.title, {super.key, this.subtitle = '', this.trailing, this.onPressed, this.onLongPress, this.child});

  @override
  Widget build(BuildContext context) {
    final c = Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFDDDDDD))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: titleStyle),
                  if (subtitle.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        subtitle,
                        style: subtitleStyle,
                        textHeightBehavior: const TextHeightBehavior(applyHeightToFirstAscent: false, applyHeightToLastDescent: false),
                      ),
                    ),
                  ?child,
                ],
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
    return onPressed == null && onLongPress == null ? c : InkWell(onTap: onPressed, onLongPress: onLongPress, child: c);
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

/// Test data: the `data` of the scripts, one group per node that has some, one row per value, named the way a step reads it
/// (`user.name` for `{{data.user.name}}`)
class _DataSection extends StatelessWidget {
  final BistLocalizations text;

  const _DataSection({required this.text});

  static Iterable<BistUnit> _withData(BistUnit c) sync* {
    if (c.data.isNotEmpty) yield c;
    if (c is BistSuite) {
      for (final child in c.units) {
        yield* _withData(child);
      }
    }
  }

  /// `data` is plain text, but a value named like a password still stays off the screen
  static Iterable<(String, String)> _rows(Map<Object?, Object?> data, [String prefix = '']) sync* {
    for (final MapEntry(:key, :value) in data.entries) {
      final name = '$prefix$key';
      if (kSecretPattern.hasMatch(name)) {
        yield (name, '••••');
      } else if (value is Map && value.isNotEmpty) {
        yield* _rows(value, '$name.');
      } else {
        yield (name, value is String ? value : jsonEncode(value));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bist = Bist.instance;
    return ListenableBuilder(
      listenable: bist,
      builder: (context, _) {
        final groups = [
          for (final script in bist.scripts)
            for (final c in _withData(script)) (c, _rows(c.data).toList()),
        ];
        return _Section(
          title: text.data,
          count: groups.fold(0, (n, g) => n + g.$2.length),
          initiallyOpen: false,
          builder: (_) => groups.isEmpty
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 16, 0),
                  child: Text(text.noData, style: _subText),
                )
              : Padding(
                  padding: const EdgeInsets.only(left: 8, right: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (c, rows) in groups)
                        _Fold(
                          key: ValueKey('bist-data-${bist.numberOf(c)}'),
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          initiallyOpen: groups.length == 1,
                          header: Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: Text.rich(
                              TextSpan(
                                text: '${bist.numberOf(c)}. ${c.name}',
                                style: _rowText,
                                children: [TextSpan(text: ' (${rows.length})', style: _subText)],
                              ),
                            ),
                          ),
                          children: [for (final (name, value) in rows) _row(name, value)],
                        ),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _row(String name, String value) => Padding(
    padding: const EdgeInsets.only(left: _Fold.chevron + 4, top: 4, bottom: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(name, style: _rowText.copyWith(color: const Color(0xFF777777))),
        ),
        const SizedBox(width: 8),
        Expanded(flex: 3, child: SelectableText(value, style: _rowText)),
      ],
    ),
  );
}

/// Title row of a section ([BistView.units], [BistView.results]) that takes the look of your own debug screen. What is
/// left out keeps BIST's look.
class BistSectionStyle {
  /// Title, both open and closed. With `inherit: false` it takes neither the font nor the spacing of the app's theme
  final TextStyle? title;

  /// "(n)" after the title
  final TextStyle? count;

  /// Arrow at the right while the section is open / closed; BIST turns its own arrow, these two are swapped
  final Widget? openIcon, closedIcon;

  /// Space around the row
  final EdgeInsetsGeometry padding;

  /// Smallest height of the row
  final double minHeight;

  const BistSectionStyle({this.title, this.count, this.openIcon, this.closedIcon, this.padding = const EdgeInsets.fromLTRB(12, 4, 8, 4), this.minHeight = 40});
}

/// Section like an ExpansionTile: "Title (n)", optional actions, then the expand arrow on the right; title and content are
/// one block, the line is under both
class _Section extends StatefulWidget {
  final String title;
  final int count;
  final List<Widget> actions;

  /// Under the title, open or closed
  final Widget? note;

  /// What shows while open; `null`: nothing under the title
  final Widget? Function(BuildContext context) builder;

  final bool initiallyOpen;
  final BistSectionStyle style;

  const _Section({
    required this.title,
    required this.count,
    required this.builder,
    this.actions = const [],
    this.note,
    this.initiallyOpen = true,
    this.style = const BistSectionStyle(),
  });

  @override
  State<_Section> createState() => _SectionState();
}

class _SectionState extends State<_Section> {
  late bool _open = widget.initiallyOpen;

  @override
  Widget build(BuildContext context) {
    final style = widget.style;
    final icon = _open ? style.openIcon : style.closedIcon;
    final content = _open ? widget.builder(context) : null;
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFDDDDDD))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _open = !_open),
            child: Container(
              padding: style.padding,
              constraints: BoxConstraints(minHeight: style.minHeight),
              child: Row(
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: widget.title,
                            style: style.title ?? const TextStyle(fontSize: 16, color: Colors.black, fontWeight: FontWeight.bold),
                          ),
                          TextSpan(
                            text: ' (${widget.count})',
                            style: style.count ?? const TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.normal),
                          ),
                        ],
                      ),
                      style: style.title,
                    ),
                  ),
                  ...widget.actions,
                  const SizedBox(width: 4),
                  icon ??
                      AnimatedRotation(
                        turns: _open ? .5 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: const Icon(Icons.expand_more, size: 24, color: Colors.grey),
                      ),
                ],
              ),
            ),
          ),
          ?widget.note,
          if (content != null) Padding(padding: const EdgeInsets.only(bottom: 10), child: content),
        ],
      ),
    );
  }
}

class _UnitsSection extends StatefulWidget {
  final VoidCallback? onRun;
  final BistLocalizations? localizations;
  final BistSectionStyle style;

  const _UnitsSection({required this.onRun, required this.localizations, required this.style});

  @override
  State<_UnitsSection> createState() => _UnitsSectionState();
}

class _UnitsSectionState extends State<_UnitsSection> {
  bool _refreshing = false;

  /// ✓ in place of ↻ for a moment: the scripts were fetched, whether or not they changed
  Timer? _done;
  String? _error;

  @override
  void dispose() {
    _done?.cancel();
    super.dispose();
  }

  Future<void> _refresh(BistRefresh refresh) async {
    if (_refreshing) return;
    _done?.cancel();
    setState(() {
      _refreshing = true;
      _done = null;
      _error = null;
    });
    String? error;
    try {
      error = await refresh();
    } catch (e) {
      error = '$e';
    }
    if (!mounted) return;
    setState(() {
      _refreshing = false;
      _error = error;
      if (error == null) _done = Timer(const Duration(seconds: 2), () => setState(() => _done = null));
    });
  }

  Widget _refreshButton(BistRefresh refresh, BistLocalizations text) => IconButton(
    key: const ValueKey('bist-refresh'),
    tooltip: text.refreshScripts,
    visualDensity: VisualDensity.compact,
    onPressed: _isBusy || _refreshing ? null : () => unawaited(_refresh(refresh)),
    icon: _refreshing
        ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
        : _done != null
        ? const Icon(Icons.check_rounded, color: Colors.green, size: 20)
        : Icon(Icons.refresh_rounded, color: _isBusy ? Colors.grey : Colors.blueAccent, size: 20),
  );

  @override
  Widget build(BuildContext context) {
    final text = widget.localizations ?? BistLocalizations.of(context);
    final onRun = widget.onRun;
    final bist = Bist.instance;
    return ListenableBuilder(
      listenable: bist,
      builder: (context, _) {
        final roots = bist.scripts;
        final refresh = bist.provider.refreshScripts;
        return _Section(
          title: text.units,
          style: widget.style,
          count: roots.length,
          note: _error == null
              ? null
              : Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                  child: SelectableText('${text.loadFailed}: $_error', style: _subText.copyWith(color: Colors.red)),
                ),
          actions: [
            if (refresh != null) _refreshButton(refresh, text),
            IconButton(
              tooltip: text.runAll,
              visualDensity: VisualDensity.compact,
              onPressed: _isBusy || roots.isEmpty ? null : () => _RunDialog.show(context, roots, onRun: onRun, text: text),
              icon: Icon(Icons.play_arrow_rounded, color: _isBusy ? Colors.grey : Colors.green, size: 24),
            ),
          ],
          builder: (_) => roots.isEmpty
              ? null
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

/// [suite] is the group of a folder of the project (`project.screens`): its row says how many it has
bool _isProjectGroup(BistSuite suite) {
  final root = suite.parent;
  return root is BistScript && root.id != null && ['api', 'components', 'screens', 'workflows'].any((f) => suite.id == '${root.id}.$f');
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
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final text = widget.text;
    final bist = Bist.instance;
    final script = c.script;
    final applies = script == null || bist.notForApp(script) == null;
    final suite = c is BistSuite ? c : null;
    final tags = [
      if (c is BistSequence) text.sequential,
      if (c.writes) text.writes,
      if (c.manual != null) text.needsTester,
      if (!applies && c is BistScript) text.notApplicable,
      if (c is BistScript && c.settings.isNotEmpty) text.hasSettings,
      if (c is BistScript && c.oldFormat) text.oldFormat,
    ];
    void run() => _RunDialog.show(context, [c], onRun: widget.onRun, text: text);
    // Groups of api and components: other tests call what is in them, nothing to run as a whole
    final canRun = suite == null || !c.isReused;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          // a suite folds open / closed, a test opens the Run dialog; long-press always opens it
          onTap: suite == null ? run : () => setState(() => _expanded = !_expanded),
          onLongPress: canRun ? run : null,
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
                        if (suite != null && _isProjectGroup(suite)) TextSpan(text: ' (${suite.units.length})', style: _subText),
                        if (tags.isNotEmpty) TextSpan(text: '  ${tags.join(' · ')}', style: _subText),
                      ],
                    ),
                  ),
                ),
                if (bist.isMainOfScript(c))
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(Icons.star_rounded, key: ValueKey('bist-main-${bist.numberOf(c)}'), size: 16, color: Colors.amber),
                  ),
                // ▶ opens the Run dialog of this node (it never starts a run by itself)
                if (canRun)
                  InkResponse(
                    key: ValueKey('bist-run-${bist.numberOf(c)}'),
                    onTap: _isBusy ? null : run,
                    radius: 18,
                    child: Icon(Icons.play_arrow_rounded, size: 20, color: _isBusy || !applies ? Colors.grey : Colors.green),
                  ),
              ],
            ),
          ),
        ),
        if (suite != null && _expanded)
          for (final child in bist.orderOf(suite))
            // The script's `pre` / `after` units run by themselves: nothing for the tester to choose
            if (script == null || !script.isSetup(child)) _UnitRow(c: child, level: widget.level + 1, onRun: widget.onRun, text: text),
      ],
    );
  }
}

class _ResultsSection extends StatelessWidget {
  final BistLocalizations? localizations;
  final BistSectionStyle style;

  const _ResultsSection({required this.localizations, required this.style});

  @override
  Widget build(BuildContext context) {
    final text = localizations ?? BistLocalizations.of(context);
    final bist = Bist.instance;
    return ListenableBuilder(
      listenable: bist,
      builder: (context, _) => _Section(
        title: text.results,
        style: style,
        count: bist.results.length,
        builder: (_) => bist.results.isEmpty
            ? null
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
        final shown = result.cases.where((c) => !_isQuietSetup(result, c));
        int count(BistStatus s) => shown.where((c) => c.status == s).length;
        final counts = [
          for (final x in BistStatus.values)
            if (x != BistStatus.running && x != BistStatus.none && count(x) > 0) '${text.status(x)} ${count(x)}',
        ].join(' · ');
        final line = [
          _time(result.time),
          if (result.mode != BistRunMode.full) text.mode(result.mode),
          if ((result.variant?.label ?? '').isNotEmpty) result.variant!.label,
          result.done ? _duration(result.duration) : text.inProgress,
          if (counts.isNotEmpty) counts,
        ].join(' · ');
        final failed = result.cases.any((u) => u.status.isFailure);
        return _Fold(
          padding: const EdgeInsets.only(left: 4, right: 8, top: 4, bottom: 4),
          initiallyOpen: !result.done,
          header: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${Bist.instance.numberOf(result.target)}. ${result.target.name}',
                      style: _rowText.copyWith(fontWeight: failed ? FontWeight.w600 : null, color: failed ? Colors.red : null),
                    ),
                    _statusLine(result.status, line, failed ? _subText.copyWith(color: Colors.red) : _subText),
                  ],
                ),
              ),
              // Web: the files are only in memory, the tester saves them
              if (kIsWeb && result.done && result.dir != null)
                IconButton(
                  tooltip: text.downloadResult,
                  visualDensity: VisualDensity.compact,
                  onPressed: () => runDownload(result.dir!),
                  icon: const Icon(Icons.download_rounded, color: Colors.blueGrey, size: 20),
                ),
            ],
          ),
          children: [
            for (final r in result.children)
              if (!_isQuietSetup(result, r)) ..._ResultTree(result, text).node(r, 1),
            const SizedBox(height: 6),
          ],
        );
      },
    );
  }
}

/// [r] is a `pre` / `after` unit of the script with nothing to tell: not in the tree of [run], nor in its counts. One that
/// did not pass, that saw errors of the app, or that the tester ran itself is there: it is why the tests are blocked.
bool _isQuietSetup(BistResult run, BistResult r) {
  final script = r.unit.script;
  if (script == null || !script.isSetup(r.unit) || script.isSetup(run.target)) return false;
  const quiet = {BistStatus.none, BistStatus.running, BistStatus.passed};
  return r.cases.every((c) => quiet.contains(c.status) && c.appErrors.isEmpty);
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
          BistStatus.manual ||
          BistStatus.skipped ||
          BistStatus.notApplicable ||
          BistStatus.blocked ||
          BistStatus.review => _statusLine(s, r.error ?? text.status(s), _subText),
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
              if (r.appErrors.isNotEmpty) Text('${text.appErrors}: ${r.appErrors.join('\n')}', style: _subText.copyWith(color: Colors.deepOrange)),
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

  Future<String> _read() => runReadCaseLogs(dir);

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

  const _Fold({super.key, required this.header, required this.children, required this.padding, this.initiallyOpen = false, this.canExpand = true});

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

/// A run is in progress and not paused: ▶ does nothing
bool get _isBusy => Bist.instance.isRunning && !Bist.instance.isPaused;

/// Run dialog: every run from the Test script section goes through it (▶ Run all, ▶ of a row, a tap on a test, long-press)
/// – what will run, the run settings of its scripts, Run / Cancel. MCP, CI and `BIST_RUN_IDS` never show it. Inserted
/// into the nearest [Overlay], so it also works above the app's Navigator (debug panels, [BistView.overlay]).
class _RunDialog extends StatefulWidget {
  /// One node, or every script (▶ Run all)
  final List<BistUnit> units;
  final VoidCallback onClose;
  final VoidCallback? onRun;
  final BistLocalizations text;

  const _RunDialog({required this.units, required this.onClose, required this.onRun, required this.text});

  static void show(BuildContext context, List<BistUnit> units, {VoidCallback? onRun, required BistLocalizations text}) {
    _showPopup(context, (close) => _RunDialog(units: units, onClose: close, onRun: onRun, text: text));
  }

  @override
  State<_RunDialog> createState() => _RunDialogState();
}

class _RunDialogState extends State<_RunDialog> {
  /// The last one chosen, until the app restarts
  static BistRunMode _lastMode = BistRunMode.full;

  List<BistUnit> get units => widget.units;

  /// One test: nothing to choose from, [BistRunMode.quick] is not shown
  late final bool _single = units.length == 1 && units.single is BistCase;
  late BistRunMode _mode = _single && _lastMode == BistRunMode.quick ? BistRunMode.full : _lastMode;

  /// Languages, screen sizes of [units] to choose from, when there are several; those chosen
  late final List<String> _allLocales = _several([
    for (final u in units)
      if (u.script case final s?) ...{?s.locale, ...s.locales},
  ]);
  late final List<String> _allSizes = _several([for (final u in units) ...?u.script?.sizes.map((x) => x.split('=').first)]);
  late final Set<String> _locales = {..._allLocales}, _sizes = {..._allSizes};

  static List<String> _several(Iterable<String> l) => l.toSet().length > 1 ? l.toSet().toList() : const [];

  /// What is chosen, for [u]: only what its script has (`null`: all of it)
  List<String>? _localesOf(BistUnit u) => _allLocales.isEmpty || _locales.length == _allLocales.length
      ? null
      : [
          for (final x in {?u.script?.locale, ...?u.script?.locales})
            if (_locales.contains(x)) x,
        ];
  List<String>? _sizesOf(BistUnit u) => _allSizes.isEmpty || _sizes.length == _allSizes.length
      ? null
      : [
          for (final x in u.script?.sizes ?? const <String>[])
            if (_sizes.contains(x.split('=').first)) x.split('=').first,
        ];

  /// Languages or screen sizes: how many are chosen, a button for all / only the first one, one chip each (no tick, the
  /// colour tells: many of them fit)
  Widget _choose(String kind, String label, List<String> all, Set<String> chosen) {
    final isAll = chosen.length == all.length;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: label,
                    style: _rowText.copyWith(fontWeight: FontWeight.w600),
                    children: [TextSpan(text: ' (${chosen.length}/${all.length})', style: _subText)],
                  ),
                ),
              ),
              InkWell(
                key: ValueKey('bist-$kind-all'),
                onTap: () => setState(() {
                  chosen.clear();
                  chosen.addAll(isAll ? [all.first] : all);
                }),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(isAll ? widget.text.chooseOnly(all.first) : widget.text.chooseAll, style: _rowText.copyWith(color: Colors.blueAccent)),
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 6,
            children: [
              for (final x in all)
                FilterChip(
                  key: ValueKey('bist-$kind-$x'),
                  label: Text(x, style: _rowText),
                  selected: chosen.contains(x),
                  showCheckmark: false,
                  visualDensity: VisualDensity.compact,
                  // At least one stays
                  onSelected: (on) => setState(
                    () => on
                        ? chosen.add(x)
                        : chosen.length > 1
                        ? chosen.remove(x)
                        : null,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  static List<BistCase> _casesOf(Iterable<BistUnit> l) => [
    for (final n in l)
      for (final u in n.runParts) ...(u is BistSuite ? u.cases : [u as BistCase]),
  ];

  /// How many tests a deep run makes, before the choices it finds on the screens
  late final int _generated = [
    for (final u in units) BistDeepPlan.of(_casesOf([u]), known: u.script?.cases, max: Bist.instance.deepMax).cases.length,
  ].fold(0, (a, b) => a + b);

  /// The scripts of [units] that have settings, in order
  late final List<BistScript> _scripts = [
    for (final s in {for (final u in units) ?u.script})
      if (s.settings.isNotEmpty) s,
  ];

  /// Settings being edited, per script: the last chosen (else the defaults, `BIST_SETTINGS`)
  late final Map<BistScript, Map<String, Object?>> _values = {
    for (final s in _scripts) s: {...Bist.instance.settingsFor(s).$1, ...?Bist.instance.lastSettings[s.id]},
  };
  late final Map<BistScript, Map<String, TextEditingController>> _texts = {
    for (final s in _scripts)
      s: {
        for (final x in s.settings)
          if (x.type == BistSettingType.text) x.id: TextEditingController(text: '${_values[s]![x.id] ?? x.defaultValue}'),
      },
  };

  @override
  void dispose() {
    for (final m in _texts.values) {
      for (final t in m.values) {
        t.dispose();
      }
    }
    super.dispose();
  }

  /// One setting: a text box, a checkbox, or chips to pick one option
  Widget _setting(BistScript script, BistSetting s) {
    final values = _values[script]!;
    final key = _scripts.length == 1 ? 'bist-setting-${s.id}' : 'bist-setting-${script.id}-${s.id}';
    return switch (s.type) {
      BistSettingType.boolean => _check(s.label, values[s.id] == true, (v) => values[s.id] = v, key: ValueKey(key), hint: s.hint),
      BistSettingType.text => Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 6, right: 8),
        child: TextField(
          key: ValueKey(key),
          controller: _texts[script]![s.id],
          style: _rowText,
          decoration: InputDecoration(labelText: s.label, helperText: s.hint, isDense: true),
          onChanged: (v) => values[s.id] = v,
        ),
      ),
      BistSettingType.choice => Padding(
        key: ValueKey(key),
        padding: const EdgeInsets.only(top: 4, bottom: 4, right: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.label, style: _subText),
            Wrap(
              spacing: 6,
              children: [
                for (final o in s.options)
                  ChoiceChip(
                    label: Text(o, style: _rowText),
                    selected: values[s.id] == o,
                    visualDensity: VisualDensity.compact,
                    onSelected: (_) => setState(() => values[s.id] = o),
                  ),
              ],
            ),
            if (s.hint != null) Text(s.hint!, style: _subText),
          ],
        ),
      ),
    };
  }

  /// Compact checkbox, ~10 dp to its label (CheckboxListTile leaves a wide gap)
  Widget _check(String label, bool value, void Function(bool v) set, {Key? key, String? hint}) => InkWell(
    key: key,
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
          Expanded(
            child: Text.rich(
              TextSpan(
                text: label,
                style: _rowText,
                children: [if (hint != null) TextSpan(text: '\n$hint', style: _subText)],
              ),
            ),
          ),
        ],
      ),
    ),
  );

  /// Goes on with the paused run; what is chosen here is not used
  void _resume() {
    widget.onClose();
    widget.onRun?.call();
    Bist.instance.resume();
  }

  /// Ends the paused run (its cleanup runs), then runs what is chosen here
  Future<void> _restart() async {
    widget.onClose();
    widget.onRun?.call();
    await _endRun();
    await _start();
  }

  Future<void> _run() async {
    widget.onClose();
    widget.onRun?.call();
    await _start();
  }

  Future<void> _start() async {
    final chosen = {
      for (final s in _scripts) s: {for (final x in s.settings) x.id: _values[s]![x.id]},
    };
    for (final e in chosen.entries) {
      if (e.key.id != null) Bist.instance.lastSettings[e.key.id!] = e.value;
    }
    _lastMode = _mode;
    for (final u in units) {
      // Run all, quick: a script without a main scenario has nothing to run
      if (units.length > 1 && (u.runParts.isEmpty || _mode == BistRunMode.quick && Bist.instance.mainOf(u).isEmpty)) continue;
      final rs = await Bist.instance.runVariants(u, settings: chosen[u.script], mode: _mode, locales: _localesOf(u), sizes: _sizesOf(u));
      if (rs.last.stopped) break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bist = Bist.instance;
    final text = widget.text;
    final one = units.length == 1 ? units.single : null;
    final mains = _mode == BistRunMode.quick ? [for (final u in units) ...bist.mainOf(u)] : const <BistUnit>[];
    final unmarked = _mode == BistRunMode.quick ? [for (final u in units) ...bist.unmarkedOf(u)] : const <BistSuite>[];
    final cases = _casesOf(_mode == BistRunMode.quick ? mains : units);
    final group = one?.parent;
    final tester = cases.where((u) => u.needsTester).length;
    final warnings = [
      for (final s in {for (final u in units) ?u.script}) ?bist.appWarning(s),
      if (_mode == BistRunMode.deep && bist.provider.isProduction) text.deepProduction,
      if (_mode == BistRunMode.quick && mains.isEmpty) text.noMain,
      if (unmarked.isNotEmpty) text.unmarkedInfo([for (final g in unmarked) g.name]),
    ];
    final info = one == null
        ? [text.suitesCount(units.length)]
        : [
            switch (one) {
              BistScript() => text.script,
              BistSequence() => text.sequence,
              BistSuite() => text.suite,
              _ => text.test,
            },
            if (one.id != null) 'id: ${one.id}',
            if (one.isWrites) text.writesInfo,
            if (one.manual != null) text.needsTesterInfo(one.manual!),
            if (one is BistScript && text.scriptInfo(one).isNotEmpty) text.scriptInfo(one),
          ];
    final paused = bist.isPaused ? bist.results.firstOrNull : null;
    final title = one == null ? text.runAll : '${bist.numberOf(one)}. ${one.name}';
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Many settings: they scroll, Run stays in sight
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 8, 0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: _rowText.copyWith(fontSize: 15, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text(info.join(' · '), style: _subText),
                          const SizedBox(height: 6),
                          // One row, also on a small phone: shrinks when it does not fit
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Row(
                              spacing: 6,
                              children: [
                                for (final m in BistRunMode.values)
                                  if (m != BistRunMode.quick || !_single)
                                    ChoiceChip(
                                      key: ValueKey('bist-mode-${m.name}'),
                                      label: Text(text.mode(m), style: _rowText),
                                      selected: _mode == m,
                                      // No tick, the colour tells
                                      showCheckmark: false,
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                                      labelPadding: EdgeInsets.zero,
                                      visualDensity: VisualDensity.compact,
                                      onSelected: (_) => setState(() => _mode = m),
                                    ),
                                // Not a way to run: opens the report over this dialog
                                ActionChip(
                                  key: const ValueKey('bist-check'),
                                  label: Text(text.checkScripts, style: _rowText.copyWith(color: Colors.blueAccent)),
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                                  labelPadding: EdgeInsets.zero,
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => _CheckDialog.show(context, text),
                                ),
                              ],
                            ),
                          ),
                          Text(switch (_mode) {
                            BistRunMode.quick => mains.isEmpty ? '' : text.quickInfo([for (final m in mains) m.name]),
                            BistRunMode.full => text.fullInfo,
                            BistRunMode.deep => text.deepInfo(_generated, bist.provider.serverName),
                          }, style: _subText),
                          const SizedBox(height: 2),
                          // Statistics: tests that will run, how many need a tester (manual / confirm / ask)
                          Text(text.stats(cases.length, tester), style: _subText.copyWith(color: const Color(0xFF444444))),
                          if (_allLocales.isNotEmpty) _choose('locale', text.languages, _allLocales, _locales),
                          if (_allSizes.isNotEmpty) _choose('size', text.screenSizes, _allSizes, _sizes),
                          if (_allLocales.isNotEmpty || _allSizes.isNotEmpty)
                            Text(
                              text.variantsInfo(
                                {
                                  for (final u in units) ...bist.variantsOf(u, mode: _mode, locales: _localesOf(u), sizes: _sizesOf(u)).map((v) => v.label),
                                }.toList(),
                              ),
                              style: _subText,
                            ),
                          for (final w in warnings) Text(w, style: _subText.copyWith(color: Colors.deepOrange)),
                          for (final s in _scripts) ...[
                            const SizedBox(height: 10),
                            Text(
                              _scripts.length == 1 && one != null ? text.runSettings : '${text.runSettings} – ${s.name}',
                              style: _rowText.copyWith(fontWeight: FontWeight.w600),
                            ),
                            for (final x in s.settings) _setting(s, x),
                          ],
                          const SizedBox(height: 8),
                          if (one != null && group != null && group.units.any((x) => identical(x, one)))
                            _check(text.mainScenario, bist.isMainOfGroup(one), (v) => unawaited(bist.setMain(one, v)), key: const ValueKey('bist-main')),
                          _check(text.screenshotOnFailure, bist.screenshots, (v) => bist.screenshots = v),
                          if (tester > 0) _check(text.skipTester, bist.skipTester, (v) => bist.skipTester = v),
                        ],
                      ),
                    ),
                  ),
                  if (paused != null)
                    Container(
                      key: const ValueKey('bist-paused-info'),
                      width: double.infinity,
                      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: _pausedColor,
                        border: Border.all(color: _pausedEdge),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(text.pausedInfo(paused.target.name, paused.ended, paused.total), style: _rowText),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 8, 8),
                    // One line on a narrow screen too: smaller instead
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          children: [
                            // Closes the dialog only; Cancel of a paused run is in [_PausedBar]
                            TextButton(onPressed: widget.onClose, child: Text(paused == null ? text.cancel : text.close)),
                            if (paused != null) ...[
                              TextButton(
                                key: const ValueKey('bist-restart'),
                                onPressed: _mode == BistRunMode.quick && mains.isEmpty ? null : _restart,
                                child: Text(text.restart),
                              ),
                              FilledButton.icon(
                                key: const ValueKey('bist-resume'),
                                style: _resumeStyle,
                                onPressed: _resume,
                                icon: const Icon(Icons.play_arrow_rounded, size: 20),
                                label: Text(text.resume),
                              ),
                            ] else
                              FilledButton.icon(
                                key: const ValueKey('bist-run'),
                                onPressed: bist.isRunning || (_mode == BistRunMode.quick && mains.isEmpty) ? null : _run,
                                icon: const Icon(Icons.play_arrow_rounded, size: 20),
                                label: Text(bist.isRunning ? text.busy : text.run),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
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
  /// `null`: follows [Bist.showOverlay]
  final bool? enabled;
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
  late OverlayEntry _entry = _newEntry();

  late bool _shown = _enabled;

  OverlayEntry _newEntry() => OverlayEntry(builder: (context) => _layer(context));

  bool get _enabled => widget.enabled ?? Bist.instance.showOverlay;

  @override
  void initState() {
    super.initState();
    Bist.instance.addListener(_follow);
  }

  @override
  void didUpdateWidget(_BistOverlay old) {
    super.didUpdateWidget(old);
    _apply();
  }

  @override
  void dispose() {
    Bist.instance.removeListener(_follow);
    super.dispose();
  }

  void _follow() {
    if (_enabled != _shown) setState(_apply);
  }

  void _apply() {
    if (_enabled == _shown) return;
    _shown = _enabled;
    if (_shown) _entry = _newEntry(); // an entry never moves to the new Overlay
    if (!_shown) _open = false; // shown again: the button, not the box
  }

  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    if (_shown) _entry.markNeedsBuild();
  }

  @override
  Widget build(BuildContext context) {
    // Always the same Stack around the app: showing / hiding the button never rebuilds the app from scratch.
    // MaterialApp.builder sits above the Navigator: give BIST its own Overlay (the run dialog, tooltips, dragging need one)
    return Stack(
      fit: StackFit.passthrough,
      children: [
        BistScreenFrame(child: widget.child ?? const SizedBox.shrink()),
        if (_shown) Positioned.fill(child: _themed(Overlay(initialEntries: [_entry]))),
      ],
    );
  }

  /// Opens the box; a run is paused first, and the box waits until it holds still: it would cover what a step taps
  Future<void> _tapped() async {
    if (Bist.instance.isRunning) await Bist.instance.pause();
    if (mounted) setState(() => _open = true);
  }

  Widget _layer(BuildContext context) {
    void close() => setState(() => _open = false);
    final size = MediaQuery.sizeOf(context);
    if (_open) {
      // Every run (MCP, BIST_RUN_IDS, the box itself) closes it first ([BistOwnUi])
      return BistOwnUi(
        onClose: close,
        child: Positioned.fill(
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
        ),
      );
    }
    final pos = _pos ?? Offset(size.width - 72, size.height * .5);
    final text = widget.text ?? BistLocalizations.of(context);
    Widget button() => ListenableBuilder(
      listenable: Bist.instance,
      // The touches of a script go through the button, so it never covers what the script taps; the tester's pause the run
      builder: (context, _) => BistTouchThrough(
        child: _BistButton(title: text.title, running: Bist.instance.isRunning, paused: Bist.instance.isPaused, onTap: _tapped),
      ),
    );
    // A step aimed at the button fails with a clear error instead of "Covered" (it ignores touches while running)
    return BistOwnUi(
      child: Positioned(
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
      ),
    );
  }
}

/// Floating button like the TLT one: "BIST" in white bold on a 60 % blue FloatingActionButton; a progress ring around it
/// while a script runs (share of the tests already run); orange while the run is paused
class _BistButton extends StatelessWidget {
  final String title;
  final bool running, paused;
  final VoidCallback onTap;

  const _BistButton({required this.title, required this.running, required this.paused, required this.onTap});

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
          backgroundColor: (paused ? Colors.orange : Colors.blue).withValues(alpha: paused ? .9 : .6),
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

/// "Check scripts" (in the Run dialog): the report of [Bist.checkScripts] for the screen under the box, like MCP `check_scripts`
class _CheckDialog extends StatelessWidget {
  final List<String> lines;
  final VoidCallback onClose;
  final BistLocalizations text;

  const _CheckDialog({required this.lines, required this.onClose, required this.text});

  static void show(BuildContext context, BistLocalizations text) {
    final lines = Bist.instance.checkScripts();
    _showPopup(context, (close) => _CheckDialog(lines: lines, onClose: close, text: text));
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

BistLocalizations _textOf(BuildContext context) => _BistPages._of(context)?.text ?? BistLocalizations.of(context);

/// ⚙ Settings, inside the same box, like the TLT settings: one [BistSettingItem] per row – "BIST v…" with the
/// switch of the BIST button, the server in use (tap: the list of servers), the script source in use (tap: the list of
/// sources), the app's own rows ([BistProvider.settingItems]), then its test toggles.
class _SettingsPage extends StatefulWidget {
  const _SettingsPage();

  @override
  State<_SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<_SettingsPage> {
  /// Like the switches of the TLT settings; off while a script runs
  Widget _switch(bool value, FutureOr<void> Function(bool) write) => Padding(
    padding: const EdgeInsets.only(right: 10),
    child: CupertinoSwitch(
      value: value,
      onChanged: Bist.instance.isRunning
          ? null
          : (v) async {
              await write(v);
              if (mounted) setState(() {});
            },
    ),
  );

  @override
  Widget build(BuildContext context) {
    final text = _textOf(context);
    final bist = Bist.instance;
    return ListenableBuilder(
      listenable: bist,
      builder: (context, _) {
        final p = bist.provider;
        final toggles = p.toggles, servers = p.servers;
        final items = p.settingItems(context);
        return ListView(
          padding: EdgeInsets.zero,
          children: [
            BistSettingItem(
              key: const ValueKey('bist-setting-button'),
              '${text.title} v$kBistVersion',
              subtitle: p.showOverlayInfo ?? text.showButton,
              trailing: _switch(bist.showOverlay, (on) async {
                bist.showOverlay = on;
                await p.saveShowOverlay(on);
              }),
            ),
            if (servers.isNotEmpty)
              BistSettingItem(
                key: const ValueKey('bist-setting-server'),
                '${text.server} {${servers.length}}',
                subtitle: p.serverName ?? '',
                onPressed: () => BistView.open(context, (_) => const _ServersPage()),
              ),
            BistSettingItem(
              key: const ValueKey('bist-setting-source'),
              '${text.source} {${bist.sources.length}}',
              subtitle: text.sourceLine(bist.source),
              onPressed: () => BistView.open(context, (_) => const _SourcesPage()),
            ),
            ...items,
            if (toggles.isEmpty && items.isEmpty) BistSettingItem(text.togglesTitle, subtitle: text.noToggles),
            for (final t in toggles) BistSettingItem(key: ValueKey('bist-toggle-${t.id}'), t.label, subtitle: t.id, trailing: _switch(t.read(), t.write)),
          ],
        );
      },
    );
  }
}

/// List of the servers, like the TLT one: name (bold), where it comes from, its address, SET on the ones not in use
class _ServersPage extends StatefulWidget {
  const _ServersPage();

  @override
  State<_ServersPage> createState() => _ServersPageState();
}

class _ServersPageState extends State<_ServersPage> {
  String? _busy;
  String? _error;

  Future<void> _set(String name) async {
    setState(() {
      _busy = name;
      _error = null;
    });
    String? error;
    try {
      error = await Bist.instance.provider.selectServer(name);
    } catch (e) {
      error = '$e';
    }
    if (!mounted) return;
    setState(() {
      _busy = null;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = _textOf(context);
    final bist = Bist.instance;
    return ListenableBuilder(
      listenable: bist,
      builder: (context, _) => Column(
        children: [
          if (_error != null) _ErrorBar(_error!),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                for (final s in bist.provider.servers)
                  _ChoiceRow(
                    key: ValueKey('bist-server-${s.name}'),
                    name: s.name,
                    note: s.note.isEmpty ? '' : '(${s.note})',
                    subtitle: s.url,
                    busy: _busy == s.name,
                    inUse: bist.provider.serverName == s.name,
                    onSet: _busy != null || bist.isRunning ? null : () => unawaited(_set(s.name)),
                    text: text,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// What went wrong, in red over a list of ⚙ Settings
class _ErrorBar extends StatelessWidget {
  final String error;

  const _ErrorBar(this.error);

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
    color: const Color(0xFFFFEBEE),
    child: SelectableText(error, style: _subText.copyWith(color: Colors.red)),
  );
}

/// One row of the servers or of the script sources: name, [note] in grey, [subtitle]; ✓ when [inUse], else SET
class _ChoiceRow extends StatelessWidget {
  final String name, note, subtitle;
  final bool busy, inUse;
  final VoidCallback? onSet, onLongPress;
  final BistLocalizations text;

  const _ChoiceRow({
    super.key,
    required this.name,
    required this.note,
    required this.subtitle,
    required this.busy,
    required this.inUse,
    required this.onSet,
    this.onLongPress,
    required this.text,
  });

  @override
  Widget build(BuildContext context) => InkWell(
    onLongPress: onLongPress,
    child: Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 0, 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFDDDDDD))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: name,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF222222)),
                      ),
                      TextSpan(
                        text: note.isEmpty ? '' : ' $note',
                        style: const TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                if (subtitle.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: BistSettingItem.subtitleStyle),
                  ),
              ],
            ),
          ),
          if (busy)
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else if (inUse)
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Icon(Icons.check_circle, size: 18, color: Colors.green),
            )
          else
            InkWell(
              onTap: onSet,
              child: Container(
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                child: Text(
                  text.set,
                  style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.blueAccent),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// List of script sources, like the TLT server list: name (bold) with "(default)" / "(URL)" / "(Paste)", the URL or the
/// number of suites under it, SET on the ones not in use, long-press an added one to delete it; "Add" pinned at the end
class _SourcesPage extends StatefulWidget {
  const _SourcesPage();

  @override
  State<_SourcesPage> createState() => _SourcesPageState();
}

class _SourcesPageState extends State<_SourcesPage> {
  String? _busy;
  String? _error;

  Future<void> _set(BistSource s) async {
    setState(() {
      _busy = s.id;
      _error = null;
    });
    final err = await Bist.instance.useSource(s.id);
    if (!mounted) return;
    setState(() {
      _busy = null;
      _error = err;
    });
  }

  void _menu(BistSource s, BistLocalizations text) {
    _showMenu(context, [(text.delete, const TextStyle(color: Colors.red), () => Bist.instance.removeSource(s.id))]);
  }

  Widget _row(BistSource s, BistLocalizations text) {
    final bist = Bist.instance;
    final inUse = bist.source.id == s.id;
    final tag = s.kind == BistSourceKind.app ? text.defaultTag : '(${text.sourceKind(s.kind)})';
    final sub = switch (s.kind) {
      BistSourceKind.url => [s.url ?? '', if (inUse && s.savedCopy) text.sourceLine(s).split(' · ').last].join(' · '),
      BistSourceKind.paste when s.time != null => '${text.suitesCount(s.suites)} · ${BistLocalizations.hhmm(s.time!)}',
      _ => text.suitesCount(s.suites),
    };
    return _ChoiceRow(
      key: ValueKey('bist-source-${s.id}'),
      name: s.kind == BistSourceKind.app ? text.sourceKind(BistSourceKind.app) : s.name,
      note: tag,
      subtitle: sub,
      busy: _busy == s.id,
      inUse: inUse,
      onSet: _busy != null || bist.isRunning ? null : () => _set(s),
      onLongPress: s.kind == BistSourceKind.app ? null : () => _menu(s, text),
      text: text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = _textOf(context);
    final bist = Bist.instance;
    return ListenableBuilder(
      listenable: bist,
      builder: (context, _) => Column(
        children: [
          if (_error != null) _ErrorBar('${text.loadFailed}: $_error'),
          Expanded(
            child: ListView(padding: EdgeInsets.zero, children: [for (final s in bist.sources) _row(s, text)]),
          ),
          // Pinned under the list
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0xFFDDDDDD))),
            ),
            child: FilledButton.icon(
              key: const ValueKey('bist-source-add'),
              style: FilledButton.styleFrom(backgroundColor: Colors.blueAccent, minimumSize: const Size.fromHeight(44)),
              onPressed: () => _AddSourceDialog.show(context, text),
              icon: const Icon(Icons.add),
              label: Text(text.add),
            ),
          ),
        ],
      ),
    );
  }
}

/// Menu like the TLT dialog: buttons in an `AlertDialog` over a 25 % black layer, a tap outside closes it
void _showMenu(BuildContext context, List<(String, TextStyle?, VoidCallback)> buttons) {
  _showPopup(
    context,
    (close) => GestureDetector(
      onTap: close,
      child: Container(
        color: Colors.black.withValues(alpha: .25),
        child: AlertDialog(
          contentPadding: EdgeInsets.zero,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (label, style, onPressed) in buttons) ...[
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: TextButton(
                    onPressed: () {
                      close();
                      onPressed();
                    },
                    child: Text(label, style: style),
                  ),
                ),
                const Divider(color: Colors.grey, height: 1),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

/// "Add" of the source list: a popup like the TLT dialogs – a name, one box for a URL or the script JSON (told apart by
/// [Bist.isUrl]), the error in red, Save (checked first; an error keeps the popup open)
class _AddSourceDialog extends StatefulWidget {
  final BistLocalizations text;
  final VoidCallback onClose;

  const _AddSourceDialog({required this.text, required this.onClose});

  static void show(BuildContext context, BistLocalizations text) {
    _showPopup(context, (close) => _AddSourceDialog(text: text, onClose: close));
  }

  @override
  State<_AddSourceDialog> createState() => _AddSourceDialogState();
}

class _AddSourceDialogState extends State<_AddSourceDialog> {
  final _name = TextEditingController();
  final _value = TextEditingController();
  bool _use = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _value.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await Bist.instance.addSource(name: _name.text, input: _value.text, use: _use);
    if (!mounted) return;
    if (err == null) return widget.onClose();
    setState(() {
      _busy = false;
      _error = err;
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.text;
    return Container(
      color: Colors.black.withValues(alpha: .25),
      child: AlertDialog(
        contentPadding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text.addSource, style: BistSettingItem.titleStyle),
                const SizedBox(height: 12),
                TextField(
                  key: const ValueKey('bist-add-name'),
                  controller: _name,
                  decoration: InputDecoration(labelText: text.name),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const ValueKey('bist-add-value'),
                  controller: _value,
                  autocorrect: false,
                  keyboardType: TextInputType.multiline,
                  minLines: 5,
                  maxLines: 10,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  decoration: InputDecoration(labelText: text.urlOrJson, hintText: text.urlOrJsonHint, alignLabelWithHint: true),
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: SelectableText(_error!, style: _subText.copyWith(color: Colors.red, fontSize: 12)),
                  ),
                Row(
                  children: [
                    Checkbox(value: _use, visualDensity: const VisualDensity(horizontal: -4, vertical: -4), onChanged: (v) => setState(() => _use = v ?? true)),
                    Expanded(child: Text(text.useNow, style: _rowText)),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(onPressed: _busy ? null : widget.onClose, child: Text(text.cancel)),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _busy ? null : _save,
                      child: _busy
                          ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : Text(text.save),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
