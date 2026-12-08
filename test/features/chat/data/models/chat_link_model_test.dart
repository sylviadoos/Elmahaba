import 'package:flutter_test/flutter_test.dart';

import 'package:al_mahhaba_school/features/chat/data/models/chat_link_model.dart';
import 'package:al_mahhaba_school/features/chat/domain/entities/chat_screen.dart';

void main() {
  test('an announcement opens Announcements, for its child', () {
    for (final screen in ['announcement', 'announcements']) {
      final link = ChatLinkModel.fromJson({
        'screen': screen,
        'student_id': 1208,
        'item_type': 'announcement',
        'item_id': 7,
      });

      expect(link?.screen, ChatScreen.announcements, reason: screen);
      expect(link?.studentId, 1208);
      expect(link?.itemId, 7);
    }
  });

  group('an excuse\'s update opens the excuse, not all of Attendance', () {
    test('under Attendance, where excuses are: `item_type` says so', () {
      final link = ChatLinkModel.fromJson({
        'screen': 'attendance',
        'student_id': 1208,
        'item_type': 'excuse',
        'item_id': 37,
      });

      expect(link?.screen, ChatScreen.excuse);
      expect(link?.studentId, 1208);
      expect(link?.itemId, 37);
    });

    test('or as its own screen', () {
      for (final screen in ['excuse', 'excuses']) {
        expect(
          ChatLinkModel.fromJson({'screen': screen, 'item_id': 37})?.screen,
          ChatScreen.excuse,
          reason: screen,
        );
      }
    });

    test('a day recorded, not said to be an absence: Attendance', () {
      final link = ChatLinkModel.fromJson({
        'screen': 'attendance',
        'student_id': 1208,
        'item_type': 'attendance',
        'item_id': 5521,
      });

      expect(link?.screen, ChatScreen.attendance);
    });
  });

  test('an absence: an excuse for that day, the record in `item_id`', () {
    for (final related in const [
      {'screen': 'attendance', 'attendance_status': 'absent'},
      {'screen': 'attendance', 'status': 'Absent'},
      {'screen': 'attendance', 'item_type': 'absence'},
      {'screen': 'absence'},
    ]) {
      final link = ChatLinkModel.fromJson({
        ...related,
        'student_id': 1208,
        'item_id': 5521,
      });

      expect(link?.screen, ChatScreen.absence, reason: '$related');
      expect(link?.studentId, 1208);
      expect(link?.itemId, 5521);
    }
  });

  test('present: Attendance', () {
    expect(
      ChatLinkModel.fromJson({
        'screen': 'attendance',
        'attendance_status': 'present',
        'item_id': 5521,
      })?.screen,
      ChatScreen.attendance,
    );
  });

  group('no status sent: the title tells an absence', () {
    const attendance = {
      'screen': 'attendance',
      'student_id': 1208,
      'item_type': 'attendance',
      'item_id': 5521,
    };

    test('"تسجيل غياب", "Absence recorded": an absence', () {
      for (final title in ['تسجيل غياب', 'Absence recorded']) {
        expect(
          ChatLinkModel.fromJson(attendance, title: title)?.screen,
          ChatScreen.absence,
          reason: title,
        );
      }
    });

    test('another title, or none: Attendance', () {
      expect(
        ChatLinkModel.fromJson(attendance, title: 'تسجيل حضور')?.screen,
        ChatScreen.attendance,
      );
      expect(ChatLinkModel.fromJson(attendance)?.screen, ChatScreen.attendance);
    });

    test('a present day changed to absent: an absence', () {
      for (final (title, text) in [
        ('تعديل الحضور', 'تم تعديل حالة أحمد من حاضر إلى غائب'),
        ('تعديل الحضور', 'أحمد غائب اليوم'),
        ('Attendance updated', 'Ahmed: present → absent'),
      ]) {
        expect(
          ChatLinkModel.fromJson(attendance, title: title, text: text)?.screen,
          ChatScreen.absence,
          reason: text,
        );
      }
    });

    test('an absent day changed to present: Attendance', () {
      for (final (title, text) in [
        ('تعديل الحضور', 'تم تعديل حالة أحمد من غائب إلى حاضر'),
        ('Attendance updated', 'Ahmed: absent → present'),
        ('تسجيل حضور', 'أحمد حاضر اليوم'),
      ]) {
        expect(
          ChatLinkModel.fromJson(attendance, title: title, text: text)?.screen,
          ChatScreen.attendance,
          reason: text,
        );
      }
    });

    test('a status sent wins over the title', () {
      expect(
        ChatLinkModel.fromJson({
          ...attendance,
          'attendance_status': 'present',
        }, title: 'تسجيل غياب')?.screen,
        ChatScreen.attendance,
      );
    });

    test('an excuse\'s update stays the excuse', () {
      expect(
        ChatLinkModel.fromJson({
          ...attendance,
          'item_type': 'excuse',
        }, title: 'قبول عذر الغياب')?.screen,
        ChatScreen.excuse,
      );
    });
  });

  test('a screen the app doesn\'t have: no link', () {
    expect(ChatLinkModel.fromJson({'screen': 'library'}), isNull);
  });
}
