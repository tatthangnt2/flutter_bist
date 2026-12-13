/// Texts of the BIST UI ([BistLocalizations], English by default) and [BistLocalizationsDelegate] to pick them by the app
/// locale. Exported by `package:flutter_bist/flutter_bist.dart`.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../flutter_bist.dart';

/// Texts of [BistView]. Translate by creating an instance with your texts, then either add a [BistLocalizationsDelegate] to
/// `MaterialApp.localizationsDelegates` or pass it to [BistView] / [BistView.overlay] (`localizations:`).
class BistLocalizations {
  /// Texts of the nearest [Localizations] (from [BistLocalizationsDelegate]); English when the app has no delegate
  static BistLocalizations of(BuildContext context) => Localizations.of<BistLocalizations>(context, BistLocalizations) ?? const BistLocalizations();

  const BistLocalizations({
    this.title = 'BIST',
    this.units = 'Scripts',
    this.results = 'Results',
    this.data = 'Test data',
    this.noData = 'Data and files that come with the scripts – coming soon',
    this.noScripts = 'No scripts – Bist.init(scriptAssets: ...) / Bist.instance.add(...)',
    this.noResults = 'No runs yet – long-press a script to run it',
    this.sequential = 'sequential',
    this.writes = '✎ writes data',
    this.needsTester = 'needs a tester',
    this.notApplicable = 'not for this version',
    this.suite = 'Suite',
    this.sequence = 'Sequential suite',
    this.test = 'Test',
    this.tests = _tests,
    this.writesInfo = 'writes data – runs on non-production servers only',
    this.needsTesterInfo = _needsTesterInfo,
    this.versions = _versions,
    this.notForVersion = _notForVersion,
    this.screenshotOnFailure = 'Screenshot on failure',
    this.skipTester = 'Skip tests that need a tester',
    this.stats = _stats,
    this.cancel = 'Cancel',
    this.run = 'Run',
    this.runAll = 'Run all',
    this.busy = 'Another run in progress',
    this.close = 'Close',
    this.today = 'Today',
    this.inProgress = 'running',
    this.runningUnit = 'Running…',
    this.waiting = 'waiting',
    this.notReached = 'not reached',
    this.folder = 'Folder',
    this.status = _status,
    this.back = 'Back',
    this.settings = 'Settings',
    this.checkScripts = 'Check scripts',
    this.loadFailed = 'Not loaded, the scripts stay as they were',
    this.urlOrJson = 'URL or script JSON',
    this.urlOrJsonHint = 'https://…/scripts.json, or the JSON: one suite or a list of suites',
    this.togglesTitle = 'Test toggles',
    this.noToggles = 'The app declares no toggles (BistProvider.toggles)',
    this.add = 'Add',
    this.addSource = 'Add a script source',
    this.name = 'Name',
    this.set = 'SET',
    this.delete = 'Delete',
    this.save = 'Save',
    this.useNow = 'Use it now',
    this.defaultTag = '(default)',
    this.sourceKind = _sourceKind,
    this.sourceLine = _sourceLine,
    this.suitesCount = _suites,
  });

  final String title, units, results, data, noData, noScripts, noResults;

  /// Tags after a script name
  final String sequential, writes, needsTester, notApplicable;

  /// Run dialog
  final String suite, sequence, test, writesInfo, screenshotOnFailure, skipTester, cancel, run, runAll, busy, close;

  /// Statistics line of the run dialog: tests in the node, how many need a tester
  final String Function(int total, int tester) stats;
  final String Function(int count) tests;
  final String Function(String reason) needsTesterInfo;
  final String Function(String? min, String? max) versions;
  final String Function(String version) notForVersion;

  /// Title bar, ⚙ Settings, Check scripts
  final String back, settings, checkScripts, loadFailed, urlOrJson, urlOrJsonHint, togglesTitle, noToggles;

  /// Script sources list and its Add popup
  final String add, addSource, name, set, delete, save, useNow, defaultTag;

  /// `1 suite`, `3 suites`
  final String Function(int n) suitesCount;

  /// Name of a script source in Settings: In the app / URL / Paste
  final String Function(BistSourceKind kind) sourceKind;

  /// Script source in use: `in the app · 2 suites`, `Staging · URL · 1 suite`, `Mine · pasted 14:05 · 1 suite`,
  /// `… · saved copy from 14:05` (a URL not reachable now)
  final String Function(BistSource source) sourceLine;

  /// Results
  final String today, inProgress, runningUnit, waiting, notReached, folder;
  final String Function(BistStatus s) status;

  static String _tests(int n) => n == 1 ? '1 test' : '$n tests';
  static String _stats(int total, int tester) => '${_tests(total)} · $tester need a tester';
  static String _needsTesterInfo(String reason) => 'needs a tester: $reason';
  static String _versions(String? min, String? max) => 'versions ${min ?? ''}..${max ?? ''}';
  static String _notForVersion(String v) => 'not for version $v';
  static String _status(BistStatus s) => s.label;
  static String _sourceKind(BistSourceKind k) => switch (k) {
    BistSourceKind.app => 'In the app',
    BistSourceKind.url => 'URL',
    BistSourceKind.paste => 'Paste',
  };
  static String _suites(int n) => n == 1 ? '1 suite' : '$n suites';
  static String _sourceLine(BistSource s) {
    final at = s.time == null ? '' : hhmm(s.time!);
    return switch (s.kind) {
      BistSourceKind.app => 'in the app · ${_suites(s.suites)}',
      BistSourceKind.url => '${s.name} · URL · ${_suites(s.suites)}${s.savedCopy ? ' · saved copy from $at' : ''}',
      BistSourceKind.paste => '${s.name} · pasted $at · ${_suites(s.suites)}',
    };
  }

  /// `14:05`
  static String hhmm(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}

/// Vietnamese texts of [BistView] (tiếng Việt): `localizations: const BistLocalizationVi()` on [BistView] /
/// [BistView.overlay], or by the app locale: `BistLocalizationsDelegate({'vi': BistLocalizationVi()})`.
class BistLocalizationVi extends BistLocalizations {
  const BistLocalizationVi()
    : super(
        noData: 'Dữ liệu, file đi kèm kịch bản – sẽ có sau',
        noScripts: 'Chưa có kịch bản – Bist.init(scriptAssets: ...)',
        noResults: 'Chưa chạy lần nào – giữ lâu một mục ở Scripts để chạy',
        sequential: 'tuần tự',
        writes: '✎ ghi DEV',
        needsTester: 'cần tester',
        notApplicable: 'không áp dụng',
        suite: 'Nhóm',
        sequence: 'Nhóm chạy lần lượt',
        test: 'Bài test',
        tests: _viTests,
        writesInfo: 'ghi dữ liệu – chỉ chạy trên máy chủ DEV',
        needsTesterInfo: _viNeedsTesterInfo,
        versions: _viVersions,
        notForVersion: _viNotForVersion,
        screenshotOnFailure: 'Chụp màn hình khi lỗi',
        skipTester: 'Bỏ qua bài cần tester',
        stats: _viStats,
        cancel: 'Huỷ',
        run: 'Chạy',
        runAll: 'Chạy tất cả',
        busy: 'Đang chạy mục khác',
        close: 'Đóng',
        inProgress: 'đang chạy',
        runningUnit: 'Đang chạy…',
        waiting: 'chờ chạy',
        notReached: 'không chạy tới',
        folder: 'Thư mục',
        back: 'Quay lại',
        settings: 'Cài đặt',
        checkScripts: 'Kiểm kịch bản',
        loadFailed: 'Không nạp được, giữ kịch bản cũ',
        urlOrJson: 'URL hoặc JSON kịch bản',
        urlOrJsonHint: 'https://…/scripts.json, hoặc JSON: một bộ hoặc danh sách bộ',
        togglesTitle: 'Tính năng thử',
        noToggles: 'App chưa khai báo công tắc nào (BistProvider.toggles)',
        add: 'Thêm',
        addSource: 'Thêm nguồn kịch bản',
        name: 'Tên',
        delete: 'Xoá',
        save: 'Lưu',
        useNow: 'Dùng ngay',
        defaultTag: '(mặc định)',
        sourceKind: _viSourceKind,
        sourceLine: _viSourceLine,
        suitesCount: _viSuites,
      );
}

String _viSourceKind(BistSourceKind k) => switch (k) {
  BistSourceKind.app => 'Trong app',
  BistSourceKind.url => 'URL',
  BistSourceKind.paste => 'Dán',
};
String _viSuites(int n) => '$n bộ';
String _viSourceLine(BistSource s) {
  final at = s.time == null ? '' : BistLocalizations.hhmm(s.time!);
  return switch (s.kind) {
    BistSourceKind.app => 'trong app · ${s.suites} bộ',
    BistSourceKind.url => '${s.name} · URL · ${s.suites} bộ${s.savedCopy ? ' · bản lưu lúc $at' : ''}',
    BistSourceKind.paste => '${s.name} · dán lúc $at · ${s.suites} bộ',
  };
}

String _viTests(int n) => '$n bài';
String _viStats(int total, int tester) => '$total bài · $tester bài cần tester';
String _viNeedsTesterInfo(String reason) => 'cần tester: $reason';
String _viVersions(String? min, String? max) => 'bản ${min ?? ''}..${max ?? ''}';
String _viNotForVersion(String v) => 'không áp dụng cho bản $v';

/// Loads [BistLocalizations] for the app locale (by language code); other languages get [fallback] (English by default).
///
/// ```dart
/// MaterialApp(
///   localizationsDelegates: [
///     const BistLocalizationsDelegate({'vi': myVietnameseTexts}),
///     ...GlobalMaterialLocalizations.delegates,
///   ],
///   builder: BistView.overlay,
/// )
/// ```
class BistLocalizationsDelegate extends LocalizationsDelegate<BistLocalizations> {
  /// Texts by language code (`'vi'`, `'fr'`…)
  final Map<String, BistLocalizations> translations;

  /// Texts for languages not in [translations]
  final BistLocalizations fallback;

  const BistLocalizationsDelegate([this.translations = const {}, this.fallback = const BistLocalizations()]);

  /// Every locale is supported: missing languages use [fallback], so BIST never blocks the app's locale
  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<BistLocalizations> load(Locale locale) => SynchronousFuture(translations[locale.languageCode] ?? fallback);

  @override
  bool shouldReload(BistLocalizationsDelegate old) => !identical(old.translations, translations) || !identical(old.fallback, fallback);
}
