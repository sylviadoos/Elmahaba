import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:al_mahhaba_school/config/theme/app_colors.dart';
import 'package:al_mahhaba_school/core/base/base_state.dart';
import 'package:al_mahhaba_school/core/extensions/context_extensions.dart';
import 'package:al_mahhaba_school/core/widgets/app_select_field.dart';
import 'package:al_mahhaba_school/core/widgets/skeleton.dart';
import 'package:al_mahhaba_school/features/excuses/domain/entities/excuse_type_entity.dart';
import 'package:al_mahhaba_school/features/excuses/presentation/extensions/excuse_labels.dart';

/// "Excuse type": the school's kinds of excuse to pick from, a placeholder
/// while they load, or why they didn't with "Try again".
class ExcuseTypeField extends StatelessWidget {
  const ExcuseTypeField({
    super.key,
    required this.types,
    required this.selected,
    required this.onSelected,
    required this.onRetry,
    this.errorText,
  });

  final BaseState<List<ExcuseTypeEntity>> types;

  /// The picked type's id.
  final int? selected;

  /// Null while sending: nothing can be picked.
  final ValueChanged<int>? onSelected;
  final VoidCallback onRetry;
  final String? errorText;

  static const double _height = 52;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = context.textTheme;

    Widget labelled(Widget child) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8.h,
      children: [
        Text(
          l10n.excuseType,
          style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        child,
      ],
    );

    final loading = labelled(
      SkeletonPulse(
        child: Container(
          height: _height.h,
          decoration: BoxDecoration(
            color: AppColors.line,
            borderRadius: BorderRadius.circular(14.r),
          ),
        ),
      ),
    );

    return types.when(
      initial: () => loading,
      loading: () => loading,
      error: (exception) => labelled(
        Row(
          spacing: 8.w,
          children: [
            Expanded(
              child: Text(
                exception.localizedMessage(context),
                style: textTheme.bodySmall?.copyWith(color: AppColors.slate),
              ),
            ),
            TextButton(onPressed: onRetry, child: Text(l10n.tryAgain)),
          ],
        ),
      ),
      success: (types) => AppSelectField<ExcuseTypeEntity>(
        label: l10n.excuseType,
        labelWeight: FontWeight.w600,
        hint: l10n.chooseExcuseType,
        height: _height,
        options: types,
        value: types.where((type) => type.id == selected).firstOrNull,
        optionLabel: (type) => type.name(context),
        onChanged: (type) => onSelected?.call(type.id),
        errorText: errorText,
      ),
    );
  }
}
