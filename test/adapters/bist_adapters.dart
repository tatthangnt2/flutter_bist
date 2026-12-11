// Adapters of flutter_bist for apps on go_router + dio (BUTTA). Proposed as `package:flutter_bist/go_router.dart` and
// `package:flutter_bist/dio.dart` (or copied into the app); kept in test/ so the package itself does not depend on them.
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_bist/flutter_bist.dart';
import 'package:go_router/go_router.dart';

/// `mockApi` / `offline` for a [Dio]: add it first in `dio.interceptors` of test builds, and connect it with
/// `attachNetwork` / `detachNetwork` of the provider ([BistGoRouterDioProvider] does both)
class BistDioInterceptor extends Interceptor {
  BistNetworkHook? hook;

  @override
  Future<void> onRequest(RequestOptions o, RequestInterceptorHandler handler) async {
    final r = await hook?.call(o.method, o.uri);
    switch (r) {
      case null:
        return handler.next(o);
      case BistOffline():
        return handler.reject(DioException.connectionError(requestOptions: o, reason: 'BIST offline'));
      case BistMockResponse(:final status, :final body):
        Object? data;
        try {
          data = jsonDecode(body);
        } catch (_) {
          data = body;
        }
        final res = Response<Object?>(requestOptions: o, statusCode: status, data: data);
        // Same as a real answer: an error only when the request's validateStatus says so (default: not 2xx). An app with
        // `validateStatus: (_) => true` reads the status itself, so it gets the 500 as an answer.
        if (!o.validateStatus(status)) {
          return handler.reject(DioException.badResponse(statusCode: status, requestOptions: o, response: res), true);
        }
        return handler.resolve(res, true);
    }
  }
}

/// Provider for an app on [GoRouter] + [Dio]: screen route and `nav` from the router, `mockApi` / `offline` through
/// [dioInterceptor]. Extend it for the rest (logs, servers, test data).
class BistGoRouterDioProvider extends BistProvider {
  /// The router in use now: an app that makes a new router (e.g. a Riverpod container made again when the server
  /// changes) passes a function that reads the current one ([BistGoRouterDioProvider.of])
  final GoRouter Function() routerOf;
  final BistDioInterceptor dioInterceptor;

  /// One router for the whole life of the app
  BistGoRouterDioProvider(GoRouter router, this.dioInterceptor) : routerOf = (() => router);

  /// The router read on each use, e.g. `BistGoRouterDioProvider.of(() => container.read(appRouterProvider), interceptor)`
  BistGoRouterDioProvider.of(this.routerOf, this.dioInterceptor);

  GoRouter get router => routerOf();

  @override
  String? get currentRoute => router.routerDelegate.currentConfiguration.uri.toString();

  @override
  Future<void> go(String path) async => router.go(path);

  @override
  void attachNetwork(BistNetworkHook hook) => dioInterceptor.hook = hook;

  @override
  void detachNetwork() => dioInterceptor.hook = null;
}
