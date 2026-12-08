import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import 'package:al_mahhaba_school/config/di/injectable_config.dart';
import 'package:al_mahhaba_school/config/routes/app_routes.dart';
import 'package:al_mahhaba_school/core/base/result.dart';
import 'package:al_mahhaba_school/core/error/app_exception.dart';
import 'package:al_mahhaba_school/features/auth/domain/auth_error_codes.dart';
import 'package:al_mahhaba_school/features/auth/presentation/pages/new_password_page.dart';
import 'package:al_mahhaba_school/features/auth/domain/entities/national_id_reset_request_entity.dart';
import 'package:al_mahhaba_school/features/auth/domain/entities/phone_proof_entity.dart';
import 'package:al_mahhaba_school/features/auth/presentation/widgets/login_locked_notice.dart';

import '../../../../helpers/form_helpers.dart';
import '../../auth_fixtures.dart';
import 'auth_page_harness.dart';

void main() {
  late AuthPageHarness harness;

  setUp(() => (harness = AuthPageHarness()).register());
  tearDown(getIt.reset);

  const page = NewPasswordPage(
    phone: phone,
    proof: FirebaseProof(firebaseIdToken),
  );

  Future<void> type(
    WidgetTester tester, {
    String pass = password,
    String confirmation = password,
  }) async {
    await tester.enterText(textFieldLabeled(l10n.newPassword), pass);
    await tester.enterText(
      textFieldLabeled(l10n.confirmNewPassword),
      confirmation,
    );
    await tester.pump();
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tapShown(buttonLabeled(l10n.saveNewPassword));
    await tester.settle();
  }

  void whenResetFails(ServerException exception) => when(
    harness.resetPassword(any),
  ).thenAnswer((_) async => Failure(exception: exception));

  group('Save waits for the rules', () {
    testWidgets('too short', (tester) async {
      await harness.pump(tester, AppRoutes.newPassword, page);
      await type(tester, pass: 'abc1', confirmation: 'abc1');

      expect(tester.isEnabled(l10n.saveNewPassword), isFalse);
    });

    testWidgets('no number', (tester) async {
      await harness.pump(tester, AppRoutes.newPassword, page);
      await type(tester, pass: 'abcdefgh', confirmation: 'abcdefgh');

      expect(tester.isEnabled(l10n.saveNewPassword), isFalse);
    });

    testWidgets("not the same twice: says so", (tester) async {
      await harness.pump(tester, AppRoutes.newPassword, page);
      await type(tester, confirmation: 'secret124');

      expect(find.text(l10n.passwordsDoNotMatch), findsOneWidget);
      expect(tester.isEnabled(l10n.saveNewPassword), isFalse);
    });

    testWidgets('all met', (tester) async {
      await harness.pump(tester, AppRoutes.newPassword, page);
      await type(tester);

      expect(tester.isEnabled(l10n.saveNewPassword), isTrue);
    });
  });

  testWidgets('saved: Password changed, then back to Log in', (tester) async {
    when(
      harness.resetPassword(any),
    ).thenAnswer((_) async => const Success(data: null));
    await harness.pump(tester, AppRoutes.newPassword, page);
    await type(tester);
    await save(tester);

    verify(harness.resetPassword(resetRequest)).called(1);
    expect(find.text(l10n.passwordChanged), findsOneWidget);

    await tester.tapShown(buttonLabeled(l10n.backToLogin));
    await tester.settle();
    expect(find.text(AppRoutes.login), findsOneWidget);
  });

  testWidgets('the proof is too old: back to Forgot password', (tester) async {
    whenResetFails(
      const ServerException(
        code: AuthErrorCodes.resetVerificationExpired,
        message: 'Too long since the code. Ask for a new one.',
      ),
    );
    await harness.pump(tester, AppRoutes.newPassword, page);
    await type(tester);
    await save(tester);

    expect(
      find.text('Too long since the code. Ask for a new one.'),
      findsOneWidget,
    );
    expect(find.text(AppRoutes.forgotPassword), findsOneWidget);
  });

  testWidgets('no account for the number: opens Register', (tester) async {
    whenResetFails(const ServerException(code: AuthErrorCodes.accountNotFound));
    await harness.pump(tester, AppRoutes.newPassword, page);
    await type(tester);
    await save(tester);

    expect(find.text(AppRoutes.register), findsOneWidget);
  });

  testWidgets("the server's field errors show under the fields", (
    tester,
  ) async {
    whenResetFails(
      const ServerException(
        statusCode: 422,
        code: 'validation_failed',
        fieldErrors: {'password': 'The password is too common.'},
      ),
    );
    await harness.pump(tester, AppRoutes.newPassword, page);
    await type(tester);
    await save(tester);

    expect(find.text('The password is too common.'), findsOneWidget);
    expect(find.text(l10n.checkHighlightedFields), findsOneWidget);
    expect(find.byType(NewPasswordPage), findsOneWidget);
  });

  group('no code sent (011…): the parent\'s national ID instead', () {
    const byNationalId = NewPasswordPage(phone: phone);
    const nationalId = '28501011234567';
    const request = NationalIdResetRequestEntity(
      phone: phone,
      nationalId: nationalId,
      password: password,
      passwordConfirmation: password,
    );

    Future<void> fill(WidgetTester tester, {String id = nationalId}) async {
      await harness.pump(tester, AppRoutes.newPassword, byNationalId);
      await tester.enterText(textFieldLabeled(l10n.parentNationalId), id);
      await type(tester);
    }

    void whenFails(ServerException exception) => when(
      harness.resetPasswordWithoutOtp(any),
    ).thenAnswer((_) async => Failure(exception: exception));

    testWidgets('asked for, over the password', (tester) async {
      await harness.pump(tester, AppRoutes.newPassword, byNationalId);

      expect(textFieldLabeled(l10n.parentNationalId), findsOneWidget);
      expect(find.text(l10n.nationalIdResetSubtitle), findsOneWidget);
    });

    testWidgets('with a code: not asked for', (tester) async {
      await harness.pump(tester, AppRoutes.newPassword, page);

      expect(textFieldLabeled(l10n.parentNationalId), findsNothing);
    });

    testWidgets('Save waits for its 14 digits', (tester) async {
      await fill(tester, id: '2850101123456');
      expect(tester.isEnabled(l10n.saveNewPassword), isFalse);

      await tester.enterText(
        textFieldLabeled(l10n.parentNationalId),
        nationalId,
      );
      await tester.pump();
      expect(tester.isEnabled(l10n.saveNewPassword), isTrue);
    });

    testWidgets('saved: sent with it, then Password changed', (tester) async {
      when(
        harness.resetPasswordWithoutOtp(any),
      ).thenAnswer((_) async => const Success(data: null));
      await fill(tester);
      await save(tester);

      verify(harness.resetPasswordWithoutOtp(request)).called(1);
      verifyNever(harness.resetPassword(any));
      expect(find.text(l10n.passwordChanged), findsOneWidget);
    });

    testWidgets('the wrong one: why, under it, until it\'s edited', (
      tester,
    ) async {
      whenFails(
        const ServerException(
          statusCode: 422,
          code: AuthErrorCodes.nationalIdIncorrect,
          message: 'The national ID is incorrect.',
        ),
      );
      await fill(tester);
      await save(tester);

      expect(find.text('The national ID is incorrect.'), findsOneWidget);
      expect(find.byType(NewPasswordPage), findsOneWidget);

      await tester.enterText(
        textFieldLabeled(l10n.parentNationalId),
        '2850101123456',
      );
      await tester.pump();
      expect(find.text('The national ID is incorrect.'), findsNothing);
    });

    testWidgets('the school has none: why, and Contact the school', (
      tester,
    ) async {
      whenFails(
        const ServerException(
          statusCode: 422,
          code: AuthErrorCodes.nationalIdNotOnFile,
          message: 'The school has no national ID for you.',
        ),
      );
      await fill(tester);
      await save(tester);

      expect(
        find.text('The school has no national ID for you.'),
        findsOneWidget,
      );
      // The message goes, uncovering it.
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      await tester.tapShown(buttonLabeled(l10n.contactTheSchool));
      await tester.settle();
      expect(find.text(AppRoutes.contact), findsOneWidget);
    });

    testWidgets('locked after 5 wrong: the time left, and no Save', (
      tester,
    ) async {
      whenFails(
        const ServerException(
          statusCode: 429,
          code: AuthErrorCodes.loginLocked,
          body: {'retry_after': 1800},
        ),
      );
      await fill(tester);
      await save(tester);

      expect(find.byType(LoginLockedNotice), findsOneWidget);
      expect(tester.isEnabled(l10n.saveNewPassword), isFalse);

      // Over once the time is.
      await tester.pump(const Duration(minutes: 30, seconds: 1));
      expect(find.byType(LoginLockedNotice), findsNothing);
      expect(tester.isEnabled(l10n.saveNewPassword), isTrue);
    });

    testWidgets('no account for the number: opens Register', (tester) async {
      whenFails(const ServerException(code: AuthErrorCodes.accountNotFound));
      await fill(tester);
      await save(tester);

      expect(find.text(AppRoutes.register), findsOneWidget);
    });

    testWidgets("the server's field errors, the national ID's too", (
      tester,
    ) async {
      whenFails(
        const ServerException(
          statusCode: 422,
          code: 'validation_failed',
          fieldErrors: {'national_id': 'Must be 14 digits.'},
        ),
      );
      await fill(tester);
      await save(tester);

      expect(find.text('Must be 14 digits.'), findsOneWidget);
    });
  });
}
