import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '/core/config/app_config.dart';
import '/core/network/dio/dio_http_interceptors.dart';

@module
abstract class DioModule {
  @lazySingleton
  Dio provideDio(AppConfig config) {
    final dio = Dio();

    dio.options = BaseOptions(
      baseUrl: config.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    );

    dio.interceptors.add(LogInterceptor(responseBody: true));
    dio.interceptors.add(DioHttpInterceptors());
    return dio;
  }
}
