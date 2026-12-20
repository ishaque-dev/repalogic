import 'package:core/core.dart';
import 'package:feature_leads/feature_leads.dart';
import 'package:feature_leads/src/data/models/lead_conflict_failure.dart';
import 'package:feature_leads/src/data/models/lead_model.dart';
import 'package:feature_leads/src/data/models/leads_request_model.dart';
import 'package:feature_leads/src/data/models/leads_response_model.dart';

class FakeLeadsServer implements ILeadsRemoteDs {
  final Map<String, LeadModel> leads = <String, LeadModel>{};

  final List<String> calls = <String>[];

  AppFailure? failure;

  bool losesNextAnswer = false;

  Future<void> Function()? duringNextWrite;

  Future<void> Function()? duringGetLeads;

  @override
  Future<LeadsResponseModel> getLeads({
    required LeadsRequestModel request,
  }) async {
    calls.add('list');
    final List<LeadModel> sent = leads.values.toList();
    await duringGetLeads?.call();
    return LeadsResponseModel(leads: sent, total: sent.length);
  }

  @override
  Future<LeadModel> createLead({required LeadModel lead}) =>
      _write('create ${lead.name}', () {
        return leads[lead.id] ??= _saved(lead, version: 1);
      });

  @override
  Future<LeadModel> updateLead({
    required LeadModel lead,
    required int version,
  }) => _write('update ${lead.name}', () {
    final LeadModel current = leads[lead.id]!;
    if (current.version != version) {
      throw LeadConflictFailure(serverLead: current);
    }
    return leads[lead.id] = _saved(lead, version: version + 1);
  });

  Future<LeadModel> _write(String call, LeadModel Function() save) async {
    calls.add(call);
    if (failure case final AppFailure failure) throw failure;
    final LeadModel saved = save();

    final Future<void> Function()? during = duringNextWrite;
    duringNextWrite = null;
    await during?.call();
    if (losesNextAnswer) {
      losesNextAnswer = false;
      throw NetworkFailure();
    }
    return saved;
  }

  LeadModel _saved(LeadModel lead, {required int version}) => LeadModel(
    id: lead.id,
    name: lead.name,
    company: lead.company,
    phone: lead.phone,
    status: lead.status,
    assignedTo: lead.assignedTo,
    version: version,
    updatedAt: DateTime.utc(2026, 1, 2),
  );
}
