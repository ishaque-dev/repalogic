import 'dart:async';

import 'package:core/core.dart';
import 'package:core_ui/core_ui.dart';
import 'package:feature_leads/feature_leads.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/mocks.dart';

void main() {
  late MockLeadsRepository leadsRepo;
  late MockLeadSyncRepository syncRepo;
  late MockNetworkInfo networkInfo;
  late StreamController<bool> connection;
  late StreamController<Either<Failure, Unit>> changes;
  late LeadSyncCubit cubit;
  late int pending;
  late bool isOnline;

  setUp(() {
    leadsRepo = MockLeadsRepository();
    syncRepo = MockLeadSyncRepository();
    networkInfo = MockNetworkInfo();
    connection = StreamController<bool>.broadcast();
    changes = StreamController<Either<Failure, Unit>>.broadcast();
    pending = 1;
    isOnline = true;
    when(() => networkInfo.isOnline).thenAnswer((_) async => isOnline);
    when(() => networkInfo.onStatusChanged)
        .thenAnswer((_) => connection.stream);
    when(leadsRepo.watchLeadChanges).thenAnswer((_) => changes.stream);
    when(syncRepo.countPendingChanges).thenAnswer((_) async => right(pending));
    cubit = LeadSyncCubit(
      syncLeadsUseCase: SyncLeadsUseCase(repository: syncRepo),
      countPendingChangesUseCase: CountPendingChangesUseCase(
        repository: syncRepo,
      ),
      watchLeadChangesUseCase: WatchLeadChangesUseCase(repository: leadsRepo),
      networkInfo: networkInfo,
    );
  });

  tearDown(() async {
    await cubit.close();
    await connection.close();
    await changes.close();
  });

  void whenSynced({
    bool isComplete = true,
    List<String> conflicts = const <String>[],
    void Function()? during,
  }) => when(syncRepo.syncLeads).thenAnswer((_) async {
    if (isComplete) pending = 0;
    during?.call();
    return right(
      SyncResultEntity(
        isComplete: isComplete,
        conflicts: conflicts,
        rejected: const <String>[],
      ),
    );
  });

  test('offline it only counts, and sends when the network returns', () async {
    whenSynced();
    isOnline = false;
    await cubit.sync();
    expect(cubit.state.pendingCount, 1);
    expect(cubit.state.isSyncing, isFalse);
    verifyNever(syncRepo.syncLeads);

    isOnline = true;
    connection.add(true);
    await pumpEventQueue();
    expect(cubit.state.pendingCount, 0);
    verify(syncRepo.syncLeads).called(1);
  });

  test('a saved lead is sent at once', () async {
    whenSynced();
    changes.add(right(unit));
    await pumpEventQueue();
    verify(syncRepo.syncLeads).called(1);
  });

  test('a change saved as a sync ends is sent too', () async {
    bool isFirst = true;
    whenSynced(
      during: () {
        if (isFirst) pending = 1;
        isFirst = false;
      },
    );
    await cubit.sync();
    verify(syncRepo.syncLeads).called(2);
    expect(cubit.state.pendingCount, 0);
  });

  test('an unreachable server is not asked again and again', () async {
    whenSynced(isComplete: false);
    await cubit.sync();
    verify(syncRepo.syncLeads).called(1);
    expect(cubit.state.pendingCount, 1);
    expect(cubit.state.isSyncing, isFalse);
  });

  test('the user is told about a conflict', () async {
    whenSynced(conflicts: <String>['Ananya Rao']);
    await cubit.sync();
    expect(
      cubit.state.message,
      AppStrings.syncConflicts(<String>['Ananya Rao']),
    );
    expect(cubit.state.messageId, 1);
  });
}
