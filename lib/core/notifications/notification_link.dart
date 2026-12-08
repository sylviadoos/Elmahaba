import 'package:al_mahhaba_school/core/utils/json_values.dart';
import 'package:al_mahhaba_school/features/chat/domain/entities/chat_link_entity.dart';
import 'package:al_mahhaba_school/features/chat/domain/entities/chat_screen.dart';

/// The screen a notification the parent tapped leads to, from its `data` —
/// null for the chat.
///
/// Everything the school sends is in the chat as well: a message, a
/// result, an absence, a reply to a complaint. So a push that names no
/// screen this app has opens the chat, where what the parent tapped is.
/// Only one that names another screen goes elsewhere.
///
/// The `data` is what the school's push carries, in the words a chat
/// item's `related` uses:
/// `{"screen": "fees", "student_id": "1208", "item_id": "5521"}`
///
/// Firebase sends every value of `data` as text, even the ids, so numbers
/// are read from either ("1208" and 1208 both).
ChatLinkEntity? notificationLink(Map<String, dynamic> data) {
  // `type` as well: the same thing under another name.
  final named = data['screen'] ?? data['type'];
  final screen = switch (named is String ? named.trim().toLowerCase() : null) {
    'excuse' || 'excuses' => ChatScreen.excuse,
    'attendance' ||
    'absence' when _isExcuse(data['item_type']) => ChatScreen.excuse,
    // An absence: an excuse for it, `item_id` being the attendance's.
    'absence' => ChatScreen.absence,
    'attendance' when _isAbsence(data) => ChatScreen.absence,
    'attendance' => ChatScreen.attendance,
    'results' || 'result' => ChatScreen.results,
    'fees' || 'fee' || 'payment' => ChatScreen.fees,
    'complaints' || 'complaint' => ChatScreen.complaint,
    'homework' => ChatScreen.homework,
    'announcements' || 'announcement' => ChatScreen.announcements,
    // "chat", "message", anything else, or nothing at all: the chat.
    _ => null,
  };
  if (screen == null) return null;
  return ChatLinkEntity(
    screen: screen,
    studentId: _id(data['student_id']),
    itemId: _id(data['item_id']),
  );
}

/// `"item_type": "excuse"`: an excuse's update, which may come under
/// Attendance, where excuses are.
bool _isExcuse(Object? itemType) =>
    itemType is String && itemType.toLowerCase().contains('excuse');

/// The day recorded is an absence: `"attendance_status": "absent"` (or
/// `"status"`), or `"item_type": "absence"`.
bool _isAbsence(Map<String, dynamic> data) {
  final status = data['attendance_status'] ?? data['status'];
  final itemType = data['item_type'];
  return (status is String && status.trim().toLowerCase() == 'absent') ||
      (itemType is String && itemType.trim().toLowerCase() == 'absence');
}

/// An id sent as a number or as text; null when it's neither.
int? _id(Object? value) => jsonDouble(value)?.toInt();

/// The child a notification is about, by `studentId`, from its `data`
/// (`student_id`, as text or a number); null when it names none.
int? notificationStudentId(Map<String, dynamic> data) =>
    _id(data['student_id']);
