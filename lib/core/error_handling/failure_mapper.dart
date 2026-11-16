import 'dart:developer';

import 'package:dio/dio.dart';

import '/core/error_handling/failure.dart';
import '/core/enumerations/response_codes.dart';
import '/core/extensions/response_statuses.dart';
import '/core/enumerations/response_statuses.dart';

/// Maps exceptions thrown by the data layer to a [Failure].
/// Only the data layer should use this, so that domain and UI do not depend
/// on infrastructure exception types.
class FailureMapper {
  const FailureMapper._();

  static Failure fromException(dynamic error) {
    if (error is DioException) {
      final failure = _fromDioException(error);
      log('-> [DIO ERR HANDLED] $failure');
      return failure;
    }

    if (error is FormatException || error is TypeError) {
      log('-> [FORMAT ERR HANDLED] Format Exception');
      return ResponseStatus.defaultError.failure;
    }

    log('-> [UNEXPECTED ERR HANDLED] ${ResponseStatus.defaultError.failure}');
    return ResponseStatus.defaultError.failure;
  }

  static Failure _fromDioException(DioException error) {
    int? statusCode = error.response?.statusCode;
    statusCode = statusCode ?? ResponseCode.defaultError.value;

    switch (error.type) {
      //
      case DioExceptionType.connectionTimeout:
        return ResponseStatus.connectTimeout.failure;
      //
      case DioExceptionType.sendTimeout:
        return ResponseStatus.sendTimeout.failure;
      //
      case DioExceptionType.receiveTimeout:
        return ResponseStatus.receiveTimeout.failure;
      //
      case DioExceptionType.cancel:
        return ResponseStatus.cancel.failure;
      //
      case DioExceptionType.connectionError:
        return ResponseStatus.connectionError.failure;
      //
      case DioExceptionType.badResponse:
        switch (ResponseCode.fromStatusCode(statusCode)) {
          //
          case ResponseCode.unauthorized:
            return ResponseStatus.unauthorized.failure;
          //
          case ResponseCode.forbidden:
            return ResponseStatus.forbidden.failure;
          //
          case ResponseCode.notFound:
            return ResponseStatus.notFound.failure;
          //
          default:
            final data = error.response?.data;
            if (data is String) {
              return Failure(statusCode, data);
            }

            return ResponseStatus.defaultError.failure;
        }
      //
      default:
        if (statusCode == ResponseCode.noInternetConnection.code) {
          return ResponseStatus.noInternetConnection.failure;
        }
        return ResponseStatus.defaultError.failure;
    }
  }
}
