import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart';

import '../repositories/i_leads_repository.dart';

class WatchLeadChangesUseCase implements UseCaseStream<Unit, NoParam> {
  final ILeadsRepository _repository;

  WatchLeadChangesUseCase({required this._repository});

  @override
  Stream<Either<Failure, Unit>> call({required NoParam parameters}) =>
      _repository.watchLeadChanges();
}
