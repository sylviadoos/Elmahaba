import 'package:flutter_test/flutter_test.dart';

import 'package:al_mahhaba_school/features/results/data/models/result_details_model.dart';
import 'package:al_mahhaba_school/features/results/domain/entities/result_details_entity.dart';
import 'package:al_mahhaba_school/features/results/presentation/extensions/subject_sections.dart';

import '../../results_fixtures.dart';

void main() {
  /// Each heading and its subjects' names, e.g. ("اللغات", "German").
  List<(String?, String)> namesOf(ResultDetailsEntity result) => [
    for (final (heading, subjects) in result.subjectsBySection)
      (heading, [for (final subject in subjects) subject.name].join(', ')),
  ];

  test("each heading once, its subjects in the sheet's order, counted "
      'or not', () {
    expect(namesOf(sectionedMonth), [
      ('المواد العادية', 'Arabic, Math'),
      ('اللغات', 'German'),
    ]);
  });

  test("a subject that doesn't say its heading: under the one listing it; "
      'one under none: together, with no heading', () {
    final data = sectionedMonthJson['data'] as Map<String, dynamic>;
    final result = ResultDetailsModel.fromJson({
      ...sectionedMonthJson,
      'data': {
        ...data,
        'subjects': [
          for (final subject in data['subjects'] as List)
            {...subject as Map<String, dynamic>, 'section': null},
          {
            'name': 'Religion',
            'section': null,
            'position': 3,
            'included_in_total': false,
            'components': <dynamic>[],
            'total': 20,
            'max_total': 20,
          },
        ],
      },
    });

    expect(namesOf(result), [
      ('المواد العادية', 'Arabic, Math'),
      ('اللغات', 'German'),
      (null, 'Religion'),
    ]);
  });
}
