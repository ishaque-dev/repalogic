import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:feature_leads/feature_leads.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/mocks.dart';

typedef LeadsResult = Either<Failure, LeadsResponseEntity>;

void main() {
  late MockLeadsRepository repo;
  late MockNetworkInfo networkInfo;
  late StreamController<bool> connection;
  late StreamController<Either<Failure, Unit>> changes;

  final List<LeadEntity> page1 = testLeads(20);
  final List<LeadEntity> page2 = testLeads(25);

  LeadsResult found(List<LeadEntity> leads, {bool hasNextPage = false}) =>
      right(LeadsResponseEntity(leads: leads, hasNextPage: hasNextPage));

  void whenSaved(FutureOr<LeadsResult> Function(LeadsRequestEntity) answer) =>
      when(() => repo.getSavedLeads(request: any(named: 'request'))).thenAnswer(
        (Invocation call) async =>
            answer(call.namedArguments[#request] as LeadsRequestEntity),
      );

  void whenFetched(FutureOr<LeadsResult> Function(LeadsRequestEntity) answer) =>
      when(() => repo.fetchLeads(request: any(named: 'request'))).thenAnswer(
        (Invocation call) async =>
            answer(call.namedArguments[#request] as LeadsRequestEntity),
      );

  LeadsBloc buildBloc() => LeadsBloc(
    getSavedLeadsUseCase: GetSavedLeadsUseCase(repository: repo),
    fetchLeadsUseCase: FetchLeadsUseCase(repository: repo),
    watchLeadChangesUseCase: WatchLeadChangesUseCase(repository: repo),
    networkInfo: networkInfo,
  );

  setUpAll(() => registerFallbackValue(const LeadsRequestEntity()));

  setUp(() {
    repo = MockLeadsRepository();
    networkInfo = MockNetworkInfo();
    connection = StreamController<bool>.broadcast();
    changes = StreamController<Either<Failure, Unit>>.broadcast();
    when(() => networkInfo.onStatusChanged)
        .thenAnswer((_) => connection.stream);
    when(repo.watchLeadChanges).thenAnswer((_) => changes.stream);
    whenSaved((_) => found(<LeadEntity>[]));
    whenFetched((_) => found(page1, hasNextPage: true));
  });

  tearDown(() async {
    await connection.close();
    await changes.close();
  });

  blocTest<LeadsBloc, LeadsState>(
    'shows the saved leads, then the ones from the server',
    setUp: () => whenSaved((_) => found(page1.take(3).toList())),
    build: buildBloc,
    act: (LeadsBloc bloc) => bloc.add(const LeadsStarted()),
    expect: () => <Matcher>[
      isA<LeadsState>().having((LeadsState s) => s.isLoading, 'loading', true),
      isA<LeadsState>()
          .having((LeadsState s) => s.leads.length, 'leads', 3)
          .having((LeadsState s) => s.isLoading, 'loading', true),
      isA<LeadsState>()
          .having((LeadsState s) => s.leads, 'leads', page1)
          .having((LeadsState s) => s.hasNextPage, 'has next page', true)
          .having((LeadsState s) => s.isLoading, 'loading', false),
    ],
  );

  blocTest<LeadsBloc, LeadsState>(
    'offline, keeps the saved leads and says so',
    setUp: () {
      whenSaved((_) => found(page1));
      whenFetched((_) => left(NetworkFailure()));
    },
    build: buildBloc,
    act: (LeadsBloc bloc) => bloc.add(const LeadsStarted()),
    verify: (LeadsBloc bloc) {
      expect(bloc.state.leads, page1);
      expect(bloc.state.isOffline, isTrue);
      expect(bloc.state.isLoading, isFalse);
    },
  );

  blocTest<LeadsBloc, LeadsState>(
    'a server error with nothing saved is an error, not offline',
    setUp: () => whenFetched((_) => left(ServerFailure())),
    build: buildBloc,
    act: (LeadsBloc bloc) => bloc.add(const LeadsStarted()),
    verify: (LeadsBloc bloc) {
      expect(bloc.state.leads, isEmpty);
      expect(bloc.state.error, AppErrorMessages.server);
      expect(bloc.state.isOffline, isFalse);
    },
  );

  blocTest<LeadsBloc, LeadsState>(
    'typing quickly asks the server once, for the last search',
    build: buildBloc,
    act: (LeadsBloc bloc) => bloc
      ..add(const LeadsSearchChanged('a'))
      ..add(const LeadsSearchChanged('an'))
      ..add(const LeadsSearchChanged('ana ')),
    wait: LeadsBloc.searchDebounce + const Duration(milliseconds: 100),
    verify: (LeadsBloc bloc) {
      final List<LeadsRequestEntity> sent = verify(
        () => repo.fetchLeads(request: captureAny(named: 'request')),
      ).captured.cast<LeadsRequestEntity>();
      expect(sent.single.search, 'ana');
      expect(bloc.state.search, 'ana');
    },
  );

  LeadsState loaded() => LeadsState(leads: page1, hasNextPage: true);

  blocTest<LeadsBloc, LeadsState>(
    'loads the next page once, however often it is asked for',
    setUp: () => whenFetched((_) => found(page2)),
    build: buildBloc,
    seed: loaded,
    act: (LeadsBloc bloc) => bloc
      ..add(const LeadsNextPageRequested())
      ..add(const LeadsNextPageRequested()),
    verify: (LeadsBloc bloc) {
      expect(bloc.state.leads, page2);
      expect(bloc.state.page, 2);
      expect(bloc.state.isLoadingMore, isFalse);
      verify(() => repo.fetchLeads(request: any(named: 'request'))).called(1);
    },
  );

  blocTest<LeadsBloc, LeadsState>(
    'a failed next page keeps the list and shows the error below it',
    setUp: () {
      whenSaved((_) => found(page1));
      whenFetched((_) => left(ServerFailure()));
    },
    build: buildBloc,
    seed: loaded,
    act: (LeadsBloc bloc) => bloc.add(const LeadsNextPageRequested()),
    verify: (LeadsBloc bloc) {
      expect(bloc.state.leads, page1);
      expect(bloc.state.page, 1);
      expect(bloc.state.loadMoreError, AppErrorMessages.server);
    },
  );

  blocTest<LeadsBloc, LeadsState>(
    'offline, the next page comes from the saved leads',
    setUp: () {
      whenSaved((_) => found(page2));
      whenFetched((_) => left(NetworkFailure()));
    },
    build: buildBloc,
    seed: loaded,
    act: (LeadsBloc bloc) => bloc.add(const LeadsNextPageRequested()),
    verify: (LeadsBloc bloc) {
      expect(bloc.state.leads, page2);
      expect(bloc.state.isOffline, isTrue);
    },
  );

  final List<LeadEntity> searchPage2 = testLeads(30);
  blocTest<LeadsBloc, LeadsState>(
    'a search can load its next page while one of the old list is on its way',
    setUp: () => whenFetched((LeadsRequestEntity request) async {
      if (request.search.isEmpty) {
        await Future<void>.delayed(const Duration(seconds: 1));
        return found(page2);
      }
      return request.page == 1
          ? found(page1, hasNextPage: true)
          : found(searchPage2);
    }),
    build: buildBloc,
    seed: loaded,
    act: (LeadsBloc bloc) async {
      bloc
        ..add(const LeadsNextPageRequested())
        ..add(const LeadsSearchChanged('lead'));
      await Future<void>.delayed(const Duration(milliseconds: 500));
      bloc.add(const LeadsNextPageRequested());
    },
    wait: const Duration(seconds: 1),
    verify: (LeadsBloc bloc) {
      expect(bloc.state.leads, searchPage2);
      expect(bloc.state.isLoadingMore, isFalse);
    },
  );

  blocTest<LeadsBloc, LeadsState>(
    'shows a change made on this phone without asking the server',
    setUp: () => whenSaved((_) => found(page2)),
    build: buildBloc,
    seed: loaded,
    act: (LeadsBloc bloc) => changes.add(right(unit)),
    verify: (LeadsBloc bloc) {
      expect(bloc.state.leads, page2);
      verifyNever(() => repo.fetchLeads(request: any(named: 'request')));
    },
  );

  blocTest<LeadsBloc, LeadsState>(
    'losing the network shows offline, and getting it back refreshes',
    setUp: () => whenSaved((_) => found(page1)),
    build: buildBloc,
    act: (LeadsBloc bloc) async {
      connection.add(false);
      await pumpEventQueue();
      expect(bloc.state.isOffline, isTrue);
      connection.add(true);
    },
    verify: (LeadsBloc bloc) {
      expect(bloc.state.isOffline, isFalse);
      verify(() => repo.fetchLeads(request: any(named: 'request'))).called(1);
    },
  );
}
