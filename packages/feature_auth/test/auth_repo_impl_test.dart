import 'package:core/core.dart';
import 'package:core_network/core_network.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/mocks.dart';

void main() {
  late MockAuthRemoteDs remoteDs;
  late MockTokenRepository tokenRepository;
  late AuthRepoImpl repo;

  setUpAll(() {
    registerFallbackValue(const LoginRequestModel(email: '', password: ''));
    registerFallbackValue(
      const AuthTokensEntity(accessToken: '', refreshToken: ''),
    );
  });

  setUp(() {
    remoteDs = MockAuthRemoteDs();
    tokenRepository = MockTokenRepository();
    repo = AuthRepoImpl(remoteDs: remoteDs, tokenRepository: tokenRepository);
    when(() => tokenRepository.saveTokens(any())).thenAnswer((_) async {});
  });

  void serverAnswers(String accessToken) {
    when(() => remoteDs.login(loginParam: any(named: 'loginParam'))).thenAnswer(
      (_) async =>
          AuthTokensModel(accessToken: accessToken, refreshToken: 'refresh'),
    );
  }

  test('login saves the tokens and returns the user', () async {
    serverAnswers(accessToken(role: 'manager'));

    final Either<Failure, SessionUserEntity> result = await repo.login(
      loginParam: testLogin,
    );

    expect(result.toNullable()?.role, UserRole.manager);
    final AuthTokensEntity saved =
        verify(() => tokenRepository.saveTokens(captureAny())).captured.single
            as AuthTokensEntity;
    expect(saved.refreshToken, 'refresh');
  });

  test('a token without a valid role is not saved', () async {
    serverAnswers(accessToken(role: 'admin'));

    final Either<Failure, SessionUserEntity> result = await repo.login(
      loginParam: testLogin,
    );

    expect(result.getLeft().toNullable(), isA<ResponseParsingFailure>());
    verifyNever(() => tokenRepository.saveTokens(any()));
  });

  test('login returns the failure from the server', () async {
    when(() => remoteDs.login(loginParam: any(named: 'loginParam')))
        .thenThrow(NetworkFailure());

    final Either<Failure, SessionUserEntity> result = await repo.login(
      loginParam: testLogin,
    );

    expect(result.getLeft().toNullable(), isA<NetworkFailure>());
  });

  test('fetchSession reads the user without calling the server', () async {
    when(tokenRepository.getTokens).thenAnswer(
      (_) async =>
          AuthTokensEntity(accessToken: accessToken(), refreshToken: 'refresh'),
    );

    final Either<Failure, SessionUserEntity?> result = await repo
        .fetchSession();

    expect(result.toNullable()?.userId, 'rep1');
    verifyZeroInteractions(remoteDs);
  });
}
