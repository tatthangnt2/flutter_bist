import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bist/flutter_bist.dart' hide expect;
import 'package:flutter_bist/flutter_bist.dart' as b;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'bist_adapters.dart';

class _Provider extends BistGoRouterDioProvider {
  _Provider(super.routerOf, super.dioInterceptor) : super.of();
  final _tmp = Directory.systemTemp.createTempSync('bist_adapters');

  @override
  Future<Directory> tempDir() async => _tmp;
}

/// Calls the API with Dio and shows the outcome
class _Orders extends StatefulWidget {
  final Dio dio;

  /// `validateStatus: (_) => true`: every status is an answer (as some API clients set it)
  final Dio dioAny;
  const _Orders(this.dio, this.dioAny);

  @override
  State<_Orders> createState() => _OrdersState();
}

class _OrdersState extends State<_Orders> {
  String text = '';

  Future<void> load({bool any = false}) async {
    try {
      final r = await (any ? widget.dioAny : widget.dio).get<Object?>('https://api.example.test/api/orders');
      setState(() => text = '${r.statusCode} ${r.data}');
    } on DioException catch (e) {
      setState(() => text = e.type == DioExceptionType.connectionError ? 'Offline' : 'E${e.response?.statusCode}');
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ElevatedButton(onPressed: load, child: const Text('Load')),
      ElevatedButton(onPressed: () => load(any: true), child: const Text('Load any status')),
      Text(text),
      TextButton(onPressed: () => context.go('/detail'), child: const Text('Open detail')),
    ],
  );
}

void main() {
  late Dio dio, dioAny;

  GoRouter makeRouter({String detail = 'Detail'}) => GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => Scaffold(body: _Orders(dio, dioAny)),
      ),
      GoRoute(
        path: '/detail',
        builder: (_, _) => Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('Pushed')))),
              child: Text(detail),
            ),
          ),
        ),
      ),
      // `/m/<id>` → `/detail` (a short link)
      GoRoute(path: '/m/:id', redirect: (_, _) => '/detail'),
    ],
  );

  late GoRouter router;
  late BistMcpServer mcp;
  var gid = 0;

  setUpAll(() async => mcp = await BistMcpServer.start(Bist.instance, port: 0));
  tearDownAll(() => mcp.close());

  setUp(() {
    final interceptor = BistDioInterceptor();
    dio = Dio()..interceptors.add(interceptor);
    dioAny = Dio(BaseOptions(validateStatus: (_) => true))..interceptors.add(interceptor);
    router = makeRouter();
    Bist.init(provider: _Provider(() => router, interceptor), dartDefine: false);
    Bist.instance.screenshots = false;
    BistTouch.wait = (d) => Future<void>.delayed(d);
  });

  Future<BistResult> run(WidgetTester tester, List<BistAction> steps) async {
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    final c = BistCase(name: 'Adapters', steps: steps);
    Bist.instance.add(BistSuite(id: 'a${gid++}', name: 'Adapters', units: [c]));
    BistResult? rs;
    Bist.instance.run(c).then((r) => rs = r).ignore();
    final until = DateTime.now().add(const Duration(seconds: 20));
    while (rs == null && DateTime.now().isBefore(until)) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    return rs!;
  }

  String? err(BistResult r) => r.cases.where((u) => u.status.isFailure).firstOrNull?.error;

  testWidgets('dio: mockApi answers, error status, offline', (tester) async {
    final r = await run(tester, [
      b.mockApi('api/orders', status: 200, body: '{"total":2}', times: 1),
      tap(BistFinder(label: 'Load')),
      b.expect(b.BistFinder(label: '200 {total: 2}'), timeout: 2000),
      b.mockApi('api/orders', status: 500, times: 1),
      tap(BistFinder(label: 'Load')),
      b.expect(b.BistFinder(label: 'E500'), timeout: 2000),
      // validateStatus accepts every status: the 500 arrives as an answer, like from a real server
      b.mockApi('api/orders', status: 500, body: '{"error":"x"}', times: 1),
      tap(BistFinder(label: 'Load any status')),
      b.expect(b.BistFinder(label: '500 {error: x}'), timeout: 2000),
      b.offline(),
      tap(BistFinder(label: 'Load')),
      b.expect(b.BistFinder(label: 'Offline'), timeout: 2000),
    ]);
    expect(r.status, BistStatus.passed, reason: err(r));
  });

  testWidgets('go_router: route of the screen and nav', (tester) async {
    final r = await run(tester, [
      b.expect(b.BistFinder(route: '/'), timeout: 1000),
      tap(BistFinder(label: 'Open detail')),
      b.expect(b.BistFinder(route: '/detail'), timeout: 2000),
      b.nav('/'),
      b.expect(b.BistFinder(label: 'Load'), timeout: 2000),
    ]);
    expect(r.status, BistStatus.passed, reason: err(r));
  });

  testWidgets('go_router: nav to a route that redirects passes (12); a page pushed with Navigator.push is seen (9)', (tester) async {
    final r = await run(tester, [
      b.nav('/m/12', timeout: 2000),
      b.expect(b.BistFinder(route: '/detail'), timeout: 1000),
      tap(BistFinder(label: 'Detail')),
      b.expect(b.BistFinder(label: 'Pushed'), timeout: 2000),
    ]);
    expect(r.status, BistStatus.passed, reason: err(r));
    expect(File('${r.cases.single.dir}/step.log').readAsStringSync(), contains('redirected to /detail'));
    Map<String, Object?>? out;
    mcp
        .handle({
          'jsonrpc': '2.0',
          'id': 1,
          'method': 'tools/call',
          'params': {'name': 'app_info'},
        })
        .then((o) => out = o)
        .ignore();
    while (out == null) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    final text = (((out!['result']! as Map)['content']! as List).first as Map)['text'] as String;
    expect(text, contains('"route": "/detail"'));
    expect(text, contains('"page": "Scaffold"'));
  });

  testWidgets('go_router: a router made again (new server) is the one used', (tester) async {
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    router = makeRouter(detail: 'Detail 2');
    final r = await run(tester, [
      b.expect(b.BistFinder(route: '/'), timeout: 1000),
      b.nav('/detail'),
      b.expect(b.BistFinder(label: 'Detail 2'), timeout: 2000),
      b.expect(b.BistFinder(route: '/detail'), timeout: 1000),
    ]);
    expect(r.status, BistStatus.passed, reason: err(r));
  });
}
