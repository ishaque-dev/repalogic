import 'package:core/core.dart';

enum LeadStatus {
  // new is a reserved word
  newLead,
  contacted,
  qualified,
  won,
  lost;

  bool get isClosed => this == LeadStatus.won || this == LeadStatus.lost;

  static List<LeadStatus> allowedFor(UserRole role, {LeadStatus? current}) {
    if (role.canCloseLeads) return values;
    if (current != null && current.isClosed) return <LeadStatus>[current];
    return values
        .where((LeadStatus status) => !status.isClosed)
        .toList(growable: false);
  }
}
