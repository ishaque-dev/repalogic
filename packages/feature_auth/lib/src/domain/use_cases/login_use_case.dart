import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart';

import '../entities/login_request_entity.dart';
import '../repositories/i_auth_repository.dart';

class LoginUseCase implements UseCase<SessionUserEntity, LoginRequestEntity> {
  final IAuthRepository _authRepository;

  LoginUseCase({required this._authRepository});

  @override
  Future<Either<Failure, SessionUserEntity>> call({
    required LoginRequestEntity parameters,
  }) => _authRepository.login(loginParam: parameters);
}
