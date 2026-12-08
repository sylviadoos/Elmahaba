import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:al_mahhaba_school/config/theme/app_colors.dart';
import 'package:al_mahhaba_school/core/constants/app_assets.dart';
import 'package:al_mahhaba_school/core/extensions/context_extensions.dart';
import 'package:al_mahhaba_school/core/widgets/app_svg_icon.dart';
import 'package:al_mahhaba_school/core/widgets/brand_red_background.dart';
import 'package:al_mahhaba_school/features/app_lock/presentation/bloc/app_lock_bloc.dart';
import 'package:al_mahhaba_school/features/app_lock/presentation/bloc/app_lock_intent.dart';
import 'package:al_mahhaba_school/features/app_lock/presentation/bloc/app_lock_state.dart';
import 'package:al_mahhaba_school/features/app_lock/presentation/extensions/unlock_prompt.dart';
import 'package:al_mahhaba_school/features/auth/presentation/extensions/log_out.dart';
import 'package:al_mahhaba_school/features/auth/presentation/extensions/parent_context.dart';

/// Over the whole app while it's locked: who's signed in, "Unlock" (the
/// phone's fingerprint, face, pattern or PIN — asked at once as it shows),
/// and "Log out" for a parent who can't. Back leaves the app.
class AppLockView extends StatefulWidget {
  const AppLockView({super.key, required this.router});

  /// The app's: back goes to this screen, not to the page under it.
  final GoRouter router;

  @override
  State<AppLockView> createState() => _AppLockViewState();
}

class _AppLockViewState extends State<AppLockView> with WidgetsBindingObserver {
  late final ChildBackButtonDispatcher _back;

  /// The phone was asked since the screen showed (or the app came back):
  /// a "Cancel" isn't followed by the prompt again — "Unlock" asks.
  bool _asked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _back = ChildBackButtonDispatcher(widget.router.backButtonDispatcher)
      ..addCallback(_onBack)
      ..takePriority();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // The prompt only shows over an app in front; otherwise on its way
      // back (didChangeAppLifecycleState). Not known yet as the app opens:
      // in front.
      final lifecycle = WidgetsBinding.instance.lifecycleState;
      if (lifecycle == null || lifecycle == AppLifecycleState.resumed) {
        _askOnce();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _back.removeCallback(_onBack);
    widget.router.backButtonDispatcher.forget(_back);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _askOnce();
      case AppLifecycleState.hidden:
        // Left, and back later: asked again then. Not while the phone's
        // own PIN screen is what hid the app.
        if (!context.read<AppLockBloc>().state.isAsking) _asked = false;
      default:
    }
  }

  Future<bool> _onBack() {
    SystemNavigator.pop();
    return SynchronousFuture(true);
  }

  void _askOnce() {
    if (_asked || !mounted) return;
    _asked = true;
    _unlock();
  }

  void _unlock() =>
      context.read<AppLockBloc>().add(UnlockAppIntent(context.unlockPrompt));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = context.textTheme;
    final name = context.watchParent()?.firstName ?? '';
    final padding = MediaQuery.paddingOf(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Material(
        child: BrandRedBackground(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              24.w,
              math.max(62.h, padding.top + 16),
              24.w,
              math.max(24.h, padding.bottom + 12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const BrandSchoolName(),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        spacing: 12.h,
                        children: [
                          const _FingerprintMark(),
                          SizedBox(height: 14.h),
                          if (name.isNotEmpty)
                            Text(
                              l10n.appLockHello(name),
                              textAlign: TextAlign.center,
                              style: textTheme.bodyLarge?.copyWith(
                                fontSize: 15.sp,
                                color: AppColors.white.withValues(alpha: 0.8),
                              ),
                            ),
                          Text(
                            l10n.appLockedTitle,
                            textAlign: TextAlign.center,
                            style: textTheme.headlineSmall?.copyWith(
                              fontSize: 26.sp,
                              height: 1.3,
                              fontWeight: FontWeight.w800,
                              color: AppColors.white,
                            ),
                          ),
                          Text(
                            l10n.appLockedMessage,
                            textAlign: TextAlign.center,
                            style: textTheme.bodyLarge?.copyWith(
                              fontSize: 15.sp,
                              height: 1.6,
                              color: AppColors.white.withValues(alpha: 0.85),
                            ),
                          ),
                          BlocSelector<AppLockBloc, AppLockState, bool>(
                            selector: (state) => state.tryLater,
                            builder: (context, tryLater) => tryLater
                                ? const _TryLaterNote()
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                BlocSelector<AppLockBloc, AppLockState, bool>(
                  selector: (state) => state.isAsking,
                  builder: (context, isAsking) =>
                      _UnlockButton(onPressed: isAsking ? null : _unlock),
                ),
                SizedBox(height: 8.h),
                TextButton(
                  onPressed: () => context.logOut(router: widget.router),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.white,
                    minimumSize: Size.fromHeight(44.h),
                  ),
                  child: Text(
                    l10n.logout,
                    style: textTheme.bodyLarge?.copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The fingerprint in white, in two pale rings.
class _FingerprintMark extends StatelessWidget {
  const _FingerprintMark();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: 128.r,
        height: 128.r,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.white.withValues(alpha: 0.08),
        ),
        child: Container(
          width: 92.r,
          height: 92.r,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.white.withValues(alpha: 0.14),
            border: Border.all(
              color: AppColors.white.withValues(alpha: 0.35),
              width: 1.5,
            ),
          ),
          child: AppSvgIcon(
            AppIcons.fingerprint,
            size: 46.r,
            color: AppColors.white,
          ),
        ),
      ),
    );
  }
}

/// "Too many tries…", in a pale pill on the red.
class _TryLaterNote extends StatelessWidget {
  const _TryLaterNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 6.h),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8.w,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 2.h),
            child: AppSvgIcon(
              AppIcons.alertCircle,
              size: 16.r,
              color: AppColors.white,
            ),
          ),
          Flexible(
            child: Text(
              context.l10n.appLockTryLater,
              style: context.textTheme.bodyMedium?.copyWith(
                fontSize: 13.sp,
                height: 1.5,
                color: AppColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Unlock", white on the red, with the fingerprint.
class _UnlockButton extends StatelessWidget {
  const _UnlockButton({required this.onPressed});

  /// Null while the phone's prompt is open.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.mahabbahRed,
        disabledBackgroundColor: AppColors.white.withValues(alpha: 0.7),
        disabledForegroundColor: AppColors.mahabbahRed.withValues(alpha: 0.7),
        minimumSize: Size.fromHeight(56.h),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18.r),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 10.w,
        children: [
          AppSvgIcon(
            AppIcons.fingerprint,
            size: 22.r,
            color: onPressed == null
                ? AppColors.mahabbahRed.withValues(alpha: 0.7)
                : AppColors.mahabbahRed,
          ),
          Text(
            context.l10n.unlockApp,
            style: context.textTheme.titleMedium?.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: onPressed == null
                  ? AppColors.mahabbahRed.withValues(alpha: 0.7)
                  : AppColors.mahabbahRed,
            ),
          ),
        ],
      ),
    );
  }
}
