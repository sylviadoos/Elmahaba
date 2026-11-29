import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:al_mahhaba_school/core/extensions/context_extensions.dart';
import 'package:al_mahhaba_school/features/results/domain/entities/monthly_certificate_entity.dart';
import 'package:al_mahhaba_school/features/results/domain/entities/result_details_entity.dart';
import 'package:al_mahhaba_school/features/results/domain/entities/result_subject_entity.dart';
import 'package:al_mahhaba_school/features/results/presentation/extensions/subject_sections.dart';
import 'package:al_mahhaba_school/features/results/presentation/widgets/certificate_download_button.dart';
import 'package:al_mahhaba_school/features/results/presentation/widgets/final_result_card.dart';
import 'package:al_mahhaba_school/features/results/presentation/widgets/result_activities_card.dart';
import 'package:al_mahhaba_school/features/results/presentation/widgets/result_info_card.dart';
import 'package:al_mahhaba_school/features/results/presentation/widgets/result_subjects_section.dart';

/// One result in full: what it is, the final result (a term's) or the
/// totals the school adds up (a month's), every subject's mark — under the
/// school's headings on a month that has them; tap one for its parts — and
/// the activities; under a month's, the [certificate] to download.
///
/// Give it the result's id as its key: another result opens its first
/// subject again.
class ResultDetailsView extends StatefulWidget {
  const ResultDetailsView({super.key, required this.result, this.certificate});

  final ResultDetailsEntity result;

  /// null hides the download (a term's); so does one with no marks on it
  /// yet, which would save as a blank page.
  final MonthlyCertificateEntity? certificate;

  @override
  State<ResultDetailsView> createState() => _ResultDetailsViewState();
}

class _ResultDetailsViewState extends State<ResultDetailsView> {
  /// The subjects shown open, each by its section and its place in it; as
  /// many as the parent opens. The first subject at first.
  final Set<(int, int)> _open = {(0, 0)};

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final result = widget.result;
    final certificate = widget.certificate;
    // A month has no final result to say they're counted in.
    final monthly = result.isMonthly;
    final sections = <(String, String?, List<ResultSubjectEntity>)>[
      if (result.sections.isEmpty) ...[
        (
          l10n.subjects,
          monthly ? null : l10n.countedInFinalResult,
          result.subjectsIncluded,
        ),
        (
          l10n.otherSubjects,
          monthly ? null : l10n.notCountedInFinalResult,
          result.subjectsNotIncluded,
        ),
      ] else
        // The school's headings; the subjects under none as other ones.
        for (final (heading, subjects) in result.subjectsBySection)
          (heading ?? l10n.otherSubjects, null, subjects),
      (l10n.highLevel, l10n.highLevelNote, result.highLevel),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 18.h,
      children: [
        // With the totals a month's sheet adds up, when it has them.
        ResultInfoCard(result: result),
        // A month has no final result, rank or percentage any more: the
        // school adds up its own totals.
        if (!result.isMonthly) FinalResultCard(result: result),
        for (final (section, (title, note, subjects)) in sections.indexed)
          if (subjects.isNotEmpty)
            ResultSubjectsSection(
              title: title,
              note: note,
              subjects: subjects,
              usesColors: result.usesColors,
              showTotals: result.showSubjectTotals,
              open: {
                for (final (inSection, index) in _open)
                  if (inSection == section) index,
              },
              // Opens it, or closes it when open; the others stay as
              // they are.
              onToggle: (index) => setState(() {
                if (!_open.remove((section, index))) {
                  _open.add((section, index));
                }
              }),
            ),
        if (result.activities.isNotEmpty)
          ResultActivitiesCard(activities: result.activities),
        if (certificate != null && certificate.hasMarks)
          CertificateDownloadButton(certificate: certificate),
      ],
    );
  }
}
