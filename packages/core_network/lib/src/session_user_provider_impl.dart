import 'package:core/core.dart';

import 'models/session_user_model.dart';

class SessionUserProviderImpl implements ISessionUserProvider {
  final ITokenRepository _tokenRepository;

  SessionUserProviderImpl({required this._tokenRepository});

  @override
  Future<SessionUserEntity> requireUser() async {
    final AuthTokensEntity? tokens = await _tokenRepository.getTokens();
    if (tokens == null) throw UnauthorizedFailure();
    return SessionUserModel.fromAccessToken(tokens.accessToken).toEntity();
  }
}
