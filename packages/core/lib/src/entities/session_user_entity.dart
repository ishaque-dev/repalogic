import 'user_role.dart';

class SessionUserEntity {
  final String userId;
  final String email;
  final UserRole role;

  const SessionUserEntity({
    required this.userId,
    required this.email,
    required this.role,
  });
}
