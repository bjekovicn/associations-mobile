import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:associations/core/error_handling/response_code.dart';
import 'package:associations/core/error_handling/failure_mapper.dart';

void main() {
  final requestOptions = RequestOptions(path: '/test');

  test('FailureMapper maps Dio timeouts and connection errors to local codes',
      () {
    final timeout = FailureMapper.fromException(DioException(
      requestOptions: requestOptions,
      type: DioExceptionType.connectionTimeout,
    ));
    expect(timeout.code, ResponseCode.connectTimeout.code);

    final offline = FailureMapper.fromException(DioException(
      requestOptions: requestOptions,
      type: DioExceptionType.connectionError,
    ));
    expect(offline.code, ResponseCode.connectionError.code);
  });

  test('FailureMapper maps bad responses by HTTP status', () {
    final notFound = FailureMapper.fromException(DioException(
      requestOptions: requestOptions,
      type: DioExceptionType.badResponse,
      response: Response(requestOptions: requestOptions, statusCode: 404),
    ));
    expect(notFound.code, ResponseCode.notFound.code);
  });

  test('FailureMapper falls back to defaultError for unexpected exceptions',
      () {
    expect(
      FailureMapper.fromException(StateError('boom')).code,
      ResponseCode.defaultError.code,
    );
    expect(
      FailureMapper.fromException(const FormatException('bad')).code,
      ResponseCode.defaultError.code,
    );
  });
}
