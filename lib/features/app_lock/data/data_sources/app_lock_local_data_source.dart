/// The app lock kept on the phone.
abstract interface class AppLockLocalDataSource {
  /// The id of the parent who turned the lock on; null while it's off.
  int? get lockedFor;

  /// Keeps [parentId] as the parent the lock is on for; null forgets it.
  Future<void> saveLockedFor(int? parentId);
}
