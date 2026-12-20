import 'package:core/core.dart';
import 'package:core_ui/core_ui.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/mocks.dart';

void main() {
  late MockAuthRepository repo;
  late MockCacheManager cache;

  setUpAll(() => registerFallbackValue(testLogin));

  setUp(() {
    repo = MockAuthRepository();
    cache = MockCacheManager();
    when(cache.clearForSignIn).thenAnswer((_) async {});
  });

  Future<void> pumpPage(WidgetTester tester) => tester.pumpWidget(
    BlocProvider<AuthBloc>(
      create: (BuildContext context) =>
          buildAuthBloc(repository: repo, cacheManager: cache),
      child: MaterialApp(theme: AppTheme.dark, home: const LoginPage()),
    ),
  );

  testWidgets('an empty form shows errors and sends nothing', (
    WidgetTester tester,
  ) async {
    await pumpPage(tester);
    await tester.tap(find.text(AppStrings.signIn));
    await tester.pump();

    expect(find.text('Enter an email address.'), findsOneWidget);
    expect(find.text('Enter a password.'), findsOneWidget);
    verifyNever(() => repo.login(loginParam: any(named: 'loginParam')));
  });

  testWidgets('sends the form and shows a failed sign-in', (
    WidgetTester tester,
  ) async {
    when(() => repo.login(loginParam: any(named: 'loginParam')))
        .thenAnswer((_) async => left(NetworkFailure()));
    await pumpPage(tester);
    await tester.enterText(
      find.byType(TextFormField).first,
      ' rep1@tyrios.test ',
    );
    await tester.enterText(find.byType(TextFormField).last, 'Pass@123');
    await tester.tap(find.text(AppStrings.signIn));
    await tester.pump();
    await tester.pump();

    final LoginRequestEntity sent =
        verify(() => repo.login(loginParam: captureAny(named: 'loginParam')))
                .captured
                .single
            as LoginRequestEntity;
    expect(sent.email, 'rep1@tyrios.test');
    expect(sent.password, 'Pass@123');
    expect(find.text(AppErrorMessages.network.toUpperCase()), findsOneWidget);
  });
}
