import '../entities/auth_tokens_entity.dart';

abstract interface class ITokenRepository {
  Future<void> saveTokens(AuthTokensEntity tokens);

  Future<AuthTokensEntity?> getTokens();

  Future<void> clearTokens();
}
