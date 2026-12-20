import 'dart:async';

import 'package:core/core.dart';
import 'package:core_ui/core_ui.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../domain/entities/sync_result_entity.dart';
import '../../domain/use_cases/count_pending_changes_use_case.dart';
import '../../domain/use_cases/sync_leads_use_case.dart';
import '../../domain/use_cases/watch_lead_changes_use_case.dart';

part 'lead_sync_state.dart';

class LeadSyncCubit extends Cubit<LeadSyncState> {
  final SyncLeadsUseCase _syncLeadsUseCase;
  final CountPendingChangesUseCase _countPendingChangesUseCase;
  final INetworkInfo _networkInfo;
  late final StreamSubscription<bool> _connectionSubscription;
  late final StreamSubscription<Either<Failure, Unit>> _changesSubscription;

  LeadSyncCubit({
    required this._syncLeadsUseCase,
    required this._countPendingChangesUseCase,
    required this._networkInfo,
    required WatchLeadChangesUseCase watchLeadChangesUseCase,
  }) : super(const LeadSyncState()) {
    _connectionSubscription = _networkInfo.onStatusChanged.listen((
      bool isOnline,
    ) {
      if (isOnline) unawaited(sync());
    });
    _changesSubscription = watchLeadChangesUseCase(parameters: const NoParam())
        .listen((_) => unawaited(sync()));
  }

  @override
  Future<void> close() async {
    await _connectionSubscription.cancel();
    await _changesSubscription.cancel();
    await super.close();
  }

  Future<void> sync() async {
    await _updatePendingCount();
    if (isClosed || state.isSyncing || state.pendingCount == 0) return;

    emit(state.copyWith(isSyncing: true));
    bool sendAgain = true;
    while (sendAgain && state.pendingCount > 0) {
      sendAgain = await _networkInfo.isOnline && await _sendChanges();
      if (isClosed) return;
      await _updatePendingCount();
      if (isClosed) return;
    }
    emit(state.copyWith(isSyncing: false));
  }

  Future<bool> _sendChanges() async {
    final Either<Failure, SyncResultEntity> result = await _syncLeadsUseCase(
      parameters: const NoParam(),
    );
    if (isClosed) return false;
    return result.fold((_) => false, (SyncResultEntity result) {
      if (result.conflicts.isNotEmpty) {
        emit(state.withMessage(AppStrings.syncConflicts(result.conflicts)));
      }
      if (result.rejected.isNotEmpty) {
        emit(state.withMessage(AppStrings.syncRejected(result.rejected)));
      }
      return result.isComplete;
    });
  }

  Future<void> _updatePendingCount() async {
    final Either<Failure, int> count = await _countPendingChangesUseCase(
      parameters: const NoParam(),
    );
    if (isClosed) return;
    count.fold(
      (_) {},
      (int count) => emit(state.copyWith(pendingCount: count)),
    );
  }
}
