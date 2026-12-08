import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:al_mahhaba_school/config/theme/app_colors.dart';
import 'package:al_mahhaba_school/core/constants/app_assets.dart';
import 'package:al_mahhaba_school/core/extensions/context_extensions.dart';

/// The version installed, struck through, an arrow, and the new one. Only
/// the new one when the installed one is unknown.
class UpdateVersionsRow extends StatelessWidget {
  const UpdateVersionsRow({
    super.key,
    required this.current,
    required this.latest,
  });

  final String current;
  final String latest;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 10.w,
      children: [
        if (current.isNotEmpty) ...[
          Flexible(
            child: _VersionBox(
              label: l10n.yourVersion,
              version: current,
              isNew: false,
            ),
          ),
          Container(
            width: 34.r,
            height: 34.r,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.blush,
              shape: BoxShape.circle,
            ),
            // Points to the new one: left in Arabic, right in English.
            child: Icon(
              Icons.arrow_forward_rounded,
              size: 18.r,
              color: AppColors.actionRed,
            ),
          ),
        ],
        Flexible(
          child: _VersionBox(
            label: l10n.newVersion,
            version: latest,
            isNew: true,
          ),
        ),
      ],
    );
  }
}

class _VersionBox extends StatelessWidget {
  const _VersionBox({
    required this.label,
    required this.version,
    required this.isNew,
  });

  final String label;
  final String version;

  /// The new one, in red; else the installed one, greyed and struck through.
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minWidth: 104.w),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: isNew ? AppColors.blush : AppColors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isNew ? AppColors.actionRed : AppColors.line,
          width: isNew ? 1.5 : 1,
        ),
      ),
      // Smaller rather than cut when the row is too narrow.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 2.h,
          children: [
            Text(
              label,
              style: context.textTheme.bodySmall?.copyWith(
                fontSize: 12.sp,
                color: isNew ? AppColors.mahabbahRed : AppColors.slate,
              ),
            ),
            Text(
              version,
              textDirection: TextDirection.ltr,
              style: TextStyle(
                fontFamily: AppFonts.montserrat,
                fontSize: 17.sp,
                fontWeight: FontWeight.w700,
                color: isNew ? AppColors.mahabbahRed : const Color(0xFFA0A4B0),
                decoration: isNew ? null : TextDecoration.lineThrough,
                decorationColor: const Color(0xFFA0A4B0),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
