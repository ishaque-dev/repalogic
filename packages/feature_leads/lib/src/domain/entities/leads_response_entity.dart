import 'lead_entity.dart';

class LeadsResponseEntity {
  final List<LeadEntity> leads;
  final bool hasNextPage;

  const LeadsResponseEntity({required this.leads, required this.hasNextPage});
}
