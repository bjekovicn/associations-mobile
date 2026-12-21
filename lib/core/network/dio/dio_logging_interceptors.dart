import 'dart:developer';
import 'package:dio/dio.dart';

class DioLoggingInterceptors extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    log(
      "\x1B[33m-> [REQ ${options.method.toUpperCase()}]\x1B[0m -> ${options.path}",
    );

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
