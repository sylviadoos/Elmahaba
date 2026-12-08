import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:al_mahhaba_school/config/theme/app_colors.dart';
import 'package:al_mahhaba_school/core/constants/app_assets.dart';
import 'package:al_mahhaba_school/core/extensions/context_extensions.dart';
import 'package:al_mahhaba_school/core/widgets/app_svg_icon.dart';

/// The red "Update" button, the download arrow after its [label]; opens
/// the store page.
class UpdateButton extends StatelessWidget {
  const UpdateButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = 56,
  });

  final String label;
  final VoidCallback onPressed;

  /// In design pixels.
  final double height;

  static const LinearGradient _gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFC23434), AppColors.actionRed, AppColors.mahabbahRed],
    stops: [0, 0.5, 1],
  );

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18.r);

    return Material(
      color: Colors.transparent,
      child: Ink(
        height: height.h,
        decoration: BoxDecoration(gradient: _gradient, borderRadius: radius),
        child: InkWell(
          onTap: onPressed,
          borderRadius: radius,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 10.w,
            children: [
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
              ),
              AppSvgIcon(AppIcons.download, size: 20.r, color: AppColors.white),
            ],
          ),
        ),
      ),
    );
  }
}
