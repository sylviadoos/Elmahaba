import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:al_mahhaba_school/config/theme/app_colors.dart';
import 'package:al_mahhaba_school/core/extensions/context_extensions.dart';

/// "Withdrawn" ("منسحب"), beside a child the school withdrew, who can't be
/// opened.
class WithdrawnBadge extends StatelessWidget {
  const WithdrawnBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: const ShapeDecoration(
        color: AppColors.errorBg,
        shape: StadiumBorder(),
      ),
      child: Text(
        context.l10n.withdrawn,
        style: context.textTheme.bodySmall?.copyWith(
          fontSize: 11.sp,
          height: 1.3,
          fontWeight: FontWeight.w700,
          color: AppColors.gradeBelow,
        ),
      ),
    );
  }
}
