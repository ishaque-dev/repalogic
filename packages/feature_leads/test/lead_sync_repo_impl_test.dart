import 'package:core/core.dart';
import 'package:feature_leads/feature_leads.dart';
import 'package:feature_leads/src/data/models/lead_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'helpers/fake_leads_server.dart';
import 'helpers/mocks.dart';
import 'helpers/test_database_helper.dart';

void main() {
  late TestDatabaseHelper databaseHelper;
  late FakeLeadsServer server;
  late FakeSessionUserProvider session;
  late LeadsLocalDsImpl localDs;
  late LeadsRepoImpl leadsRepo;
  late LeadSyncRepoImpl syncRepo;

  setUpAll(sqfliteFfiInit);

  void startApp() {
    final MockNetworkInfo networkInfo = MockNetworkInfo();
    when(() => networkInfo.isOnline).thenAnswer((_) async => true);
    localDs = LeadsLocalDsImpl(databaseHelper: databaseHelper);
    leadsRepo = LeadsRepoImpl(
      remoteDs: server,
      localDs: localDs,
      networkInfo: networkInfo,
      sessionUserProvider: session,
    );
    syncRepo = LeadSyncRepoImpl(
      remoteDs: server,
      localDs: localDs,
      sessionUserProvider: session,
    );
  }

  setUp(() {
    databaseHelper = TestDatabaseHelper();
    server = FakeLeadsServer();
    session = FakeSessionUserProvider();
    startApp();
  });

  tearDown(() => databaseHelper.delete());

  Future<LeadEntity> save(LeadRequestEntity request) async {
    final Either<Failure, LeadEntity> result = await leadsRepo.saveLead(
      request: request,
    );
    return result.getOrElse((Failure failure) => throw failure);
  }

  Future<SyncResultEntity> sync() async {
    final Either<Failure, SyncResultEntity> result = await syncRepo.syncLeads();
    return result.getOrElse((Failure failure) => throw failure);
  }

  Future<int> countPending() async => (await syncRepo.countPendingChanges())
      .getOrElse((Failure failure) => throw failure);

  Future<void> seedLead(LeadModel lead) async {
    server.leads[lead.id] = lead;
    await leadsRepo.fetchLeads(request: const LeadsRequestEntity());
    server.calls.clear();
  }

  test('a change survives a restart and is then sent', () async {
    final LeadEntity lead = await save(testRequest());
    expect(lead.isPending, isTrue);

    await databaseHelper.restart();
    startApp();
    expect(await countPending(), 1);

    expect((await sync()).isComplete, isTrue);
    expect(server.leads.keys, <String>[lead.id]);
    expect(await countPending(), 0);
    final LeadModel? saved = await localDs.getLead(userId: 'rep1', id: lead.id);
    expect(saved?.version, 1);
    expect(saved?.isPending, isFalse);
  });

  test('changes are sent oldest first', () async {
    await save(testRequest(name: 'First'));
    await save(testRequest(name: 'Second'));
    await sync();
    expect(server.calls, <String>['create First', 'create Second']);
  });

  test('a create whose answer was lost does not make a duplicate', () async {
    await save(testRequest());
    server.losesNextAnswer = true;
    expect((await sync()).isComplete, isFalse);
    expect(await countPending(), 1);

    expect((await sync()).isComplete, isTrue);
    expect(server.leads, hasLength(1));
    expect(await countPending(), 0);
  });

  test('an edit after a lost create answer still arrives', () async {
    final LeadEntity lead = await save(testRequest());
    server.losesNextAnswer = true;
    await sync();
    await save(testRequest(id: lead.id, name: 'Ananya R'));

    await sync();
    expect(server.leads.values.single.name, 'Ananya R');
    expect(await countPending(), 0);
  });

  test('an edit whose answer was lost is not a conflict', () async {
    await seedLead(testLeadModel());
    await save(testRequest(id: 'lead-1', name: 'Ananya R'));
    server.losesNextAnswer = true;
    await sync();

    final SyncResultEntity result = await sync();
    expect(result.conflicts, isEmpty);
    expect(server.leads['lead-1']?.version, 2);
    expect(await countPending(), 0);
  });

  test('edits of an unsent lead are sent as one create', () async {
    final LeadEntity lead = await save(testRequest(name: 'First'));
    await save(testRequest(id: lead.id, name: 'Second'));
    expect(await countPending(), 1);

    await sync();
    expect(server.calls, <String>['create Second']);
  });

  test('an edit made while the lead is being sent is sent next', () async {
    final LeadEntity lead = await save(testRequest(name: 'First'));
    server.duringNextWrite = () async {
      await save(testRequest(id: lead.id, name: 'Second'));
    };

    final SyncResultEntity result = await sync();
    expect(result.conflicts, isEmpty);
    expect(server.calls, <String>['create First', 'update Second']);
    expect(server.leads.values.single.name, 'Second');
    expect(await countPending(), 0);
  });

  test('in a conflict the server wins and the user is told', () async {
    await seedLead(testLeadModel());
    await save(testRequest(id: 'lead-1', name: 'Ananya R'));
    server.leads['lead-1'] = testLeadModel(status: LeadStatus.won, version: 2);

    final SyncResultEntity result = await sync();
    expect(result.conflicts, <String>['Ananya R']);
    expect(server.leads['lead-1']?.status, LeadStatus.won);
    final LeadModel? saved = await localDs.getLead(
      userId: 'rep1',
      id: 'lead-1',
    );
    expect(saved?.name, 'Ananya Rao');
    expect(saved?.status, LeadStatus.won);
    expect(await countPending(), 0);
  });

  test('a server error keeps the queue and stops the sync', () async {
    await save(testRequest(name: 'First'));
    await save(testRequest(name: 'Second'));
    server.failure = ServerFailure();

    expect((await sync()).isComplete, isFalse);
    expect(server.calls, <String>['create First']);
    expect(await countPending(), 2);
  });

  test('a refused change is dropped and reported', () async {
    await save(testRequest());
    server.failure = ValidationFailure();

    final SyncResultEntity result = await sync();
    expect(result.isComplete, isTrue);
    expect(result.rejected, <String>['Ananya Rao']);
    expect(await countPending(), 0);
  });

  test('overlapping syncs send a change once', () async {
    await save(testRequest());
    await Future.wait(<Future<SyncResultEntity>>[sync(), sync()]);
    expect(server.calls, hasLength(1));
  });

  test('a user only sends their own changes', () async {
    await save(testRequest());
    session.user = testManager;
    await sync();
    expect(server.calls, isEmpty);

    session.user = testRep;
    expect(await countPending(), 1);
  });
}
