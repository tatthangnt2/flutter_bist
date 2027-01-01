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
    this.units = 'Test script',
    this.results = 'Test result',
    this.data = 'Test data',
    this.noData = 'The scripts have no data',
    this.sequential = 'sequential',
    this.writes = '✎ writes data',
    this.needsTester = 'needs a tester',
    this.notApplicable = 'not for this app',
    this.hasSettings = '⚙ settings',
    this.oldFormat = 'old format',
    this.script = 'Script',
    this.runSettings = 'Run settings',
    this.scriptInfo = _scriptInfo,
    this.suite = 'Suite',
    this.sequence = 'Sequential suite',
    this.test = 'Test',
    this.tests = _tests,
    this.writesInfo = 'writes data – runs on non-production servers only',
    this.needsTesterInfo = _needsTesterInfo,
    this.screenshotOnFailure = 'Screenshot on failure',
    this.skipTester = 'Skip tests that need a tester',
    this.stats = _stats,
    this.cancel = 'Cancel',
    this.run = 'Run',
    this.runAll = 'Run all',
    this.refreshScripts = 'Get the scripts again',
    this.busy = 'Another run in progress',
    this.resume = 'Continue',
    this.restart = 'Run from the start',
    this.pausedInfo = _pausedInfo,
    this.close = 'Close',
    this.today = 'Today',
    this.inProgress = 'running',
    this.runningUnit = 'Running…',
    this.appErrors = 'App error',
    this.waiting = 'waiting',
    this.notReached = 'not reached',
    this.folder = 'Folder',
    this.status = _status,
    this.back = 'Back',
    this.settings = 'Settings',
    this.checkScripts = 'Check scripts',
    this.downloadResult = 'Download the run (logs, screenshots, junit.xml) as one HTML file',
    this.loadFailed = 'Not loaded, the scripts stay as they were',
    this.urlOrJson = 'URL or script JSON',
    this.urlOrJsonHint = 'https://…/scripts.json, or the JSON: one script or a list of scripts',
    this.showButton = 'Shows the BIST button over the app',
    this.server = 'Server',
    this.source = 'BIST source',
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
    this.quick = 'Quick test',
    this.full = 'Full test',
    this.deep = 'Deep test',
    this.quickInfo = _quickInfo,
    this.fullInfo = 'Every test written in the scripts',
    this.deepInfo = _deepInfo,
    this.deepProduction = 'Production server: no generated test will run',
    this.mainScenario = 'Main scenario (runs first, and in a quick test)',
    this.noMain = 'No main scenario here',
    this.unmarkedInfo = _unmarkedInfo,
    this.variantsInfo = _variantsInfo,
    this.languages = 'Languages',
    this.screenSizes = 'Screen sizes',
    this.chooseAll = 'All',
    this.chooseOnly = _chooseOnly,
  });

  /// The three ways to run (`BistRunMode`)
  final String quick, full, deep;

  /// What each one runs; quick: names of the main scenarios; deep: how many tests BIST will make, name of the server
  final String Function(List<String> names) quickInfo;
  final String fullInfo;
  final String Function(int generated, String? server) deepInfo;
  final String deepProduction, mainScenario, noMain;

  /// Quick test: groups without a branch marked as main, where the first one runs
  final String Function(List<String> groups) unmarkedInfo;

  /// The runs of the languages, screen sizes chosen, in order (`vi · phone`)
  final String Function(List<String> runs) variantsInfo;

  /// Over the languages, the screen sizes to choose from, and the buttons that choose all of them, only the first one
  final String languages, screenSizes, chooseAll;
  final String Function(String first) chooseOnly;

  /// Name of [mode]
  String mode(BistRunMode mode) => switch (mode) {
    BistRunMode.quick => quick,
    BistRunMode.full => full,
    BistRunMode.deep => deep,
  };

  final String title, units, results, data, noData;

  /// Rows of ⚙ Settings: under "BIST v…" (its switch), then the lists of servers and of script sources
  final String showButton, server, source;

  /// Tags after a script name
  final String sequential, writes, needsTester, notApplicable, hasSettings, oldFormat;

  /// Second line of a script: version it is for, published by / on, last saved (`for 1.107.0 · published by An
  /// 2026-12-14 · saved 2026-12-14 09:30`); empty when the script has none of them
  final String Function(BistScript script) scriptInfo;

  /// Run dialog
  final String script, runSettings, suite, sequence, test, writesInfo, screenshotOnFailure, skipTester, cancel, run, runAll, refreshScripts, busy, close;

  /// Run dialog while a run is paused: go on with it, or end it and run what the dialog says from the start; what is paused, how
  /// many of its tests have ended
  final String resume, restart;
  final String Function(String name, int ended, int total) pausedInfo;

  /// Statistics line of the run dialog: tests in the node, how many need a tester
  final String Function(int total, int tester) stats;
  final String Function(int count) tests;
  final String Function(String reason) needsTesterInfo;

  /// Title bar, ⚙ Settings, Check scripts, download a run (web)
  final String back, settings, checkScripts, downloadResult, loadFailed, urlOrJson, urlOrJsonHint, togglesTitle, noToggles;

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
  final String today, inProgress, runningUnit, appErrors, waiting, notReached, folder;
  final String Function(BistStatus s) status;

  static String _tests(int n) => n == 1 ? '1 test' : '$n tests';
  static String _stats(int total, int tester) => '${_tests(total)} · $tester need a tester';
  static String _needsTesterInfo(String reason) => 'needs a tester: $reason';
  static String _scriptInfo(BistScript s) => _info(s, 'for', 'published', 'by', 'saved');

  /// [s] metadata in words: [forW] version, [published] [by] who date, [saved] date
  static String _info(BistScript s, String forW, String published, String by, String saved) {
    final versions = {
      for (final v in s.appIds.values)
        if (v.isNotEmpty) v,
    };
    return [
      if (versions.isNotEmpty) '$forW ${versions.join(', ')}',
      if (s.publish != null || s.publishDate != null) [published, if (s.publish != null) '$by ${s.publish}', ?_day(s.publishDate)].join(' '),
      if (s.lastModify != null) '$saved ${_day(s.lastModify)}',
    ].join(' · ');
  }

  /// `2026-12-14T09:30:00` → `2026-12-14 09:30`
  static String? _day(String? iso) {
    final t = iso == null ? null : DateTime.tryParse(iso);
    if (t == null) return iso;
    final d = '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
    return t.hour == 0 && t.minute == 0 && !iso!.contains('T') ? d : '$d ${hhmm(t)}';
  }

  static String _names(List<String> names, String more) => [...names.take(3), if (names.length > 3) '$more ${names.length - 3}'].join(', ');
  static String _quickInfo(List<String> names) => 'Only the main scenarios: ${_names(names, 'and')}${names.length > 3 ? ' more' : ''}';
  static String _unmarkedInfo(List<String> groups) => 'No main branch marked, the first one runs: ${_names(groups, 'and')}${groups.length > 3 ? ' more' : ''}';
  static String _variantsInfo(List<String> runs) => switch (runs.length) {
    < 2 => 'Runs in ${runs.join()}',
    <= 5 => 'All in ${runs.first}, then the screens in ${runs.skip(1).join(', ')}',
    _ => '${runs.length} runs: all in ${runs.first}, then only the screens in the other ${runs.length - 1}',
  };
  static String _chooseOnly(String first) => 'Only $first';
  static String _deepInfo(int n, String? server) =>
      'Every test, then about $n tests BIST makes from the forms: odd values, double tap, combinations. '
      'They may create data on ${server ?? 'the server'}.';

  static String _status(BistStatus s) => s.label;
  static String _sourceKind(BistSourceKind k) => switch (k) {
    BistSourceKind.app => 'In the app',
    BistSourceKind.url => 'URL',
    BistSourceKind.paste => 'Paste',
  };
  static String _pausedInfo(String name, int ended, int total) => 'Paused: $name ($ended/$total)';
  static String _suites(int n) => n == 1 ? '1 script' : '$n scripts';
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
        units: 'Kịch bản',
        results: 'Kết quả',
        data: 'Dữ liệu thử',
        noData: 'Kịch bản không có dữ liệu',
        sequential: 'tuần tự',
        writes: '✎ ghi DEV',
        needsTester: 'cần kiểm thử viên',
        notApplicable: 'không dành cho app này',
        hasSettings: '⚙ có cài đặt',
        oldFormat: 'định dạng cũ',
        script: 'Kịch bản',
        runSettings: 'Cài đặt lần chạy',
        scriptInfo: _viScriptInfo,
        suite: 'Nhóm',
        sequence: 'Nhóm chạy lần lượt',
        test: 'Bài kiểm thử',
        tests: _viTests,
        writesInfo: 'ghi dữ liệu – chỉ chạy trên máy chủ DEV',
        needsTesterInfo: _viNeedsTesterInfo,
        screenshotOnFailure: 'Chụp màn hình khi lỗi',
        skipTester: 'Bỏ qua bài cần kiểm thử viên',
        stats: _viStats,
        cancel: 'Huỷ',
        run: 'Chạy',
        runAll: 'Chạy tất cả',
        refreshScripts: 'Tải lại kịch bản',
        busy: 'Đang chạy mục khác',
        resume: 'Tiếp tục',
        restart: 'Chạy lại từ đầu',
        pausedInfo: _viPausedInfo,
        close: 'Đóng',
        today: 'Hôm nay',
        inProgress: 'đang chạy',
        runningUnit: 'Đang chạy…',
        appErrors: 'Lỗi của app',
        waiting: 'chờ chạy',
        notReached: 'không chạy tới',
        folder: 'Thư mục',
        status: _viStatus,
        back: 'Quay lại',
        settings: 'Cài đặt',
        checkScripts: 'Kiểm kịch bản',
        downloadResult: 'Tải lần chạy (log, ảnh, junit.xml) thành một tệp HTML',
        loadFailed: 'Không nạp được, giữ kịch bản cũ',
        urlOrJson: 'URL hoặc JSON kịch bản',
        urlOrJsonHint: 'https://…/scripts.json, hoặc JSON: một kịch bản hoặc danh sách kịch bản',
        showButton: 'Hiện nút BIST trên app',
        server: 'Máy chủ',
        source: 'Nguồn BIST',
        togglesTitle: 'Tính năng thử',
        noToggles: 'App chưa khai báo công tắc nào (BistProvider.toggles)',
        add: 'Thêm',
        addSource: 'Thêm nguồn kịch bản',
        name: 'Tên',
        set: 'ĐẶT',
        delete: 'Xoá',
        save: 'Lưu',
        useNow: 'Dùng ngay',
        defaultTag: '(mặc định)',
        sourceKind: _viSourceKind,
        sourceLine: _viSourceLine,
        suitesCount: _viSuites,
        quick: 'Chạy nhanh',
        full: 'Chạy đủ',
        deep: 'Chạy sâu',
        quickInfo: _viQuickInfo,
        variantsInfo: _viVariantsInfo,
        languages: 'Ngôn ngữ',
        screenSizes: 'Khổ màn hình',
        chooseAll: 'Tất cả',
        chooseOnly: _viChooseOnly,
        fullInfo: 'Mọi bài đã viết trong kịch bản',
        deepInfo: _viDeepInfo,
        deepProduction: 'Máy chủ Production: không chạy bài tự sinh',
        mainScenario: 'Kịch bản chính (chạy trước, có trong Chạy nhanh)',
        noMain: 'Không có kịch bản chính ở đây',
        unmarkedInfo: _viUnmarkedInfo,
      );
}

String _viStatus(BistStatus s) => switch (s) {
  BistStatus.none => 'Chưa chạy',
  BistStatus.running => 'Đang chạy',
  BistStatus.passed => 'Đạt',
  BistStatus.failed => 'Lỗi',
  BistStatus.skipped => 'Bỏ qua',
  BistStatus.preFailed => 'Lỗi bước chuẩn bị',
  BistStatus.manual => 'Cần kiểm thử viên',
  BistStatus.notApplicable => 'Không áp dụng',
  BistStatus.blocked => 'Bị chặn',
  BistStatus.review => 'Cần xem lại',
};
String _viSourceKind(BistSourceKind k) => switch (k) {
  BistSourceKind.app => 'Trong app',
  BistSourceKind.url => 'URL',
  BistSourceKind.paste => 'Dán',
};
String _viSuites(int n) => '$n kịch bản';
String _viSourceLine(BistSource s) {
  final at = s.time == null ? '' : BistLocalizations.hhmm(s.time!);
  return switch (s.kind) {
    BistSourceKind.app => 'trong app · ${s.suites} kịch bản',
    BistSourceKind.url => '${s.name} · URL · ${s.suites} kịch bản${s.savedCopy ? ' · bản lưu lúc $at' : ''}',
    BistSourceKind.paste => '${s.name} · dán lúc $at · ${s.suites} kịch bản',
  };
}

String _viVariantsInfo(List<String> runs) => switch (runs.length) {
  < 2 => 'Chạy ở ${runs.join()}',
  <= 5 => 'Chạy hết ở ${runs.first}, rồi các màn hình ở ${runs.skip(1).join(', ')}',
  _ => '${runs.length} lượt chạy: chạy hết ở ${runs.first}, ${runs.length - 1} lượt còn lại chỉ chạy các màn hình',
};
String _viChooseOnly(String first) => 'Chỉ $first';
String _viQuickInfo(List<String> names) => 'Chỉ chạy kịch bản chính: ${BistLocalizations._names(names, 'và')}${names.length > 3 ? ' bài khác' : ''}';
String _viUnmarkedInfo(List<String> groups) =>
    'Chưa đánh dấu nhánh chính, chạy nhánh đầu ở: ${BistLocalizations._names(groups, 'và')}${groups.length > 3 ? ' nhóm khác' : ''}';
String _viDeepInfo(int n, String? server) =>
    'Mọi bài đã viết, rồi khoảng $n bài BIST tự sinh từ các biểu mẫu: giá trị lạ, chạm hai lần, tổ hợp lựa chọn. '
    'Có thể tạo dữ liệu trên ${server ?? 'máy chủ'}.';
String _viTests(int n) => '$n bài';
String _viPausedInfo(String name, int ended, int total) => 'Đang tạm dừng: $name ($ended/$total)';
String _viStats(int total, int tester) => '$total bài · $tester bài cần kiểm thử viên';
String _viNeedsTesterInfo(String reason) => 'cần kiểm thử viên: $reason';
String _viScriptInfo(BistScript s) => BistLocalizations._info(s, 'cho bản', 'xuất bản', 'bởi', 'lưu');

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
