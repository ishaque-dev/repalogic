import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart';

import '../repositories/i_auth_repository.dart';

class FetchSessionUseCase implements UseCase<SessionUserEntity?, NoParam> {
  final IAuthRepository _authRepository;

  FetchSessionUseCase({required this._authRepository});

  @override
  Future<Either<Failure, SessionUserEntity?>> call({
    required NoParam parameters,
  }) => _authRepository.fetchSession();
}
