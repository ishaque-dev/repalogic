import '../models/lead_model.dart';
import '../models/pending_change_model.dart';

abstract interface class ILeadsLocalDs {
  Stream<void> get changes;

  Future<List<LeadModel>> getLeads({
    required String userId,
    required String search,
    required int limit,
  });

  Future<LeadModel?> getLead({required String userId, required String id});

  Future<Map<String, int>> getVersions({required String userId});

  Future<void> cacheLeads({
    required String userId,
    required List<LeadModel> leads,
    required Map<String, int> knownVersions,
  });

  Future<void> saveChange({
    required String userId,
    required LeadModel lead,
    required bool isNew,
  });

  Future<PendingChangeModel?> getNextChange({required String userId});

  Future<int> countChanges({required String userId});

  Future<void> completeChange({
    required String userId,
    required PendingChangeModel change,
    required LeadModel serverLead,
  });

  Future<void> discardChange({
    required String userId,
    required PendingChangeModel change,
    LeadModel? serverLead,
  });
}
