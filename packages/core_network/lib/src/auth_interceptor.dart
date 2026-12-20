import 'dart:async';
import 'dart:developer';

import 'package:core/core.dart';
import 'package:dio/dio.dart';

import 'api_strings.dart';
import 'models/auth_tokens_model.dart';
import 'url_strings.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this._dio,
    required this._refreshDio,
    required this._tokenRepository,
    required this._sessionExpiryNotifier,
  });

  final Dio _dio;

  final Dio _refreshDio;
  final ITokenRepository _tokenRepository;
  final SessionExpiryNotifier _sessionExpiryNotifier;

  static const String _retriedKey = 'auth_retried';

  // requests failing together share one refresh
  Future<String?>? _renewal;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (UrlStrings.isAuthPath(options.path)) return handler.next(options);
    try {
      final AuthTokensEntity? tokens = await _tokenRepository.getTokens();
      if (tokens != null) {
        options.headers[ApiStrings.authorization] = _bearer(tokens.accessToken);
      }
      handler.next(options);
    } catch (error, stackTrace) {
      handler.reject(_asDioException(options, error, stackTrace), true);
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final RequestOptions options = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        UrlStrings.isAuthPath(options.path) ||
        options.extra[_retriedKey] == true) {
      return handler.next(err);
    }
    try {
      final String? accessToken = await _renewOnce(
        rejectedHeader: options.headers[ApiStrings.authorization],
      );
      if (accessToken == null) return handler.next(err);

      options.extra[_retriedKey] = true;
      handler.resolve(await _dio.fetch<Object?>(options));
    } catch (error, stackTrace) {
      handler.reject(_asDioException(options, error, stackTrace));
    }
  }

  Future<String?> _renewOnce({required Object? rejectedHeader}) {
    return _renewal ??= _renew(rejectedHeader: rejectedHeader)
        .whenComplete(() => _renewal = null);
  }

  Future<String?> _renew({required Object? rejectedHeader}) async {
    final AuthTokensEntity? current = await _tokenRepository.getTokens();
    if (current == null) return null;

    // another request may have refreshed already
    if (_bearer(current.accessToken) != rejectedHeader) {
      return current.accessToken;
    }

    final AuthTokensEntity renewed = await _requestTokens(current.refreshToken);

    final AuthTokensEntity? latest = await _tokenRepository.getTokens();
    if (latest?.refreshToken != current.refreshToken) {
      return latest?.accessToken;
    }
    await _tokenRepository.saveTokens(renewed);
    log('Access token refreshed', name: 'auth');
    return renewed.accessToken;
  }

  Future<AuthTokensEntity> _requestTokens(String refreshToken) async {
    try {
      final Response<Map<String, Object?>> response = await _refreshDio
          .post<Map<String, Object?>>(
            UrlStrings.refreshToken,
            data: <String, Object?>{ApiStrings.refreshToken: refreshToken},
          );
      return AuthTokensModel.fromJson(response.data).toEntity();
    } on DioException catch (error) {
      if (_isRejected(error.response?.statusCode)) await _endSession();
      rethrow;
    }
  }

  // only log out if the server rejects the refresh token
  bool _isRejected(int? statusCode) =>
      statusCode == 400 || statusCode == 401 || statusCode == 403;

  Future<void> _endSession() async {
    log('Refresh token rejected, signing out', name: 'auth');
    await _tokenRepository.clearTokens();
    _sessionExpiryNotifier.notifySessionExpired();
  }

  String _bearer(String accessToken) => '${ApiStrings.bearer} $accessToken';

  DioException _asDioException(
    RequestOptions options,
    Object error,
    StackTrace stackTrace,
  ) {
    if (error is DioException) return error;
    return DioException(
      requestOptions: options,
      error: error,
      stackTrace: stackTrace,
    );
  }
}
