import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:al_mahhaba_school/config/routes/app_routes.dart';
import 'package:al_mahhaba_school/features/chat/domain/entities/chat_link_entity.dart';
import 'package:al_mahhaba_school/features/chat/domain/entities/chat_screen.dart';
import 'package:al_mahhaba_school/features/chat/presentation/extensions/chat_link_navigation.dart';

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

  testWidgets('an absence: Attendance, as before', (tester) async {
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
}
