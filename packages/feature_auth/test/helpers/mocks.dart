import 'dart:convert';

import 'package:core/core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRemoteDs extends Mock implements IAuthRemoteDs {}

class MockAuthRepository extends Mock implements IAuthRepository {}

class MockCacheManager extends Mock implements ICacheManager {}

class MockTokenRepository extends Mock implements ITokenRepository {}

const SessionUserEntity testUser = SessionUserEntity(
  userId: 'rep1',
  email: 'rep1@tyrios.test',
  role: UserRole.rep,
);

const LoginRequestEntity testLogin = LoginRequestEntity(
  email: 'rep1@tyrios.test',
  password: 'Pass@123',
);

String accessToken({String role = 'rep'}) {
  final String claims = base64Url.encode(
    utf8.encode(
      jsonEncode(<String, Object?>{
        'sub': 'rep1',
        'email': 'rep1@tyrios.test',
        'role': role,
      }),
    ),
  );
  return 'header.$claims.signature';
}

AuthBloc buildAuthBloc({
  required IAuthRepository repository,
  required ICacheManager cacheManager,
  SessionExpiryNotifier? sessionExpiryNotifier,
}) => AuthBloc(
  loginUseCase: LoginUseCase(authRepository: repository),
  fetchSessionUseCase: FetchSessionUseCase(authRepository: repository),
  logoutUseCase: LogoutUseCase(authRepository: repository),
  cacheManager: cacheManager,
  sessionExpiryNotifier: sessionExpiryNotifier ?? SessionExpiryNotifier(),
);
