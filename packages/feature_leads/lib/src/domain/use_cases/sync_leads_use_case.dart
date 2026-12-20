import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart';

import '../entities/sync_result_entity.dart';
import '../repositories/i_lead_sync_repository.dart';

class SyncLeadsUseCase implements UseCase<SyncResultEntity, NoParam> {
  final ILeadSyncRepository _repository;

  SyncLeadsUseCase({required this._repository});

  @override
  Future<Either<Failure, SyncResultEntity>> call({
    required NoParam parameters,
  }) => _repository.syncLeads();
}
