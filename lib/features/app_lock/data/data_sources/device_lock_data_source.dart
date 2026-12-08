import 'package:al_mahhaba_school/features/app_lock/domain/entities/unlock_prompt_entity.dart';

/// The phone's own lock: its fingerprint, face, pattern, PIN or password.
abstract interface class DeviceLockDataSource {
  /// Android and iOS; false elsewhere (the web, a desktop).
  bool get isSupported;

  /// Whether the phone has a screen lock set up.
  Future<bool> hasScreenLock();

  /// Shows the phone's prompt. True when the parent passed it, false when
  /// they didn't; throws `LocalAuthException` (or a `PlatformException`)
  /// when it couldn't ask.
  Future<bool> authenticate(UnlockPromptEntity prompt);
}
