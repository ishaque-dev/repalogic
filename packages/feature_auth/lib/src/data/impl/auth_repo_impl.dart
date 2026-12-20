import 'package:core/core.dart';
import 'package:core_network/core_network.dart';
import 'package:fpdart/fpdart.dart';

import '../../domain/entities/login_request_entity.dart';
import '../../domain/repositories/i_auth_repository.dart';
import '../data_sources/i_auth_remote_ds.dart';
import '../models/login_request_model.dart';

class AuthRepoImpl implements IAuthRepository {
  final IAuthRemoteDs _remoteDs;
  final ITokenRepository _tokenRepository;

  AuthRepoImpl({required this._remoteDs, required this._tokenRepository});

  @override
  Future<Either<Failure, SessionUserEntity>> login({
    required LoginRequestEntity loginParam,
  }) async {
    try {
      final AuthTokensModel tokens = await _remoteDs.login(
        loginParam: LoginRequestModel.fromEntity(loginParam),
      );
      final SessionUserModel user = SessionUserModel.fromAccessToken(
        tokens.accessToken,
      );
      await _tokenRepository.saveTokens(tokens.toEntity());
      return right(user.toEntity());
    } catch (error) {
      return left(AppErrorHandler.handle(error));
    }
  }

  @override
  Future<Either<Failure, SessionUserEntity?>> fetchSession() async {
    try {
      final AuthTokensEntity? tokens = await _tokenRepository.getTokens();
      if (tokens == null) return right(null);
      return right(
        SessionUserModel.fromAccessToken(tokens.accessToken).toEntity(),
      );
    } catch (error) {
      return left(AppErrorHandler.handle(error));
    }
  }

  @override
  Future<Either<Failure, Unit>> logout() async {
    try {
      await _tokenRepository.clearTokens();
      return right(unit);
    } catch (error) {
      return left(AppErrorHandler.handle(error));
    }
  }
}
