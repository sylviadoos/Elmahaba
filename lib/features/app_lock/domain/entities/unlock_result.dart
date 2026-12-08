/// How asking the phone to unlock the app (fingerprint, face, or its own
/// screen lock) went.
enum UnlockResult {
  /// The parent is who the phone knows.
  unlocked,

  /// Not this time: cancelled, a finger it didn't know, the prompt closed
  /// by the system… The parent can try again.
  notUnlocked,

  /// The phone has no screen lock at all, so there's nothing to unlock
  /// with.
  noScreenLock,

  /// The phone isn't asking for now (too many tries, the sensor busy…):
  /// its pattern or PIN, or again in a moment.
  tryLater,
}
