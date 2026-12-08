import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mockito/mockito.dart';

import 'package:al_mahhaba_school/config/l10n/translations/app_localizations.dart';
import 'package:al_mahhaba_school/config/theme/app_theme.dart';
import 'package:al_mahhaba_school/core/base/base_state.dart';
import 'package:al_mahhaba_school/core/widgets/screen_util_scope.dart';
import 'package:al_mahhaba_school/features/app_lock/domain/entities/unlock_prompt_entity.dart';
import 'package:al_mahhaba_school/features/app_lock/domain/entities/unlock_result.dart';
import 'package:al_mahhaba_school/features/app_lock/presentation/bloc/app_lock_bloc.dart';
import 'package:al_mahhaba_school/features/app_lock/presentation/widgets/app_lock_gate.dart';
import 'package:al_mahhaba_school/features/auth/domain/entities/parent_entity.dart';
import 'package:al_mahhaba_school/features/auth/presentation/view_model/parent_state.dart';
import 'package:al_mahhaba_school/features/auth/presentation/view_model/parent_view_model.dart';

import '../../../../helpers/test_app.dart';
import '../../../auth/auth_fixtures.dart' show parent;
import '../../app_lock_mocks.mocks.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  late MockParentViewModel parentViewModel;
  late StreamController<ParentState> parentChanges;
  late MockGetAppLockUseCase getAppLock;
  late MockSetAppLockUseCase setAppLock;
  late MockHasScreenLockUseCase hasScreenLock;
  late MockUnlockAppUseCase unlockApp;
  late GoRouter router;

  final signedIn = BaseState.success(parent);

  void lockedFor(int? parentId) =>
      when(getAppLock()).thenReturn((isSupported: true, lockedFor: parentId));

  void phoneSays(UnlockResult result) =>
      when(unlockApp(any)).thenAnswer((_) async => result);

  setUp(() {
    parentViewModel = MockParentViewModel();
    parentChanges = StreamController.broadcast();
    addTearDown(parentChanges.close);
    when(parentViewModel.stream).thenAnswer((_) => parentChanges.stream);
    getAppLock = MockGetAppLockUseCase();
    setAppLock = MockSetAppLockUseCase();
    hasScreenLock = MockHasScreenLockUseCase();
    unlockApp = MockUnlockAppUseCase();
    lockedFor(parent.id);
    phoneSays(UnlockResult.notUnlocked);
  });

  void becomes(ParentState state) {
    when(parentViewModel.state).thenReturn(state);
    parentChanges.add(state);
  }

  /// The app, as `app.dart` builds it, on Home ([who] using it), with
  /// Chat under it to open.
  Future<void> pumpApp(WidgetTester tester, {ParentState? who}) async {
    tester.usePhoneScreen();
    when(parentViewModel.state).thenReturn(who ?? signedIn);
    router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Center(child: Text('Home'))),
          routes: [
            GoRoute(
              path: 'chat',
              builder: (_, _) =>
                  const Scaffold(body: Center(child: Text('Chat'))),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ScreenUtilScope(
        child: MultiBlocProvider(
          providers: [
            BlocProvider<ParentViewModel>.value(value: parentViewModel),
            BlocProvider(
              create: (_) =>
                  AppLockBloc(getAppLock, setAppLock, hasScreenLock, unlockApp),
            ),
          ],
          child: Builder(
            builder: (_) => MaterialApp.router(
              theme: AppTheme.light(const Locale('en')),
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: router,
              builder: (context, child) =>
                  AppLockGate(router: router, child: child!),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  bool locked(WidgetTester tester) =>
      find.text(en.appLockedTitle).hitTestable().evaluate().isNotEmpty;

  testWidgets('on: the app opens locked, and the phone is asked at once', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(locked(tester), isTrue);
    expect(
      find.text(en.appLockHello(parent.name.split(' ').first)),
      findsOneWidget,
    );
    // The page under it can't be reached.
    expect(find.text('Home').hitTestable(), findsNothing);
    final asked = verify(unlockApp(captureAny)).captured;
    expect(asked, [
      UnlockPromptEntity(
        title: en.unlockAppPromptTitle,
        reason: en.unlockAppPromptReason,
        cancel: en.cancel,
      ),
    ]);
  });

  testWidgets('the phone knows the parent: the app, as it was', (tester) async {
    phoneSays(UnlockResult.unlocked);
    await pumpApp(tester);

    expect(locked(tester), isFalse);
    expect(find.text('Home').hitTestable(), findsOneWidget);
  });

  testWidgets('cancelled: still locked, not asked again until "Unlock"', (
    tester,
  ) async {
    await pumpApp(tester);
    // Its prompt closing brings the app back in front.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(locked(tester), isTrue);
    verify(unlockApp(any)).called(1);

    phoneSays(UnlockResult.unlocked);
    await tester.tap(find.text(en.unlockApp));
    await tester.pumpAndSettle();

    expect(locked(tester), isFalse);
    verify(unlockApp(any)).called(1);
  });

  testWidgets('too many tries: says so, still locked', (tester) async {
    phoneSays(UnlockResult.tryLater);
    await pumpApp(tester);

    expect(locked(tester), isTrue);
    expect(find.text(en.appLockTryLater), findsOneWidget);
  });

  testWidgets('back on the lock screen leaves the app, not the page under it', (
    tester,
  ) async {
    await pumpApp(tester);
    router.go('/chat');
    await tester.pumpAndSettle();
    var leftTheApp = false;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.pop') leftTheApp = true;
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(leftTheApp, isTrue);
    expect(router.state.uri.path, '/chat');
  });

  testWidgets('away 5 minutes: locked on coming back, and asked again', (
    tester,
  ) async {
    /// The app left for [time], then back. (The test's clock follows
    /// the time pumped.)
    Future<void> awayFor(Duration time) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await tester.pump(time);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
    }

    phoneSays(UnlockResult.unlocked);
    await pumpApp(tester);
    expect(locked(tester), isFalse);

    await awayFor(const Duration(minutes: 1));
    expect(locked(tester), isFalse, reason: 'a moment away');

    phoneSays(UnlockResult.notUnlocked);
    await awayFor(const Duration(minutes: 5));
    expect(locked(tester), isTrue);
    verify(unlockApp(any)).called(2);
  });

  testWidgets('off: never locked', (tester) async {
    lockedFor(null);
    await pumpApp(tester);

    expect(locked(tester), isFalse);
    verifyNever(unlockApp(any));
  });

  testWidgets('a visitor: never locked', (tester) async {
    await pumpApp(tester, who: const BaseState<ParentEntity>.initial());

    expect(locked(tester), isFalse);
  });

  testWidgets('signed out (the session ended…): the lock off, and gone', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(locked(tester), isTrue);

    becomes(const BaseState<ParentEntity>.initial());
    await tester.pumpAndSettle();

    expect(locked(tester), isFalse);
    verify(setAppLock(null)).called(1);
  });
}
