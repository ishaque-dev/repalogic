import 'package:core/core.dart';

enum LeadStatus {
  // new is a reserved word
  newLead,
  contacted,
  qualified,
  won,
  lost;

  bool get isClosed => this == LeadStatus.won || this == LeadStatus.lost;

  static List<LeadStatus> allowedFor(UserRole role, {LeadStatus? current}) =>
      values
          .where(
            (LeadStatus status) =>
                !status.isClosed || role.canCloseLeads || status == current,
          )
          .toList(growable: false);
}
