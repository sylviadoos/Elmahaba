import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mockito/mockito.dart';

import 'package:al_mahhaba_school/config/di/injectable_config.dart';
import 'package:al_mahhaba_school/config/routes/app_routes.dart';
import 'package:al_mahhaba_school/core/base/result.dart';
import 'package:al_mahhaba_school/core/error/app_exception.dart';
import 'package:al_mahhaba_school/features/excuses/domain/entities/excusable_absence_entity.dart';
import 'package:al_mahhaba_school/features/excuses/domain/entities/excusable_absences_entity.dart';
import 'package:al_mahhaba_school/features/excuses/domain/entities/excuse_details_entity.dart';
import 'package:al_mahhaba_school/features/excuses/domain/entities/excuse_ineligible_reason.dart';
import 'package:al_mahhaba_school/features/excuses/domain/entities/excuse_rules_entity.dart';
import 'package:al_mahhaba_school/features/excuses/domain/entities/excuse_status.dart';
import 'package:al_mahhaba_school/features/excuses/domain/entities/excuse_summary_entity.dart';
import 'package:al_mahhaba_school/features/excuses/domain/entities/excuse_type_entity.dart';
import 'package:al_mahhaba_school/features/excuses/presentation/pages/absence_excuse_page.dart';
import 'package:al_mahhaba_school/features/excuses/presentation/pages/excuse_details_page.dart';
import 'package:al_mahhaba_school/features/excuses/presentation/pages/new_excuse_page.dart';
import 'package:al_mahhaba_school/features/excuses/presentation/view_model/excusable_absences_view_model.dart';
import 'package:al_mahhaba_school/features/excuses/presentation/view_model/excuse_details_view_model.dart';
import 'package:al_mahhaba_school/features/excuses/presentation/view_model/new_excuse_view_model.dart';

import '../../../../helpers/result_dummy.dart';
import '../../../../helpers/test_app.dart';
import '../../excuses_fixtures.dart';
import '../../excuses_mocks.mocks.dart';

/// The absence the chat names.
const _attendanceId = 5521;

/// Its day, as the school has it: [canSubmit], with [excuse] sent.
ExcusableAbsencesEntity _absences({
  bool canSubmit = true,
  ExcuseSummaryEntity? excuse,
}) => ExcusableAbsencesEntity(
  rules: ExcuseRulesEntity.defaults,
  absences: [
    ExcusableAbsenceEntity(
      attendanceId: 4100,
      date: DateTime(2026, 11, 2),
      canSubmit: true,
    ),
    ExcusableAbsenceEntity(
      attendanceId: _attendanceId,
      date: DateTime(2026, 11, 30),
      canSubmit: canSubmit,
      ineligibleReason: canSubmit ? null : ExcuseIneligibleReason.windowClosed,
      excuse: excuse,
    ),
  ],
);

const _sent = ExcuseDetailsEntity(
  id: 37,
  attendanceId: _attendanceId,
  status: ExcuseStatus.submitted,
  submittedByYou: true,
  canAddDocuments: false,
  maxDocuments: 5,
);

void main() {
  late MockGetExcusableAbsencesUseCase getAbsences;
  late MockGetExcuseDetailsUseCase getDetails;

  setUpAll(() {
    provideResultDummy<ExcusableAbsencesEntity>();
    provideResultDummy<List<ExcuseTypeEntity>>();
    provideResultDummy<ExcuseDetailsEntity>();
  });

  setUp(() {
    getAbsences = MockGetExcusableAbsencesUseCase();
    getDetails = MockGetExcuseDetailsUseCase();
    final getTypes = MockGetExcuseTypesUseCase();
    when(getTypes()).thenAnswer((_) async => const Success(data: [illness]));
    when(
      getDetails(any, any),
    ).thenAnswer((_) async => const Success(data: _sent));
    getIt
      ..registerFactory(() => ExcusableAbsencesViewModel(getAbsences))
      ..registerFactory(
        () => NewExcuseViewModel(getTypes, MockSubmitExcuseUseCase()),
      )
      ..registerFactory(
        () => ExcuseDetailsViewModel(
          getDetails,
          MockAddExcuseDocumentsUseCase(),
          MockDownloadExcuseDocumentUseCase(),
          MockPreviewExcuseDocumentUseCase(),
        ),
      );
  });
  tearDown(getIt.reset);

  /// The page for the absence of child 1208, opened from the chat.
  Future<void> pump(WidgetTester tester) async {
    tester.usePhoneScreen();
    final router = GoRouter(
      initialLocation: AppRoutes.absenceExcuseOf(1208, _attendanceId),
      routes: [
        GoRoute(
          path: AppRoutes.absenceExcuse,
          builder: (_, state) => AbsenceExcusePage(
            childId: int.parse(state.pathParameters['childId']!),
            attendanceId: int.parse(state.pathParameters['id']!),
          ),
        ),
        GoRoute(
          path: AppRoutes.attendance,
          builder: (_, _) => const Text('Attendance'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(TestApp(router: router));
    await tester.pumpAndSettle();
  }

  testWidgets('the school still takes one: the form, for that day', (
    tester,
  ) async {
    when(getAbsences(1208)).thenAnswer((_) async => Success(data: _absences()));

    await pump(tester);

    final form = tester.widget<NewExcusePage>(find.byType(NewExcusePage));
    expect(form.args.childId, 1208);
    expect(form.args.absence.attendanceId, _attendanceId);
    expect(form.args.rules, ExcuseRulesEntity.defaults);
  });

  testWidgets('one already sent for it: that excuse', (tester) async {
    when(getAbsences(1208)).thenAnswer(
      (_) async => Success(
        data: _absences(
          canSubmit: false,
          excuse: const ExcuseSummaryEntity(
            id: 37,
            status: ExcuseStatus.submitted,
          ),
        ),
      ),
    );

    await pump(tester);

    expect(find.byType(NewExcusePage), findsNothing);
    final page = tester.widget<ExcuseDetailsPage>(
      find.byType(ExcuseDetailsPage),
    );
    expect(page.childId, 1208);
    expect(page.excuseId, 37);
    verify(getDetails(1208, 37)).called(1);
  });

  testWidgets('too late, or not an absence it knows: Attendance', (
    tester,
  ) async {
    for (final absences in [
      _absences(canSubmit: false),
      const ExcusableAbsencesEntity(
        rules: ExcuseRulesEntity.defaults,
        absences: [],
      ),
    ]) {
      when(getAbsences(1208)).thenAnswer((_) async => Success(data: absences));

      await pump(tester);

      expect(find.text('Attendance'), findsOneWidget);
    }
  });

  testWidgets('not loaded: why, and again', (tester) async {
    when(
      getAbsences(1208),
    ).thenAnswer((_) async => const Failure(exception: NetworkException()));

    await pump(tester);

    expect(find.byType(NewExcusePage), findsNothing);
    when(getAbsences(1208)).thenAnswer((_) async => Success(data: _absences()));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.byType(NewExcusePage), findsOneWidget);
  });
}
