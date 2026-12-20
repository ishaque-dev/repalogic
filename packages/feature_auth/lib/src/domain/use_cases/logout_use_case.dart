import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart';

import '../repositories/i_auth_repository.dart';

class LogoutUseCase implements UseCase<Unit, NoParam> {
  final IAuthRepository _authRepository;

  LogoutUseCase({required this._authRepository});

  @override
  Future<Either<Failure, Unit>> call({required NoParam parameters}) =>
      _authRepository.logout();
}
