class MockUser {
  const MockUser({required this._id, required this._role});

  final String _id;
  final String _role;

  String get id => _id;
  String get role => _role;
  String get email => '$_id@tyrios.test';
  bool get isManager => _role == 'manager';
}

const String mockPassword = 'Pass@123';

const List<MockUser> mockUsers = <MockUser>[
  MockUser(id: 'rep1', role: 'rep'),
  MockUser(id: 'rep2', role: 'rep'),
  MockUser(id: 'manager', role: 'manager'),
];
