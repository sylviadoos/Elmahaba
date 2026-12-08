import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:al_mahhaba_school/config/di/injectable_config.dart';
import 'package:al_mahhaba_school/config/routes/app_routes.dart';
import 'package:al_mahhaba_school/core/base/base_state.dart';
import 'package:al_mahhaba_school/core/constants/app_assets.dart';
import 'package:al_mahhaba_school/core/error/app_exception.dart';
import 'package:al_mahhaba_school/core/widgets/app_loading.dart';
import 'package:al_mahhaba_school/core/widgets/state_message.dart';
import 'package:al_mahhaba_school/features/auth/presentation/widgets/retry_or_log_in_button.dart';
import 'package:al_mahhaba_school/features/excuses/domain/entities/excusable_absence_entity.dart';
import 'package:al_mahhaba_school/features/excuses/domain/entities/excusable_absences_entity.dart';
import 'package:al_mahhaba_school/features/excuses/presentation/excuse_args.dart';
import 'package:al_mahhaba_school/features/excuses/presentation/pages/excuse_details_page.dart';
import 'package:al_mahhaba_school/features/excuses/presentation/pages/new_excuse_page.dart';
import 'package:al_mahhaba_school/features/excuses/presentation/view_model/excusable_absences_event.dart';
import 'package:al_mahhaba_school/features/excuses/presentation/view_model/excusable_absences_view_model.dart';
import 'package:al_mahhaba_school/features/excuses/presentation/widgets/excuse_page_header.dart';

/// An excuse for one absence, as an absence in the chat opens it: the
/// form when the school still takes one for the day (popping the excuse
/// once sent), the excuse when one was sent; Attendance when neither.
class AbsenceExcusePage extends StatelessWidget {
  const AbsenceExcusePage({
    super.key,
    required this.childId,
    required this.attendanceId,
  });

  /// The child's `studentId`.
  final int childId;

  /// The absence's attendance record.
  final int attendanceId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          getIt<ExcusableAbsencesViewModel>()
            ..doAction(LoadExcusableAbsencesEvent(childId)),
      child: _AbsenceExcuseView(childId: childId, attendanceId: attendanceId),
    );
  }
}

class _AbsenceExcuseView extends StatelessWidget {
  const _AbsenceExcuseView({required this.childId, required this.attendanceId});

  final int childId;
  final int attendanceId;

  ExcusableAbsenceEntity? _absence(ExcusableAbsencesEntity absences) => absences
      .absences
      .where((absence) => absence.attendanceId == attendanceId)
      .firstOrNull;

  /// Neither an excuse to send nor one sent: the day, on Attendance.
  bool _nothingToShow(ExcusableAbsencesState state) {
    final absences = state.data;
    if (state.state != StateType.success || absences == null) return false;
    final absence = _absence(absences);
    return absence == null || (absence.excuse == null && !absence.canSubmit);
  }

  void _load(BuildContext context) => context
      .read<ExcusableAbsencesViewModel>()
      .doAction(LoadExcusableAbsencesEvent(childId));

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ExcusableAbsencesViewModel, ExcusableAbsencesState>(
      listenWhen: (_, current) => _nothingToShow(current),
      listener: (context, _) => context.go(AppRoutes.attendance),
      builder: (context, state) {
        final absences = state.data;
        final absence = absences == null ? null : _absence(absences);
        if (state.state == StateType.success && absences != null) {
          final excuse = absence?.excuse;
          if (excuse != null) {
            return ExcuseDetailsPage(
              childId: childId,
              excuseId: excuse.id,
              rules: absences.rules,
            );
          }
          if (absence != null && absence.canSubmit) {
            return NewExcusePage(
              args: NewExcuseArgs(
                childId: childId,
                absence: absence,
                rules: absences.rules,
              ),
            );
          }
        }
        return _Waiting(
          exception: state.state == StateType.error ? state.exception : null,
          onRetry: () => _load(context),
        );
      },
    );
  }
}

/// The header, and the absence loading, or why it didn't.
class _Waiting extends StatelessWidget {
  const _Waiting({required this.exception, required this.onRetry});

  final AppException? exception;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final exception = this.exception;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ExcusePageHeader(),
            Expanded(
              child: exception == null
                  ? const AppLoading()
                  : SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: StateMessage(
                        icon: AppIcons.navAttendance,
                        title: exception.localizedMessage(context),
                        action: RetryOrLogInButton(
                          exception: exception,
                          onRetry: onRetry,
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
