import 'package:al_mahhaba_school/features/app_lock/domain/entities/unlock_prompt_entity.dart';
import 'package:al_mahhaba_school/features/app_lock/domain/entities/unlock_result.dart';

/// The app lock: turned on by a parent in Settings, on this phone only.
/// Never throws.
abstract interface class AppLockRepo {
  /// Whether the app can be locked on this platform at all: Android and
  /// iOS. No lock elsewhere (the web, a desktop).
  bool get isSupported;

  /// The parent who turned the lock on (their id); null while it's off.
  int? get lockedFor;

  /// Turns the lock on for the parent with [parentId], or off (null).
  Future<void> lockFor(int? parentId);

  /// Whether the phone has a screen lock to unlock the app with:
  /// a fingerprint, a face, a pattern, a PIN or a password.
  Future<bool> hasScreenLock();

  /// Asks the phone who's holding it: a fingerprint or a face, else its
  /// pattern, PIN or password.
  Future<UnlockResult> unlock(UnlockPromptEntity prompt);
}
