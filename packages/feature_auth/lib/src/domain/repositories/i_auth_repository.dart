import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart';

import '../entities/login_request_entity.dart';

abstract interface class IAuthRepository {
  Future<Either<Failure, SessionUserEntity>> login({
    required LoginRequestEntity loginParam,
  });

  Future<Either<Failure, SessionUserEntity?>> fetchSession();

  Future<Either<Failure, Unit>> logout();
}
