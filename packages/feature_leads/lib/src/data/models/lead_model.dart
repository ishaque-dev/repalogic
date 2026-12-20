import '../../domain/entities/lead_entity.dart';
import '../../domain/entities/lead_status.dart';

class LeadModel {
  final String id;
  final String name;
  final String company;
  final String phone;
  final LeadStatus status;
  final String assignedTo;
  final int version;
  final DateTime updatedAt;
  final bool isPending;

  const LeadModel({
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

  factory LeadModel.fromJson(Object? json) {
    if (json case {
      'id': final String id,
      'name': final String name,
      'company': final String company,
      'phone': final String phone,
      'status': final String status,
      'assignedTo': final String assignedTo,
      'version': final int version,
      'updatedAt': final String updatedAt,
    }) {
      return LeadModel(
        id: id,
        name: name,
        company: company,
        phone: phone,
        status: _statusFrom(status),
        assignedTo: assignedTo,
        version: version,
        updatedAt: DateTime.parse(updatedAt),
      );
    }
    throw const FormatException('The lead is missing a field.');
  }

  factory LeadModel.fromDatabaseMap(Map<String, Object?> row) => LeadModel(
    id: row['id']! as String,
    name: row['name']! as String,
    company: row['company']! as String,
    phone: row['phone']! as String,
    status: _statusFrom(row['status']! as String),
    assignedTo: row['assignedTo']! as String,
    version: row['version']! as int,
    updatedAt: DateTime.fromMicrosecondsSinceEpoch(
      row['updatedAt']! as int,
      isUtc: true,
    ),
    isPending: row['isPending'] == 1,
  );

  Map<String, Object?> toDatabaseMap({required String userId}) =>
      <String, Object?>{
        'userId': userId,
        'id': id,
        'name': name,
        'company': company,
        'phone': phone,
        'status': _statusName(status),
        'assignedTo': assignedTo,
        'version': version,
        'updatedAt': updatedAt.microsecondsSinceEpoch,
      };

  Map<String, Object?> toCreateJson() => <String, Object?>{
    'id': id,
    ..._details(),
  };

  Map<String, Object?> toUpdateJson({required int version}) =>
      <String, Object?>{'version': version, ..._details()};

  LeadEntity toEntity() => LeadEntity(
    id: id,
    name: name,
    company: company,
    phone: phone,
    status: status,
    assignedTo: assignedTo,
    version: version,
    updatedAt: updatedAt,
    isPending: isPending,
  );

  bool hasSameDetails(LeadModel other) =>
      name == other.name &&
      company == other.company &&
      phone == other.phone &&
      status == other.status;

  Map<String, Object?> _details() => <String, Object?>{
    'name': name,
    'company': company,
    'phone': phone,
    'status': _statusName(status),
  };

  static const String _newStatus = 'new';

  static String _statusName(LeadStatus status) =>
      status == LeadStatus.newLead ? _newStatus : status.name;

  static LeadStatus _statusFrom(String name) => LeadStatus.values.firstWhere(
    (LeadStatus status) => _statusName(status) == name,
    orElse: () => throw FormatException('Unknown lead status: $name'),
  );
}
