import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/mocks.dart';

void main() {
  late MockAuthRepository repo;
  late MockCacheManager cache;
  late SessionExpiryNotifier expiry;

  setUpAll(() => registerFallbackValue(testLogin));

  setUp(() {
    repo = MockAuthRepository();
    cache = MockCacheManager();
    expiry = SessionExpiryNotifier();
    when(cache.clearForSignIn).thenAnswer((_) async {});
    when(cache.clearAll).thenAnswer((_) async {});
  });

  AuthBloc build() => buildAuthBloc(
    repository: repo,
    cacheManager: cache,
    sessionExpiryNotifier: expiry,
  );

  void loginAnswers(Either<Failure, SessionUserEntity> result) =>
      when(() => repo.login(loginParam: any(named: 'loginParam')))
          .thenAnswer((_) async => result);

  group('session check', () {
    blocTest<AuthBloc, AuthState>(
      'a saved session signs the user in',
      setUp: () =>
          when(repo.fetchSession).thenAnswer((_) async => right(testUser)),
      build: build,
      act: (AuthBloc bloc) => bloc.add(const SessionCheckRequested()),
      expect: () => const <AuthState>[
        SessionLoading(),
        SessionAuthenticated(testUser),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'no saved session goes to sign-in',
      setUp: () => when(repo.fetchSession).thenAnswer((_) async => right(null)),
      build: build,
      act: (AuthBloc bloc) => bloc.add(const SessionCheckRequested()),
      expect: () => const <AuthState>[
        SessionLoading(),
        SessionUnauthenticated(),
      ],
    );
  });

  group('login', () {
    blocTest<AuthBloc, AuthState>(
      'success clears cached data but not unsent changes',
      setUp: () => loginAnswers(right(testUser)),
      build: build,
      act: (AuthBloc bloc) =>
          bloc.add(const LoginRequested(request: testLogin)),
      expect: () => const <AuthState>[
        AuthLoading(),
        SessionAuthenticated(testUser),
      ],
      verify: (_) {
        verify(cache.clearForSignIn).called(1);
        verifyNever(cache.clearAll);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'failure shows the message',
      setUp: () => loginAnswers(left(NetworkFailure())),
      build: build,
      act: (AuthBloc bloc) =>
          bloc.add(const LoginRequested(request: testLogin)),
      expect: () => const <AuthState>[
        AuthLoading(),
        AuthFailure(AppErrorMessages.network),
      ],
    );
  });

  group('logout', () {
    blocTest<AuthBloc, AuthState>(
      'clears everything',
      setUp: () => when(repo.logout).thenAnswer((_) async => right(unit)),
      build: build,
      seed: () => const SessionAuthenticated(testUser),
      act: (AuthBloc bloc) => bloc.add(const AuthLogoutRequested()),
      expect: () => const <AuthState>[SessionUnauthenticated()],
      verify: (_) => verify(cache.clearAll).called(1),
    );

    blocTest<AuthBloc, AuthState>(
      'a failure keeps the session and its data',
      setUp: () =>
          when(repo.logout).thenAnswer((_) async => left(CacheWriteFailure())),
      build: build,
      seed: () => const SessionAuthenticated(testUser),
      act: (AuthBloc bloc) => bloc.add(const AuthLogoutRequested()),
      expect: () => const <AuthState>[
        AuthLogoutFailure(AppErrorMessages.cacheWrite),
        SessionAuthenticated(testUser),
      ],
      verify: (_) => verifyNever(cache.clearAll),
    );
  });

  blocTest<AuthBloc, AuthState>(
    'an expired session signs out and keeps unsent changes',
    build: build,
    seed: () => const SessionAuthenticated(testUser),
    act: (AuthBloc _) => expiry.notifySessionExpired(),
    expect: () => const <AuthState>[
      SessionUnauthenticated(message: AppErrorMessages.unauthorized),
    ],
    verify: (_) => verifyNever(cache.clearAll),
  );
}
