import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import 'package:al_mahhaba_school/config/di/injectable_config.dart';
import 'package:al_mahhaba_school/config/routes/app_routes.dart';
import 'package:al_mahhaba_school/core/base/result.dart';
import 'package:al_mahhaba_school/core/error/app_exception.dart';
import 'package:al_mahhaba_school/features/auth/domain/auth_error_codes.dart';
import 'package:al_mahhaba_school/features/auth/presentation/pages/forgot_password_page.dart';

import '../../../../helpers/form_helpers.dart';
import '../../auth_fixtures.dart';
import 'auth_page_harness.dart';

void main() {
  late AuthPageHarness harness;

  setUp(() => (harness = AuthPageHarness()).register());
  tearDown(getIt.reset);

  Future<void> sendCode(WidgetTester tester) async {
    await harness.pump(
      tester,
      AppRoutes.forgotPassword,
      const ForgotPasswordPage(),
    );
    await tester.enterText(textFieldLabeled(l10n.mobileNumber), phone);
    await tester.pump();
    await tester.tapShown(buttonLabeled(l10n.sendCode));
    await tester.settle();
  }

  void whenChecked({required bool otpRequired}) => when(
    harness.checkResetPhone(phone),
  ).thenAnswer((_) async => Success(data: otpRequired));

  testWidgets('Send code waits for a whole Egyptian mobile', (tester) async {
    await harness.pump(
      tester,
      AppRoutes.forgotPassword,
      const ForgotPasswordPage(),
    );
    expect(tester.isEnabled(l10n.sendCode), isFalse);

    await tester.enterText(textFieldLabeled(l10n.mobileNumber), '0101234567');
    await tester.pump();
    expect(tester.isEnabled(l10n.sendCode), isFalse);

    await tester.enterText(textFieldLabeled(l10n.mobileNumber), phone);
    await tester.pump();
    expect(tester.isEnabled(l10n.sendCode), isTrue);
  });

  testWidgets('a number that gets a code: the code page for it', (
    tester,
  ) async {
    whenChecked(otpRequired: true);
    await sendCode(tester);

    verify(harness.checkResetPhone(phone)).called(1);
    expect(find.text(AppRoutes.resetCode), findsOneWidget);
    expect(harness.extras[AppRoutes.resetCode], phone);
  });

  testWidgets('a number that gets no code (011…): the new password, with '
      'no proof — the national ID is asked there', (tester) async {
    whenChecked(otpRequired: false);
    await sendCode(tester);

    expect(find.text(AppRoutes.newPassword), findsOneWidget);
    expect(harness.extras[AppRoutes.newPassword], (phone, null));
  });

  testWidgets('no account with the number: why, then Register', (tester) async {
    when(harness.checkResetPhone(phone)).thenAnswer(
      (_) async => const Failure(
        exception: ServerException(
          code: AuthErrorCodes.accountNotFound,
          message: 'No account uses this number.',
        ),
      ),
    );
    await sendCode(tester);

    expect(find.text('No account uses this number.'), findsOneWidget);
    expect(find.text(AppRoutes.register), findsOneWidget);
  });

  testWidgets('the school changed the number: its message as sent, stays', (
    tester,
  ) async {
    const message = 'This number is no longer on your account.';
    when(harness.checkResetPhone(phone)).thenAnswer(
      (_) async => const Failure(
        exception: ServerException(
          statusCode: 404,
          code: AuthErrorCodes.phoneNoLongerRegistered,
          message: message,
        ),
      ),
    );
    await sendCode(tester);

    expect(find.text(message), findsOneWidget);
    expect(find.byType(ForgotPasswordPage), findsOneWidget);
    expect(find.text(AppRoutes.resetCode), findsNothing);
  });

  testWidgets('any other error: why, and the page stays', (tester) async {
    when(
      harness.checkResetPhone(phone),
    ).thenAnswer((_) async => const Failure(exception: NetworkException()));
    await sendCode(tester);

    expect(find.text(l10n.noInternet), findsOneWidget);
    expect(find.text(AppRoutes.resetCode), findsNothing);
    expect(find.text(AppRoutes.newPassword), findsNothing);
  });

  testWidgets('Log in goes back to Log in', (tester) async {
    await harness.pump(
      tester,
      AppRoutes.forgotPassword,
      const ForgotPasswordPage(),
    );
    await tester.tapShown(buttonLabeled(l10n.login));
    await tester.settle();

    expect(find.text(AppRoutes.login), findsOneWidget);
  });
}
