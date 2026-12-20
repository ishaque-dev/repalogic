import 'lead_model.dart';

class PendingChangeModel {
  final int queueId;

  final bool isCreate;
  final LeadModel lead;

  const PendingChangeModel({
    required this.queueId,
    required this.isCreate,
    required this.lead,
  });
}
