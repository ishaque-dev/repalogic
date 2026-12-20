import 'dart:developer';

import 'package:dio/dio.dart';

class DefaultInterceptor extends Interceptor {
  static const String _name = 'api';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    log('--> ${options.method} ${options.path}', name: _name);
    handler.next(options);
  }

  @override
  void onResponse(
    Response<Object?> response,
    ResponseInterceptorHandler handler,
  ) {
    final RequestOptions request = response.requestOptions;
    log(
      '<-- ${response.statusCode} ${request.method} ${request.path}',
      name: _name,
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final RequestOptions request = err.requestOptions;
    log(
      '<-- ${err.response?.statusCode ?? err.type.name} '
      '${request.method} ${request.path}',
      name: _name,
    );
    handler.next(err);
  }
}
