import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:al_mahhaba_school/config/theme/app_colors.dart';
import 'package:al_mahhaba_school/core/extensions/context_extensions.dart';
import 'package:al_mahhaba_school/core/extensions/string_extensions.dart';
import 'package:al_mahhaba_school/core/widgets/brand_red_background.dart';
import 'package:al_mahhaba_school/core/widgets/red_header.dart';
import 'package:al_mahhaba_school/features/app_version/domain/entities/app_version_entity.dart';
import 'package:al_mahhaba_school/features/app_version/presentation/widgets/update_animation.dart';
import 'package:al_mahhaba_school/features/app_version/presentation/widgets/update_button.dart';
import 'package:al_mahhaba_school/features/app_version/presentation/widgets/update_versions_row.dart';

/// What the whole app is while an update is forced: the school's name and
/// the update animation on the brand red, then what to do, in white — the
/// version installed and the new one, and "Update now" only. Nothing under
/// it to reach.
class ForcedUpdateView extends StatelessWidget {
  const ForcedUpdateView({
    super.key,
    required this.update,
    required this.onUpdate,
  });

  final AppVersionEntity update;
  final VoidCallback onUpdate;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Material(
        child: BrandRedBackground(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: math.max(62.h, topInset + 16)),
              const BrandSchoolName(),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) => Center(
                    child: UpdateAnimation(
                      size: math.min(270.r, constraints.maxHeight),
                    ),
                  ),
                ),
              ),
              _Details(update: update, onUpdate: onUpdate),
            ],
          ),
        ),
      ),
    );
  }
}

/// The white part, its top edge wavy: why, the versions, "Update now".
class _Details extends StatelessWidget {
  const _Details({required this.update, required this.onUpdate});

  final AppVersionEntity update;
  final VoidCallback onUpdate;

  /// Where "Update now" goes on this phone.
  static String get _store =>
      defaultTargetPlatform == TargetPlatform.iOS ? 'App Store' : 'Google Play';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = context.textTheme;
    final message = update.message.isNotEmpty
        ? update.message
        : l10n.updateRequiredMessage;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(top: -25.r, left: 0, right: 0, child: const HeaderWave()),
        Container(
          color: AppColors.white,
          padding: EdgeInsets.fromLTRB(
            22.w,
            18.h,
            22.w,
            math.max(34.h, bottomInset + 16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14.h,
            children: [
              const Center(child: _RequiredChip()),
              Text(
                l10n.updateToContinue,
                textAlign: TextAlign.center,
                style: textTheme.headlineSmall?.copyWith(
                  fontSize: 25.sp,
                  height: 34 / 25,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              Text(
                message,
                textAlign: TextAlign.center,
                textDirection: message.textDirection,
                style: textTheme.bodyLarge?.copyWith(
                  fontSize: 15.sp,
                  height: 25 / 15,
                  color: AppColors.slate,
                ),
              ),
              if (update.latestVersion.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(top: 4.h, bottom: 2.h),
                  child: UpdateVersionsRow(
                    current: update.currentVersion,
                    latest: update.latestVersion,
                  ),
                ),
              Padding(
                padding: EdgeInsets.only(top: 6.h),
                child: UpdateButton(
                  label: l10n.updateNowFull,
                  height: 58,
                  onPressed: onUpdate,
                ),
              ),
              Text(
                l10n.updateOpensStore(_store),
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 12.sp,
                  color: AppColors.slate,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// "Update required", with a clock, in a pale red pill.
class _RequiredChip extends StatelessWidget {
  const _RequiredChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: AppColors.blush,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6.w,
        children: [
          Icon(
            Icons.schedule_rounded,
            size: 14.r,
            color: AppColors.mahabbahRed,
          ),
          Text(
            context.l10n.updateRequired,
            style: context.textTheme.bodySmall?.copyWith(
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.mahabbahRed,
            ),
          ),
        ],
      ),
    );
  }
}
