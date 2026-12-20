import 'package:fpdart/fpdart.dart';

import '../failures/failure.dart';

abstract interface class UseCase<R, P> {
  Future<Either<Failure, R>> call({required P parameters});
}

abstract interface class UseCaseSync<R, P> {
  Either<Failure, R> call({required P parameters});
}

abstract interface class UseCaseStream<R, P> {
  Stream<Either<Failure, R>> call({required P parameters});
}

abstract interface class UseCaseGeneric<R, P> {
  R call({required P parameters});
}

class NoParam {
  const NoParam();
}
