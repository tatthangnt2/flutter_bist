part of '../flutter_bist.dart';

/// One fake response of `mockApi`
class _ApiMock {
  final String api;
  final int status;
  final String? body;
  final int? delay;
  int? times;
  final String? method;

  /// Stays after the run ends (`keep: true`)
  final bool keep;

  _ApiMock(this.api, this.status, this.body, this.delay, this.times, this.method, {this.keep = false});

  bool matches(String m, Uri uri) => uri.toString().contains(api) && (method == null || m.toUpperCase() == method);
}

/// Fake server: matching (url, method, times, delay, offline) lives here; [BistProvider.attachNetwork] turns the result
/// into the app's HTTP client response. One for the app ([Bist]): attached on the first `mockApi` / `offline`; when a run
/// ends ([endRun]) the mocks / offline without `keep` are removed, and it is detached once nothing is left.
class _NetworkMock {
  final _mocks = <_ApiMock>[];
  bool _offline = false;
  bool _offlineKept = false;
  bool _attached = false;

  /// Receives one log line per request answered here (blocked by offline, or a mock) – see [Bist._emitLog]
  void Function(BistLog log)? onLog;

  bool get offline => _offline;

  /// Mocks / offline that stay after the run, as a short text for `app_info` (`null`: none)
  String? get kept {
    final parts = [
      if (_offline && _offlineKept) 'offline',
      for (final m in _mocks)
        if (m.keep) 'mockApi ${m.method ?? '*'} "${m.api}" → ${m.status}',
    ];
    return parts.isEmpty ? null : parts.join(', ');
  }

  void setOffline(bool v, {bool keep = false}) {
    _attach();
    _offline = v;
    _offlineKept = v && keep;
    _detachIfEmpty();
  }

  void add(_ApiMock m) {
    _attach();
    _mocks.insert(0, m); // the newest mock wins
  }

  void reset() {
    _mocks.clear();
    _offline = false;
    _offlineKept = false;
    _detachIfEmpty();
  }

  void _attach() {
    if (_attached) return;
    Bist.instance.provider.attachNetwork(_onRequest);
    _attached = true;
  }

  void _detachIfEmpty() {
    if (!_attached || _offline || _mocks.isNotEmpty) return;
    _attached = false;
    Bist.instance.provider.detachNetwork();
  }

  /// End of a run: removes what was not kept
  void endRun() {
    _mocks.removeWhere((m) => !m.keep);
    if (!_offlineKept) _offline = false;
    _detachIfEmpty();
  }

  void _log(String what, String method, Uri uri) => onLog?.call(
    BistLog(
      'BIST $what ${method.toUpperCase()} ${uri.path}',
      level: 'warn',
      time: DateTime.now(),
      data: {'url': '${uri.hasAuthority ? '${uri.scheme}://${uri.authority}' : ''}${uri.path}'},
    ),
  );

  Future<BistMockResult?> _onRequest(String method, Uri uri) async {
    if (_offline) {
      _log('offline', method, uri);
      return const BistOffline();
    }
    final m = _mocks.where((m) => m.matches(method, uri)).firstOrNull;
    if (m == null) return null;
    if (m.times != null) {
      m.times = m.times! - 1;
      if (m.times! <= 0) _mocks.remove(m);
    }
    _log('mockApi ${m.status}', method, uri);
    if (m.delay != null && m.delay! > 0) await Future<void>.delayed(Duration(milliseconds: m.delay!));
    return BistMockResponse(m.status, m.body ?? '{}', message: m.status >= 400 ? serverMessage(m.body) : null);
  }

  /// Message in an error body (`message` / `Message` / `error` / `title`), or the body itself when it is plain text
  static String? serverMessage(String? body) {
    if (body == null || body.trim().isEmpty) return null;
    try {
      final j = jsonDecode(body);
      if (j is Map) {
        for (final k in const ['message', 'Message', 'error', 'title']) {
          if (j[k] is String && (j[k] as String).isNotEmpty) return j[k] as String;
        }
      }
      return null;
    } on FormatException {
      return body;
    }
  }
}
