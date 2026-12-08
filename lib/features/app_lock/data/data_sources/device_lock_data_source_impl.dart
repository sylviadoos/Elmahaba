import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:local_auth_darwin/local_auth_darwin.dart';

import 'package:al_mahhaba_school/features/app_lock/data/data_sources/device_lock_data_source.dart';
import 'package:al_mahhaba_school/features/app_lock/domain/entities/unlock_prompt_entity.dart';

@LazySingleton(as: DeviceLockDataSource)
class DeviceLockDataSourceImpl implements DeviceLockDataSource {
  DeviceLockDataSourceImpl(this._auth);

  final LocalAuthentication _auth;

  @override
  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Future<bool> hasScreenLock() async =>
      isSupported && await _auth.isDeviceSupported();

  @override
  Future<bool> authenticate(UnlockPromptEntity prompt) => _auth.authenticate(
    localizedReason: prompt.reason,
    authMessages: [
      AndroidAuthMessages(
        signInTitle: prompt.title,
        signInHint: '',
        cancelButton: prompt.cancel,
      ),
      IOSAuthMessages(cancelButton: prompt.cancel),
    ],
    // The pattern, PIN or password too: a phone without a fingerprint, or
    // one that stopped taking it after too many tries, still opens it.
    biometricOnly: false,
    // No "Confirm" after a face is recognized: it's the parent's phone.
    sensitiveTransaction: false,
  );
}
