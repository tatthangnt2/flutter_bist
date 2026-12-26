part of '../flutter_bist.dart';

/// One element of a snapshot: `e3 button "Save" #save disabled @200,640`
class _SnapLine {
  final String ref, type, label, state;

  /// `Key` of a button / input (what a step finds with `id`)
  final String? key;
  final Offset at;

  const _SnapLine(this.ref, this.type, this.label, this.key, this.state, this.at);

  /// Line shown to the agent (ref for `tap_ref`, position)
  String get line => '$ref $doc @${at.dx.round()},${at.dy.round()}';

  /// Line of the snapshot file: no ref, no position (they change every time and make two files hard to compare)
  String get doc => '$type "$label"${key == null ? '' : ' #$key'}$state';
}

/// The screen as agents see it through MCP: a name for the screen, the snapshot file, filters, and the steps of the loaded
/// scripts that do not match it.
abstract final class _BistScreen {
  /// Format of the snapshot file (first line), raised when lines change meaning
  static const fileVersion = 1;

  /// `web`, `ios`, `android`, `macos`… – folder of the snapshot file
  static String get platform => platformOs;

  /// Name of the screen, as the file name: route without parameters (`/post/123?x=1` → `post_id`), then
  /// `-page-<class>` for a page pushed over that route without the router ([pushedPage]: `explore-page-profile-screen`;
  /// a named one: its own route), `-dialog-<title>` when a dialog / bottom sheet is open, or `-tab-<tab>` for the selected
  /// tab of a tab bar
  static String name(String? route) {
    final page = pushedPage(route);
    var name = page != null && page.startsWith('/') ? _routeName(page) : _routeName(route);
    if (page != null && !page.startsWith('/')) name = '$name-page-${slug(page.replaceAllMapped(RegExp('([a-z0-9])([A-Z])'), (m) => '${m[1]} ${m[2]}'))}';
    final dialog = _dialogName();
    if (dialog != null) return '$name-dialog-$dialog';
    final tab = _tabName();
    return tab == null ? name : '$name-tab-$tab';
  }

  static String _routeName(String? route) {
    final path = (route ?? '').split(RegExp('[?#]')).first;
    final segments = [
      for (final s in path.split('/'))
        if (s.isNotEmpty) RegExp(r'^(\d+|[0-9a-fA-F-]{16,})$').hasMatch(s) ? 'id' : slug(s),
    ];
    final name = segments.where((s) => s.isNotEmpty).join('_');
    return name.isEmpty ? 'root' : name;
  }

  /// The page on top when the app's router does not know it – `Navigator.push(MaterialPageRoute(…))` inside a go_router
  /// route (the router still reports the route below): its route name when it has one, else the class of the page
  /// widget (`ProfileScreen`, or `page`). `null` when the top page is the one of [route] (or one the router built).
  static String? pushedPage(String? route) {
    final current = _BistExecutor._trimRoute((route ?? '').split(RegExp('[?#]')).first);
    // Every ModalRoute puts a PageStorage around its page; the routes of an Overlay come bottom to top: the last current
    // page route found is the one on top (a nested Navigator's page inside it comes after it too)
    ModalRoute<Object?>? top;
    for (final e in _BistExecutor._all((e) => e.widget is PageStorage)) {
      final r = ModalRoute.of(e);
      if (r is PageRoute && r.isCurrent && r.isActive) top = r;
    }
    if (top == null || top.settings is Page) return null;
    final n = top.settings.name;
    if (n != null && n.isNotEmpty) return _BistExecutor._trimRoute(n.split(RegExp('[?#]')).first) == current ? null : n;
    // MaterialPageRoute / CupertinoPageRoute: Semantics(scopesRoute: true, child: <the page>)
    for (final e in _BistExecutor._all((e) => e.widget is Semantics && (e.widget as Semantics).properties.scopesRoute == true)) {
      final child = (e.widget as Semantics).child;
      if (child != null && identical(ModalRoute.of(e), top)) return child.runtimeType.toString().replaceAll(RegExp('<.*'), '');
    }
    return 'page';
  }

  static const _vn = {'a': 'àáạảãâầấậẩẫăằắặẳẵ', 'e': 'èéẹẻẽêềếệểễ', 'i': 'ìíịỉĩ', 'o': 'òóọỏõôồốộổỗơờớợởỡ', 'u': 'ùúụủũưừứựửữ', 'y': 'ỳýỵỷỹ', 'd': 'đ'};
  static final _plain = {
    for (final e in _vn.entries)
      for (final c in e.value.split('')) c: e.key,
  };

  /// Lower case, without Vietnamese accents (`Cài đặt` → `cai dat`): for file names and loose matching
  static String fold(String s) => s.toLowerCase().split('').map((c) => _plain[c] ?? c).join();

  /// [s] for a file name: folded, numbers and quoted parts dropped, `a-z 0-9` joined by `-`, at most 30 characters
  static String slug(String s) {
    final t = fold(s).replaceAll(RegExp(r'''["'“”‘’«»][^"'“”‘’«»]*["'“”‘’«»]'''), ' ').replaceAll(RegExp(r'\d+'), ' ');
    final out = t.replaceAll(RegExp('[^a-z]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
    return out.length > 30 ? out.substring(0, 30).replaceAll(RegExp(r'-+$'), '') : out;
  }

  /// Name of the open dialog / bottom sheet: its route name, else its first text
  static String? _dialogName() {
    for (final e in _BistExecutor._all((e) => e.widget is Dialog || e.widget is AlertDialog || e.widget is BottomSheet || e.widget is CupertinoAlertDialog)) {
      final route = ModalRoute.of(e);
      if (route != null && !route.isCurrent) continue;
      final n = route?.settings.name;
      if (n != null && n.isNotEmpty) return slug(n).isEmpty ? 'dialog' : slug(n);
      String? first;
      void visit(Element c) {
        if (first != null) return;
        final t = _W.textOf(c.widget)?.trim();
        if (t != null && t.isNotEmpty) first = t;
        c.visitChildren(visit);
      }

      visit(e);
      final s = first == null ? '' : slug(first!);
      return s.isEmpty ? 'dialog' : s;
    }
    return null;
  }

  /// Label of the selected tab of the first tab bar on screen
  static String? _tabName() {
    for (final e in _BistExecutor._all((e) => e.widget is TabBar)) {
      if (_BistExecutor._visible([e]).isEmpty) continue;
      final bar = e.widget as TabBar;
      final controller = bar.controller ?? DefaultTabController.maybeOf(e);
      if (controller == null || controller.index >= bar.tabs.length) continue;
      final tab = bar.tabs[controller.index];
      final text = tab is Tab ? (tab.text ?? (tab.child is Text ? (tab.child! as Text).data : null)) : null;
      if (text != null && slug(text).isNotEmpty) return slug(text);
      return 'tab${controller.index + 1}';
    }
    return null;
  }

  /// Why the screen should not replace its snapshot file (`null`: save it): production data, or still loading
  static String? skipReason(BistProvider p) {
    if (p.isProduction) return 'production server';
    return isLoading ? 'still loading' : null;
  }

  /// A progress indicator is on screen
  static bool get isLoading => _BistExecutor._visible(
    _BistExecutor._all((e) => e.widget is CircularProgressIndicator || e.widget is LinearProgressIndicator || e.widget is CupertinoActivityIndicator),
  ).isNotEmpty;

  /// Content of the snapshot file: a header (format, app, device, server, route, time), then one line per element
  static String fileText(BistProvider p, String screen, List<_SnapLine> lines) {
    String two(int v) => v.toString().padLeft(2, '0');
    final t = DateTime.now();
    return [
      '# flutter_bist snapshot $fileVersion · $screen',
      '# app ${p.appName ?? '?'} ${p.appVersion ?? ''} · $platform ${p.deviceName ?? ''} · server ${p.serverName ?? '?'}',
      '# route ${p.currentRoute ?? '?'} · ${t.year}-${two(t.month)}-${two(t.day)} ${two(t.hour)}:${two(t.minute)}',
      for (final l in lines) l.doc,
    ].join('\n');
  }

  /// [lines] kept by `find` (text or key contains it, accents and case ignored) and `only` (types, e.g. `button,input`).
  /// Neither: only what can be tapped or typed into (no plain texts).
  static List<_SnapLine> filter(List<_SnapLine> lines, Object? find, Object? only) {
    final f = find is String && find.trim().isNotEmpty ? fold(find.trim()) : null;
    final types = switch (only) {
      final String s when s.trim().isNotEmpty => s.split(RegExp(r'[,\s]+')).where((t) => t.isNotEmpty).toSet(),
      final List<Object?> l when l.isNotEmpty => l.whereType<String>().toSet(),
      _ => null,
    };
    return [
      for (final l in lines)
        if ((f == null || fold(l.label).contains(f) || (l.key != null && fold(l.key!).contains(f))) &&
            (types != null ? types.contains(l.type) : (f != null || l.type != 'text')))
          l,
    ];
  }

  /// Up to 3 lines close to [find] (shared words, letters in order, the same text without spaces / dashes), comparing the
  /// label and the Key, for a `find` that matched nothing. One word: a lower bar (`logout` ~ `Log out`, `sign-out`).
  static List<_SnapLine> similar(List<_SnapLine> lines, String find) {
    final f = fold(find.trim());
    String compact(String s) => s.replaceAll(RegExp(r'[\s\-_.·:/]+'), '');
    final fc = compact(f);
    final words = f.split(RegExp(r'[\s\-_.·:/]+')).where((w) => w.length > 1).toSet();
    double score(String text) {
      final a = fold(text);
      final ac = compact(a);
      if (fc.isNotEmpty && (ac.contains(fc) || (ac.length > 2 && fc.contains(ac)))) return 1;
      final shared = words.where(a.contains).length / (words.isEmpty ? 1 : words.length);
      // Longest common subsequence, relative to the longer text
      final dp = List.generate(fc.length + 1, (_) => List.filled(ac.length + 1, 0));
      for (var i = 1; i <= fc.length; i++) {
        for (var j = 1; j <= ac.length; j++) {
          dp[i][j] = fc[i - 1] == ac[j - 1] ? dp[i - 1][j - 1] + 1 : math.max(dp[i - 1][j], dp[i][j - 1]);
        }
      }
      final longest = math.max(fc.length, ac.length);
      return math.max(shared, longest == 0 ? 0 : dp[fc.length][ac.length] / longest);
    }

    final bar = words.length <= 1 ? .4 : .5;
    final ranked = [
      for (final l in lines)
        if (l.label.isNotEmpty || l.key != null) (l, math.max(l.label.isEmpty ? 0.0 : score(l.label), l.key == null ? 0.0 : score(l.key!))),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    return [
      for (final (l, s) in ranked.take(3))
        if (s >= bar) l,
    ];
  }

  /// Steps of the loaded scripts that run on the screen now (after a `nav` to this route with no tap in between, or with
  /// `route:` of this route) and whose element is not on it: (`<case> step <n>: <step>`). Steps with `{{variables}}`,
  /// `notExpect` and steps after a tap (the screen may have changed) are not checked.
  static List<String> missingSteps(Bist bist) {
    final now = _BistExecutor._trimRoute((bist.provider.currentRoute ?? '').split(RegExp('[?#]')).first);
    final out = <String>[];
    void steps(String where, List<BistAction> list) {
      String? route;
      for (final (i, s) in list.indexed) {
        final j = s.toJson();
        final cmd = j['cmd'];
        final path = j['path'];
        if (cmd == 'nav' && path is String) {
          route = path;
          continue;
        }
        final stepRoute = j['route'] is String ? j['route']! as String : route;
        // `toggle` has an id too, but finds nothing
        final finds = kFindCommands.contains(cmd) && (j['label'] is String || j['id'] is String || j['icon'] is String);
        if (cmd == 'expect' && !finds && j['route'] is String) route = j['route']! as String;
        if (finds && cmd != 'notExpect' && stepRoute != null && !jsonEncode(j).contains('{{')) {
          if (_BistExecutor._trimRoute(stepRoute.split(RegExp('[?#]')).first) == now && !_shown(j)) out.add('$where step ${i + 1}: ${_describe(j)}');
        }
        // A tap / back / sub-test may open another screen: the route of the next steps is unknown
        if (!{'expect', 'notExpect', 'wait', 'input', 'log', 'note', 'perf', 'snapshot'}.contains(cmd)) route = null;
      }
    }

    void unit(BistUnit u, String path) {
      final where = '$path${u.id ?? u.name}';
      steps('$where (pre)', u.pre);
      if (u is BistCase) steps(where, u.steps);
      if (u is BistSuite) {
        for (final c in u.allUnits) {
          unit(c, '$where/');
        }
      }
      steps('$where (after)', u.after);
    }

    for (final r in bist.scripts) {
      unit(r, '');
    }
    return out;
  }

  static String _describe(Map<String, Object?> j) => [
    j['cmd'],
    if (j['label'] != null) '"${j['label']}"',
    if (j['id'] != null) '#${j['id']}',
    if (j['icon'] != null) 'icon:${j['icon']}',
    if (j['type'] != null) '(${j['type']})',
  ].join(' ');

  /// The element of step [j] is on screen now (no waiting, no scrolling)
  static bool _shown(Map<String, Object?> j) {
    final text = j['label'] as String?;
    final key = j['id'] as String?;
    final icon = j['icon'] as String?;
    final type = WidgetType.values.where((t) => t.name == j['type']).firstOrNull;
    final match = TextMatch.values.where((t) => t.name == j['match']).firstOrNull ?? TextMatch.exact;
    // An image / SVG icon named by the app's provider: not checked here
    if (text == null && key == null && _W.icons[icon] == null) return true;
    final q = _Query(text: text, id: key, icon: icon, type: type, match: match);
    final List<Element> base;
    if (text != null) {
      base = _BistExecutor._all((e) => _W.textsOf(e.widget).any((t) => t != null && q.textMatches(t.trim())));
    } else if (key != null) {
      base = _BistExecutor._all((e) => q.idMatches(_BistExecutor._keyOf(e.widget)));
    } else {
      base = _BistExecutor._all((e) => e.widget is Icon && (e.widget as Icon).icon?.codePoint == _W.icons[icon]?.codePoint);
    }
    final hits = base.where((e) => (key == null || text == null || _BistExecutor._hasKeyAround(e, key)) && (type == null || _BistExecutor._isType(e, type)));
    return _BistExecutor._visible(hits.toList()).isNotEmpty;
  }
}
