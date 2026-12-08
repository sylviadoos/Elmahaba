import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:al_mahhaba_school/config/l10n/translations/app_localizations.dart';
import 'package:al_mahhaba_school/features/chat/domain/entities/chat_item_entity.dart';
import 'package:al_mahhaba_school/features/chat/domain/entities/chat_link_entity.dart';
import 'package:al_mahhaba_school/features/chat/domain/entities/chat_scope.dart';
import 'package:al_mahhaba_school/features/chat/domain/entities/chat_screen.dart';
import 'package:al_mahhaba_school/features/chat/domain/entities/chat_sender.dart';
import 'package:al_mahhaba_school/features/chat/presentation/widgets/chat_automated_note.dart';
import 'package:al_mahhaba_school/features/chat/presentation/widgets/chat_school_item.dart';

import '../../../../helpers/test_app.dart';

/// Attendance taken, as the system records it in the chat.
ChatItemEntity _attendance({
  bool isAutomated = true,
  String? note,
  ChatLinkEntity link = const ChatLinkEntity(screen: ChatScreen.attendance),
}) => ChatItemEntity(
  key: 'event:33',
  sender: ChatSender.school,
  sentAt: DateTime(2026, 11, 30, 14, 50),
  scope: ChatScope.private,
  title: 'Attendance recorded',
  text: 'Present on 2026-11-30.',
  isRead: true,
  isEdited: false,
  isDeleted: false,
  canReply: false,
  link: link,
  isAutomated: isAutomated,
  automatedNote: note,
);

void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  Future<void> pump(
    WidgetTester tester,
    ChatItemEntity item, {
    ValueChanged<ChatLinkEntity>? onOpenLink,
  }) async {
    tester.usePhoneScreen();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: SingleChildScrollView(
              child: ChatSchoolItem(
                item: item,
                onOpenLink: onOpenLink ?? (_) {},
              ),
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(TestApp(router: router));
    await tester.pumpAndSettle();
  }

  /// The pill over the card.
  String chip(WidgetTester tester) => tester
      .widgetList<Text>(find.byType(Text))
      .map((text) => text.data ?? '')
      .firstWhere((text) => text.contains(' · '));

  testWidgets('an automatic notice: said so over it, and the school\'s '
      'words under it', (tester) async {
    await pump(
      tester,
      _attendance(note: 'An automatic message, not a reply to you.'),
    );

    expect(chip(tester), startsWith(en.chatAutomated));
    expect(chip(tester), isNot(contains(en.chatPrivate)));
    expect(
      find.text('An automatic message, not a reply to you.'),
      findsOneWidget,
    );
  });

  testWidgets('automatic, the school saying nothing of it: the app\'s words', (
    tester,
  ) async {
    await pump(tester, _attendance());

    expect(find.text(en.chatAutomatedNote), findsOneWidget);
  });

  testWidgets('from someone at the school: as before, no note', (tester) async {
    await pump(tester, _attendance(isAutomated: false));

    expect(chip(tester), startsWith(en.chatPrivate));
    expect(find.byType(ChatAutomatedNote), findsNothing);
  });

  testWidgets('an absence: "View absence" opens Attendance, "Submit excuse" '
      'the excuse for that day', (tester) async {
    const absence = ChatLinkEntity(
      screen: ChatScreen.absence,
      studentId: 1208,
      itemId: 5521,
    );
    final opened = <ChatLinkEntity>[];
    await pump(tester, _attendance(link: absence), onOpenLink: opened.add);

    expect(find.text(en.viewAttendance), findsNothing);
    await tester.tap(find.text(en.viewAbsence));
    await tester.tap(find.text(en.submitExcuse));

    expect(opened, const [
      ChatLinkEntity(
        screen: ChatScreen.attendance,
        studentId: 1208,
        itemId: 5521,
      ),
      absence,
    ]);
  });

  testWidgets('any other link: its one button', (tester) async {
    await pump(tester, _attendance());

    expect(find.text(en.viewAttendance), findsOneWidget);
    expect(find.text(en.viewAbsence), findsNothing);
    expect(find.text(en.submitExcuse), findsNothing);
  });
}
