import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:mockito/mockito.dart';

import 'package:al_mahhaba_school/features/app_lock/data/repos/app_lock_repo_impl.dart';
import 'package:al_mahhaba_school/features/app_lock/domain/entities/unlock_result.dart';

import '../../app_lock_fixtures.dart';
import '../../app_lock_mocks.mocks.dart';

void main() {
  late MockAppLockLocalDataSource local;
  late MockDeviceLockDataSource device;
  late AppLockRepoImpl repo;

  setUp(() {
    local = MockAppLockLocalDataSource();
    device = MockDeviceLockDataSource();
    repo = AppLockRepoImpl(local, device);
  });

  test('who the lock is on for, and turning it on or off', () async {
    when(local.lockedFor).thenReturn(7);
    when(device.isSupported).thenReturn(true);

    expect(repo.lockedFor, 7);
    expect(repo.isSupported, isTrue);

    await repo.lockFor(9);
    await repo.lockFor(null);
    verifyInOrder([local.saveLockedFor(9), local.saveLockedFor(null)]);
  });

  test('a screen lock the phone can\'t say about: none', () async {
    when(device.hasScreenLock()).thenThrow(PlatformException(code: 'x'));

    expect(await repo.hasScreenLock(), isFalse);
  });

  group('unlock', () {
    void throws(Object error) =>
        when(device.authenticate(prompt)).thenThrow(error);

    test('passed, or not', () async {
      when(device.authenticate(prompt)).thenAnswer((_) async => true);
      expect(await repo.unlock(prompt), UnlockResult.unlocked);

      when(device.authenticate(prompt)).thenAnswer((_) async => false);
      expect(await repo.unlock(prompt), UnlockResult.notUnlocked);
    });

    test('cancelled, or closed by the system: not unlocked', () async {
      for (final code in [
        LocalAuthExceptionCode.userCanceled,
        LocalAuthExceptionCode.systemCanceled,
        LocalAuthExceptionCode.timeout,
        LocalAuthExceptionCode.authInProgress,
      ]) {
        throws(LocalAuthException(code: code));
        expect(
          await repo.unlock(prompt),
          UnlockResult.notUnlocked,
          reason: '$code',
        );
      }
    });

    test('a phone without any screen lock', () async {
      for (final code in [
        LocalAuthExceptionCode.noCredentialsSet,
        LocalAuthExceptionCode.noBiometricHardware,
        LocalAuthExceptionCode.noBiometricsEnrolled,
      ]) {
        throws(LocalAuthException(code: code));
        expect(
          await repo.unlock(prompt),
          UnlockResult.noScreenLock,
          reason: '$code',
        );
      }
    });

    test(
      'too many tries, the sensor busy, or any other error: later',
      () async {
        for (final error in [
          LocalAuthException(code: LocalAuthExceptionCode.temporaryLockout),
          LocalAuthException(code: LocalAuthExceptionCode.biometricLockout),
          LocalAuthException(
            code:
                LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable,
          ),
          PlatformException(code: 'x'),
          UnimplementedError(),
        ]) {
          throws(error);
          expect(
            await repo.unlock(prompt),
            UnlockResult.tryLater,
            reason: '$error',
          );
        }
      },
    );
  });
}
