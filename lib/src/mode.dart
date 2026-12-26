part of '../flutter_bist.dart';

/// How much of the scripts a run covers ([Bist.run], the run dialog, MCP `run`, `--dart-define=BIST_RUN_MODE=quick`)
enum BistRunMode {
  /// Only the main scenarios ([Bist.mainOf]) and what they need
  quick,

  /// Every test written in the scripts
  full,

  /// [full], then tests BIST makes itself from the forms of the tests that passed ([BistDeepPlan]). They type and send
  /// odd values: never on a production server.
  deep;

  /// The mode called [name] (`quick`, `full`, `deep`), `null` when there is none
  static BistRunMode? of(String? name) => values.where((m) => m.name == name?.trim().toLowerCase()).firstOrNull;
}

/// Tags that mark a unit as a main scenario in the script (`tags: ['main']`; `chinh` is the Vietnamese word)
const kBistMainTags = {'main', 'chinh'};

/// Folders of a project whose scripts are there to be called with `runTest`: running the project leaves them out
const kBistReuseFolders = ['api', 'components'];

/// The tree of a project: one group per folder, with the id `<script id>.<folder>` (`project.screens`)
extension BistProjectTree on BistUnit {
  /// This is the group of one of the [kBistReuseFolders] (`project.components`)
  bool get isReuseGroup {
    final root = parent;
    return this is BistSuite && root is BistScript && root.id != null && kBistReuseFolders.any((f) => id == '${root.id}.$f');
  }

  /// This is in one of the [kBistReuseFolders], or the group itself: `runTest`, `needs` and a run of this very node work
  /// as for any other, but the BIST box has no ▶ for the groups in it
  bool get isReused => path.any((u) => u.isReuseGroup);

  /// What a run of this node covers: a project without the groups of [kBistReuseFolders], any other node as it is
  List<BistUnit> get runParts {
    final me = this;
    return me is BistScript && me.units.any((u) => u.isReuseGroup)
        ? [
            for (final u in me.units)
              if (!u.isReuseGroup) u,
          ]
        : [me];
  }
}

/// The main scenarios: which units they are, and the tester's own choice ([setMain], remembered on the device)
extension BistMainScenarios on Bist {
  /// The main scenarios in [node], in script order – what a [BistRunMode.quick] run covers. A suite, sequence or script is a
  /// point where the flow branches; at each one a quick run takes only:
  ///
  /// - the branches marked as main ([setMain], else a tag of [kBistMainTags]). A marked suite or sequence counts as a
  ///   whole, e.g. a flow that goes through several accounts;
  /// - none marked: the branches with a mark further inside;
  /// - no mark at all: the first branch ([unmarkedOf] tells where). One for a tester ([BistUnit.manual]) is passed over.
  ///
  /// The other branches are left out, whatever is marked inside them.
  List<BistUnit> mainOf(BistUnit node) {
    node = _unwrap(node);
    if (node is! BistSuite || isMarkedMain(node)) return node.runParts;
    return [for (final u in _branchesOf(node)) ...mainOf(u)];
  }

  /// The groups where a quick run of [node] takes the first of several branches only because none is marked: it may not be
  /// the main one (e.g. "Cancel")
  List<BistSuite> unmarkedOf(BistUnit node) {
    node = _unwrap(node);
    if (node is! BistSuite || isMarkedMain(node)) return const [];
    final units = node.units.where((u) => !u.isReuseGroup);
    return [if (!units.any(_hasMark) && units.where(_canLead).length > 1) node, for (final u in _branchesOf(node)) ...unmarkedOf(u)];
  }

  /// The branches of [g] a quick run follows
  List<BistUnit> _branchesOf(BistSuite g) {
    final units = g.units.where((u) => !u.isReuseGroup);
    final marked = units.where(isMarkedMain).toList();
    if (marked.isNotEmpty) return marked;
    final deeper = units.where(_hasMark).toList();
    return deeper.isNotEmpty ? deeper : units.where(_canLead).take(1).toList();
  }

  /// [u] is marked, or something inside it is
  bool _hasMark(BistUnit u) => isMarkedMain(u) || u is BistSuite && u.manual == null && _mainChoice(u) != false && u.units.any(_hasMark);

  /// [u] can be the first branch: it has a test that runs without a tester, and the tester did not turn it off
  bool _canLead(BistUnit u) => u.manual == null && _mainChoice(u) != false && (u is! BistSuite || u.units.any(_canLead));

  /// [u] itself is marked as main: chosen on this device, else by a tag in the script (tags of its parents do not count)
  bool isMarkedMain(BistUnit u) => _mainChoice(u) ?? u.tags.any(kBistMainTags.contains);

  /// [u] is a main scenario of its group: marked, or the test a quick run of the group starts with when nothing is marked
  bool isMainOfGroup(BistUnit u) {
    final group = u.parent;
    return isMarkedMain(u) || group != null && u is! BistSuite && _branchesOf(group).any((x) => identical(x, u));
  }

  /// What [g] contains, in the order it runs: a script's `pre` units, the main scenarios marked by the script or the tester,
  /// the others, the `after` units. The items of a sequence keep their order. Numbers follow the script, not this order.
  List<BistUnit> orderOf(BistSuite g) => g is BistScript ? [...g.preUnits, ...g.runOrder, ...g.afterUnits] : g.runOrder;

  /// Whether a quick run of the script of [u] runs [u]: it is a main scenario, or inside one
  bool isMain(BistUnit u) {
    final path = u.path;
    for (final (i, x) in path.indexed) {
      if (x is! BistSuite || isMarkedMain(x)) return true;
      if (i + 1 < path.length && !_branchesOf(x).any((b) => identical(b, path[i + 1]))) return false;
    }
    return false;
  }

  /// [u] is one of the main scenarios of its script ([mainOf]), not only inside one: the star in the list
  bool isMainOfScript(BistUnit u) => isMain(u) && !u.path.any((x) => !identical(x, u) && isMarkedMain(x));

  /// The tester's choice for [u]: main or not; `null` forgets it (the script decides again). Kept on the device
  /// (`BistProvider.storageDir`), not written to the script. Choosing one more keeps the main scenario its group has: the
  /// first test, when nothing was marked yet.
  Future<void> setMain(BistUnit u, bool? main) async {
    final (script, unit) = _mainKey(u);
    final group = u.parent;
    if (main == true && group != null && !group.units.any(isMarkedMain)) {
      for (final m in _branchesOf(group)) {
        // Not a group: marked, it would run as a whole
        if (m is! BistSuite) (_mainChoices[script] ??= {})[_mainKey(m).$2] = true;
      }
    }
    if (main == null) {
      _mainChoices[script]?.remove(unit);
    } else {
      (_mainChoices[script] ??= {})[unit] = main;
    }
    _changed();
    try {
      await storageWriteSource(provider.storageDir, 'main.json', jsonEncode(_mainChoices));
    } catch (e) {
      debugPrint('[BIST] cannot save the main scenarios: $e');
    }
  }

  /// The main scenarios of [c]; with [only], those of the nodes asked for: a group gives its own, a test counts only when it
  /// is in one of [c]
  List<BistUnit> _mainIn(BistUnit c, Iterable<BistUnit>? only) {
    final mains = mainOf(c);
    if (only == null) return mains;
    return [
      for (final o in only)
        if (o.path.any((x) => mains.any((m) => identical(x, m)))) o else if (o is BistSuite) ...mainOf(o),
    ];
  }

  /// Warning of a quick run of [c] (or of the nodes [only]) that had to guess a main branch, `null` when all are marked
  String? _unmarkedWarning(BistUnit c, Iterable<BistUnit>? only) {
    final groups = <BistSuite>{
      for (final g in unmarkedOf(c))
        if (only == null || only.any((o) => o.path.any((x) => identical(x, g)))) g,
      if (only != null)
        for (final o in only) ...unmarkedOf(o),
    };
    if (groups.isEmpty) return null;
    final names = [for (final g in groups.take(5)) '"${g.name}"', if (groups.length > 5) '… ${groups.length - 5} more'];
    return 'No main branch marked in ${names.join(', ')}: the first one runs. Mark the main one with tags: [\'main\']';
  }

  bool? _mainChoice(BistUnit u) {
    if (_mainChoices.isEmpty) return null;
    final (script, unit) = _mainKey(u);
    return _mainChoices[script]?[unit];
  }

  /// A unit without id is known by its number and name: a script changed since then does not mark another unit by mistake
  static (String, String) _mainKey(BistUnit u) => (u.path.first.id ?? u.path.first.name, u.id ?? '${u.number} ${u.name}');

  Future<void> _restoreMain() async {
    _mainChoices.clear();
    try {
      final text = await storageReadSource(provider.storageDir, 'main.json');
      if (text == null) return;
      for (final MapEntry(:key, :value) in (jsonDecode(text) as Map).entries) {
        _mainChoices['$key'] = {
          for (final e in (value as Map).entries)
            if (e.value is bool) '${e.key}': e.value as bool,
        };
      }
    } catch (e) {
      debugPrint('[BIST] cannot read the main scenarios: $e');
    }
  }
}

extension on BistSuite {
  /// [units] as they run: main scenarios marked by the script or the tester first, the others in script order. The order
  /// of a sequence never changes, and a unit that needs another one keeps its place.
  List<BistUnit> get runOrder {
    if (this is BistSequence) return units;
    bool first(BistUnit u) => u.needs.isEmpty && Bist.instance.isMarkedMain(u);
    return [...units.where(first), ...units.where((u) => !first(u))];
  }
}
