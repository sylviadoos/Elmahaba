import 'dart:async';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:al_mahhaba_school/config/di/injectable_config.dart';
import 'package:al_mahhaba_school/config/routes/app_routes.dart';
import 'package:al_mahhaba_school/config/theme/app_colors.dart';
import 'package:al_mahhaba_school/core/base/base_state.dart';
import 'package:al_mahhaba_school/core/constants/app_assets.dart';
import 'package:al_mahhaba_school/core/error/app_exception.dart';
import 'package:al_mahhaba_school/core/extensions/context_extensions.dart';
import 'package:al_mahhaba_school/core/widgets/app_back_button.dart';
import 'package:al_mahhaba_school/core/widgets/app_button.dart';
import 'package:al_mahhaba_school/core/widgets/app_text_field.dart';
import 'package:al_mahhaba_school/core/widgets/red_header.dart';
import 'package:al_mahhaba_school/core/widgets/red_header_title.dart';
import 'package:al_mahhaba_school/core/widgets/scrollable_fill.dart';
import 'package:al_mahhaba_school/features/auth/domain/auth_error_codes.dart';
import 'package:al_mahhaba_school/features/auth/domain/entities/national_id_reset_request_entity.dart';
import 'package:al_mahhaba_school/features/auth/domain/entities/phone_proof_entity.dart';
import 'package:al_mahhaba_school/features/auth/domain/entities/reset_password_request_entity.dart';
import 'package:al_mahhaba_school/features/auth/presentation/extensions/auth_field_errors.dart';
import 'package:al_mahhaba_school/features/auth/presentation/extensions/login_locked.dart';
import 'package:al_mahhaba_school/features/auth/presentation/view_model/auth_event.dart';
import 'package:al_mahhaba_school/features/auth/presentation/view_model/auth_state.dart';
import 'package:al_mahhaba_school/features/auth/presentation/view_model/auth_view_model.dart';
import 'package:al_mahhaba_school/features/auth/presentation/widgets/login_locked_notice.dart';
import 'package:al_mahhaba_school/features/auth/presentation/widgets/parent_national_id_field.dart';
import 'package:al_mahhaba_school/features/auth/presentation/widgets/password_changed_card.dart';
import 'package:al_mahhaba_school/features/auth/presentation/widgets/password_rules.dart';

/// Forgot password, step 3: the new password, typed twice and checked
/// against the rules as it's typed; then "Password changed".
///
/// Without a [proof] (a number the school's SMS doesn't reach, so no code
/// was sent), the parent's national ID is typed first: it proves the
/// account is theirs instead.
class NewPasswordPage extends StatelessWidget {
  const NewPasswordPage({super.key, required this.phone, this.proof});

  /// The number verified on the code page, or typed on Forgot password.
  final String phone;

  /// That the parent owns [phone], sent with the new password; null when
  /// no code was sent.
  final PhoneProofEntity? proof;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthViewModel>(),
      child: _NewPasswordView(phone: phone, proof: proof),
    );
  }
}

class _NewPasswordView extends StatefulWidget {
  const _NewPasswordView({required this.phone, required this.proof});

  final String phone;
  final PhoneProofEntity? proof;

  @override
  State<_NewPasswordView> createState() => _NewPasswordViewState();
}

class _NewPasswordViewState extends State<_NewPasswordView> {
  final TextEditingController _nationalId = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirmation = TextEditingController();

  /// The server's field errors (`national_id`, `password`,
  /// `password_confirmation`), shown until the fields are edited.
  Map<String, String> _serverErrors = const {};

  /// The school has no national ID for this parent: only it can help.
  bool _notOnFile = false;

  /// Too many wrong national IDs: locked until then.
  DateTime? _lockedUntil;

  /// Ticks every second while [_lockedUntil] runs.
  Timer? _ticker;

  bool get _byNationalId => widget.proof == null;

  @override
  void dispose() {
    _ticker?.cancel();
    _nationalId.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Duration get _lockLeft {
    final until = _lockedUntil;
    if (until == null) return Duration.zero;
    final left = until.difference(clock.now());
    return left.isNegative ? Duration.zero : left;
  }

  /// Counts the lock down, from when it ends.
  void _lockFor(Duration duration) {
    final until = clock.now().add(duration);
    _ticker?.cancel();
    setState(() => _lockedUntil = until);
    _ticker = Timer.periodic(const Duration(seconds: 1), (ticker) {
      if (!clock.now().isBefore(until)) ticker.cancel();
      if (mounted) setState(() {});
    });
  }

  void _save() {
    FocusScope.of(context).unfocus();
    final proof = widget.proof;
    context.read<AuthViewModel>().doAction(
      proof == null
          ? ResetPasswordWithoutOtpEvent(
              NationalIdResetRequestEntity(
                phone: widget.phone,
                nationalId: _nationalId.text,
                password: _password.text,
                passwordConfirmation: _confirmation.text,
              ),
            )
          : ResetPasswordEvent(
              ResetPasswordRequestEntity(
                phone: widget.phone,
                proof: proof,
                password: _password.text,
                passwordConfirmation: _confirmation.text,
              ),
            ),
    );
  }

  void _onError(BuildContext context, AppException exception) {
    final l10n = context.l10n;
    final fieldErrors = exception.authFieldErrors;
    if (fieldErrors.isNotEmpty) {
      setState(() => _serverErrors = fieldErrors);
      context.showSnackBar(l10n.checkHighlightedFields, isError: true);
      return;
    }

    switch (exception) {
      // Not the national ID the school has: under it, to type again.
      case ServerException(
        code: AuthErrorCodes.nationalIdIncorrect,
        :final message?,
      ):
        setState(() => _serverErrors = {'national_id': message});
        return;
      // Too many wrong ones: the time left counts down over Save.
      case ServerException(code: AuthErrorCodes.loginLocked)
          when exception.loginLockedFor != null:
        _lockFor(exception.loginLockedFor!);
        return;
      default:
    }

    // The server's message says what to do; the app takes the parent there.
    context.showSnackBar(exception.localizedMessage(context), isError: true);
    switch (exception) {
      // The proof of the number is too old or wrong: start again for a
      // new code.
      case ServerException(
        code: AuthErrorCodes.resetVerificationExpired ||
            AuthErrorCodes.firebaseTokenInvalid ||
            AuthErrorCodes.firebasePhoneMismatch ||
            AuthErrorCodes.otpExpired ||
            AuthErrorCodes.otpLocked,
      ):
        context.go(AppRoutes.forgotPassword);
      // The school's code, checked only now, was mistyped: back to type it
      // again.
      case ServerException(code: AuthErrorCodes.otpIncorrect)
          when context.canPop():
        context.pop();
      case ServerException(code: AuthErrorCodes.accountNotFound):
        context.go(AppRoutes.register);
      case ServerException(code: AuthErrorCodes.nationalIdNotOnFile):
        setState(() => _notOnFile = true);
      default:
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final password = _password.text;
    final confirmation = _confirmation.text;
    final mismatch = confirmation.isNotEmpty && confirmation != password;
    final lockLeft = _lockLeft;
    final isLocked = lockLeft > Duration.zero;
    final canSave =
        PasswordRule.allMet(password, confirmation) &&
        (!_byNationalId ||
            _nationalId.text.length == ParentNationalIdField.length) &&
        !isLocked;

    AppTextField passwordField({
      required TextEditingController controller,
      required String label,
      required String hint,
      required TextInputAction action,
      String? errorText,
    }) => AppTextField(
      label: label,
      hint: hint,
      controller: controller,
      prefixIcon: AppIcons.lock,
      isPassword: true,
      errorText: errorText,
      textInputAction: action,
      autofillHints: const [AutofillHints.newPassword],
      // The rules follow what's typed; the server's errors go.
      onChanged: (_) => setState(() => _serverErrors = const {}),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.mahabbahRed,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RedHeader(
              horizontalPadding: 24,
              bottomPadding: 50,
              watermarkTop: 74,
              watermarkSize: const Size(250, 178),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 18.h,
                children: [
                  const AppBackButton(fallbackRoute: AppRoutes.forgotPassword),
                  RedHeaderTitle(
                    title: l10n.setNewPassword,
                    subtitle: _byNationalId
                        ? l10n.nationalIdResetSubtitle
                        : l10n.setNewPasswordSubtitle,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ColoredBox(
                color: AppColors.white,
                child: ScrollableFill(
                  padding: EdgeInsets.fromLTRB(
                    24.w,
                    30.h,
                    24.w,
                    math.max(36.h, bottomInset + 16),
                  ),
                  child: BlocConsumer<AuthViewModel, AuthState>(
                    listenWhen: (_, state) => state.state == StateType.error,
                    listener: (context, state) =>
                        _onError(context, state.exception!),
                    builder: (context, state) {
                      if (state.data is PasswordReset) {
                        return Align(
                          alignment: Alignment.topCenter,
                          child: PasswordChangedCard(
                            title: l10n.passwordChanged,
                            message: l10n.logInWithNewPassword,
                            actionLabel: l10n.backToLogin,
                            onAction: () => context.go(AppRoutes.login),
                          ),
                        );
                      }

                      return AutofillGroup(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 18.h,
                          children: [
                            if (_byNationalId)
                              ParentNationalIdField(
                                controller: _nationalId,
                                errorText: _serverErrors['national_id'],
                                onChanged: (_) => setState(() {
                                  _serverErrors = const {};
                                  _notOnFile = false;
                                }),
                              ),
                            passwordField(
                              controller: _password,
                              label: l10n.newPassword,
                              hint: l10n.enterNewPassword,
                              action: TextInputAction.next,
                              errorText: _serverErrors['password'],
                            ),
                            passwordField(
                              controller: _confirmation,
                              label: l10n.confirmNewPassword,
                              hint: l10n.typeItAgain,
                              action: TextInputAction.done,
                              errorText: mismatch
                                  ? l10n.passwordsDoNotMatch
                                  : _serverErrors['password_confirmation'],
                            ),
                            PasswordRules(
                              password: password,
                              confirmation: confirmation,
                            ),
                            if (isLocked) LoginLockedNotice(left: lockLeft),
                            AppButton(
                              label: l10n.saveNewPassword,
                              isLoading: state.state == StateType.loading,
                              onPressed: canSave ? _save : null,
                            ),
                            // Only the school can add the national ID.
                            if (_notOnFile)
                              TextButton(
                                onPressed: () =>
                                    context.push(AppRoutes.contact),
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.actionRed,
                                  minimumSize: Size.fromHeight(44.h),
                                ),
                                child: Text(l10n.contactTheSchool),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
