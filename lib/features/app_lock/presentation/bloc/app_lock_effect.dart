/// What happens once on turning the lock on, from `AppLockBloc` to
/// Settings.
sealed class AppLockEffect {
  const AppLockEffect();
}

/// The phone has no screen lock to lock the app with: set one up first.
final class NoScreenLockEffect extends AppLockEffect {
  const NoScreenLockEffect();
}

/// The phone didn't ask, for now (too many tries…).
final class TryLaterEffect extends AppLockEffect {
  const TryLaterEffect();
}
