import 'package:core/core.dart';

import 'lead_model.dart';

final class LeadConflictFailure extends AppFailure {
  final LeadModel serverLead;

  LeadConflictFailure({required this.serverLead, super.cause})
    : super(type: FailureType.conflict, message: AppErrorMessages.conflict);
}
