import 'dart:convert';

import 'package:core/core.dart';

class SessionUserModel {
  final String userId;
  final String email;
  final UserRole role;

  const SessionUserModel({
    required this.userId,
    required this.email,
    required this.role,
  });

  factory SessionUserModel.fromAccessToken(String token) {
    final List<String> parts = token.split('.');
    if (parts.length != 3) {
      throw const FormatException('The access token is not a JWT.');
    }
    final Object? claims = jsonDecode(
      utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
    );
    if (claims case {
      'sub': final String userId,
      'email': final String email,
      'role': final String rawRole,
    }) {
      final UserRole? role = ApiFormat.parseEnum<UserRole>(
        UserRole.values,
        rawRole,
      );
      if (role != null) {
        return SessionUserModel(userId: userId, email: email, role: role);
      }
    }
    throw const FormatException('The access token is missing a valid claim.');
  }

  SessionUserEntity toEntity() =>
      SessionUserEntity(userId: userId, email: email, role: role);
}
