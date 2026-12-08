import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:al_mahhaba_school/config/routes/app_routes.dart';
import 'package:al_mahhaba_school/features/chat/domain/entities/chat_link_entity.dart';
import 'package:al_mahhaba_school/features/chat/domain/entities/chat_screen.dart';
import 'package:al_mahhaba_school/features/chat/presentation/extensions/chat_link_navigation.dart';
import 'package:al_mahhaba_school/features/excuses/domain/entities/excuse_details_entity.dart';
import 'package:al_mahhaba_school/features/excuses/domain/entities/excuse_status.dart';

/// As the school has it once sent.
const _sent = ExcuseDetailsEntity(
  id: 37,
  attendanceId: 5521,
  status: ExcuseStatus.submitted,
  submittedByYou: true,
  canAddDocuments: false,
  maxDocuments: 5,
);

void main() {
  /// The chat, with Attendance and an excuse's page behind it, each saying
  /// where it is; tapping the chat's button opens [link].
  Future<void> tapLink(
    WidgetTester tester,
    ChatLinkEntity link, {
    int? studentId,
  }) async {
    final router = GoRouter(
      initialLocation: '/chat',
      routes: [
        GoRoute(
          path: '/chat',
          builder: (context, _) => TextButton(
            onPressed: () => context.openChatLink(link, studentId: studentId),
            child: const Text('Open'),
          ),
        ),
        GoRoute(
          path: AppRoutes.attendance,
          builder: (_, _) => const Text('Attendance'),
        ),
        // The form for an absence: "Send" pops the excuse, as sent.
        GoRoute(
          path: AppRoutes.absenceExcuse,
          builder: (context, state) => TextButton(
            onPressed: () => context.pop(_sent),
            child: Text(
              'Excuse for '
              '${state.pathParameters['id']} '
              'of ${state.pathParameters['childId']}',
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.excuseDetails,
          builder: (_, state) => Text(
            'Excuse ${state.pathParameters['id']} '
            'of ${state.pathParameters['childId']}',
          ),
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets('an excuse: its own page, for its child', (tester) async {
    await tapLink(
      tester,
      const ChatLinkEntity(
        screen: ChatScreen.excuse,
        studentId: 1208,
        itemId: 37,
      ),
    );

    expect(find.text('Excuse 37 of 1208'), findsOneWidget);
  });

  testWidgets('an excuse naming no child: the chat item\'s', (tester) async {
    await tapLink(
      tester,
      const ChatLinkEntity(screen: ChatScreen.excuse, itemId: 37),
      studentId: 1209,
    );

    expect(find.text('Excuse 37 of 1209'), findsOneWidget);
  });

  testWidgets('an excuse without its id: Attendance, where excuses are', (
    tester,
  ) async {
    await tapLink(
      tester,
      const ChatLinkEntity(screen: ChatScreen.excuse, studentId: 1208),
    );

    expect(find.text('Attendance'), findsOneWidget);
  });

  testWidgets('a day recorded: Attendance, as before', (tester) async {
    await tapLink(
      tester,
      const ChatLinkEntity(
        screen: ChatScreen.attendance,
        studentId: 1208,
        itemId: 5521,
      ),
    );

    expect(find.text('Attendance'), findsOneWidget);
  });

  testWidgets('an absence: the excuse for that day, of its child', (
    tester,
  ) async {
    await tapLink(
      tester,
      const ChatLinkEntity(
        screen: ChatScreen.absence,
        studentId: 1208,
        itemId: 5521,
      ),
    );

    expect(find.text('Excuse for 5521 of 1208'), findsOneWidget);
  });

  testWidgets('the excuse sent for it: opened', (tester) async {
    await tapLink(
      tester,
      const ChatLinkEntity(screen: ChatScreen.absence, itemId: 5521),
      studentId: 1209,
    );

    await tester.tap(find.text('Excuse for 5521 of 1209'));
    await tester.pumpAndSettle();

    expect(find.text('Excuse 37 of 1209'), findsOneWidget);
  });

  testWidgets('an absence without its record: Attendance', (tester) async {
    await tapLink(
      tester,
      const ChatLinkEntity(screen: ChatScreen.absence, studentId: 1208),
    );

    expect(find.text('Attendance'), findsOneWidget);
  });
}
