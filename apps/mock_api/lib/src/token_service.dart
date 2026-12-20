import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';

import 'mock_users.dart';

class TokenService {
  TokenService({
    this._accessLifetime = const Duration(seconds: 60),
    this._refreshLifetime = const Duration(days: 7),
  });

  final Duration _accessLifetime;
  final Duration _refreshLifetime;

  static final SecretKey _key = SecretKey('mock-api-only');

  static const String _access = 'access';
  static const String _refresh = 'refresh';

  Map<String, Object?> issue(MockUser user) => <String, Object?>{
    'accessToken': _sign(user, _access, _accessLifetime),
    'refreshToken': _sign(user, _refresh, _refreshLifetime),
  };

  MockUser? userForAccessToken(String token) => _verify(token, _access);

  MockUser? userForRefreshToken(String token) => _verify(token, _refresh);

  String _sign(MockUser user, String type, Duration lifetime) =>
      JWT(<String, Object?>{
        'sub': user.id,
        'email': user.email,
        'role': user.role,
        'type': type,
      }).sign(_key, expiresIn: lifetime);

  MockUser? _verify(String token, String type) {
    final Object? payload = JWT.tryVerify(token, _key)?.payload;
    if (payload is! Map<Object?, Object?> || payload['type'] != type) {
      return null;
    }
    for (final MockUser user in mockUsers) {
      if (user.id == payload['sub']) return user;
    }
    return null;
  }
}
