import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:al_mahhaba_school/config/l10n/translations/app_localizations.dart';
import 'package:al_mahhaba_school/features/complaints/presentation/extensions/complaint_labels.dart';

void main() {
  /// [at]'s date and time, as [locale] shows it.
  Future<String> labelIn(
    WidgetTester tester,
    String locale,
    DateTime at,
  ) async {
    late String label;
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            label = at.dateTimeLabel(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    return label;
  }

  testWidgets('12-hour, as on the school portal: the afternoon is PM', (
    tester,
  ) async {
    expect(
      await labelIn(tester, 'en', DateTime(2026, 11, 3, 15, 5)),
      '3 Nov 2026, 3:05 PM',
    );
  });

  testWidgets('the morning is AM, with no leading zero', (tester) async {
    expect(
      await labelIn(tester, 'en', DateTime(2026, 11, 3, 9, 15)),
      '3 Nov 2026, 9:15 AM',
    );
  });

  testWidgets('in Arabic: م for the afternoon', (tester) async {
    final label = await labelIn(tester, 'ar', DateTime(2026, 11, 3, 15, 5));

    expect(label, contains('م'));
    expect(label, isNot(contains('15')));
  });
}
