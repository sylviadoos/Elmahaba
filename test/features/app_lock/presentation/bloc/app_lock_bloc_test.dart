import 'package:bloc_test/bloc_test.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import 'package:al_mahhaba_school/features/app_lock/domain/entities/unlock_result.dart';
import 'package:al_mahhaba_school/features/app_lock/presentation/bloc/app_lock_bloc.dart';
import 'package:al_mahhaba_school/features/app_lock/presentation/bloc/app_lock_effect.dart';
import 'package:al_mahhaba_school/features/app_lock/presentation/bloc/app_lock_intent.dart';
import 'package:al_mahhaba_school/features/app_lock/presentation/bloc/app_lock_state.dart';

import '../../app_lock_fixtures.dart';
import '../../app_lock_mocks.mocks.dart';

void main() {
  late MockGetAppLockUseCase getAppLock;
  late MockSetAppLockUseCase setAppLock;
  late MockHasScreenLockUseCase hasScreenLock;
  late MockUnlockAppUseCase unlockApp;

  const on = AppLockState(isSupported: true, isOn: true);
  const locked = AppLockState(isSupported: true, isOn: true, isLocked: true);
  const off = AppLockState(isSupported: true);

  void lockedFor(int? parentId, {bool isSupported = true}) => when(
    getAppLock(),
  ).thenReturn((isSupported: isSupported, lockedFor: parentId));

  void phoneSays(UnlockResult result) =>
      when(unlockApp(prompt)).thenAnswer((_) async => result);

  AppLockBloc build() =>
      AppLockBloc(getAppLock, setAppLock, hasScreenLock, unlockApp);

  setUp(() {
    getAppLock = MockGetAppLockUseCase();
    setAppLock = MockSetAppLockUseCase();
    hasScreenLock = MockHasScreenLockUseCase();
    unlockApp = MockUnlockAppUseCase();
    lockedFor(null);
    when(hasScreenLock()).thenAnswer((_) async => true);
  });

  group('as the app opens', () {
    blocTest<AppLockBloc, AppLockState>(
      'the parent kept on the phone turned it on: locked',
      setUp: () => lockedFor(7),
      build: build,
      act: (bloc) => bloc.add(const ParentSignedInIntent(7)),
      expect: () => [locked],
    );

    blocTest<AppLockBloc, AppLockState>(
      'turned on by someone else: off for this parent',
      setUp: () => lockedFor(3),
      build: build,
      act: (bloc) => bloc.add(const ParentSignedInIntent(7)),
      expect: () => [off],
    );

    blocTest<AppLockBloc, AppLockState>(
      'off: not locked',
      build: build,
      act: (bloc) => bloc.add(const ParentSignedInIntent(7)),
      expect: () => [off],
    );

    blocTest<AppLockBloc, AppLockState>(
      'no lock where the app can\'t be locked (the web, a desktop)',
      setUp: () => lockedFor(7, isSupported: false),
      build: build,
      act: (bloc) => bloc.add(const ParentSignedInIntent(7)),
      expect: () => [const AppLockState()],
    );
  });

  blocTest<AppLockBloc, AppLockState>(
    'logging in later doesn\'t lock: only the parent kept as the app opens',
    setUp: () => lockedFor(7),
    build: build,
    act: (bloc) => bloc
      ..add(const ParentSignedOutIntent())
      ..add(const ParentSignedInIntent(7)),
    expect: () => [off, on],
  );

  blocTest<AppLockBloc, AppLockState>(
    'signing out turns it off: the next parent turns it on for themselves',
    setUp: () => lockedFor(7),
    build: build,
    act: (bloc) => bloc
      ..add(const ParentSignedInIntent(7))
      ..add(const ParentSignedOutIntent()),
    expect: () => [locked, off],
    verify: (_) => verify(setAppLock(null)).called(1),
  );

  group('coming back to the app', () {
    var now = DateTime(2026, 12, 6, 8);

    /// The lock on and open, then away for [away].
    Future<AppLockState> awayFor(Duration away) =>
        withClock(Clock(() => now), () async {
          lockedFor(7);
          phoneSays(UnlockResult.unlocked);
          final bloc = build()
            ..add(const ParentSignedInIntent(7))
            ..add(const UnlockAppIntent(prompt));
          await pumpEventQueue();
          expect(bloc.state, on);

          bloc.add(const AppLeftIntent());
          await pumpEventQueue();
          now = now.add(away);
          bloc.add(const AppBackIntent());
          await pumpEventQueue();
          await bloc.close();
          return bloc.state;
        });

    test('after 5 minutes away: locked', () async {
      expect(await awayFor(const Duration(minutes: 5)), locked);
    });

    test('a moment away (a photo, the store, a call): still open', () async {
      expect(await awayFor(const Duration(minutes: 4, seconds: 59)), on);
    });

    test('lock off: never locked', () async {
      await withClock(Clock(() => now), () async {
        final bloc = build()
          ..add(const ParentSignedInIntent(7))
          ..add(const AppLeftIntent());
        await pumpEventQueue();
        now = now.add(const Duration(hours: 1));
        bloc.add(const AppBackIntent());
        await pumpEventQueue();
        expect(bloc.state, off);
        await bloc.close();
      });
    });
  });

  group('unlocking', () {
    blocTest<AppLockBloc, AppLockState>(
      'the phone knows the parent: open',
      setUp: () {
        lockedFor(7);
        phoneSays(UnlockResult.unlocked);
      },
      build: build,
      act: (bloc) => bloc
        ..add(const ParentSignedInIntent(7))
        ..add(const UnlockAppIntent(prompt)),
      expect: () => [locked, locked.copyWith(isAsking: true), on],
    );

    blocTest<AppLockBloc, AppLockState>(
      'cancelled: still locked, to try again',
      setUp: () {
        lockedFor(7);
        phoneSays(UnlockResult.notUnlocked);
      },
      build: build,
      act: (bloc) => bloc
        ..add(const ParentSignedInIntent(7))
        ..add(const UnlockAppIntent(prompt)),
      expect: () => [locked, locked.copyWith(isAsking: true), locked],
    );

    blocTest<AppLockBloc, AppLockState>(
      'too many tries: still locked, saying so',
      setUp: () {
        lockedFor(7);
        phoneSays(UnlockResult.tryLater);
      },
      build: build,
      act: (bloc) => bloc
        ..add(const ParentSignedInIntent(7))
        ..add(const UnlockAppIntent(prompt)),
      expect: () => [
        locked,
        locked.copyWith(isAsking: true),
        locked.copyWith(tryLater: true),
      ],
    );

    blocTest<AppLockBloc, AppLockState>(
      'the phone\'s screen lock was taken off: the lock goes off, open',
      setUp: () {
        lockedFor(7);
        phoneSays(UnlockResult.noScreenLock);
      },
      build: build,
      act: (bloc) => bloc
        ..add(const ParentSignedInIntent(7))
        ..add(const UnlockAppIntent(prompt)),
      expect: () => [locked, locked.copyWith(isAsking: true), off],
      verify: (_) => verify(setAppLock(null)).called(1),
    );

    blocTest<AppLockBloc, AppLockState>(
      'not locked: the phone isn\'t asked',
      build: build,
      act: (bloc) => bloc
        ..add(const ParentSignedInIntent(7))
        ..add(const UnlockAppIntent(prompt)),
      expect: () => [off],
      verify: (_) => verifyNever(unlockApp(any)),
    );
  });

  group('turning it on in Settings', () {
    blocTest<AppLockBloc, AppLockState>(
      'the phone knows the parent: on, for them',
      setUp: () => phoneSays(UnlockResult.unlocked),
      build: build,
      act: (bloc) => bloc
        ..add(const ParentSignedInIntent(7))
        ..add(const TurnLockOnIntent(prompt)),
      expect: () => [off, off.copyWith(isAsking: true), on],
      verify: (_) => verify(setAppLock(7)).called(1),
    );

    blocTest<AppLockBloc, AppLockState>(
      'cancelled: stays off',
      setUp: () => phoneSays(UnlockResult.notUnlocked),
      build: build,
      act: (bloc) => bloc
        ..add(const ParentSignedInIntent(7))
        ..add(const TurnLockOnIntent(prompt)),
      expect: () => [off, off.copyWith(isAsking: true), off],
      verify: (_) => verifyNever(setAppLock(any)),
    );

    test('a phone without a screen lock: off, set one up first', () async {
      when(hasScreenLock()).thenAnswer((_) async => false);
      final bloc = build()..add(const ParentSignedInIntent(7));
      final effects = <AppLockEffect>[];
      bloc.effects.listen(effects.add);

      bloc.add(const TurnLockOnIntent(prompt));
      await pumpEventQueue();

      expect(bloc.state, off);
      expect(effects, [isA<NoScreenLockEffect>()]);
      verifyNever(unlockApp(any));
      await bloc.close();
    });

    test('too many tries: off, try later', () async {
      phoneSays(UnlockResult.tryLater);
      final bloc = build()..add(const ParentSignedInIntent(7));
      final effects = <AppLockEffect>[];
      bloc.effects.listen(effects.add);

      bloc.add(const TurnLockOnIntent(prompt));
      await pumpEventQueue();

      expect(bloc.state, off);
      expect(effects, [isA<TryLaterEffect>()]);
      await bloc.close();
    });

    blocTest<AppLockBloc, AppLockState>(
      'no parent signed in: nothing',
      build: build,
      act: (bloc) => bloc.add(const TurnLockOnIntent(prompt)),
      expect: () => <AppLockState>[],
    );
  });

  blocTest<AppLockBloc, AppLockState>(
    'turning it off in Settings',
    setUp: () {
      lockedFor(7);
      phoneSays(UnlockResult.unlocked);
    },
    build: build,
    act: (bloc) => bloc
      ..add(const ParentSignedInIntent(7))
      ..add(const UnlockAppIntent(prompt))
      ..add(const TurnLockOffIntent()),
    skip: 3,
    expect: () => [off],
    verify: (_) => verify(setAppLock(null)).called(1),
  );
}
