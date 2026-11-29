import 'package:flutter_test/flutter_test.dart';

import 'package:al_mahhaba_school/features/children/data/models/child_model.dart';

import '../../children_fixtures.dart';

void main() {
  group('enrollment_status', () {
    test('enrolled: everything as before', () {
      expect(omarEnrolled.isWithdrawn, isFalse);
      expect(omarEnrolled.grade, 'Fourth Primary');
    });

    test(
      'withdrawn, sent with little more than the name: read all the same',
      () {
        expect(monaWithdrawn.isWithdrawn, isTrue);
        expect(monaWithdrawn.studentId, 710);
        expect(monaWithdrawn.name, 'منى أحمد');
        expect(monaWithdrawn.grade, isEmpty);
        expect(monaWithdrawn.relationship, isEmpty);
      },
    );

    test('none, from an older server or a saved list: enrolled', () {
      expect(ereny.isWithdrawn, isFalse);
      final json = ereny.toJson()..remove('enrollment_status');

      expect(ChildModel.fromJson(json).isWithdrawn, isFalse);
    });

    test('saved and read back the same', () {
      for (final child in [omarEnrolled, monaWithdrawn]) {
        expect(ChildModel.fromJson(child.toJson()), child);
      }
    });
  });

  test('marked withdrawn: who they are, and nothing else of theirs', () {
    final withdrawn = ereny.asWithdrawn();

    expect(withdrawn.isWithdrawn, isTrue);
    expect(withdrawn.studentId, ereny.studentId);
    expect(withdrawn.name, ereny.name);
    expect(withdrawn.nameAr, ereny.nameAr);
    expect(withdrawn.nationalId, isEmpty);
    expect(withdrawn.grade, isEmpty);
    expect(withdrawn.className, isEmpty);
    expect(withdrawn.academicYear, isEmpty);
  });
}
