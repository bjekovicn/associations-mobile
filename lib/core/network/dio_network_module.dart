import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:associations/di.dart';
import 'package:injectable/injectable.dart';

import '/core/config/app_config_module.dart';

@module
abstract class DioNetworkModule {
  @lazySingleton
  Dio provideDio() {
    final dio = Dio();

    dio.options = BaseOptions(
      baseUrl: getIt<AppConfig>().baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    );

    dio.interceptors.add(LogInterceptor(responseBody: true));
    dio.interceptors.add(DioHttpInterceptors());
    return dio;
  }
}

// HTTP INTERCEPTORS
class DioHttpInterceptors extends Interceptor {
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    //
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    //
    super.onResponse(response, handler);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) return super.onError(err, handler);
    //
    super.onError(err, handler);
  }
}

// LOGGING INTERCEPTORS
class DioLoggingInterceptors extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    log(
      "\x1B[33m-> [REQ ${options.method.toUpperCase()}]\x1B[0m -> ${options.path}",
    );

    // if (options.headers.isNotEmpty) {
    //   log("-> [HEADERS]");
    //   options.headers.forEach((k, v) => log('   $k: $v'));
    // }

    if (options.queryParameters.isNotEmpty) {
      log("\x1B[33m-> [REQ QUERY]");
      options.queryParameters.forEach((k, v) => log('   $k: $v'));
    }

    if (options.data != null) {
      log("\x1B[33m-> [REQ BODY]");
      log("   ${options.data}");
    }

    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    log("\x1B[31m-> [REQ ERROR]  ${err.response != null ? err.response!.data : err}");
    super.onError(err, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    log('\x1B[32m-> [RES ${response.statusCode}]\x1B[0m -> ${response.requestOptions.path}');
    super.onResponse(response, handler);
  }
}
