import 'package:flutter_test/flutter_test.dart';

import 'package:al_mahhaba_school/features/results/data/models/result_details_model.dart';

import '../../results_fixtures.dart';

void main() {
  group('a month the school set up in Result settings', () {
    test("its headings, in the sheet's order", () {
      expect(
        [
          for (final section in sectionedMonth.sections)
            (section.name, section.subjects.join(', ')),
        ],
        [('المواد العادية', 'Arabic, Math'), ('اللغات', 'German')],
      );
    });

    test('its totals; one with no marks yet has none', () {
      expect(
        [
          for (final column in sectionedMonth.totalColumns)
            (
              column.name,
              column.subjects.join(', '),
              column.total,
              column.maxTotal,
            ),
        ],
        [
          ('Total', 'Arabic, Math', 75, 80),
          ('Total with Languages', 'Arabic, Math, German', null, 120),
        ],
      );
    });

    test("each subject's heading and place", () {
      expect(
        [
          for (final subject in [
            ...sectionedMonth.subjectsIncluded,
            ...sectionedMonth.subjectsNotIncluded,
          ])
            (subject.name, subject.section, subject.position),
        ],
        [
          ('Arabic', 'المواد العادية', 0),
          ('Math', 'المواد العادية', 1),
          ('German', 'اللغات', 2),
        ],
      );
    });

    test("the subjects' totals hidden; no rank", () {
      expect(sectionedMonth.showSubjectTotals, isFalse);
      expect(sectionedMonth.rank, isNull);
    });

    test('the totals hidden however the school writes it', () {
      for (final hidden in [false, 0, '0', 'false']) {
        final result = ResultDetailsModel.fromJson({
          ...sectionedMonthJson,
          'data': {'show_subject_totals': hidden},
        });
        expect(result.showSubjectTotals, isFalse, reason: 'for $hidden');
      }
    });
  });

  group('an older month, or a class with no settings', () {
    test("no headings and no totals; each subject's total shown", () {
      expect(october.sections, isEmpty);
      expect(october.totalColumns, isEmpty);
      expect(october.showSubjectTotals, isTrue);
      expect(october.subjectsIncluded.first.section, isNull);
      expect(october.subjectsIncluded.first.position, isNull);
    });

    test('as the API sends it now: empty lists, totals shown', () {
      final result = ResultDetailsModel.fromJson({
        ...octoberJson,
        'data': {
          ...octoberJson['data'] as Map<String, dynamic>,
          'show_subject_totals': true,
          'sections': <dynamic>[],
          'total_columns': <dynamic>[],
        },
      });

      expect(result.sections, isEmpty);
      expect(result.totalColumns, isEmpty);
      expect(result.showSubjectTotals, isTrue);
    });
  });
}
