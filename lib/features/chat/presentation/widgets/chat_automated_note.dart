import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:al_mahhaba_school/config/theme/app_colors.dart';
import 'package:al_mahhaba_school/core/constants/app_assets.dart';
import 'package:al_mahhaba_school/core/extensions/context_extensions.dart';
import 'package:al_mahhaba_school/core/extensions/string_extensions.dart';
import 'package:al_mahhaba_school/core/widgets/app_svg_icon.dart';
import 'package:al_mahhaba_school/core/widgets/dashed_border.dart';

/// At the foot of an automatic notice's card, under a dashed line: that
/// the system sent it, not someone answering the parent — in the school's
/// words ([note]) or the app's.
class ChatAutomatedNote extends StatelessWidget {
  const ChatAutomatedNote({super.key, this.note});

  final String? note;

  @override
  Widget build(BuildContext context) {
    final text = note ?? context.l10n.chatAutomatedNote;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10.h,
      children: [
        const DashedLine(color: AppColors.line, thickness: 1),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6.w,
          children: [
            Padding(
              padding: EdgeInsets.only(top: 2.h),
              child: AppSvgIcon(
                AppIcons.info,
                size: 14.r,
                color: AppColors.goldDeep,
              ),
            ),
            Expanded(
              child: Text(
                text,
                textDirection: text.textDirection,
                textAlign: context.isRtl ? TextAlign.right : TextAlign.left,
                style: context.textTheme.bodySmall?.copyWith(
                  fontSize: 12.sp,
                  color: AppColors.slate,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
