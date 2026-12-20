import 'failure.dart';

enum FailureType {
  unknown,
  network,
  timeout,
  requestCancelled,
  unauthorized,
  forbidden,
  notFound,
  conflict,
  validation,
  rateLimit,
  server,
  cacheRead,
  cacheWrite,
  responseParsing,
}

class AppFailure extends Failure {
  AppFailure({
    required this._type,
    required super.message,
    this._statusCode,
    this._cause,
    this._code,
  });

  final FailureType _type;
  final int? _statusCode;
  final Object? _cause;
  final String? _code;

  FailureType get type => _type;
  int? get statusCode => _statusCode;
  Object? get cause => _cause;

  bool get isConnectionProblem =>
      _type == FailureType.network || _type == FailureType.timeout;

  String? get code => _code;
}

final class DefaultFailure extends AppFailure {
  DefaultFailure({super.cause, String? message})
    : super(
        type: FailureType.unknown,
        message: message ?? AppErrorMessages.unknown,
      );
}

final class NetworkFailure extends AppFailure {
  NetworkFailure({super.cause, String? message})
    : super(
        type: FailureType.network,
        message: message ?? AppErrorMessages.network,
      );
}

final class RequestTimeoutFailure extends AppFailure {
  RequestTimeoutFailure({super.cause, String? message})
    : super(
        type: FailureType.timeout,
        message: message ?? AppErrorMessages.timeout,
      );
}

final class RequestCancelledFailure extends AppFailure {
  RequestCancelledFailure({super.cause, String? message})
    : super(
        type: FailureType.requestCancelled,
        message: message ?? AppErrorMessages.requestCancelled,
      );
}

final class UnauthorizedFailure extends AppFailure {
  UnauthorizedFailure({super.cause, String? message})
    : super(
        type: FailureType.unauthorized,
        message: message ?? AppErrorMessages.unauthorized,
      );
}

final class ForbiddenFailure extends AppFailure {
  ForbiddenFailure({super.cause, String? message})
    : super(
        type: FailureType.forbidden,
        message: message ?? AppErrorMessages.forbidden,
      );
}

final class NotFoundFailure extends AppFailure {
  NotFoundFailure({super.cause, String? message})
    : super(
        type: FailureType.notFound,
        message: message ?? AppErrorMessages.notFound,
      );
}

final class ConflictFailure extends AppFailure {
  ConflictFailure({super.cause, String? message})
    : super(
        type: FailureType.conflict,
        message: message ?? AppErrorMessages.conflict,
      );
}

final class ValidationFailure extends AppFailure {
  ValidationFailure({super.cause, String? message})
    : super(
        type: FailureType.validation,
        message: message ?? AppErrorMessages.validation,
      );
}

final class RateLimitFailure extends AppFailure {
  RateLimitFailure({super.cause, String? message})
    : super(
        type: FailureType.rateLimit,
        message: message ?? AppErrorMessages.rateLimit,
      );
}

final class ServerFailure extends AppFailure {
  ServerFailure({super.cause, super.statusCode, String? message})
    : super(
        type: FailureType.server,
        message: message ?? AppErrorMessages.server,
      );
}

final class CacheReadFailure extends AppFailure {
  CacheReadFailure({super.cause, String? message})
    : super(
        type: FailureType.cacheRead,
        message: message ?? AppErrorMessages.cacheRead,
      );
}

final class CacheWriteFailure extends AppFailure {
  CacheWriteFailure({super.cause, String? message})
    : super(
        type: FailureType.cacheWrite,
        message: message ?? AppErrorMessages.cacheWrite,
      );
}

final class ResponseParsingFailure extends AppFailure {
  ResponseParsingFailure({super.cause, String? message})
    : super(
        type: FailureType.responseParsing,
        message: message ?? AppErrorMessages.responseParsing,
      );
}

final class ApiFailure extends AppFailure {
  ApiFailure({
    required super.type,
    required super.message,
    super.statusCode,
    super.code,
    super.cause,
  });
}

abstract final class AppErrorMessages {
  static const String unknown = 'Something went wrong. Please try again later.';
  static const String network =
      'No internet connection. Please check your network.';
  static const String timeout = 'The request took too long. Please try again.';
  static const String requestCancelled = 'The request was cancelled.';
  static const String unauthorized =
      'Your session has expired. Please sign in again.';
  static const String forbidden =
      'You do not have permission to perform this action.';
  static const String closeLeadForbidden =
      'Only a sales manager can mark a lead Won or Lost.';
  static const String notFound = 'The requested item could not be found.';
  static const String conflict =
      'This item was changed elsewhere. Please refresh and try again.';
  static const String validation = 'Please check the entered information.';
  static const String rateLimit =
      'Too many requests. Please wait a moment and try again.';
  static const String server =
      'The server is unavailable. Please try again later.';
  static const String cacheRead = 'Unable to load the saved data.';
  static const String cacheWrite = 'Unable to save your changes locally.';
  static const String responseParsing = 'The received data could not be read.';
  static const String insecureConnection =
      'A secure connection could not be established.';
}
