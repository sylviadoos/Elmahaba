import 'dart:math' as math;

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
import 'package:al_mahhaba_school/core/utils/app_regex.dart';
import 'package:al_mahhaba_school/core/widgets/app_back_button.dart';
import 'package:al_mahhaba_school/core/widgets/app_button.dart';
import 'package:al_mahhaba_school/core/widgets/app_text_field.dart';
import 'package:al_mahhaba_school/core/widgets/country_code_prefix.dart';
import 'package:al_mahhaba_school/core/widgets/icon_box.dart';
import 'package:al_mahhaba_school/core/widgets/red_header.dart';
import 'package:al_mahhaba_school/core/widgets/red_header_title.dart';
import 'package:al_mahhaba_school/core/widgets/scrollable_fill.dart';
import 'package:al_mahhaba_school/features/auth/domain/auth_error_codes.dart';
import 'package:al_mahhaba_school/features/auth/domain/entities/phone_proof_entity.dart';
import 'package:al_mahhaba_school/features/auth/presentation/extensions/auth_field_errors.dart';
import 'package:al_mahhaba_school/features/auth/presentation/view_model/auth_event.dart';
import 'package:al_mahhaba_school/features/auth/presentation/view_model/auth_state.dart';
import 'package:al_mahhaba_school/features/auth/presentation/view_model/auth_view_model.dart';
import 'package:al_mahhaba_school/features/auth/presentation/widgets/prompt_link.dart';

/// Forgot password, step 1: the account's mobile. The school says whether
/// it gets a reset code (the code page next), or — a number its SMS
/// doesn't reach (011…) — the parent's national ID is asked instead (the
/// new password page, with it).
class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthViewModel>(),
      child: const _ForgotPasswordView(),
    );
  }
}

class _ForgotPasswordView extends StatefulWidget {
  const _ForgotPasswordView();

  @override
  State<_ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<_ForgotPasswordView> {
  final TextEditingController _phone = TextEditingController();

  /// The server's error for the number, shown until it's edited.
  String? _phoneError;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  void _backToLogin() =>
      context.canPop() ? context.pop() : context.go(AppRoutes.login);

  void _next() {
    FocusScope.of(context).unfocus();
    context.read<AuthViewModel>().doAction(CheckResetPhoneEvent(_phone.text));
  }

  void _onState(BuildContext context, AuthState state) {
    if (state.data case ResetPhoneChecked(:final phone, :final otpRequired)) {
      if (otpRequired) {
        // The code page sends it as it opens.
        context.push(AppRoutes.resetCode, extra: phone);
      } else {
        // No code: the national ID proves the number instead.
        context.push(
          AppRoutes.newPassword,
          extra: (phone, null) as (String, PhoneProofEntity?),
        );
      }
      return;
    }

    final exception = state.exception;
    if (exception == null) return;
    final phoneError = exception.authFieldErrors['phone_number'];
    if (phoneError != null) {
      setState(() => _phoneError = phoneError);
      return;
    }
    context.showSnackBar(exception.localizedMessage(context), isError: true);
    // No account with this number: signing up is what it needs.
    if (exception case ServerException(code: AuthErrorCodes.accountNotFound)) {
      context.go(AppRoutes.register);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final isValid = AppRegExp.isPhoneNumberValid(_phone.text);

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
                  const AppBackButton(fallbackRoute: AppRoutes.login),
                  RedHeaderTitle(
                    title: l10n.forgotPasswordQuestion,
                    subtitle: l10n.forgotPasswordSubtitle,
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 20.h,
                    children: [
                      Center(
                        child: IconBox(
                          AppIcons.lockReset,
                          size: 72.r,
                          iconSize: 32.r,
                          radius: 24.r,
                        ),
                      ),
                      // The full 11 digits after +2, like Log in.
                      AppTextField(
                        label: l10n.mobileNumber,
                        hint: l10n.fullPhoneHint,
                        controller: _phone,
                        prefix: const CountryCodePrefix(code: '+2'),
                        helperText: l10n.useRegisteredNumber,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [
                          AutofillHints.telephoneNumberNational,
                        ],
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(11),
                        ],
                        errorText: _phoneError,
                        // Enables Send code once the number is complete;
                        // the server's error goes.
                        onChanged: (_) => setState(() => _phoneError = null),
                      ),
                      BlocConsumer<AuthViewModel, AuthState>(
                        listenWhen: (_, state) =>
                            state.state == StateType.success ||
                            state.state == StateType.error,
                        listener: _onState,
                        builder: (context, state) => AppButton(
                          label: l10n.sendCode,
                          isLoading: state.state == StateType.loading,
                          onPressed: isValid ? _next : null,
                        ),
                      ),
                      const Spacer(),
                      PromptLink(
                        prompt: l10n.rememberedIt,
                        action: l10n.login,
                        onTap: _backToLogin,
                      ),
                    ],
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
