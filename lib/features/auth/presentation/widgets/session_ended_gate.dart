import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:al_mahhaba_school/config/theme/app_colors.dart';
import 'package:al_mahhaba_school/core/constants/app_assets.dart';
import 'package:al_mahhaba_school/core/error/app_exception.dart';
import 'package:al_mahhaba_school/core/extensions/context_extensions.dart';
import 'package:al_mahhaba_school/core/network/session_ended_notifier.dart';
import 'package:al_mahhaba_school/core/widgets/app_button.dart';
import 'package:al_mahhaba_school/core/widgets/state_message.dart';
import 'package:al_mahhaba_school/features/auth/presentation/extensions/log_out.dart';
import 'package:al_mahhaba_school/features/auth/presentation/view_model/parent_state.dart';
import 'package:al_mahhaba_school/features/auth/presentation/view_model/parent_view_model.dart';

/// Over the whole app (`MaterialApp.router`'s `builder`, see `app.dart`):
/// once the server stops taking the signed-in parent's session — it ended,
/// the account was logged in on another phone, or it was closed — why, and
/// "Log out", **instead of** whatever page is open: Home, Chat, Results…
/// Nothing under it works without the session, so nothing else closes it.
///
/// Not for a visitor, or on the way to Log in: only while a parent is
/// signed in.
class SessionEndedGate extends StatelessWidget {
  const SessionEndedGate({
    super.key,
    required this.sessionEnded,
    required this.router,
    required this.child,
  });

  final SessionEndedNotifier sessionEnded;

  /// The app's: this sits above it, so it can't be found from here.
  final GoRouter router;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ParentViewModel, ParentState>(
      // Another parent signed in, or none: the old reason isn't theirs.
      listenWhen: (previous, current) => previous.data?.id != current.data?.id,
      listener: (_, _) => sessionEnded.clear(),
      buildWhen: (previous, current) =>
          (previous.data == null) != (current.data == null),
      builder: (context, parent) => ValueListenableBuilder<AppException?>(
        valueListenable: sessionEnded,
        builder: (context, exception, _) => Stack(
          fit: StackFit.expand,
          children: [
            child,
            if (exception != null && parent.data != null)
              _SessionEndedView(
                exception: exception,
                onLogOut: () => context.logOut(router: router),
              ),
          ],
        ),
      ),
    );
  }
}

/// Why the session ended, and "Log out", over the whole screen.
class _SessionEndedView extends StatelessWidget {
  const _SessionEndedView({required this.exception, required this.onLogOut});

  final AppException exception;
  final VoidCallback onLogOut;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
            child: StateMessage(
              icon: AppIcons.lock,
              title: exception.localizedMessage(context),
              topPadding: 0,
              action: AppButton(
                label: context.l10n.logout,
                expand: false,
                onPressed: onLogOut,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
