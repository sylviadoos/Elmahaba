import 'package:al_mahhaba_school/features/results/domain/entities/result_details_entity.dart';
import 'package:al_mahhaba_school/features/results/domain/entities/result_subject_entity.dart';

extension SubjectSections on ResultDetailsEntity {
  /// A month's subjects under the school's [sections], each heading once
  /// with its subjects, in the sheet's order; the subjects under none
  /// together, with a null heading.
  List<(String?, List<ResultSubjectEntity>)> get subjectsBySection {
    // Counted and not counted are kept apart; the sheet's order is one.
    final subjects = [
      ...subjectsIncluded,
      ...subjectsNotIncluded,
    ].indexed.toList();
    subjects.sort((a, b) {
      final byPlace = (a.$2.position ?? _last).compareTo(
        b.$2.position ?? _last,
      );
      return byPlace != 0 ? byPlace : a.$1.compareTo(b.$1);
    });
    // The subject says its heading; the heading's list, when it doesn't.
    final headingOf = {
      for (final section in sections)
        for (final subject in section.subjects) subject: section.name,
    };
    final groups = <String?, List<ResultSubjectEntity>>{};
    for (final (_, subject) in subjects) {
      groups
          .putIfAbsent(subject.section ?? headingOf[subject.name], () => [])
          .add(subject);
    }
    return [for (final MapEntry(:key, :value) in groups.entries) (key, value)];
  }

  /// After every placed one.
  static const int _last = 1 << 30;
}
