import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../domain/entities/lead_entity.dart';
import '../../domain/entities/leads_request_entity.dart';
import '../../domain/entities/leads_response_entity.dart';
import '../../domain/use_cases/fetch_leads_use_case.dart';
import '../../domain/use_cases/get_saved_leads_use_case.dart';
import '../../domain/use_cases/watch_lead_changes_use_case.dart';

part 'leads_event.dart';
part 'leads_state.dart';

class LeadsBloc extends Bloc<LeadsEvent, LeadsState> {
  final GetSavedLeadsUseCase _getSavedLeadsUseCase;
  final FetchLeadsUseCase _fetchLeadsUseCase;
  late final StreamSubscription<bool> _connectionSubscription;
  late final StreamSubscription<Either<Failure, Unit>> _changesSubscription;

  static const Duration searchDebounce = Duration(milliseconds: 350);

  LeadsBloc({
    required this._getSavedLeadsUseCase,
    required this._fetchLeadsUseCase,
    required WatchLeadChangesUseCase watchLeadChangesUseCase,
    required INetworkInfo networkInfo,
  }) : super(const LeadsState()) {
    on<LeadsQueryEvent>(_onQuery, transformer: restartable());
    on<LeadsNextPageRequested>(_onNextPage);
    on<LeadsChangedOnPhone>(_onChangedOnPhone, transformer: restartable());
    on<LeadsConnectionLost>(
      (LeadsConnectionLost event, Emitter<LeadsState> emit) =>
          emit(state.copyWith(isOffline: true)),
    );
    _connectionSubscription = networkInfo.onStatusChanged.listen(
      (bool isOnline) =>
          add(isOnline ? const LeadsRefreshed() : const LeadsConnectionLost()),
    );
    _changesSubscription = watchLeadChangesUseCase(parameters: const NoParam())
        .listen((_) => add(const LeadsChangedOnPhone()));
  }

  @override
  Future<void> close() async {
    await _connectionSubscription.cancel();
    await _changesSubscription.cancel();
    await super.close();
  }

  Future<void> _onQuery(LeadsQueryEvent event, Emitter<LeadsState> emit) async {
    final String search = event is LeadsSearchChanged
        ? event.search.trim()
        : state.search;
    emit(state.copyWith(search: search, isLoading: true, isLoadingMore: false));

    final LeadsRequestEntity request = LeadsRequestEntity(search: search);
    final Either<Failure, LeadsResponseEntity> saved =
        await _getSavedLeadsUseCase(parameters: request);
    if (emit.isDone) return;
    saved.fold((_) {}, (LeadsResponseEntity response) {
      emit(
        state.copyWith(
          leads: response.leads,
          page: request.page,
          hasNextPage: response.hasNextPage,
        ),
      );
    });

    // debounce
    if (event is LeadsSearchChanged && search.isNotEmpty) {
      await Future<void>.delayed(searchDebounce);
      if (emit.isDone) return;
    }

    final Either<Failure, LeadsResponseEntity> fetched =
        await _fetchLeadsUseCase(parameters: request);
    if (emit.isDone) return;
    fetched.fold(
      (Failure failure) => emit(
        state.copyWith(
          isLoading: false,
          isOffline: _isConnectionProblem(failure),
          error: failure.message,
        ),
      ),
      (LeadsResponseEntity response) => emit(
        state.copyWith(
          leads: response.leads,
          page: request.page,
          hasNextPage: response.hasNextPage,
          isLoading: false,
          isOffline: false,
        ),
      ),
    );
  }

  Future<void> _onNextPage(
    LeadsNextPageRequested event,
    Emitter<LeadsState> emit,
  ) async {
    // droppable() would block paging after a new search
    if (!state.hasNextPage || state.isLoading || state.isLoadingMore) return;
    final LeadsRequestEntity request = LeadsRequestEntity(
      page: state.page + 1,
      search: state.search,
    );
    bool isOutdated() =>
        emit.isDone ||
        state.search != request.search ||
        state.page != request.page - 1;

    emit(state.copyWith(isLoadingMore: true));
    final Either<Failure, LeadsResponseEntity> fetched =
        await _fetchLeadsUseCase(parameters: request);
    if (isOutdated()) return;

    final Failure? failure = fetched.getLeft().toNullable();
    LeadsResponseEntity? response = fetched.toNullable();
    if (failure != null) {
      final Either<Failure, LeadsResponseEntity> saved =
          await _getSavedLeadsUseCase(parameters: request);
      if (isOutdated()) return;
      response = saved.toNullable();
    }

    final bool isOffline = failure != null && _isConnectionProblem(failure);
    if (response == null ||
        (failure != null && response.leads.length <= state.leads.length)) {
      emit(
        state.copyWith(
          isLoadingMore: false,
          isOffline: isOffline,
          loadMoreError: failure?.message,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        leads: response.leads,
        page: request.page,
        hasNextPage: response.hasNextPage,
        isLoadingMore: false,
        isOffline: isOffline,
      ),
    );
  }

  Future<void> _onChangedOnPhone(
    LeadsChangedOnPhone event,
    Emitter<LeadsState> emit,
  ) async {
    final LeadsRequestEntity request = LeadsRequestEntity(
      page: state.page,
      search: state.search,
    );
    final Either<Failure, LeadsResponseEntity> saved =
        await _getSavedLeadsUseCase(parameters: request);
    if (emit.isDone ||
        state.search != request.search ||
        state.page != request.page) {
      return;
    }
    saved.fold((_) {}, (LeadsResponseEntity response) {
      emit(
        state.copyWith(
          leads: response.leads,
          hasNextPage: state.hasNextPage || response.hasNextPage,
          error: state.error,
          loadMoreError: state.loadMoreError,
        ),
      );
    });
  }

  bool _isConnectionProblem(Failure failure) =>
      failure is AppFailure && failure.isConnectionProblem;
}
