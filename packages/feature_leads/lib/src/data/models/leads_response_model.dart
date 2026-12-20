import 'lead_model.dart';

class LeadsResponseModel {
  final List<LeadModel> leads;

  final int total;

  const LeadsResponseModel({required this.leads, required this.total});

  factory LeadsResponseModel.fromJson(Map<String, Object?>? json) {
    if (json case {
      'data': final List<Object?> data,
      'pagination': {'total': final int total},
    }) {
      return LeadsResponseModel(
        leads: data.map(LeadModel.fromJson).toList(growable: false),
        total: total,
      );
    }
    throw const FormatException('The lead list is missing a field.');
  }
}
