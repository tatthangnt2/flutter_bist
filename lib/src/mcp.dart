part of '../flutter_bist.dart';

/// MCP server inside the app ([Model Context Protocol](https://modelcontextprotocol.io), Streamable HTTP transport, JSON
/// responses): AI agents (Claude Code, Cursor, Codex…) list the scripts, run them, run steps they write on the fly, read
/// the results, logs and screenshots, and look at the screen – on a real device and in a release build.
///
/// Start it with [Bist.serveMcp] or `--dart-define=BIST_MCP_PORT=7357` (see [Bist.init]). The agent connects to
/// [url] (`http://localhost:7357/mcp`):
/// - iOS simulator, desktop: as is (same machine);
/// - Android (emulator or USB device): `adb forward tcp:7357 tcp:7357` first;
/// - a device on Wi-Fi: start with `shared: true` (listens on every network interface, needs a [token]) and use the
///   device IP.
///
/// Claude Code: `claude mcp add bist -- dart run flutter_bist:bist_mcp` (bridge `bin/bist_mcp.dart`, runs `adb forward`
/// itself), or straight over HTTP: `claude mcp add --transport http bist http://localhost:7357/mcp` (with a token: `--header "Authorization: Bearer TOKEN"`).
/// Not on the web (a browser cannot listen on a port).
class BistMcpServer {
  /// MCP versions this server speaks, newest first (the client's version is used when listed, else the newest)
  static const protocolVersions = ['2025-11-25', '2025-06-18', '2025-03-26'];

  /// Port used when none is given
  static const defaultPort = 7357;

  final Bist bist;
  PlatformMcpHttpHandle? _http;
  PlatformMcpWsHandle? _ws;

  /// Required as `Authorization: Bearer <token>` when set
  final String? token;

  BistMcpServer._(this.bist, this.token);

  /// Newest app logs (at most 300), for the `logs` tool
  final _logs = <BistLog>[];
  BistProvider? _logsFrom;
  void Function()? _stopLogs;

  void Function()? _stopOwnLogs;

  void _addLog(BistLog l) {
    _logs.add(l);
    if (_logs.length > 300) _logs.removeAt(0);
  }

  /// Listens to the logs of the current provider (again when [Bist.init] replaced it), and once to BIST's own lines
  /// (requests blocked by `offline`, answered by `mockApi`)
  void _listenLogs() {
    _stopOwnLogs ??= bist._listenOwnLogs(_addLog);
    if (identical(_logsFrom, bist.provider)) return;
    _stopLogs?.call();
    _logsFrom = bist.provider;
    _stopLogs = bist.provider.listenLogs(_addLog);
  }

  /// One log as a short line; values of secret-looking keys (token, password…) hidden
  static String _logLine(BistLog l) {
    String two(int v) => v.toString().padLeft(2, '0');
    var data = _logData(l.data);
    data = data.replaceAllMapped(RegExp(r'"([^"]*)"\s*:\s*("(?:[^"\\]|\\.)*"|[^,}\]]+)'), (m) => kSecretPattern.hasMatch(m[1]!) ? '"${m[1]}":"***"' : m[0]!);
    if (data.length > 200) data = '${data.substring(0, 200)}…';
    return '${two(l.time.hour)}:${two(l.time.minute)}:${two(l.time.second)} ${l.level} ${l.tag}${data.isEmpty ? '' : ' $data'}';
  }

  /// Data of a log as text: JSON, values JSON does not know (Duration, DateTime, an object of the app) by their `toString`
  static String _logData(Object? data) {
    if (data == null) return '';
    if (data is String) return data;
    try {
      return jsonEncode(data, toEncodable: (v) => '$v');
    } catch (_) {
      return '$data'; // Keys that are not text, a list inside itself
    }
  }

  /// Starts listening on [port] (`0`: any free port) – loopback only unless [shared]. [shared] without [token] makes a
  /// random token (printed in the `BIST|` line).
  static Future<BistMcpServer> start(Bist bist, {int port = defaultPort, bool shared = false, String? token}) async {
    if (kIsWeb) throw UnsupportedError('The BIST MCP server does not run on the web');
    if (shared && (token == null || token.isEmpty)) {
      final r = math.Random.secure();
      token = List.generate(16, (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
    }
    final cleanToken = token == null || token.isEmpty ? null : token;
    final mcp = BistMcpServer._(bist, cleanToken);
    mcp._http = await platformStartMcpHttp(
      port: port,
      shared: shared,
      token: cleanToken,
      onJsonRpc: mcp._handleBody,
      onError: (Object e) => debugPrint('[BIST] MCP: $e'),
    );
    mcp._listenLogs();
    return mcp;
  }

  /// Connects to an MCP bridge over WebSocket (reverse connection – works on Flutter Web as well as mobile/desktop).
  static Future<BistMcpServer> connectWebSocket(Bist bist, {required Uri url, String? token}) async {
    final cleanToken = token == null || token.isEmpty ? null : token;
    final mcp = BistMcpServer._(bist, cleanToken);
    mcp._listenLogs();
    mcp._ws = await platformConnectMcpWs(url: url, token: cleanToken, onJsonRpc: mcp._handleBody, onLog: (String m) => debugPrint('[BIST] $m'));
    return mcp;
  }

  int get port => _http?.port ?? _ws?.url.port ?? 0;

  /// Address the agent connects to (HTTP) or the bridge URL connected to (WebSocket)
  Uri get url => _http?.url ?? _ws!.url;

  /// Whether the WebSocket reverse connection is currently open (always true for HTTP server mode until closed)
  bool get connected => _http != null || (_ws?.connected ?? false);

  Future<void> close() async {
    _stopLogs?.call();
    _stopOwnLogs?.call();
    await _http?.close();
    await _ws?.close();
  }

  Future<Object?> _handleBody(Object? body) async {
    if (body is List) {
      final all = [for (final m in body) await handle(m)].nonNulls.toList();
      return all.isEmpty ? null : all;
    }
    return handle(body);
  }

  // ==== JSON-RPC ====

  /// Answers one JSON-RPC message (`null` for a notification or a response: nothing to send back)
  @visibleForTesting
  Future<Map<String, Object?>?> handle(Object? message) async {
    if (message is! Map || message['jsonrpc'] != '2.0') return _error(null, -32600, 'Invalid request');
    final id = message['id'];
    final method = message['method'];
    if (method is! String) return null; // a response from the client
    if (id == null) return null; // a notification (notifications/initialized, cancelled…)
    final params = message['params'] is Map ? Map<String, Object?>.from(message['params'] as Map) : const <String, Object?>{};
    switch (method) {
      case 'initialize':
        final asked = params['protocolVersion'];
        return _ok(id, {
          'protocolVersion': protocolVersions.contains(asked) ? asked : protocolVersions.first,
          'capabilities': {'tools': <String, Object?>{}},
          'serverInfo': {'name': 'flutter_bist', 'title': 'BIST – ${bist.provider.appName ?? 'app'}', 'version': kBistVersion},
          'instructions': _instructions,
        });
      case 'ping':
        return _ok(id, <String, Object?>{});
      case 'tools/list':
        return _ok(id, {'tools': _tools});
      case 'tools/call':
        final name = params['name'];
        if (!_tools.any((t) => t['name'] == name)) return _error(id, -32602, 'Unknown tool: $name');
        final args = params['arguments'] is Map ? Map<String, Object?>.from(params['arguments'] as Map) : <String, Object?>{};
        try {
          return _ok(id, await _call(name as String, args));
        } on _ToolError catch (e) {
          return _ok(id, _text(e.message, error: true));
        } catch (e) {
          return _ok(id, _text('$e', error: true));
        }
      default:
        return _error(id, -32601, 'Method not found: $method');
    }
  }

  static Map<String, Object?> _ok(Object? id, Object? result) => {'jsonrpc': '2.0', 'id': id, 'result': result};

  static Map<String, Object?> _error(Object? id, int code, String message) => {
    'jsonrpc': '2.0',
    'id': id,
    'error': {'code': code, 'message': message},
  };

  static Map<String, Object?> _text(String text, {bool error = false}) => {
    'content': [
      {'type': 'text', 'text': text},
    ],
    if (error) 'isError': true,
  };

  static Map<String, Object?> _json(Object? json) => _text(const JsonEncoder.withIndent(' ').convert(json));

  static Map<String, Object?> _image(List<int> jpg, [String? note]) => {
    'content': [
      if (note != null) {'type': 'text', 'text': note},
      {'type': 'image', 'data': base64Encode(jpg), 'mimeType': 'image/jpeg'},
    ],
  };

  // ==== Tools ====

  static const _instructions =
      'BIST runs test scripts inside this Flutter app and drives its UI like a finger. '
      'Call app_info first: when production is true the app talks to the real server – only read (no steps that create, '
      'change or delete data; nodes marked writes are refused there). '
      'list_scripts shows the scripts (number, id, last status); run runs a node by number or id with its preconditions; '
      'run_steps runs steps you write (same JSON as the script steps, e.g. {"cmd":"tap","label":"Save"}). '
      'run has a mode: quick (main scenarios), full, deep (adds generated tests, numbered <test>.g1…; status review = a person '
      'has to say whether the app did right: read its error). '
      'A failed test gives the error and the texts on screen; read_file reads its logs / screenshots (paths from the '
      'result), screenshot and screen show the app now. One run at a time.';

  static Map<String, Object?> _tool(String name, String description, [Map<String, Object?> props = const {}, List<String> required = const []]) => {
    'name': name,
    'description': description,
    'inputSchema': {'type': 'object', 'properties': props, if (required.isNotEmpty) 'required': required},
  };

  static const _node = {'type': 'string', 'description': 'Node number (e.g. "1.2.3") or id'};

  static final _tools = [
    _tool(
      'app_info',
      'The app: name, version, device, server (production or not), language (locale), test toggles (turn with the toggle step), '
          'current route, whether a run is in progress.',
    ),
    _tool('list_scripts', 'Outline of the loaded scripts: number, type, name, id, last status, flags (writes, tester, manual).', {
      'node': {..._node, 'description': 'Only this node (number or id); default: every script'},
      'depth': {'type': 'integer', 'description': 'Levels below the node to show (default: all)'},
    }),
    _tool('get_script', 'The JSON of one node (its steps, pre / after actions, children).', {'node': _node}, ['node']),
    _tool(
      'run',
      'Runs a node (a script, a suite or a test) with the pre units of its script, the preconditions of its suites and the '
          'items before it in a sequence. Waits for the end and returns the result tree (status, error, screen texts, folder '
          'and files of each test).',
      {
        'node': _node,
        'settings': {
          'type': 'object',
          'description':
              'Values of the script settings (see list_scripts / get_script), e.g. {"account":"review","slow":true}; '
              'the others keep their default. Steps read them as {{data.<id>}}',
        },
        'tags': {
          'type': 'array',
          'items': {'type': 'string'},
          'description': 'Only the tests of the node with one of these tags (e.g. ids of test cases), and what they need',
        },
        'mode': {
          'type': 'string',
          'enum': [for (final m in BistRunMode.values) m.name],
          'description':
              'quick: only the main scenarios (flag main in list_scripts); full (default): every written test; deep: full, then tests '
              'BIST makes itself from the forms (odd values, double tap, combinations) – they create data, none on production',
        },
        'locales': {
          'type': 'array',
          'items': {'type': 'string'},
          'description':
              'Languages to run in, of the locales of the script, e.g. ["en"]. Default: full / deep run in its first language and size, then '
              'go through the screens in the other sizes and languages; quick in the first ones only',
        },
        'sizes': {
          'type': 'array',
          'items': {'type': 'string'},
          'description': 'Screen sizes to run at, of the sizes of the script, e.g. ["desktop"] (needs BistView.overlay)',
        },
        'wait': {'type': 'boolean', 'description': 'Wait for the end (default true); false: start and return, then call results'},
        'skipTester': {'type': 'boolean', 'description': 'Skip tests that need a tester (confirm / ask), default true'},
      },
      ['node'],
    ),
    _tool(
      'run_steps',
      'Runs steps written now as one test (not saved). Each step is script JSON: the command in "cmd", e.g. '
          '{"cmd":"tap","label":"Login"} (or "id": Key, "icon"), {"cmd":"input","label":"Phone","value":"0900000000"} (value = '
          'what to type), {"cmd":"expect","label":"Home"}, {"cmd":"nav","path":"/settings"}, {"cmd":"runTest","script":"<node id>"}, '
          '{"cmd":"mockApi","api":"/posts/1","status":404,"body":{"message":"Gone"}}, {"cmd":"offline","keep":true} '
          '(kept across calls until {"cmd":"resetApi"}), {"cmd":"locale","value":"vi"}, {"cmd":"toggle","id":"new-ui","on":true}, {"cmd":"snapshot"}. Prefer "id" (Key) to "label": texts '
          'change with the language – with text steps pass locale. Wrong steps are not run: the answer names each step and key to fix. '
          'Returns the result like run, then the screen it ended on (name, element count; with find / only: the matching '
          'lines, as snapshot).',
      {
        'steps': {
          'type': 'array',
          'items': {'type': 'object'},
          'description': 'Actions in script JSON, each with "cmd"',
        },
        'name': {'type': 'string', 'description': 'Name of the test (default "MCP")'},
        'writes': {'type': 'boolean', 'description': 'The steps create / change / delete data (refused on production)'},
        'locale': {
          'type': 'string',
          'description': 'Language the steps are written for (e.g. "vi"): the app switches to it first and back after (BistProvider.switchLocale)',
        },
        ..._screenFilters,
      },
      ['steps'],
    ),
    _tool('results', 'Runs so far (newest first, index 0), or the result tree of one run.', {
      'run': {'type': 'integer', 'description': 'Index of the run (0 = newest); omit for the list'},
    }),
    _tool(
      'read_file',
      'Reads a file of a run: a .log as text, a .jpg screenshot as an image. Path from a result (dir + file).',
      {
        'path': {'type': 'string', 'description': 'Absolute path, or relative to the BIST folder (e.g. "2026-11-25 20-50-01/1.2/step.log")'},
      },
      ['path'],
    ),
    _tool('screenshot', 'Screenshot of the app now (JPEG). With out (bridge only): saved to that file, only the path returned.', {
      'out': {'type': 'string', 'description': 'File to save to (bridge bin/bist_mcp.dart): relative to its --out folder, or absolute'},
    }),
    _tool('screen', 'Texts shown on the screen now (at most 40) and the current route.'),
    _tool(
      'snapshot',
      'What is on screen as short lines, cheaper than a screenshot: `screen <name> · route …`, then `e3 button "Save" #key @x,y`, '
          '`e4 input "Phone" value "…"`, `e5 text "Total 120"` (label, Key, state). Returns only the lines kept by find / only; '
          'neither: buttons, inputs, checkboxes (no plain texts). The bridge saves every element to '
          '<--out>/snapshot/<platform>/<screen>.txt (read it when needed) and with diff returns what changed. Use a ref '
          'with tap_ref; refs change after every snapshot.',
      {
        ..._screenFilters,
        'max': {'type': 'integer', 'description': 'Most lines returned (default 60)'},
        'look': {
          'type': 'boolean',
          'description': 'true = add colour, background, contrast, font and size to each line, to compare with the design (use with find / only)',
        },
        'diff': {
          'description':
              'Bridge only: true = what changed since the saved file of this screen; a path = since that file. '
              'For data that changes; not needed to find a button',
        },
      },
    ),
    _tool('logs', 'Newest app logs (API calls, errors…), oldest first, one short line each; secret values hidden.', {
      'errors': {'type': 'boolean', 'description': 'Only errors (level error / damage)'},
      'tag': {'type': 'string', 'description': 'Only logs whose tag contains this'},
      'find': {'type': 'string', 'description': 'Only logs whose line (tag or data) contains this text (case and Vietnamese accents ignored)'},
      'limit': {'type': 'integer', 'description': 'Most lines (default 30)'},
    }),
    _tool(
      'tap_ref',
      'Taps the element with this ref from the last snapshot, then returns a new snapshot.',
      {
        'ref': {'type': 'string', 'description': 'e.g. "e3"'},
      },
      ['ref'],
    ),
    _tool(
      'check_scripts',
      'Steps of the loaded scripts that run on this screen (after a nav to this route, or with route:) and whose element is '
          'not on it now: a script that would fail here. No waiting, no scrolling: elements below the fold are reported too.',
    ),
  ];

  static const _screenFilters = {
    'find': {'type': 'string', 'description': 'Only lines whose label or Key contains this (case and Vietnamese accents ignored)'},
    'only': {'type': 'string', 'description': 'Only these types, e.g. "button,input" (button, input, checkbox, radio, dropdown, text, image)'},
  };

  Future<Map<String, Object?>> _call(String name, Map<String, Object?> a) async {
    _listenLogs();
    final p = bist.provider;
    switch (name) {
      case 'app_info':
        final route = _orNull(() => p.currentRoute);
        return _json({
          'app': _orNull(() => p.appName),
          'version': _orNull(() => p.appVersion),
          'appId': ?_orNull(() => bist.appId),
          'device': _orNull(() => p.deviceName),
          'server': _orNull(() => p.serverName),
          'production': _orNull(() => p.isProduction),
          'locale': ?_locale(p),
          if (p.toggles.isNotEmpty) 'toggles': [for (final t in p.toggles) _toggleJson(t)],
          'route': route,
          'page': ?_orNull(() => _BistScreen.pushedPage(route)),
          'ready': _isReady(p),
          'network': ?bist._network.kept,
          'running': bist.isRunning,
          if (bist.isPaused) 'paused': true,
          'scripts': bist.scripts.length,
          'results': bist.results.length,
          'bist': kBistVersion,
        });
      case 'list_scripts':
        final depth = a['depth'] is int ? a['depth'] as int : 1 << 20;
        final roots = a['node'] == null ? bist.scripts : [_find(a['node'])];
        final lines = <String>[];
        for (final r in roots) {
          _outline(r, 0, depth, lines);
        }
        return _text(lines.isEmpty ? 'No scripts loaded' : lines.join('\n'));
      case 'get_script':
        return _json(_find(a['node']).toJson());
      case 'run':
        final node = _find(a['node']);
        final given = a['settings'];
        if (given != null && given is! Map) throw const _ToolError('settings: an object {"<setting id>": value}');
        final settings = given == null ? null : Map<String, Object?>.from(given as Map);
        final script = node.script;
        if (script != null) {
          final (_, errors) = bist.settingsFor(script, settings);
          if (errors.isNotEmpty) throw _ToolError('Not run: ${errors.join('; ')}');
        } else if (settings != null && settings.isNotEmpty) {
          throw const _ToolError('Not run: this node has no script settings');
        }
        final mode = a['mode'] == null ? BistRunMode.full : BistRunMode.of('${a['mode']}');
        if (mode == null) throw _ToolError('mode: ${BistRunMode.values.map((m) => m.name).join(', ')}');
        final tags = a['tags'];
        if (tags != null && (tags is! List || tags.isEmpty || tags.any((t) => t is! String))) throw const _ToolError('tags: a list of tags');
        List<BistUnit>? only;
        if (tags is List) {
          only = [
            for (final c in node is BistSuite ? node.cases : [node as BistCase])
              if (c.allTags.any(tags.contains)) c,
          ];
          if (only.isEmpty) throw _ToolError('Not run: no test of "${node.name}" has one of the tags ${tags.join(', ')}');
        }
        List<String>? names(String k) {
          final v = a[k];
          if (v == null) return null;
          if (v is! List || v.any((t) => t is! String)) throw _ToolError('$k: a list of names');
          return v.cast<String>();
        }

        final locales = names('locales'), sizes = names('sizes');
        final wrong = bist.variantErrors(node, locales: locales, sizes: sizes);
        if (wrong.isNotEmpty) throw _ToolError('Not run: ${wrong.join('; ')}');
        return _run(
          node,
          locales: locales,
          sizes: sizes,
          wait: a['wait'] != false,
          skipTester: a['skipTester'] != false,
          settings: settings,
          only: only,
          mode: mode,
        );
      case 'run_steps':
        final (steps, renamed, errors) = _readSteps(a);
        if (errors.isNotEmpty) {
          // Nothing run: say which step / key is wrong, and still show where the app is
          final msg = ['Steps not run – fix and call run_steps again:', ...errors, if (renamed.isNotEmpty) 'renamed: ${renamed.join(', ')}'].join('\n');
          return _withScreen(_text(msg, error: true), a, quiet: a['find'] == null && a['only'] == null, header: 'Screen now:');
        }
        final BistScript root;
        try {
          root = BistScript.fromJson({
            'bist': kBistFormat,
            'type': 'script',
            'id': 'mcp',
            'name': 'MCP',
            'units': [
              {
                'type': 'case',
                'name': a['name'] is String ? a['name'] : 'MCP',
                'writes': a['writes'] == true,
                if (a['locale'] is String) 'locale': a['locale'],
                'steps': steps,
              },
            ],
          });
        } on FormatException catch (e) {
          return _withScreen(_text('Steps not run: ${e.message}', error: true), a, quiet: true, header: 'Screen now:');
        }
        var out = await _run(root.units.single, wait: true, skipTester: false);
        if (renamed.isNotEmpty)
          out = {
            ...out,
            'content': [
              ...out['content']! as List,
              {'type': 'text', 'text': 'renamed: ${renamed.join(', ')} – use the real names next time'},
            ],
          };
        final failed = bist.results.firstOrNull?.status.isFailure ?? false;
        // A text step failed without a locale: say which language the app shows (the texts may be another language's)
        final textSteps = localeWarnings({'type': 'case', 'locale': a['locale'], 'steps': steps});
        if (failed && textSteps.isNotEmpty) {
          out = {
            ...out,
            'content': [
              ...out['content']! as List,
              {'type': 'text', 'text': 'the app is in locale "${_locale(p) ?? '?'}": text steps depend on the language – find by id, or pass locale'},
            ],
          };
        }
        return _withScreen(out, a, quiet: a['find'] == null && a['only'] == null, failed: failed);
      case 'results':
        final i = a['run'];
        if (i == null) {
          return _json([for (final (n, r) in bist.results.indexed) _runSummary(r, n)]);
        }
        if (i is! int || i < 0 || i >= bist.results.length) throw _ToolError('No run $i (${bist.results.length} runs)');
        return _json(_resultJson(bist.results[i], root: true));
      case 'read_file':
        return _read(a['path']);
      case 'screenshot':
        final jpg = await _BistExecutor._captureJpg();
        if (jpg == null) throw const _ToolError('Cannot take a screenshot now (nothing painted yet)');
        return _image(jpg);
      case 'screen':
        return _json({'route': p.currentRoute, 'page': ?_BistScreen.pushedPage(p.currentRoute), 'texts': _BistExecutor._screenTexts()});
      case 'logs':
        final limit = a['limit'] is int ? a['limit'] as int : 30;
        final tag = a['tag'] is String ? a['tag'] as String : null;
        final find = a['find'] is String && (a['find'] as String).trim().isNotEmpty ? _BistScreen.fold((a['find'] as String).trim()) : null;
        final list = _logs
            .where((l) => (a['errors'] != true || l.isError) && (tag == null || l.tag.contains(tag)))
            .map(_logLine)
            .where((line) => find == null || _BistScreen.fold(line).contains(find))
            .toList();
        final shown = list.skip(math.max(0, list.length - limit));
        return _text([if (list.length > limit) '… ${list.length - limit} older', ...shown].join('\n'));
      case 'snapshot':
        try {
          return _withScreen(null, a);
        } catch (_) {
          if (_isReady(p)) rethrow;
          throw const _ToolError('The app is still starting or waits for a system dialog (a permission): answer it, then call snapshot again');
        }
      case 'check_scripts':
        return _text(bist.checkScripts().join('\n'));
      case 'tap_ref':
        if (bist.isRunning) throw const _ToolError('A run is in progress');
        final e = _BistExecutor._refs[a['ref']];
        if (e == null || !e.mounted) throw _ToolError('No element ${a['ref']} on screen now – call snapshot again');
        // Refs are elements of the app (the snapshot leaves the BIST panel out): close the panel that covers them
        if (BistOwnUi.closeAll()) await Future<void>.delayed(BistTouch.settle);
        final err = await BistTouch.tap(e);
        if (err != null) throw _ToolError(err);
        await Future<void>.delayed(const Duration(milliseconds: 300));
        final page = _BistScreen.pushedPage(p.currentRoute);
        return _text(['route ${p.currentRoute ?? '?'}${page == null ? '' : ' · page $page'}', ..._BistExecutor._snapshot()].join('\n'));
    }
    throw _ToolError('Unknown tool: $name');
  }

  static Map<String, Object?> _toggleJson(BistToggle t) {
    bool? on;
    try {
      on = t.read();
    } catch (_) {}
    return {'id': t.id, 'label': t.label, 'on': on};
  }

  static String? _locale(BistProvider p) => _orNull(() => p.currentLocale);

  /// Value of a getter of the app's provider; `null` when it throws (the app is still starting)
  static T? _orNull<T>(T? Function() read) {
    try {
      return read();
    } catch (_) {
      return null;
    }
  }

  static bool _isReady(BistProvider p) => _orNull(() => p.isReady) ?? false;

  /// Steps of `run_steps` as the agent wrote them: `steps` (or `actions`; a list, one step, or JSON text), names agents
  /// often use renamed (`command` → `cmd`, runTest `id` → `script`, …). Returns (steps, renames, errors – one line per
  /// wrong step: `step 2 (tap): …`).
  static (List<Object?>, List<String>, List<String>) _readSteps(Map<String, Object?> a) {
    final renamed = <String>[];
    var raw = a['steps'];
    if (raw == null && a['actions'] != null) {
      raw = a['actions'];
      renamed.add('actions → steps');
    }
    if (raw is String) {
      try {
        raw = jsonDecode(raw);
      } on FormatException catch (e) {
        return (const [], renamed, ['steps: not valid JSON (${e.message}) – pass a list of objects, e.g. [{"cmd":"tap","label":"Save"}]']);
      }
    }
    if (raw is Map) raw = [raw];
    if (raw is! List || raw.isEmpty) {
      final keys = a.keys.where((k) => !k.startsWith('_')).toList();
      return (const [], renamed, ['steps: a non-empty list of actions, e.g. [{"cmd":"tap","label":"Save"}] (arguments given: ${keys.join(', ')})']);
    }
    final steps = <Object?>[];
    final errors = <String>[];
    for (final (i, s) in raw.indexed) {
      if (s is! Map) {
        errors.add('step ${i + 1}: an object like {"cmd":"tap","label":"Save"}, not ${s.runtimeType}');
        continue;
      }
      final step = _deepCopy(s) as Map<String, Object?>;
      for (final r in renameStepAliases(step)) {
        renamed.add('step ${i + 1} $r');
      }
      steps.add(step);
      try {
        BistAction.fromJson(step);
      } on FormatException catch (e) {
        final cmd = step['cmd'] is String ? ' (${step['cmd']})' : '';
        for (final line in e.message.split('\n')) {
          errors.add(line.replaceFirst(RegExp(r'^Step'), 'step ${i + 1}$cmd'));
        }
      }
    }
    return (steps, renamed, errors);
  }

  static Object? _deepCopy(Object? v) => switch (v) {
    Map() => <String, Object?>{for (final e in v.entries) '${e.key}': _deepCopy(e.value)},
    List() => [for (final x in v) _deepCopy(x)],
    _ => v,
  };

  BistUnit _find(Object? idOrNumber) {
    if (idOrNumber is! String || idOrNumber.isEmpty) throw const _ToolError('node: a number (e.g. "1.2") or an id');
    return bist.find(idOrNumber) ?? (throw _ToolError('No such node: $idOrNumber (see list_scripts)'));
  }

  void _outline(BistUnit u, int level, int depth, List<String> lines) {
    final type = switch (u) {
      BistScript() => 'script',
      BistSequence() => 'sequence',
      BistSuite() => 'suite',
      _ => 'case',
    };
    final last = bist.lastStatus(u);
    final flags = [
      if (bist.isMainOfScript(u)) 'main',
      if (u.writes) 'writes',
      if (u is BistCase && u.needsTester) 'tester',
      if (u.manual != null) 'manual',
      if (u.needs.isNotEmpty) 'needs ${u.needs.join(', ')}',
      if (u.data.isNotEmpty) 'data: ${u.data.keys.join(', ')}',
      if (u is BistScript) ...[
        if (u.appIds.isNotEmpty) 'apps: ${u.appIds.entries.map((e) => e.value.isEmpty ? e.key : '${e.key} ${e.value}').join(', ')}',
        if (u.publish != null || u.publishDate != null) 'published ${[?u.publish, ?u.publishDate].join(' ')}',
        if (u.lastModify != null) 'modified ${u.lastModify}',
        if (u.settings.isNotEmpty) 'settings: ${u.settings.map((x) => '${x.id}=${x.defaultValue}').join(', ')}',
        if (u.oldFormat) 'old format',
        ?bist.appWarning(u),
      ],
    ];
    lines.add(
      '${'  ' * level}${bist.numberOf(u)} [$type] ${u.name}'
      '${u.id == null ? '' : ' (id: ${u.id})'}'
      '${last == BistStatus.none ? '' : ' – ${last.name}'}'
      '${flags.isEmpty ? '' : ' {${flags.join(', ')}}'}',
    );
    if (u is BistSuite && level < depth) {
      for (final c in u.allUnits) {
        _outline(c, level + 1, depth, lines);
      }
    }
  }

  /// Snapshot answer (appended to [result] when given): `screen <name> · route … · N elements`, the lines kept by
  /// `find` / `only` (none when [quiet]), a line about script steps missing here; with `_save` (set by the bridge) the
  /// file content under `bistSave` – the bridge writes it, compares it (`diff`) and removes it before the agent sees it.
  Map<String, Object?> _withScreen(
    Map<String, Object?>? result,
    Map<String, Object?> a, {
    bool quiet = false,
    bool failed = false,
    String header = 'Ended on:',
  }) {
    final p = bist.provider;
    final all = _BistExecutor._snapLines();
    final screen = _BistScreen.name(p.currentRoute);
    final page = _BistScreen.pushedPage(p.currentRoute);
    final max = a['max'] is int ? a['max'] as int : 60;
    final kept = _BistScreen.filter(all, a['find'], a['only']);
    final texts = all.where((l) => l.type == 'text').length;
    final under = _BistExecutor.underBarrier;
    final head =
        'screen $screen · route ${p.currentRoute ?? '?'}${page == null ? '' : ' · page $page'} · ${all.length} elements'
        '${under == 0 ? '' : ' ($under under the dialog left out)'}';
    final find = a['find'];
    final lines = <String>[
      if (result != null) header,
      if (quiet || a['find'] != null || a['only'] != null) head else '$head ($texts texts not shown: find / only "text")',
      if (BistOwnUi.isOpen) 'BIST panel is open over the app (left out here): run, run_steps and tap_ref close it first',
      if (!quiet) ...[
        for (final l in kept.take(max)) '${l.line}${a['look'] == true ? ' · ${_BistExecutor.lookOf(l.ref)}' : ''}',
        if (kept.length > max) '… ${kept.length - max} more',
        if (kept.isEmpty && find is String) ...['0/${all.length} match "$find"', for (final l in _BistScreen.similar(all, find)) 'similar: ${l.line}'],
      ],
    ];
    final missing = _BistScreen.missingSteps(bist).length;
    if (missing > 0) lines.add('scripts: $missing steps not on this screen (check_scripts)');
    final text = {'type': 'text', 'text': lines.join('\n')};
    final skip = failed ? 'the steps failed' : _BistScreen.skipReason(p);
    return {
      ...?result,
      'content': [...?(result?['content'] as List?), text],
      if (a['_save'] == true) 'bistSave': {'platform': _BistScreen.platform, 'screen': screen, 'skip': ?skip, 'text': _BistScreen.fileText(p, screen, all)},
    };
  }

  Future<Map<String, Object?>> _run(
    BistUnit node, {
    required bool wait,
    required bool skipTester,
    Map<String, Object?>? settings,
    List<BistUnit>? only,
    BistRunMode mode = BistRunMode.full,
    List<String>? locales,
    List<String>? sizes,
  }) async {
    if (bist.isPaused) throw const _ToolError('Another run is in progress, paused by the tester – ask them to continue it in the BIST box');
    if (bist.isRunning) throw const _ToolError('Another run is in progress – wait for it (results) and try again');
    final before = bist.skipTester;
    bist.skipTester = skipTester;
    final future = bist
        .runVariants(node, settings: settings, only: only, mode: mode, locales: locales, sizes: sizes)
        .whenComplete(() => bist.skipTester = before);
    if (!wait) {
      unawaited(future);
      return _text('Started ${bist.numberOf(node)} "${node.name}" – call results (run 0) to follow it');
    }
    final rs = await future;
    return _json(
      rs.length == 1
          ? _resultJson(rs.single, root: true)
          : {
              'runs': [for (final r in rs) _resultJson(r, root: true)],
            },
    );
  }

  Map<String, Object?> _runSummary(BistResult r, int index) => {
    'run': index,
    'target': '${bist.numberOf(r.target)} ${r.target.name}',
    'time': r.time.toIso8601String(),
    if (r.mode != BistRunMode.full) 'mode': r.mode.name,
    if ((r.variant?.label ?? '').isNotEmpty) 'variant': r.variant!.label,
    'status': r.status.name,
    'counts': _counts(r),
    'ms': r.duration.inMilliseconds,
    'dir': ?r.dir,
  };

  static Map<String, int> _counts(BistResult r) => {
    for (final s in BistStatus.values)
      if (s != BistStatus.none && r.count(s) > 0) s.name: r.count(s),
  };

  Map<String, Object?> _resultJson(BistResult r, {bool root = false}) {
    List<String>? files;
    final dir = r.dir;
    if (r.isCase && dir != null) {
      try {
        files = runListFiles(dir);
      } catch (_) {}
    }
    return {
      if (root) ...{
        'target': bist.numberOf(r.target),
        if (r.mode != BistRunMode.full) 'mode': r.mode.name,
        if ((r.variant?.label ?? '').isNotEmpty) 'variant': r.variant!.label,
        'done': r.done,
        'counts': _counts(r),
        if (r.cases.any((c) => c.appErrors.isNotEmpty)) 'withAppErrors': r.cases.where((c) => c.appErrors.isNotEmpty).length,
        if (r.warnings.isNotEmpty) 'warnings': r.warnings,
      },
      'number': r.number,
      'name': r.unit.name,
      'id': ?r.unit.id,
      'status': r.status.name,
      'error': ?r.error,
      if (r.appErrors.isNotEmpty) 'appErrors': r.appErrors,
      if (r.duration > Duration.zero) 'ms': r.duration.inMilliseconds,
      'dir': ?dir,
      'files': ?files,
      // Tests not run (outside the target) are left out: they only make the tree longer
      if (r.children.isNotEmpty)
        'children': [
          for (final c in r.children)
            if (c.status != BistStatus.none || identical(c.unit, r.target)) _resultJson(c),
        ],
    };
  }

  Future<Map<String, Object?>> _read(Object? path) async {
    if (path is! String || path.isEmpty) throw const _ToolError('path: a file of a run');
    final PlatformReadFileResult f;
    try {
      f = await runReadBistFile(bist.provider.tempDir, path);
    } on ArgumentError catch (e) {
      throw _ToolError('${e.message}');
    }
    if (f.isImage) return _image(f.bytes ?? const [], f.realPath);
    final text = f.text ?? '';
    return _text(text.length > 100000 ? '${text.substring(0, 100000)}\n… (cut, ${text.length} characters)' : text);
  }
}

class _ToolError {
  final String message;

  const _ToolError(this.message);
}
