import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:local_auth/local_auth.dart';

import 'package:al_mahhaba_school/features/app_lock/data/data_sources/app_lock_local_data_source.dart';
import 'package:al_mahhaba_school/features/app_lock/data/data_sources/device_lock_data_source.dart';
import 'package:al_mahhaba_school/features/app_lock/domain/entities/unlock_prompt_entity.dart';
import 'package:al_mahhaba_school/features/app_lock/domain/entities/unlock_result.dart';
import 'package:al_mahhaba_school/features/app_lock/domain/repos/app_lock_repo.dart';

@LazySingleton(as: AppLockRepo)
class AppLockRepoImpl implements AppLockRepo {
  AppLockRepoImpl(this._local, this._device);

  final AppLockLocalDataSource _local;
  final DeviceLockDataSource _device;

  @override
  bool get isSupported => _device.isSupported;

  @override
  int? get lockedFor => _local.lockedFor;

  @override
  Future<void> lockFor(int? parentId) async {
    try {
      await _local.saveLockedFor(parentId);
    } on Object catch (e) {
      debugPrint('App lock: $e');
    }
  }

  @override
  Future<bool> hasScreenLock() async {
    try {
      return await _device.hasScreenLock();
    } on Object catch (e) {
      debugPrint('App lock: $e');
      return false;
    }
  }

  @override
  Future<UnlockResult> unlock(UnlockPromptEntity prompt) async {
    try {
      return await _device.authenticate(prompt)
          ? UnlockResult.unlocked
          : UnlockResult.notUnlocked;
    } on LocalAuthException catch (e) {
      return switch (e.code) {
        LocalAuthExceptionCode.noCredentialsSet ||
        LocalAuthExceptionCode.noBiometricHardware ||
        LocalAuthExceptionCode.noBiometricsEnrolled =>
          // Asked with the pattern or PIN allowed: these come only from a
          // phone without any screen lock.
          UnlockResult.noScreenLock,
        LocalAuthExceptionCode.temporaryLockout ||
        LocalAuthExceptionCode.biometricLockout ||
        LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable =>
          UnlockResult.tryLater,
        _ => UnlockResult.notUnlocked,
      };
    } on PlatformException catch (e) {
      debugPrint('App lock: $e');
      return UnlockResult.tryLater;
    } on Object catch (e) {
      // No plugin (a platform without one): nothing to unlock with.
      debugPrint('App lock: $e');
      return UnlockResult.tryLater;
    }
  }
}
