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
  late MockLeadsRepository repo;
  late bool isSaved;

  setUpAll(() => registerFallbackValue(testRequest()));

  setUp(() {
    repo = MockLeadsRepository();
    isSaved = false;
    when(() => repo.saveLead(request: any(named: 'request')))
        .thenAnswer((_) async => right(testLead(1)));
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    SessionUserEntity user = testRep,
    String? leadId,
  }) async {
    await tester.pumpWidget(
      BlocProvider<LeadFormCubit>(
        create: (BuildContext context) => LeadFormCubit(
          getLeadUseCase: GetLeadUseCase(repository: repo),
          saveLeadUseCase: SaveLeadUseCase(repository: repo),
          sessionUserProvider: FakeSessionUserProvider(user),
        )..load(leadId: leadId).ignore(),
        child: MaterialApp(
          theme: AppTheme.dark,
          home: LeadFormPage(
            isNew: leadId == null,
            onSaved: () => isSaved = true,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  Finder field(int index) => find.byType(TextFormField).at(index);

  Future<void> submit(WidgetTester tester) async {
    await tester.ensureVisible(find.text(AppStrings.save));
    await tester.tap(find.text(AppStrings.save));
    await tester.pump();
    await tester.pump();
  }

  testWidgets('an empty form shows every error and saves nothing', (
    WidgetTester tester,
  ) async {
    await pumpPage(tester);
    await submit(tester);

    expect(find.text('Enter a name.'), findsOneWidget);
    expect(find.text('Enter a company.'), findsOneWidget);
    expect(find.text('Enter a mobile number.'), findsOneWidget);
    verifyNever(() => repo.saveLead(request: any(named: 'request')));
  });

  testWidgets('a phone number that is not an Indian mobile is refused', (
    WidgetTester tester,
  ) async {
    await pumpPage(tester);
    await tester.enterText(field(0), 'Ananya Rao');
    await tester.enterText(field(1), 'Rao Provision Stores');
    await tester.enterText(field(2), '12345 67890');
    await submit(tester);

    expect(
      find.text('Enter a valid 10-digit Indian mobile number.'),
      findsOneWidget,
    );
    verifyNever(() => repo.saveLead(request: any(named: 'request')));
  });

  testWidgets('a valid form is saved with the chosen status', (
    WidgetTester tester,
  ) async {
    await pumpPage(tester);
    await tester.enterText(field(0), 'Ananya Rao');
    await tester.enterText(field(1), 'Rao Provision Stores');
    await tester.enterText(field(2), '98765 43210');
    await tester.tap(find.text(AppStrings.statusContacted));
    await submit(tester);

    final LeadRequestEntity sent =
        verify(() => repo.saveLead(request: captureAny(named: 'request')))
                .captured
                .single
            as LeadRequestEntity;
    expect(sent.id, isNull);
    expect(sent.name, 'Ananya Rao');
    expect(sent.status, LeadStatus.contacted);
    expect(isSaved, isTrue);
  });

  testWidgets('only a manager is offered Won and Lost', (
    WidgetTester tester,
  ) async {
    await pumpPage(tester);
    expect(find.text(AppStrings.statusWon), findsNothing);
    expect(find.text(AppStrings.statusLost), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await pumpPage(tester, user: testManager);
    expect(find.text(AppStrings.statusWon), findsOneWidget);
    expect(find.text(AppStrings.statusLost), findsOneWidget);
  });

  testWidgets('editing starts with the saved values', (
    WidgetTester tester,
  ) async {
    when(() => repo.getLead(id: 'lead-1'))
        .thenAnswer((_) async => right(testLead(1)));
    await pumpPage(tester, leadId: 'lead-1');
    expect(find.text('Lead 1'), findsOneWidget);
    await submit(tester);

    final LeadRequestEntity sent =
        verify(() => repo.saveLead(request: captureAny(named: 'request')))
                .captured
                .single
            as LeadRequestEntity;
    expect(sent.id, 'lead-1');
  });
}
