import 'package:core/core.dart';
import 'package:core_network/core_network.dart';
import 'package:fpdart/fpdart.dart';

import '../../domain/entities/sync_result_entity.dart';
import '../../domain/repositories/i_lead_sync_repository.dart';
import '../data_sources/i_leads_local_ds.dart';
import '../data_sources/i_leads_remote_ds.dart';
import '../models/lead_conflict_failure.dart';
import '../models/lead_model.dart';
import '../models/pending_change_model.dart';

class LeadSyncRepoImpl implements ILeadSyncRepository {
  final ILeadsRemoteDs _remoteDs;
  final ILeadsLocalDs _localDs;
  final ISessionUserProvider _sessionUserProvider;

  LeadSyncRepoImpl({
    required this._remoteDs,
    required this._localDs,
    required this._sessionUserProvider,
  });

  Future<Either<Failure, SyncResultEntity>>? _running;

  @override
  Future<Either<Failure, SyncResultEntity>> syncLeads() =>
      _running ??= _sync().whenComplete(() => _running = null);

  @override
  Future<Either<Failure, int>> countPendingChanges() async {
    try {
      final SessionUserEntity user = await _sessionUserProvider.requireUser();
      return right(await _localDs.countChanges(userId: user.userId));
    } catch (error) {
      return left(AppErrorHandler.handle(error));
    }
  }

  Future<Either<Failure, SyncResultEntity>> _sync() async {
    final List<String> conflicts = <String>[];
    final List<String> rejected = <String>[];
    SyncResultEntity result({required bool isComplete}) => SyncResultEntity(
      isComplete: isComplete,
      conflicts: conflicts,
      rejected: rejected,
    );

    try {
      while (true) {
        final SessionUserEntity user = await _sessionUserProvider.requireUser();
        final PendingChangeModel? change = await _localDs.getNextChange(
          userId: user.userId,
        );
        if (change == null) return right(result(isComplete: true));

        try {
          await _localDs.completeChange(
            userId: user.userId,
            change: change,
            serverLead: await _send(change),
          );
        } on LeadConflictFailure catch (conflict) {
          // server wins
          await _localDs.discardChange(
            userId: user.userId,
            change: change,
            serverLead: conflict.serverLead,
          );
          conflicts.add(change.lead.name);
        } on AppFailure catch (failure) {
          if (!_isRejection(failure)) return right(result(isComplete: false));
          await _localDs.discardChange(userId: user.userId, change: change);
          rejected.add(change.lead.name);
        }
      }
    } catch (error) {
      return left(AppErrorHandler.handle(error));
    }
  }

  Future<LeadModel> _send(PendingChangeModel change) async {
    final LeadModel lead = change.lead;
    int version = lead.version;
    if (change.isCreate) {
      final LeadModel created = await _remoteDs.createLead(lead: lead);
      if (created.hasSameDetails(lead)) return created;
      version = created.version;
    }
    try {
      return await _remoteDs.updateLead(lead: lead, version: version);
    } on LeadConflictFailure catch (conflict) {
      // our earlier request already saved this
      if (conflict.serverLead.hasSameDetails(lead)) return conflict.serverLead;
      rethrow;
    }
  }

  bool _isRejection(AppFailure failure) => switch (failure.type) {
    FailureType.validation ||
    FailureType.forbidden ||
    FailureType.notFound ||
    FailureType.conflict => true,
    _ => false,
  };
}
