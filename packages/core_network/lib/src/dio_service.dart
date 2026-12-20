import 'dart:developer';

import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:dio_smart_retry/dio_smart_retry.dart';
import 'package:flutter/foundation.dart';

import 'auth_interceptor.dart';
import 'interceptors.dart';
import 'request_method.dart';

class DioService {
  DioService({
    required String baseUrl,
    required ITokenRepository tokenRepository,
    required SessionExpiryNotifier sessionExpiryNotifier,
  }) : _dio = _createDio(baseUrl) {
    final Dio refreshDio = _createDio(baseUrl);
    _addCommonInterceptors(refreshDio);

    // auth must be added first
    _dio.interceptors.add(
      AuthInterceptor(
        dio: _dio,
        refreshDio: refreshDio,
        tokenRepository: tokenRepository,
        sessionExpiryNotifier: sessionExpiryNotifier,
      ),
    );
    _addCommonInterceptors(_dio);
  }

  final Dio _dio;

  static const Duration _timeout = Duration(seconds: 25);

  static Dio _createDio(String baseUrl) => Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: _timeout,
      receiveTimeout: _timeout,
      sendTimeout: _timeout,
    ),
  );

  static void _addCommonInterceptors(Dio dio) {
    dio.interceptors.addAll(<Interceptor>[
      DefaultInterceptor(),
      RetryInterceptor(dio: dio, logPrint: kDebugMode ? log : null),
    ]);
  }

  Future<Response<T>> makeRESTrequest<T>({
    required String urlPath,
    required RequestMethod method,
    Object? data,
    Map<String, Object?>? queryParameters,
    Options? options,
    bool allowRetry = true,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final Options baseOptions = options ?? Options();

    final Options requestOptions = baseOptions.copyWith(
      method: method.getMethodName,
    );
    if (!allowRetry) requestOptions.disableRetry = true;
    return _dio.request<T>(
      urlPath,
      data: data,
      queryParameters: queryParameters,
      options: requestOptions,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );
  }
}
