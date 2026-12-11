import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bist/flutter_bist.dart' hide expect;
import 'package:flutter_bist/flutter_bist.dart' as b;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'bist_adapters.dart';

class _Provider extends BistGoRouterDioProvider {
  _Provider(super.router, super.dioInterceptor);
  final _tmp = Directory.systemTemp.createTempSync('bist_adapters');

  @override
  Future<Directory> tempDir() async => _tmp;
}

/// Calls the API with Dio and shows the outcome
class _Orders extends StatefulWidget {
  final Dio dio;
  const _Orders(this.dio);

  @override
  State<_Orders> createState() => _OrdersState();
}

class _OrdersState extends State<_Orders> {
  String text = '';

  Future<void> load() async {
    try {
      final r = await widget.dio.get<Object?>('https://api.example.test/api/orders');
      setState(() => text = '${r.statusCode} ${r.data}');
    } on DioException catch (e) {
      setState(() => text = e.type == DioExceptionType.connectionError ? 'Offline' : 'E${e.response?.statusCode}');
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ElevatedButton(onPressed: load, child: const Text('Load')),
      Text(text),
      TextButton(onPressed: () => context.go('/detail'), child: const Text('Open detail')),
    ],
  );
}

void main() {
  late Dio dio;
  late GoRouter router;
  var gid = 0;

  setUp(() {
    final interceptor = BistDioInterceptor();
    dio = Dio()..interceptors.add(interceptor);
    router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(body: _Orders(dio)),
        ),
        GoRoute(
          path: '/detail',
          builder: (_, _) => const Scaffold(body: Text('Detail')),
        ),
      ],
    );
    Bist.init(provider: _Provider(router, interceptor), dartDefine: false);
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
      tap(text: 'Load'),
      b.expect(text: '200 {total: 2}', timeout: 2000),
      b.mockApi('api/orders', status: 500, times: 1),
      tap(text: 'Load'),
      b.expect(text: 'E500', timeout: 2000),
      b.offline(),
      tap(text: 'Load'),
      b.expect(text: 'Offline', timeout: 2000),
    ]);
    expect(r.status, BistStatus.passed, reason: err(r));
  });

  testWidgets('go_router: route of the screen and nav', (tester) async {
    final r = await run(tester, [
      b.expect(route: '/', timeout: 1000),
      tap(text: 'Open detail'),
      b.expect(route: '/detail', timeout: 2000),
      b.nav('/'),
      b.expect(text: 'Load', timeout: 2000),
    ]);
    expect(r.status, BistStatus.passed, reason: err(r));
  });
}
