import 'package:core/core.dart';
import 'package:feature_leads/feature_leads.dart';
import 'package:feature_leads/src/data/models/lead_model.dart';
import 'package:mocktail/mocktail.dart';

class MockLeadsRepository extends Mock implements ILeadsRepository {}

class MockLeadSyncRepository extends Mock implements ILeadSyncRepository {}

class MockNetworkInfo extends Mock implements INetworkInfo {}

class FakeSessionUserProvider extends Fake implements ISessionUserProvider {
  SessionUserEntity user;

  FakeSessionUserProvider([this.user = testRep]);

  @override
  Future<SessionUserEntity> requireUser() async => user;
}

const SessionUserEntity testRep = SessionUserEntity(
  userId: 'rep1',
  email: 'rep1@tyrios.test',
  role: UserRole.rep,
);

const SessionUserEntity testManager = SessionUserEntity(
  userId: 'manager',
  email: 'manager@tyrios.test',
  role: UserRole.manager,
);

LeadEntity testLead(int number, {LeadStatus status = LeadStatus.newLead}) =>
    LeadEntity(
      id: 'lead-$number',
      name: 'Lead $number',
      company: 'Company $number',
      phone: '+919000000001',
      status: status,
      assignedTo: 'rep1',
      version: 1,
      updatedAt: DateTime.utc(2026),
    );

List<LeadEntity> testLeads(int count) =>
    List<LeadEntity>.generate(count, testLead);

LeadModel testLeadModel({
  String id = 'lead-1',
  String name = 'Ananya Rao',
  LeadStatus status = LeadStatus.newLead,
  String assignedTo = 'rep1',
  int version = 1,
}) => LeadModel(
  id: id,
  name: name,
  company: 'Rao Provision Stores',
  phone: '+919000000001',
  status: status,
  assignedTo: assignedTo,
  version: version,
  updatedAt: DateTime.utc(2026),
);

LeadRequestEntity testRequest({
  String? id,
  String name = 'Ananya Rao',
  LeadStatus status = LeadStatus.newLead,
}) => LeadRequestEntity(
  id: id,
  name: name,
  company: 'Rao Provision Stores',
  phone: '90000 00001',
  status: status,
);
