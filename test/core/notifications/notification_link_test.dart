import 'package:flutter_test/flutter_test.dart';

import 'package:al_mahhaba_school/core/notifications/notification_link.dart';
import 'package:al_mahhaba_school/features/chat/domain/entities/chat_screen.dart';

void main() {
  group('the chat, where everything the school sends is', () {
    test('a message: it names no screen', () {
      expect(notificationLink(const {'type': 'message'}), isNull);
    });

    test('a push with nothing in it at all', () {
      expect(notificationLink(const {}), isNull);
    });

    test('a screen this app does not have', () {
      expect(notificationLink(const {'screen': 'library'}), isNull);
    });

    test('"chat" itself', () {
      expect(notificationLink(const {'screen': 'chat'}), isNull);
    });
  });

  group('a screen the push names', () {
    test('as `screen`, the word a chat item uses', () {
      expect(
        notificationLink(const {'screen': 'fees'})?.screen,
        ChatScreen.fees,
      );
    });

    test('as `type`: the same thing under another name', () {
      expect(
        notificationLink(const {'type': 'attendance'})?.screen,
        ChatScreen.attendance,
      );
    });

    test('whatever its spelling or case', () {
      for (final (named, screen) in [
        ('result', ChatScreen.results),
        ('results', ChatScreen.results),
        ('Fee', ChatScreen.fees),
        ('PAYMENT', ChatScreen.fees),
        ('complaint', ChatScreen.complaint),
        ('complaints', ChatScreen.complaint),
        (' homework ', ChatScreen.homework),
        ('absence', ChatScreen.absence),
        ('announcement', ChatScreen.announcements),
        ('Announcements', ChatScreen.announcements),
      ]) {
        expect(
          notificationLink({'screen': named})?.screen,
          screen,
          reason: named,
        );
      }
    });
  });

  group('an excuse\'s update: the excuse, not all of Attendance', () {
    test('under Attendance, where `item_type` says so', () {
      final link = notificationLink(const {
        'screen': 'attendance',
        'item_type': 'excuse',
        'item_id': '37',
        'student_id': '1208',
      });

      expect(link?.screen, ChatScreen.excuse);
      expect(link?.itemId, 37);
      expect(link?.studentId, 1208);
    });

    test('or as its own screen', () {
      expect(
        notificationLink(const {'screen': 'excuse'})?.screen,
        ChatScreen.excuse,
      );
    });

    test('a day recorded, not said to be an absence: Attendance', () {
      expect(
        notificationLink(const {
          'screen': 'attendance',
          'item_type': 'attendance',
        })?.screen,
        ChatScreen.attendance,
      );
    });
  });

  test('an absence: an excuse for that day, the record in item_id', () {
    for (final data in const [
      {'screen': 'attendance', 'attendance_status': 'absent'},
      {'screen': 'attendance', 'status': 'Absent'},
      {'screen': 'attendance', 'item_type': 'absence'},
      {'screen': 'absence'},
    ]) {
      final link = notificationLink({
        ...data,
        'item_id': '5521',
        'student_id': '1208',
      });

      expect(link?.screen, ChatScreen.absence, reason: '$data');
      expect(link?.itemId, 5521);
      expect(link?.studentId, 1208);
    }
  });

  group('the ids, which Firebase sends as text', () {
    test('a complaint: its id opens it', () {
      final link = notificationLink(const {
        'screen': 'complaints',
        'item_id': '5521',
        'student_id': '1208',
      });

      expect(link?.itemId, 5521);
      expect(link?.studentId, 1208);
    });

    test('sent as numbers all the same', () {
      final link = notificationLink(const {
        'screen': 'homework',
        'item_id': 41,
        'student_id': 1208,
      });

      expect(link?.itemId, 41);
      expect(link?.studentId, 1208);
    });

    test('missing or not a number: the screen opens without them', () {
      final link = notificationLink(const {
        'screen': 'homework',
        'student_id': '',
      });

      expect(link?.screen, ChatScreen.homework);
      expect(link?.studentId, isNull);
      expect(link?.itemId, isNull);
    });
  });
}
