import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' show DateFormat;

import 'package:al_mahhaba_school/config/theme/app_colors.dart';
import 'package:al_mahhaba_school/core/extensions/context_extensions.dart';
import 'package:al_mahhaba_school/core/extensions/double_extensions.dart';
import 'package:al_mahhaba_school/core/extensions/string_extensions.dart';
import 'package:al_mahhaba_school/core/widgets/red_header.dart';
import 'package:al_mahhaba_school/features/results/domain/entities/result_details_entity.dart';
import 'package:al_mahhaba_school/features/results/domain/entities/result_total_column_entity.dart';
import 'package:al_mahhaba_school/features/results/presentation/extensions/result_labels.dart';

/// The result: its title, when it was published, the student and its
/// month and year on red; under them, the totals a month's sheet adds up,
/// each "Total  75 / 120" (a dash for one with no marks yet).
///
/// The school's words decide each side: an Arabic title is on the right
/// with the month on the left, and an Arabic total's name on the right
/// with its mark on the left — in either language of the app.
class ResultInfoCard extends StatelessWidget {
  const ResultInfoCard({super.key, required this.result});

  final ResultDetailsEntity result;

  /// The totals' colors, in turn.
  static const _totalColors = [AppColors.mahabbahRed, AppColors.info];

  @override
  Widget build(BuildContext context) {
    final columns = result.totalColumns;
    final radius = BorderRadius.circular(20.r);

    return Container(
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: AppColors.line),
      ),
      decoration: BoxDecoration(color: AppColors.white, borderRadius: radius),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(result: result),
          if (columns.isNotEmpty)
            Padding(
              padding: EdgeInsets.fromLTRB(18.w, 4.h, 18.w, 4.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, column) in columns.indexed) ...[
                    if (index > 0)
                      const Divider(height: 1, color: AppColors.hairline),
                    _TotalRow(
                      column: column,
                      color: _totalColors[index % _totalColors.length],
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The title, when it was published and the student, with the month and
/// year beside them, on red.
class _Header extends StatelessWidget {
  const _Header({required this.result});

  final ResultDetailsEntity result;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = context.textTheme;
    final faded = textTheme.bodySmall?.copyWith(
      fontSize: 12.sp,
      color: AppColors.white.withValues(alpha: 0.82),
    );
    final publishedAt = result.publishedAt;
    final title = result.title.isEmpty ? l10n.result : result.title;
    // A month's by its month; a term's, whose title says which, by its
    // year alone.
    final period = result.isMonthly ? result.label(context) : null;

    return Directionality(
      textDirection: title.textDirection,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.centerStart,
            end: AlignmentDirectional.centerEnd,
            colors: [AppColors.mahabbahRed, AppColors.maroon],
          ),
        ),
        child: Stack(
          children: [
            PositionedDirectional(
              top: -14.r,
              start: -10.r,
              child: const HeaderWatermark(size: Size(96, 96)),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 11.h),
              child: Row(
                spacing: 12.w,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 3.h,
                      children: [
                        Text(
                          title,
                          style: textTheme.bodyLarge?.copyWith(
                            fontSize: 17.sp,
                            height: 24 / 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.white,
                          ),
                        ),
                        if (publishedAt != null)
                          Text(
                            l10n.publishedOn(
                              DateFormat(
                                'd MMM y',
                                Localizations.localeOf(context).toString(),
                              ).format(publishedAt.toLocal()),
                            ),
                            style: faded,
                          ),
                        if (result.studentName.isNotEmpty)
                          Text(result.studentName, style: faded),
                      ],
                    ),
                  ),
                  if (period != null || result.academicYear.isNotEmpty)
                    _PeriodChip(period: period, year: result.academicYear),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "October" over "2026-2027", on the red.
class _PeriodChip extends StatelessWidget {
  const _PeriodChip({required this.period, required this.year});

  final String? period;
  final String year;

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final period = this.period;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.22)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (period != null)
            Text(
              period,
              style: textTheme.titleSmall?.copyWith(
                fontSize: 14.sp,
                height: 1.25,
                fontWeight: FontWeight.w800,
                color: AppColors.white,
              ),
            ),
          if (year.isNotEmpty)
            Text(
              year,
              style: textTheme.bodySmall?.copyWith(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.white.withValues(alpha: 0.82),
              ),
            ),
        ],
      ),
    );
  }
}

/// "▍Total            75 / 120": the mark in [color], on the side away
/// from the name, which is on its own language's side.
class _TotalRow extends StatelessWidget {
  const _TotalRow({required this.column, required this.color});

  final ResultTotalColumnEntity column;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;

    return Directionality(
      textDirection: column.name.textDirection,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: Row(
          spacing: 10.w,
          children: [
            Container(
              width: 4.w,
              height: 22.h,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            Expanded(
              child: Text(
                column.name,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 14.sp,
                  height: 1.3,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text.rich(
              TextSpan(
                text: column.total?.oneDecimal ?? '—',
                children: [
                  TextSpan(
                    text: ' / ${column.maxTotal.oneDecimal}',
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.mist,
                    ),
                  ),
                ],
              ),
              textDirection: TextDirection.ltr,
              style: textTheme.titleLarge?.copyWith(
                fontSize: 22.sp,
                height: 1.2,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
