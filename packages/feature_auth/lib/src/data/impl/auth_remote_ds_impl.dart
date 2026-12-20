import 'package:core_network/core_network.dart';
import 'package:dio/dio.dart';

import '../data_sources/i_auth_remote_ds.dart';
import '../models/login_request_model.dart';

class AuthRemoteDsImpl implements IAuthRemoteDs {
  final DioService _dioService;

  AuthRemoteDsImpl({required this._dioService});

  @override
  Future<AuthTokensModel> login({required LoginRequestModel loginParam}) async {
    try {
      final Response<Map<String, Object?>> response = await _dioService
          .makeRESTrequest<Map<String, Object?>>(
            urlPath: UrlStrings.login,
            method: RequestMethod.postRequest,
            data: loginParam.toJson(),
          );
      return AuthTokensModel.fromJson(response.data);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorHandler.handle(error), stackTrace);
    }
  }
}
