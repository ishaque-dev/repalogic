import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart';

import '../entities/sync_result_entity.dart';

abstract interface class ILeadSyncRepository {
  Future<Either<Failure, SyncResultEntity>> syncLeads();

  Future<Either<Failure, int>> countPendingChanges();
}
