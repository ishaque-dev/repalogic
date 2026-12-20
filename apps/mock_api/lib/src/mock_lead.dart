class MockLead {
  const MockLead({
    required this._id,
    required this._name,
    required this._company,
    required this._phone,
    required this._status,
    required this._assignedTo,
    required this._version,
    required this._updatedAt,
  });

  static const Set<String> statuses = <String>{
    'new',
    'contacted',
    'qualified',
    ...closedStatuses,
  };
  static const Set<String> closedStatuses = <String>{'won', 'lost'};

  final String _id;
  final String _name;
  final String _company;
  final String _phone;
  final String _status;
  final String _assignedTo;
  final int _version;
  final DateTime _updatedAt;

  String get id => _id;
  String get name => _name;
  String get status => _status;
  String get assignedTo => _assignedTo;
  int get version => _version;
  DateTime get updatedAt => _updatedAt;

  MockLead edited({
    String? name,
    String? company,
    String? phone,
    String? status,
  }) => MockLead(
    id: _id,
    name: name ?? _name,
    company: company ?? _company,
    phone: phone ?? _phone,
    status: status ?? _status,
    assignedTo: _assignedTo,
    version: _version + 1,
    updatedAt: DateTime.now().toUtc(),
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': _id,
    'name': _name,
    'company': _company,
    'phone': _phone,
    'status': _status,
    'assignedTo': _assignedTo,
    'version': _version,
    'updatedAt': _updatedAt.toIso8601String(),
  };
}
