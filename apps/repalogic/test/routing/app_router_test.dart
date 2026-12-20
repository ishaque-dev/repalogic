import 'package:core/core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repalogic/routing/app_router.dart';
import 'package:repalogic/routing/route_strings.dart';

const SessionAuthenticated _signedIn = SessionAuthenticated(
  SessionUserEntity(
    userId: 'rep1',
    email: 'rep1@tyrios.test',
    role: UserRole.rep,
  ),
);

void main() {
  String? from(AuthState state, String location) =>
      AppRouter.redirectFor(state, location);

  test('reading the saved session shows the splash', () {
    expect(from(const AuthInitial(), RouteStrings.leads), RouteStrings.splash);
    expect(from(const SessionLoading(), RouteStrings.splash), isNull);
  });

  test('signed out, signing in or a failed sign-in stay on sign-in', () {
    for (final AuthState state in const <AuthState>[
      SessionUnauthenticated(),
      AuthLoading(),
      AuthFailure('x'),
    ]) {
      expect(from(state, RouteStrings.leads), RouteStrings.login);
      expect(from(state, RouteStrings.login), isNull);
    }
  });

  test('signed in leaves the splash and sign-in, and nothing else', () {
    expect(from(_signedIn, RouteStrings.splash), RouteStrings.leads);
    expect(from(_signedIn, RouteStrings.login), RouteStrings.leads);
    expect(from(_signedIn, RouteStrings.newLeadPath), isNull);
  });
}
