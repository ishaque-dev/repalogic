import 'lead_status.dart';

class LeadRequestEntity {
  final String? id;
  final String name;
  final String company;
  final String phone;
  final LeadStatus status;

  const LeadRequestEntity({
    required this.name,
    required this.company,
    required this.phone,
    required this.status,
    this.id,
  });
}
