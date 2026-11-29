import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:al_mahhaba_school/config/l10n/translations/app_localizations.dart';
import 'package:al_mahhaba_school/features/children/presentation/widgets/child_picker_sheet.dart';

import '../../../../helpers/test_app.dart';
import '../../children_fixtures.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  /// "Choose a child" over Omar (enrolled) and Mona (withdrawn), Omar
  /// shown; [picked] gets what it pops.
  Future<void> openSheet(
    WidgetTester tester,
    void Function(int?) picked,
  ) async {
    tester.usePhoneScreen();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () async => picked(
                await ChildPickerSheet.show(
                  context,
                  children: [omarEnrolled, monaWithdrawn],
                  selected: 0,
                ),
              ),
              child: const Text('Pick'),
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(TestApp(router: router));
    await tester.tap(find.text('Pick'));
    await tester.pumpAndSettle();
  }

  testWidgets('a withdrawn child: listed, marked so, and not opened', (
    tester,
  ) async {
    int? result = -99;
    await openSheet(tester, (index) => result = index);

    expect(find.text(monaWithdrawn.name), findsOneWidget);
    expect(find.text(l10n.withdrawn), findsOneWidget);

    await tester.tap(find.text(monaWithdrawn.name));
    await tester.pumpAndSettle();

    // Still open: nothing picked.
    expect(find.text(l10n.chooseChild), findsOneWidget);
    expect(result, -99);
  });

  testWidgets('an enrolled one is picked as before', (tester) async {
    int? result;
    await openSheet(tester, (index) => result = index);

    await tester.tap(find.text(omarEnrolled.name));
    await tester.pumpAndSettle();

    expect(result, 0);
  });
}
