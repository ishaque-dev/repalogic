import 'dart:async';
import 'dart:io';

import 'package:core/core.dart';
import 'package:dio/dio.dart';

final class AppErrorHandler {
  const AppErrorHandler._();

  static Failure handle(Object error) {
    if (error is Failure) return error;

    final String errorStr = error.toString();

    if (error is DioException) return fromDio(error);
    if (error is SocketException || error is HttpException) {
      return NetworkFailure(cause: error);
    }
    if (error is TimeoutException) return RequestTimeoutFailure(cause: error);
    if (error is FormatException) return ResponseParsingFailure(cause: error);

    if (errorStr.contains('TypeError')) {
      return ResponseParsingFailure(cause: error);
    }

    return DefaultFailure(cause: error);
  }

  static Failure fromDio(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return RequestTimeoutFailure(cause: error);
      case DioExceptionType.cancel:
        return RequestCancelledFailure(cause: error);
      case DioExceptionType.connectionError:
        return NetworkFailure(cause: error);
      case DioExceptionType.badCertificate:
        return NetworkFailure(
          cause: error,
          message: AppErrorMessages.insecureConnection,
        );
      case DioExceptionType.badResponse:
        return fromApiResponse(error);
      case DioExceptionType.unknown:
        final Object? cause = error.error;
        return cause == null || identical(cause, error)
            ? DefaultFailure(cause: error)
            : handle(cause);
    }
  }

  static Failure fromApiResponse(DioException error) {
    final int? statusCode = error.response?.statusCode;
    final Failure fallback = fromStatusCode(statusCode, cause: error);
    final Object? body = error.response?.data;
    if (body is! Map<Object?, Object?>) return fallback;

    final Object? detail = body['detail'];
    final String? code = body['code']?.toString();
    final String message = detail is String && detail.trim().isNotEmpty
        ? detail
        : fallback.message;

    return ApiFailure(
      type: fallback is AppFailure ? fallback.type : FailureType.unknown,
      message: message,
      statusCode: statusCode,
      code: code,
      cause: error,
    );
  }

  static Failure fromStatusCode(int? statusCode, {Object? cause}) {
    return switch (statusCode) {
      null || 0 => NetworkFailure(cause: cause),
      400 || 422 => ValidationFailure(cause: cause),
      401 => UnauthorizedFailure(cause: cause),
      403 => ForbiddenFailure(cause: cause),
      404 => NotFoundFailure(cause: cause),
      408 || 504 => RequestTimeoutFailure(cause: cause),
      409 => ConflictFailure(cause: cause),
      429 => RateLimitFailure(cause: cause),
      >= 500 && <= 599 => ServerFailure(cause: cause, statusCode: statusCode),
      _ => DefaultFailure(cause: cause),
    };
  }
}
