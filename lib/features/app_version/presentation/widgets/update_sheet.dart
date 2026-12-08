import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:al_mahhaba_school/config/theme/app_colors.dart';
import 'package:al_mahhaba_school/core/constants/app_assets.dart';
import 'package:al_mahhaba_school/core/extensions/context_extensions.dart';
import 'package:al_mahhaba_school/core/extensions/string_extensions.dart';
import 'package:al_mahhaba_school/features/app_version/domain/entities/app_version_entity.dart';
import 'package:al_mahhaba_school/features/app_version/presentation/widgets/update_animation.dart';
import 'package:al_mahhaba_school/features/app_version/presentation/widgets/update_button.dart';

/// The sheet offering an update that isn't forced: the update animation
/// with the new version, what the school says (or the app's own words),
/// "Update" and "Later". Placed at the bottom by whoever shows it.
class UpdateSheet extends StatelessWidget {
  const UpdateSheet({
    super.key,
    required this.update,
    required this.onUpdate,
    required this.onLater,
  });

  final AppVersionEntity update;

  /// Opens the store page.
  final VoidCallback onUpdate;
  final VoidCallback onLater;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = context.textTheme;
    final message = update.message.isNotEmpty
        ? update.message
        : l10n.updateAvailableMessage;
    final media = MediaQuery.of(context);

    return ConstrainedBox(
      // Under the status bar on a short phone, scrolling inside.
      constraints: BoxConstraints(
        maxHeight: media.size.height - media.padding.top - 24,
      ),
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            22.w,
            10.h,
            22.w,
            math.max(30.h, media.padding.bottom + 16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42.w,
                  height: 5.h,
                  decoration: BoxDecoration(
                    color: AppColors.handle,
                    borderRadius: BorderRadius.circular(3.r),
                  ),
                ),
              ),
              SizedBox(height: 10.h),
              Stack(
                children: [
                  Center(child: UpdateAnimation(size: 230.r)),
                  if (update.latestVersion.isNotEmpty)
                    Positioned(
                      top: 18.h,
                      left: 0,
                      child: _NewBadge(update.latestVersion),
                    ),
                ],
              ),
              SizedBox(height: 12.h),
              Text(
                l10n.updateAvailable,
                textAlign: TextAlign.center,
                style: textTheme.headlineSmall?.copyWith(
                  fontSize: 24.sp,
                  height: 32 / 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                message,
                textAlign: TextAlign.center,
                textDirection: message.textDirection,
                style: textTheme.bodyLarge?.copyWith(
                  fontSize: 15.sp,
                  height: 24 / 15,
                  color: AppColors.slate,
                ),
              ),
              SizedBox(height: 16.h),
              UpdateButton(label: l10n.updateNow, onPressed: onUpdate),
              SizedBox(height: 12.h),
              SizedBox(
                height: 46.h,
                child: TextButton(
                  onPressed: onLater,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.slate,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                  ),
                  child: Text(
                    l10n.updateLater,
                    style: textTheme.bodyLarge?.copyWith(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slate,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "NEW · v1.0.3", in green.
class _NewBadge extends StatelessWidget {
  const _NewBadge(this.version);

  final String version;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: AppColors.successBg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        context.l10n.newVersionBadge(version),
        textDirection: TextDirection.ltr,
        style: TextStyle(
          fontFamily: AppFonts.montserrat,
          fontSize: 12.sp,
          fontWeight: FontWeight.w700,
          color: AppColors.successDeep,
        ),
      ),
    );
  }
}
