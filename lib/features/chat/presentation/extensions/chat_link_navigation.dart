import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'package:al_mahhaba_school/config/routes/app_routes.dart';
import 'package:al_mahhaba_school/features/chat/domain/entities/chat_link_entity.dart';
import 'package:al_mahhaba_school/features/chat/domain/entities/chat_screen.dart';
import 'package:al_mahhaba_school/features/excuses/domain/entities/excuse_details_entity.dart';
import 'package:al_mahhaba_school/features/excuses/presentation/excuse_args.dart';
import 'package:al_mahhaba_school/features/homework/presentation/homework_args.dart';

extension ChatLinkNavigation on BuildContext {
  /// Opens the screen a chat item leads to: a tab, a complaint, an excuse,
  /// or the homework it names (else the homework list) of the link's child (else
  /// [studentId], the item's).
  void openChatLink(ChatLinkEntity link, {int? studentId}) =>
      GoRouter.of(this).openChatLink(link, studentId: studentId);
}

extension ChatLinkRouting on GoRouter {
  /// [ChatLinkNavigation.openChatLink] on the router itself, for a tapped
  /// notification: it is handled above `MaterialApp.router`, where
  /// `GoRouter.of(context)` can't reach it.
  void openChatLink(ChatLinkEntity link, {int? studentId}) {
    switch (link.screen) {
      case ChatScreen.attendance:
        go(AppRoutes.attendance);
      // An excuse for the day it names (the one sent, if any), opened once
      // sent; Attendance without the day or its child.
      case ChatScreen.absence:
        final attendanceId = link.itemId;
        final childId = link.studentId ?? studentId;
        if (attendanceId == null || childId == null) {
          go(AppRoutes.attendance);
        } else {
          push<ExcuseDetailsEntity>(
            AppRoutes.absenceExcuseOf(childId, attendanceId),
          ).then((sent) {
            if (sent == null) return;
            push(
              AppRoutes.excuseDetailsOf(childId, sent.id),
              extra: ExcuseDetailsArgs(shown: sent),
            );
          });
        }
      // The excuse it names, on its own page; Attendance, where excuses
      // are, without its id or its child's.
      case ChatScreen.excuse:
        final excuseId = link.itemId;
        final childId = link.studentId ?? studentId;
        if (excuseId == null || childId == null) {
          go(AppRoutes.attendance);
        } else {
          push(AppRoutes.excuseDetailsOf(childId, excuseId));
        }
      case ChatScreen.results:
        go(AppRoutes.results);
      case ChatScreen.fees:
        go(AppRoutes.fees);
      case ChatScreen.complaint:
        final complaintId = link.itemId;
        push(
          complaintId == null
              ? AppRoutes.complaints
              : AppRoutes.complaintDetailsOf(complaintId),
        );
      // The homework it names, on its own page; the list without one.
      case ChatScreen.homework:
        final homeworkId = link.itemId;
        final childId = link.studentId ?? studentId;
        if (homeworkId == null) {
          push(AppRoutes.homework, extra: childId);
        } else {
          push(
            AppRoutes.homeworkDetailsOf(homeworkId),
            extra: HomeworkArgs(studentId: childId),
          );
        }
      case ChatScreen.announcements:
        push(AppRoutes.announcements, extra: link.studentId ?? studentId);
    }
  }
}
