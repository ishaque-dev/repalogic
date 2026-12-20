import 'dart:convert';

import 'package:core/core.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenRepoImpl implements ITokenRepository {
  TokenRepoImpl({required this._secureStorage});

  final FlutterSecureStorage _secureStorage;

  static const String _tokensKey = 'auth_tokens';
  static const String _accessKey = 'access';
  static const String _refreshKey = 'refresh';

  AuthTokensEntity? _tokens;

  // stops a slow read from bringing back old tokens
  int _changes = 0;

  void _remember(AuthTokensEntity? tokens) {
    _changes++;
    _tokens = tokens;
  }

  @override
  Future<void> saveTokens(AuthTokensEntity tokens) async {
    _remember(null);
    await _secureStorage.write(
      key: _tokensKey,
      value: jsonEncode(<String, Object?>{
        _accessKey: tokens.accessToken,
        _refreshKey: tokens.refreshToken,
      }),
    );
    _remember(tokens);
  }

  @override
  Future<AuthTokensEntity?> getTokens() async {
    final AuthTokensEntity? known = _tokens;
    if (known != null) return known;
    final int changes = _changes;
    final AuthTokensEntity? stored = _decode(
      await _secureStorage.read(key: _tokensKey),
    );
    if (changes == _changes) _tokens = stored;
    return stored;
  }

  @override
  Future<void> clearTokens() async {
    _remember(null);
    await _secureStorage.delete(key: _tokensKey);
    _remember(null);
  }

  AuthTokensEntity? _decode(String? value) {
    if (value == null) return null;
    final Object? json = jsonDecode(value);
    if (json case {
      _accessKey: final String accessToken,
      _refreshKey: final String refreshToken,
    }) {
      return AuthTokensEntity(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
    }
    return null;
  }
}
