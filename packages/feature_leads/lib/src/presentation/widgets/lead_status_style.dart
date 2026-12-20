import 'package:core_ui/core_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/lead_status.dart';

extension LeadStatusStyle on LeadStatus {
  String get label => switch (this) {
    LeadStatus.newLead => AppStrings.statusNew,
    LeadStatus.contacted => AppStrings.statusContacted,
    LeadStatus.qualified => AppStrings.statusQualified,
    LeadStatus.won => AppStrings.statusWon,
    LeadStatus.lost => AppStrings.statusLost,
  };

  Color get color => switch (this) {
    LeadStatus.newLead => AppColors.textPrimary,
    LeadStatus.contacted => AppColors.pending,
    LeadStatus.qualified => AppColors.lime,
    LeadStatus.won => AppColors.success,
    LeadStatus.lost => AppColors.danger,
  };
}
