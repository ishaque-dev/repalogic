part of 'lead_form_cubit.dart';

enum LeadFormStatus { loading, ready, saving, saved, failure }

class LeadFormState extends Equatable {
  final LeadFormStatus status;

  final LeadEntity? lead;

  final List<LeadStatus> allowedStatuses;
  final String? error;

  const LeadFormState({
    this.status = LeadFormStatus.loading,
    this.lead,
    this.allowedStatuses = const <LeadStatus>[],
    this.error,
  });

  LeadFormState copyWith({LeadFormStatus? status, String? error}) =>
      LeadFormState(
        status: status ?? this.status,
        lead: lead,
        allowedStatuses: allowedStatuses,
        error: error,
      );

  @override
  List<Object?> get props => <Object?>[status, lead, allowedStatuses, error];
}
