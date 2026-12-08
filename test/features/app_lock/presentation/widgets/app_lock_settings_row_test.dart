import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mockito/mockito.dart';

import 'package:al_mahhaba_school/config/l10n/translations/app_localizations.dart';
import 'package:al_mahhaba_school/features/app_lock/domain/entities/unlock_result.dart';
import 'package:al_mahhaba_school/features/app_lock/presentation/bloc/app_lock_bloc.dart';
import 'package:al_mahhaba_school/features/app_lock/presentation/bloc/app_lock_intent.dart';
import 'package:al_mahhaba_school/features/app_lock/presentation/widgets/app_lock_settings_row.dart';

import '../../../../helpers/test_app.dart';
import '../../app_lock_mocks.mocks.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  late MockGetAppLockUseCase getAppLock;
  late MockSetAppLockUseCase setAppLock;
  late MockHasScreenLockUseCase hasScreenLock;
  late MockUnlockAppUseCase unlockApp;
  late AppLockBloc bloc;

  void canLock({required bool isSupported}) => when(
    getAppLock(),
  ).thenReturn((isSupported: isSupported, lockedFor: null));

  void phoneSays(UnlockResult result) =>
      when(unlockApp(any)).thenAnswer((_) async => result);

  setUp(() {
    getAppLock = MockGetAppLockUseCase();
    setAppLock = MockSetAppLockUseCase();
    hasScreenLock = MockHasScreenLockUseCase();
    unlockApp = MockUnlockAppUseCase();
    canLock(isSupported: true);
    when(hasScreenLock()).thenAnswer((_) async => true);
  });

  /// Settings with the row, parent 7 signed in.
  Future<void> pump(WidgetTester tester) async {
    tester.usePhoneScreen();
    bloc = AppLockBloc(getAppLock, setAppLock, hasScreenLock, unlockApp)
      ..add(const ParentSignedInIntent(7));
    addTearDown(bloc.close);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: AppLockSettingsRow()),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      TestApp(
        router: router,
        providers: [BlocProvider<AppLockBloc>.value(value: bloc)],
      ),
    );
    await tester.pumpAndSettle();
  }

  bool isOn(WidgetTester tester) =>
      tester.widget<Switch>(find.byType(Switch)).value;

  testWidgets('off at first; on once the phone knows the parent', (
    tester,
  ) async {
    phoneSays(UnlockResult.unlocked);
    await pump(tester);
    expect(find.text(en.appLock), findsOneWidget);
    expect(isOn(tester), isFalse);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(isOn(tester), isTrue);
    verify(setAppLock(7)).called(1);

    // Tapping the row turns it off.
    await tester.tap(find.text(en.appLock));
    await tester.pumpAndSettle();

    expect(isOn(tester), isFalse);
    verify(setAppLock(null)).called(1);
  });

  testWidgets('cancelled: stays off', (tester) async {
    phoneSays(UnlockResult.notUnlocked);
    await pump(tester);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(isOn(tester), isFalse);
    verifyNever(setAppLock(any));
  });

  testWidgets('a phone without a screen lock: off, and set one up first', (
    tester,
  ) async {
    when(hasScreenLock()).thenAnswer((_) async => false);
    await pump(tester);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(isOn(tester), isFalse);
    expect(find.text(en.appLockNoScreenLock), findsOneWidget);
  });

  testWidgets('too many tries: off, and try later', (tester) async {
    phoneSays(UnlockResult.tryLater);
    await pump(tester);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(isOn(tester), isFalse);
    expect(find.text(en.appLockTryLater), findsOneWidget);
  });

  testWidgets('where the app can\'t be locked (the web, a desktop): no row', (
    tester,
  ) async {
    canLock(isSupported: false);
    await pump(tester);

    expect(find.text(en.appLock), findsNothing);
  });
}
