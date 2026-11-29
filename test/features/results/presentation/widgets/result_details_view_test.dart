import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:al_mahhaba_school/config/l10n/translations/app_localizations.dart';
import 'package:al_mahhaba_school/features/results/data/models/result_details_model.dart';
import 'package:al_mahhaba_school/features/results/domain/entities/monthly_certificate_entity.dart';
import 'package:al_mahhaba_school/features/results/domain/entities/result_details_entity.dart';
import 'package:al_mahhaba_school/features/results/presentation/widgets/certificate_download_button.dart';
import 'package:al_mahhaba_school/features/results/presentation/widgets/final_result_card.dart';
import 'package:al_mahhaba_school/features/results/presentation/widgets/result_details_view.dart';

import '../../../../helpers/test_app.dart';
import '../../results_fixtures.dart';

/// [certificate] with nothing published on it yet.
MonthlyCertificateEntity blank({
  bool withMonths = false,
  bool withSubjects = false,
}) => MonthlyCertificateEntity(
  studentName: certificate.studentName,
  studentNameAr: certificate.studentNameAr,
  grade: certificate.grade,
  className: certificate.className,
  academicYear: certificate.academicYear,
  months: withMonths ? certificate.months : const [],
  subjects: withSubjects ? certificate.subjects : const [],
);

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  Future<void> pumpView(
    WidgetTester tester,
    MonthlyCertificateEntity? shown, {
    ResultDetailsEntity? result,
  }) async {
    tester.usePhoneScreen();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: SingleChildScrollView(
              child: ResultDetailsView(
                result: result ?? october,
                certificate: shown,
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

  bool offersDownload(WidgetTester tester) =>
      find.byType(CertificateDownloadButton).evaluate().isNotEmpty;

  testWidgets('marks published: the certificate can be downloaded', (
    tester,
  ) async {
    await pumpView(tester, certificate);

    expect(offersDownload(tester), isTrue);
    expect(find.text(l10n.downloadCertificate), findsOneWidget);
  });

  testWidgets('nothing on it yet: no download, it would save blank', (
    tester,
  ) async {
    await pumpView(tester, blank());

    expect(offersDownload(tester), isFalse);
  });

  testWidgets('months but no subjects marked: still nothing to download', (
    tester,
  ) async {
    await pumpView(tester, blank(withMonths: true));

    expect(offersDownload(tester), isFalse);
  });

  testWidgets('subjects but no month published: nothing to download', (
    tester,
  ) async {
    await pumpView(tester, blank(withSubjects: true));

    expect(offersDownload(tester), isFalse);
  });

  testWidgets("a term's result: no certificate at all", (tester) async {
    await pumpView(tester, null);

    expect(offersDownload(tester), isFalse);
  });

  group("a month's sheet", () {
    testWidgets('no final result, rank or percentage', (tester) async {
      await pumpView(tester, null);

      expect(find.byType(FinalResultCard), findsNothing);
      expect(find.text(l10n.finalResult), findsNothing);
    });

    testWidgets("a term's still has its final result", (tester) async {
      await pumpView(tester, null, result: firstTerm);

      expect(find.byType(FinalResultCard), findsOneWidget);
    });

    testWidgets('the subjects under their headings, in order', (tester) async {
      await pumpView(tester, null, result: sectionedMonth);

      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(top('المواد العادية'), lessThan(top('Arabic')));
      expect(top('Arabic'), lessThan(top('Math')));
      expect(top('Math'), lessThan(top('اللغات')));
      expect(top('اللغات'), lessThan(top('German')));
      // Not the counted / not counted groups of an older month.
      expect(find.text(l10n.countedInFinalResult), findsNothing);
      expect(find.text(l10n.notCountedInFinalResult), findsNothing);
    });

    testWidgets('each total, out of its maximum; a dash with no marks yet', (
      tester,
    ) async {
      await pumpView(tester, null, result: sectionedMonth);

      expect(find.text('Total'), findsOneWidget);
      expect(find.text('75 / 80', findRichText: true), findsOneWidget);
      expect(find.text('Total with Languages'), findsOneWidget);
      expect(find.text('— / 120', findRichText: true), findsOneWidget);
    });

    testWidgets('the school\'s Arabic on the right, its mark on the left; '
        'English the other way', (tester) async {
      final json = {
        ...sectionedMonthJson,
        'data': {
          ...sectionedMonthJson['data'] as Map<String, dynamic>,
          'total_columns': [
            {'name': 'المجموع', 'total': 75, 'max_total': 120},
            {'name': 'Total with Languages', 'total': 50, 'max_total': 80},
          ],
        },
      };
      await pumpView(tester, null, result: ResultDetailsModel.fromJson(json));

      double left(Finder finder) => tester.getCenter(finder).dx;
      expect(
        left(find.text('المجموع')),
        greaterThan(left(find.text('75 / 120', findRichText: true))),
      );
      expect(
        left(find.text('Total with Languages')),
        lessThan(left(find.text('50 / 80', findRichText: true))),
      );
      // The Arabic title too, with its month on the left.
      expect(
        left(find.text('نتيجة شهر أكتوبر')),
        greaterThan(left(find.text('October'))),
      );
    });

    testWidgets("the subjects' totals hidden: no mark after a subject, its "
        'parts still there', (tester) async {
      await pumpView(tester, null, result: sectionedMonth);

      expect(find.text('36 / 40', findRichText: true), findsNothing);
      expect(find.text('39 / 40', findRichText: true), findsNothing);
      // The first subject is open: its parts show.
      expect(find.text('Monthly exam'), findsOneWidget);
      expect(find.text('13 / 15', findRichText: true), findsOneWidget);
    });

    testWidgets('more than one subject open at once; tapping an open one '
        'closes only it', (tester) async {
      await pumpView(tester, null, result: sectionedMonth);

      // Arabic is open at first; opening Math leaves it open.
      expect(find.text('13 / 15', findRichText: true), findsOneWidget);
      await tester.tap(find.text('Math'));
      await tester.pumpAndSettle();
      expect(find.text('13 / 15', findRichText: true), findsOneWidget);
      expect(find.text('15 / 15', findRichText: true), findsOneWidget);

      // And German, under another heading.
      await tester.ensureVisible(find.text('German'));
      await tester.tap(find.text('German'));
      await tester.pumpAndSettle();
      expect(find.text('Monthly exam'), findsNWidgets(3));

      // Closing Arabic closes it alone.
      await tester.ensureVisible(find.text('Arabic'));
      await tester.tap(find.text('Arabic'));
      await tester.pumpAndSettle();
      expect(find.text('13 / 15', findRichText: true), findsNothing);
      expect(find.text('15 / 15', findRichText: true), findsOneWidget);
      expect(find.text('Monthly exam'), findsNWidgets(2));
    });

    testWidgets("an older month: each subject's total, no totals card, and "
        'nothing about a final result it has no more', (tester) async {
      await pumpView(tester, null);

      expect(find.text('Total'), findsNothing);
      expect(find.text(l10n.subjects), findsOneWidget);
      expect(find.text(l10n.otherSubjects), findsOneWidget);
      expect(find.text(l10n.countedInFinalResult), findsNothing);
      expect(find.text(l10n.notCountedInFinalResult), findsNothing);
      expect(find.text('38 / 40', findRichText: true), findsOneWidget);
    });

    testWidgets("a term's still says what counts in its final result", (
      tester,
    ) async {
      await pumpView(tester, null, result: firstTerm);

      expect(find.text(l10n.countedInFinalResult), findsOneWidget);
      expect(find.text(l10n.notCountedInFinalResult), findsOneWidget);
    });
  });
}
