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
  late MockNetworkInfo networkInfo;
  late LeadsLocalDsImpl localDs;
  late LeadsRepoImpl repo;

  setUpAll(sqfliteFfiInit);

  setUp(() {
    databaseHelper = TestDatabaseHelper();
    server = FakeLeadsServer();
    session = FakeSessionUserProvider();
    networkInfo = MockNetworkInfo();
    when(() => networkInfo.isOnline).thenAnswer((_) async => true);
    localDs = LeadsLocalDsImpl(databaseHelper: databaseHelper);
    repo = LeadsRepoImpl(
      remoteDs: server,
      localDs: localDs,
      networkInfo: networkInfo,
      sessionUserProvider: session,
    );
  });

  tearDown(() => databaseHelper.delete());

  Future<void> seed(LeadModel lead) async {
    server.leads[lead.id] = lead;
    await repo.fetchLeads(request: const LeadsRequestEntity());
  }

  Failure? failureOf(Either<Failure, Object?> result) =>
      result.getLeft().toNullable();

  group('roles', () {
    for (final LeadStatus status in <LeadStatus>[
      LeadStatus.won,
      LeadStatus.lost,
    ]) {
      test('a rep cannot mark a lead ${status.name}', () async {
        await seed(testLeadModel());
        final Either<Failure, LeadEntity> result = await repo.saveLead(
          request: testRequest(id: 'lead-1', status: status),
        );
        expect(failureOf(result), isA<ForbiddenFailure>());
        expect(await localDs.countChanges(userId: 'rep1'), 0);
      });
    }

    test('a manager can mark any lead Won', () async {
      session.user = testManager;
      await seed(testLeadModel());
      final Either<Failure, LeadEntity> result = await repo.saveLead(
        request: testRequest(id: 'lead-1', status: LeadStatus.won),
      );
      expect(result.toNullable()?.status, LeadStatus.won);
      expect(result.toNullable()?.assignedTo, 'rep1');
    });

    test('a rep can edit a lead that is already Won', () async {
      await seed(testLeadModel(status: LeadStatus.won));
      final Either<Failure, LeadEntity> result = await repo.saveLead(
        request: testRequest(
          id: 'lead-1',
          name: 'Ananya R',
          status: LeadStatus.won,
        ),
      );
      expect(result.isRight(), isTrue);
    });

    test('a rep cannot reopen a Won lead', () async {
      await seed(testLeadModel(status: LeadStatus.won));
      final Either<Failure, LeadEntity> result = await repo.saveLead(
        request: testRequest(id: 'lead-1', status: LeadStatus.newLead),
      );
      expect(failureOf(result), isA<ForbiddenFailure>());
      expect(await localDs.countChanges(userId: 'rep1'), 0);
    });

    test('a manager can reopen a Won lead', () async {
      session.user = testManager;
      await seed(testLeadModel(status: LeadStatus.won));
      final Either<Failure, LeadEntity> result = await repo.saveLead(
        request: testRequest(id: 'lead-1', status: LeadStatus.newLead),
      );
      expect(result.toNullable()?.status, LeadStatus.newLead);
    });

    test("a rep cannot edit another rep's lead", () async {
      await seed(testLeadModel(assignedTo: 'rep2'));
      final Either<Failure, LeadEntity> result = await repo.saveLead(
        request: testRequest(id: 'lead-1'),
      );
      expect(failureOf(result), isA<ForbiddenFailure>());
    });
  });

  test('a new lead gets a UUID and a +91 number', () async {
    final LeadEntity lead = (await repo.saveLead(request: testRequest()))
        .getOrElse((Failure failure) => throw failure);
    expect(lead.id, hasLength(36));
    expect(lead.phone, '+919000000001');
    expect(lead.assignedTo, 'rep1');
  });

  test('offline, saved leads can be read and searched', () async {
    await seed(testLeadModel());
    when(() => networkInfo.isOnline).thenAnswer((_) async => false);

    final Either<Failure, LeadsResponseEntity> fetched = await repo.fetchLeads(
      request: const LeadsRequestEntity(),
    );
    expect(failureOf(fetched), isA<NetworkFailure>());

    Future<int> count(String search) async =>
        (await repo.getSavedLeads(request: LeadsRequestEntity(search: search)))
            .fold((_) => -1, (LeadsResponseEntity saved) => saved.leads.length);
    expect(await count('ananya'), 1);
    expect(await count('someone else'), 0);
  });

  test('a refresh does not overwrite an unsent change', () async {
    await seed(testLeadModel());
    await repo.saveLead(
      request: testRequest(id: 'lead-1', name: 'Ananya R'),
    );

    final Either<Failure, LeadsResponseEntity> result = await repo.fetchLeads(
      request: const LeadsRequestEntity(),
    );
    final LeadEntity lead = result.toNullable()!.leads.single;
    expect(lead.name, 'Ananya R');
    expect(lead.isPending, isTrue);
  });

  test('a list older than a finished sync does not undo it', () async {
    await seed(testLeadModel());
    await repo.saveLead(
      request: testRequest(id: 'lead-1', name: 'Ananya R'),
    );
    final LeadSyncRepoImpl syncRepo = LeadSyncRepoImpl(
      remoteDs: server,
      localDs: localDs,
      sessionUserProvider: session,
    );
    server.duringGetLeads = () async {
      await syncRepo.syncLeads();
    };

    final Either<Failure, LeadsResponseEntity> result = await repo.fetchLeads(
      request: const LeadsRequestEntity(),
    );
    expect(result.toNullable()!.leads.single.name, 'Ananya R');
  });

  test('pages hold 20 leads', () async {
    for (int i = 0; i < 25; i++) {
      server.leads['lead-$i'] = testLeadModel(id: 'lead-$i');
    }
    final LeadsResponseEntity first = (await repo.fetchLeads(
      request: const LeadsRequestEntity(),
    )).toNullable()!;
    expect(first.leads, hasLength(20));
    expect(first.hasNextPage, isTrue);

    final LeadsResponseEntity second = (await repo.fetchLeads(
      request: const LeadsRequestEntity(page: 2),
    )).toNullable()!;
    expect(second.leads, hasLength(25));
    expect(second.hasNextPage, isFalse);
  });
}
