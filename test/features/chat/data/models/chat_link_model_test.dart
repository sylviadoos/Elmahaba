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

    test('an absence is still Attendance', () {
      final link = ChatLinkModel.fromJson({
        'screen': 'attendance',
        'student_id': 1208,
        'item_type': 'attendance',
        'item_id': 5521,
      });

      expect(link?.screen, ChatScreen.attendance);
    });
  });

  test('a screen the app doesn\'t have: no link', () {
    expect(ChatLinkModel.fromJson({'screen': 'library'}), isNull);
  });
}
