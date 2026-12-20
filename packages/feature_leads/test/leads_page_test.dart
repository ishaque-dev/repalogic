import 'dart:async';

import 'package:core/core.dart';
import 'package:core_ui/core_ui.dart';
import 'package:feature_leads/feature_leads.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/mocks.dart';

void main() {
  late MockLeadsRepository leadsRepo;
  late MockLeadSyncRepository syncRepo;
  late MockNetworkInfo networkInfo;
  late int pending;
  late bool isSignedOut;

  setUpAll(() => registerFallbackValue(const LeadsRequestEntity()));

  setUp(() {
    leadsRepo = MockLeadsRepository();
    syncRepo = MockLeadSyncRepository();
    networkInfo = MockNetworkInfo();
    pending = 0;
    isSignedOut = false;
    when(() => networkInfo.isOnline).thenAnswer((_) async => false);
    when(() => networkInfo.onStatusChanged)
        .thenAnswer((_) => const Stream<bool>.empty());
    when(leadsRepo.watchLeadChanges)
        .thenAnswer((_) => const Stream<Either<Failure, Unit>>.empty());
    when(syncRepo.countPendingChanges).thenAnswer((_) async => right(pending));
  });

  void whenLeads({required int saved, Failure? failure, int total = 0}) {
    LeadsResponseEntity page(LeadsRequestEntity request, int count) {
      final int wanted = request.page * 20;
      return LeadsResponseEntity(
        leads: testLeads(count < wanted ? count : wanted),
        hasNextPage: count > wanted,
      );
    }

    LeadsRequestEntity requestOf(Invocation call) =>
        call.namedArguments[#request] as LeadsRequestEntity;
    when(() => leadsRepo.getSavedLeads(request: any(named: 'request')))
        .thenAnswer(
          (Invocation call) async => right(page(requestOf(call), saved)),
        );
    when(() => leadsRepo.fetchLeads(request: any(named: 'request'))).thenAnswer(
      (Invocation call) async =>
          failure == null ? right(page(requestOf(call), total)) : left(failure),
    );
  }

  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: <BlocProvider<StateStreamableSource<Object?>>>[
          BlocProvider<LeadsBloc>(
            create: (BuildContext context) => LeadsBloc(
              getSavedLeadsUseCase: GetSavedLeadsUseCase(repository: leadsRepo),
              fetchLeadsUseCase: FetchLeadsUseCase(repository: leadsRepo),
              watchLeadChangesUseCase: WatchLeadChangesUseCase(
                repository: leadsRepo,
              ),
              networkInfo: networkInfo,
            )..add(const LeadsStarted()),
          ),
          BlocProvider<LeadSyncCubit>(
            create: (BuildContext context) {
              final LeadSyncCubit cubit = LeadSyncCubit(
                syncLeadsUseCase: SyncLeadsUseCase(repository: syncRepo),
                countPendingChangesUseCase: CountPendingChangesUseCase(
                  repository: syncRepo,
                ),
                watchLeadChangesUseCase: WatchLeadChangesUseCase(
                  repository: leadsRepo,
                ),
                networkInfo: networkInfo,
              );
              unawaited(cubit.sync());
              return cubit;
            },
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: LeadsPage(
            user: testRep,
            onNewLead: () {},
            onOpenLead: (_) {},
            onSignOut: () => isSignedOut = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('offline shows the banner above the saved leads', (
    WidgetTester tester,
  ) async {
    whenLeads(saved: 3, failure: NetworkFailure());
    await pumpPage(tester);
    expect(find.text(AppStrings.offlineMessage), findsOneWidget);
    expect(find.text('Lead 0'), findsOneWidget);
  });

  testWidgets('no leads, and no leads with an error', (
    WidgetTester tester,
  ) async {
    whenLeads(saved: 0);
    await pumpPage(tester);
    expect(find.text(AppStrings.noLeads), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    whenLeads(saved: 0, failure: ServerFailure());
    await pumpPage(tester);
    expect(find.text(AppErrorMessages.server), findsOneWidget);

    whenLeads(saved: 0, total: 2);
    await tester.tap(find.text(AppStrings.retry));
    await tester.pumpAndSettle();
    expect(find.text('Lead 1'), findsOneWidget);
  });

  testWidgets('scrolling to the end loads the next page', (
    WidgetTester tester,
  ) async {
    whenLeads(saved: 0, total: 25);
    await pumpPage(tester);
    await tester.scrollUntilVisible(
      find.text('Lead 24'),
      300,
      scrollable: find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('Lead 24'), findsOneWidget);
  });

  testWidgets('reaching the end during a refresh still loads the next page', (
    WidgetTester tester,
  ) async {
    whenLeads(saved: 25, failure: NetworkFailure());
    await pumpPage(tester);
    final Completer<Either<Failure, LeadsResponseEntity>> answer =
        Completer<Either<Failure, LeadsResponseEntity>>();
    when(() => leadsRepo.fetchLeads(request: any(named: 'request')))
        .thenAnswer((_) => answer.future);
    final LeadsBloc bloc =
        tester.element(find.byType(LeadsPage)).read<LeadsBloc>()
          ..add(const LeadsRefreshed());
    await tester.pump();
    await tester.pump();
    await tester.drag(find.byType(ListView), const Offset(0, -5000));
    await tester.pump();
    expect(bloc.state.isLoading, isTrue);

    answer.complete(left(NetworkFailure()));
    await tester.pumpAndSettle();
    expect(bloc.state.leads, hasLength(25));
  });

  testWidgets('signing out with unsent changes asks first', (
    WidgetTester tester,
  ) async {
    pending = 2;
    whenLeads(saved: 3, failure: NetworkFailure());
    await pumpPage(tester);
    expect(find.text(AppStrings.changesWaiting(2)), findsOneWidget);

    await tester.tap(find.byTooltip(AppStrings.signOut));
    await tester.pumpAndSettle();
    expect(isSignedOut, isFalse);
    expect(find.text(AppStrings.signOutLosesChanges(2)), findsOneWidget);
  });
}
