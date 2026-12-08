import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:al_mahhaba_school/config/theme/app_colors.dart';
import 'package:al_mahhaba_school/core/constants/app_assets.dart';
import 'package:al_mahhaba_school/core/extensions/context_extensions.dart';
import 'package:al_mahhaba_school/core/widgets/app_text_field.dart';

/// The parent's own national ID, 14 digits, with how many are typed —
/// what proves the account is theirs when the school texts no code.
class ParentNationalIdField extends StatelessWidget {
  const ParentNationalIdField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.errorText,
  });

  /// Digits in an Egyptian national ID.
  static const int length = 14;

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppTextField(
      controller: controller,
      label: l10n.parentNationalId,
      labelTrailing: Text(
        '${controller.text.length} / $length',
        style: context.textTheme.bodySmall?.copyWith(color: AppColors.slate),
      ),
      hint: l10n.nationalIdDigitsHint,
      prefixIcon: AppIcons.idCard,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      letterSpacing: 0.5,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(length),
      ],
      onChanged: onChanged,
      errorText: errorText,
      helperText: l10n.parentNationalIdNote,
    );
  }
}
