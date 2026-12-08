import 'package:al_mahhaba_school/features/chat/domain/entities/chat_link_entity.dart';
import 'package:al_mahhaba_school/features/chat/domain/entities/chat_screen.dart';

class ChatLinkModel extends ChatLinkEntity {
  const ChatLinkModel({required super.screen, super.studentId, super.itemId});

  /// The item's `related`: { "screen": "attendance", "student_id": 1208,
  ///   "item_type": "attendance", "item_id": 5521,
  ///   "attendance_status": "absent" }
  ///
  /// Null for a screen this app doesn't have. [title] and [text] are the
  /// item's: they tell an absence when the server doesn't (see
  /// [isAbsence]).
  static ChatLinkModel? fromJson(
    Map<String, dynamic> json, {
    String? title,
    String? text,
  }) {
    // "attendance" and "homework" seen so far; the others as the app names
    // them.
    final screen = switch (json['screen']) {
      // An excuse's update may come under Attendance, where excuses are:
      // `item_type` says it's the excuse.
      'excuse' || 'excuses' => ChatScreen.excuse,
      'attendance' ||
      'absence' when isExcuse(json['item_type']) => ChatScreen.excuse,
      // An absence: an excuse for it, `item_id` being the attendance's.
      'absence' => ChatScreen.absence,
      'attendance' when isAbsence(json, title: title, text: text) =>
        ChatScreen.absence,
      'attendance' => ChatScreen.attendance,
      'results' || 'result' => ChatScreen.results,
      'fees' || 'fee' => ChatScreen.fees,
      'complaints' || 'complaint' => ChatScreen.complaint,
      'homework' => ChatScreen.homework,
      'announcements' || 'announcement' => ChatScreen.announcements,
      _ => null,
    };
    if (screen == null) return null;
    return ChatLinkModel(
      screen: screen,
      studentId: json['student_id'] as int?,
      itemId: json['item_id'] as int?,
    );
  }

  /// `"item_type": "excuse"` (or "excuses", "medical_excuse"…).
  static bool isExcuse(Object? itemType) =>
      itemType is String && itemType.toLowerCase().contains('excuse');

  /// The day recorded is an absence: `"attendance_status": "absent"` (or
  /// `"status"`), or `"item_type": "absence"`. Without a status, its
  /// [title] or [text] says so: "تسجيل غياب", "Absence recorded" (the
  /// server doesn't send one yet). A day changed ("من حاضر إلى غائب",
  /// "from present to absent"): the state it ends in, the one named last.
  /// A status sent, whatever it is, is what counts.
  static bool isAbsence(
    Map<String, dynamic> json, {
    String? title,
    String? text,
  }) {
    final status = json['attendance_status'] ?? json['status'];
    final itemType = json['item_type'];
    if (itemType is String && itemType.trim().toLowerCase() == 'absence') {
      return true;
    }
    if (status is String && status.trim().isNotEmpty) {
      return status.trim().toLowerCase() == 'absent';
    }
    final words = '${title ?? ''}\n${text ?? ''}'.toLowerCase();
    final absent = _lastOf(words, _absentWords);
    return absent >= 0 && absent > _lastOf(words, _presentWords);
  }

  static const _absentWords = ['غياب', 'غائب', 'absen'];
  static const _presentWords = ['حاضر', 'present'];

  /// Where the last of [words] starts in [text]; -1 for none.
  static int _lastOf(String text, List<String> words) =>
      words.map(text.lastIndexOf).fold(-1, (last, at) => at > last ? at : last);
}
