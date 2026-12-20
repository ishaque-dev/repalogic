import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart';

import '../repositories/i_lead_sync_repository.dart';

class CountPendingChangesUseCase implements UseCase<int, NoParam> {
  final ILeadSyncRepository _repository;

  CountPendingChangesUseCase({required this._repository});

  @override
  Future<Either<Failure, int>> call({required NoParam parameters}) =>
      _repository.countPendingChanges();
}
