import 'package:core/core.dart';
import 'package:core_network/core_network.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../domain/entities/lead_entity.dart';
import '../../domain/entities/lead_request_entity.dart';
import '../../domain/entities/lead_status.dart';
import '../../domain/use_cases/get_lead_use_case.dart';
import '../../domain/use_cases/save_lead_use_case.dart';

part 'lead_form_state.dart';

class LeadFormCubit extends Cubit<LeadFormState> {
  final GetLeadUseCase _getLeadUseCase;
  final SaveLeadUseCase _saveLeadUseCase;
  final ISessionUserProvider _sessionUserProvider;

  LeadFormCubit({
    required this._getLeadUseCase,
    required this._saveLeadUseCase,
    required this._sessionUserProvider,
  }) : super(const LeadFormState());

  Future<void> load({String? leadId}) async {
    try {
      final SessionUserEntity user = await _sessionUserProvider.requireUser();
      LeadEntity? lead;
      if (leadId != null) {
        final Either<Failure, LeadEntity> result = await _getLeadUseCase(
          parameters: leadId,
        );
        lead = result.fold(
          (Failure failure) => throw failure,
          (LeadEntity lead) => lead,
        );
      }
      if (isClosed) return;
      emit(
        LeadFormState(
          status: LeadFormStatus.ready,
          lead: lead,
          allowedStatuses: LeadStatus.allowedFor(
            user.role,
            current: lead?.status,
          ),
        ),
      );
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: LeadFormStatus.failure,
          error: AppErrorHandler.handle(error).message,
        ),
      );
    }
  }

  Future<void> save(LeadRequestEntity request) async {
    if (state.status != LeadFormStatus.ready) return;
    emit(state.copyWith(status: LeadFormStatus.saving));
    final Either<Failure, LeadEntity> result = await _saveLeadUseCase(
      parameters: request,
    );
    if (isClosed) return;
    result.fold(
      (Failure failure) => emit(
        state.copyWith(status: LeadFormStatus.ready, error: failure.message),
      ),
      (_) => emit(state.copyWith(status: LeadFormStatus.saved)),
    );
  }
}
