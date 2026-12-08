import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:al_mahhaba_school/config/routes/app_routes.dart';
import 'package:al_mahhaba_school/config/theme/app_colors.dart';
import 'package:al_mahhaba_school/core/extensions/context_extensions.dart';
import 'package:al_mahhaba_school/core/widgets/app_back_button.dart';
import 'package:al_mahhaba_school/core/widgets/red_header.dart';

/// "Medical excuse" in red with back (Attendance when there's nothing to
/// go back to), as the excuse pages have it.
class ExcusePageHeader extends StatelessWidget {
  const ExcusePageHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return RedHeader(
      horizontalPadding: 16,
      bottomPadding: 40,
      watermarkTop: 20,
      watermarkSize: const Size(200, 143),
      child: Row(
        spacing: 10.w,
        children: [
          const AppBackButton(fallbackRoute: AppRoutes.attendance),
          Expanded(
            child: Text(
              context.l10n.medicalExcuse,
              style: context.textTheme.headlineMedium?.copyWith(
                fontSize: 24.sp,
                height: 1.25,
                letterSpacing: 0,
                color: AppColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
