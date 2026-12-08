import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:al_mahhaba_school/config/theme/app_colors.dart';
import 'package:al_mahhaba_school/core/constants/app_assets.dart';
import 'package:al_mahhaba_school/core/extensions/context_extensions.dart';

/// The brand red, darker going down, with the logo mark and rings faint on
/// it: behind the screens that stand instead of the app (a forced update,
/// the app lock).
class BrandRedBackground extends StatelessWidget {
  const BrandRedBackground({super.key, required this.child});

  final Widget child;

  /// 165°: from the top, a little left, down.
  static const LinearGradient _gradient = LinearGradient(
    begin: Alignment(-0.27, -1),
    end: Alignment(0.27, 1),
    colors: [AppColors.actionRed, AppColors.mahabbahRed, AppColors.maroon],
    stops: [0, 0.52, 1],
  );

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: _gradient),
      child: Stack(children: [const _Backdrop(), child]),
    );
  }
}

/// The faint logo mark and rings on the red.
class _Backdrop extends StatelessWidget {
  const _Backdrop();

  Widget _ring(double size, double alpha) => Container(
    width: size.r,
    height: size.r,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(
        color: AppColors.white.withValues(alpha: alpha),
        width: 2,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Stack(
        children: [
          Positioned(
            left: -90.w,
            top: 40.h,
            child: Transform.rotate(
              angle: -14 * math.pi / 180,
              child: Opacity(
                opacity: 0.07,
                child: SvgPicture.asset(AppImages.logoMarkWhite, width: 300.w),
              ),
            ),
          ),
          Positioned(right: -80.w, top: 300.h, child: _ring(240, 0.08)),
          Positioned(right: -40.w, top: 340.h, child: _ring(160, 0.06)),
        ],
      ),
    );
  }
}

/// The logo mark and "Al Mahabbah Schools", in white, for the red.
class BrandSchoolName extends StatelessWidget {
  const BrandSchoolName({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 8.w,
      children: [
        SvgPicture.asset(
          AppImages.logoMarkWhite,
          width: 26.r,
          height: 19.r,
          fit: BoxFit.contain,
        ),
        Text(
          context.l10n.schoolName,
          style: TextStyle(
            fontFamily: AppFonts.montserrat,
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
            color: AppColors.white.withValues(alpha: 0.92),
          ),
        ),
      ],
    );
  }
}
