import 'package:flutter_test/flutter_test.dart';

import 'package:al_mahhaba_school/features/chat/data/models/chat_item_model.dart';
import 'package:al_mahhaba_school/features/chat/domain/entities/chat_screen.dart';

/// An item as `GET v1/parent/chat` sends it, with [extra] over it.
Map<String, dynamic> _item([Map<String, dynamic> extra = const {}]) => {
  'key': 'event:33',
  'kind': 'event',
  'sender': 'school',
  'created_at': '2026-11-30T12:50:00+00:00',
  'scope': 'private',
  'title': 'Attendance recorded',
  'text': 'Present on 2026-11-30.',
  'is_read': true,
  ...extra,
};

void main() {
  group('is_automated, automated_note', () {
    test('an automatic notice: so, with what the school says of it', () {
      final item = ChatItemModel.fromJson(
        _item({
          'is_automated': true,
          'automated_note': ' رسالة آلية من النظام، وليست ردًا على رسائلك. ',
        }),
      );

      expect(item.isAutomated, isTrue);
      expect(
        item.automatedNote,
        'رسالة آلية من النظام، وليست ردًا على رسائلك.',
      );
    });

    test('automatic, saying nothing of it: no note', () {
      for (final note in [null, '', '  ']) {
        final item = ChatItemModel.fromJson(
          _item({'is_automated': true, 'automated_note': note}),
        );

        expect(item.isAutomated, isTrue);
        expect(item.automatedNote, isNull, reason: '$note');
      }
    });

    test('someone at the school writing: not automatic, no note', () {
      final item = ChatItemModel.fromJson(
        _item({'is_automated': false, 'automated_note': 'stray'}),
      );

      expect(item.isAutomated, isFalse);
      expect(item.automatedNote, isNull);
    });

    test('neither sent, as by an older server: not automatic', () {
      final item = ChatItemModel.fromJson(_item());

      expect(item.isAutomated, isFalse);
      expect(item.automatedNote, isNull);
    });
  });

  test('marked read: still automatic, the note kept', () {
    final item = ChatItemModel.fromJson(
      _item({'is_automated': true, 'automated_note': 'Automatic.'}),
    ).withRead(false);

    expect(item.isAutomated, isTrue);
    expect(item.automatedNote, 'Automatic.');
  });

  test('the text tells a day changed to absent: Submit excuse', () {
    final item = ChatItemModel.fromJson(
      _item({
        'title': 'تعديل الحضور',
        'text': 'تم تعديل حالة أحمد من حاضر إلى غائب.',
        'related': {
          'screen': 'attendance',
          'student_id': 1208,
          'item_type': 'attendance',
          'item_id': 5521,
        },
      }),
    );

    expect(item.link?.screen, ChatScreen.absence);
  });
}
