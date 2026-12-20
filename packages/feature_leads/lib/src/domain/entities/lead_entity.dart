import 'lead_status.dart';

class LeadEntity {
  final String id;
  final String name;
  final String company;
  final String phone;
  final LeadStatus status;
  final String assignedTo;

  final int version;
  final DateTime updatedAt;

  final bool isPending;

  const LeadEntity({
    required this.id,
    required this.name,
    required this.company,
    required this.phone,
    required this.status,
    required this.assignedTo,
    required this.version,
    required this.updatedAt,
    this.isPending = false,
  });
}
