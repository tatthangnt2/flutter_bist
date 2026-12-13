import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bist/flutter_bist.dart' hide expect;
import 'package:flutter_bist/flutter_bist.dart' as b;
import 'package:flutter_test/flutter_test.dart';

/// Provider with its own storage folder (what Settings remembers) and temp folder
class _Provider extends BistProvider {
  final Directory storage;
  final Directory tmp = Directory.systemTemp.createTempSync('bist_source_tmp');
  bool production = false;

  _Provider(this.storage);

  @override
  Future<Directory> storageDir() async => storage;

  @override
  Future<Directory> tempDir() async => tmp;

  @override
  bool get isProduction => production;

  @override
  String? get serverName => production ? 'PROD' : 'DEV';
}

/// One script file in the app's assets
class _Bundle extends CachingAssetBundle {
  static const script = '{"schema":4,"type":"suite","id":"app","name":"App scripts","units":[{"type":"case","name":"a","steps":[{"cmd":"wait","ms":1}]}]}';

  @override
  Future<ByteData> load(String key) async {
    final text = key == 'AssetManifest.bin' ? null : (key == 'assets/bist/app.json' ? script : null);
    if (key == 'AssetManifest.bin') {
      return const StandardMessageCodec().encodeMessage(<String, Object>{
        'assets/bist/app.json': [
          {'asset': 'assets/bist/app.json'},
        ],
      })!;
    }
    if (text == null) throw FlutterError('no asset $key');
    return ByteData.sublistView(utf8.encode(text));
  }
}

String _suite(String id, {bool writes = false}) => jsonEncode({
  'schema': 4,
  'type': 'suite',
  'id': id,
  'name': 'Suite $id',
  'units': [
    {
      'type': 'case',
      'name': 'c',
      'writes': writes,
      'steps': [
        {'cmd': 'wait', 'ms': 1},
      ],
    },
  ],
});

class _RealHttp extends HttpOverrides {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory storage;
  late _Provider provider;

  setUp(() async {
    storage = Directory.systemTemp.createTempSync('bist_source');
    provider = _Provider(storage);
    Bist.instance.download = (_) async => throw const SocketException('offline');
    await Bist.init(provider: provider, scriptAssets: 'assets/bist/', bundle: _Bundle(), dartDefine: false);
  });

  List<String> ids() => [for (final s in Bist.instance.scripts) s.id!];

  test('starts with the app scripts', () {
    expect(ids(), ['app']);
    expect(Bist.instance.source.kind, BistSourceKind.app);
    expect(const BistLocalizations().sourceLine(Bist.instance.source), 'in the app · 1 suite');
    expect(const BistLocalizationVi().sourceLine(Bist.instance.source), 'trong app · 1 bộ');
  });

  test('paste: one root or a list replaces the scripts; invalid JSON / script keeps them, with the errors', () async {
    expect(await Bist.instance.loadPasted('[${_suite('p1')},${_suite('p2')}]'), isNull);
    expect(ids(), ['p1', 'p2']);
    expect(Bist.instance.source.kind, BistSourceKind.paste);
    expect(const BistLocalizations().sourceLine(Bist.instance.source), matches(RegExp(r'^pasted at \d\d:\d\d · 2 suites$')));

    expect(await Bist.instance.loadPasted('{oops'), startsWith('Not JSON'));
    final bad = await Bist.instance.loadPasted('{"schema":4,"type":"suite","id":"x","name":"x","units":[{"type":"case","name":"c","steps":[{"cmd":"tapp"}]}]}');
    expect(bad, contains('unknown command "tapp"'));
    expect(ids(), ['p1', 'p2'], reason: 'the old scripts stay');
  });

  test('remembered across app starts; back to the app scripts', () async {
    await Bist.instance.loadPasted(_suite('p1'));
    expect(await Bist.init(provider: _Provider(storage), scriptAssets: 'assets/bist/', bundle: _Bundle(), dartDefine: false), 1);
    expect(ids(), ['p1']);
    expect(Bist.instance.source.kind, BistSourceKind.paste);

    expect(await Bist.instance.useAppScripts(), isNull);
    expect(ids(), ['app']);
    await Bist.init(provider: _Provider(storage), scriptAssets: 'assets/bist/', bundle: _Bundle(), dartDefine: false);
    expect(Bist.instance.source.kind, BistSourceKind.app);
    expect(ids(), ['app']);
  });

  test('URL: downloaded and saved; offline at the next start: the saved copy, "saved copy from …"', () async {
    Bist.instance.download = (u) async => u.path.endsWith('s.json') ? _suite('u1') : throw const HttpException('HTTP 404');
    expect(await Bist.instance.loadUrl('https://example.com/bist/v2/s.json'), isNull);
    expect(ids(), ['u1']);
    expect(Bist.instance.source.shortUrl, 'example.com/…/s.json');
    expect(const BistLocalizations().sourceLine(Bist.instance.source), 'example.com/…/s.json · 1 suite');

    expect(await Bist.instance.loadUrl('https://example.com/missing.json'), contains('HTTP 404'));
    expect(ids(), ['u1'], reason: 'a failed download keeps the scripts');
    expect(await Bist.instance.loadUrl('not a url'), startsWith('Not a URL'));

    Bist.instance.download = (_) async => throw const SocketException('offline');
    await Bist.init(provider: _Provider(storage), scriptAssets: 'assets/bist/', bundle: _Bundle(), dartDefine: false);
    await Future<void>.delayed(const Duration(milliseconds: 50)); // the background download fails
    expect(ids(), ['u1']);
    expect(Bist.instance.source.savedCopy, isTrue);
    expect(const BistLocalizationVi().sourceLine(Bist.instance.source), matches(RegExp(r'^example.com/…/s.json \(bản lưu lúc \d\d:\d\d\) · 1 bộ$')));

    // Online again: the background download replaces the saved copy
    Bist.instance.download = (_) async => _suite('u2');
    await Bist.init(provider: _Provider(storage), scriptAssets: 'assets/bist/', bundle: _Bundle(), dartDefine: false);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(ids(), ['u2']);
    expect(Bist.instance.source.savedCopy, isFalse);
  });

  test('URL with the real HttpClient (dart:io)', () async {
    await HttpOverrides.runWithHttpOverrides(() async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((req) {
        req.response
          ..statusCode = req.uri.path == '/s.json' ? 200 : 404
          ..write(req.uri.path == '/s.json' ? _suite('net') : 'no')
          ..close();
      });
      Bist.instance.download = Bist.httpGet;
      expect(await Bist.instance.loadUrl('http://127.0.0.1:${server.port}/s.json'), isNull);
      expect(ids(), ['net']);
      expect(await Bist.instance.loadUrl('http://127.0.0.1:${server.port}/x.json'), contains('HTTP 404'));
      await server.close(force: true);
    }, _RealHttp());
  });

  testWidgets('a downloaded script that writes data is still refused on production', (tester) async {
    await Bist.instance.loadPasted(_suite('w', writes: true));
    provider.production = true;
    Bist.instance.screenshots = false;
    await tester.pumpWidget(const MaterialApp(home: Text('x')));
    BistResult? r;
    Bist.instance.run(Bist.instance.scripts.single).then((x) => r = x).ignore();
    final until = DateTime.now().add(const Duration(seconds: 10));
    while (r == null && DateTime.now().isBefore(until)) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(r!.cases.single.error, contains('Production server'));
  });

  test('showBistOverlay: true shows the button in release builds too; default: not in release', () {
    expect(Bist.overlayShown(release: true), isFalse);
    expect(Bist.overlayShown(release: false), isTrue);
    expect(Bist.overlayShown(flag: true, release: true), isTrue);
    expect(Bist.overlayShown(define: true, release: true), isTrue, reason: '--dart-define=SHOW_BIST_OVERLAY=true');
    expect(Bist.overlayShown(flag: false, define: true), isFalse);
  });

  testWidgets('Bist.init(showBistOverlay:) decides whether BistView.overlay shows its button', (tester) async {
    Widget app() => MaterialApp(builder: BistView.overlay, home: const Text('App'));
    await Bist.init(provider: provider, dartDefine: false, showBistOverlay: false);
    await tester.pumpWidget(app());
    expect(find.byType(FloatingActionButton), findsNothing);
    await Bist.init(provider: provider, dartDefine: false, showBistOverlay: true);
    await tester.pumpWidget(Container());
    await tester.pumpWidget(app());
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(b.kTestCommands, containsAll(['toggle', 'snapshot']));
  });
}
