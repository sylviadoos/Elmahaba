import 'package:al_mahhaba_school/features/app_lock/domain/entities/unlock_prompt_entity.dart';

/// What changes the app lock, sent to `AppLockBloc`.
sealed class AppLockIntent {
  const AppLockIntent();
}

/// A parent is signed in: as the app opens (the one kept on the phone), or
/// on logging in.
final class ParentSignedInIntent extends AppLockIntent {
  const ParentSignedInIntent(this.parentId);

  final int parentId;
}

/// No parent any more (log out, the session ended, the account deleted):
/// the lock goes off — the next parent turns it on for themselves.
final class ParentSignedOutIntent extends AppLockIntent {
  const ParentSignedOutIntent();
}

/// The app went to the background.
final class AppLeftIntent extends AppLockIntent {
  const AppLeftIntent();
}

/// The app is back in front: locked if it was away long enough.
final class AppBackIntent extends AppLockIntent {
  const AppBackIntent();
}

/// "Unlock" on the lock screen (or the screen just showing): the phone's
/// prompt.
final class UnlockAppIntent extends AppLockIntent {
  const UnlockAppIntent(this.prompt);

  final UnlockPromptEntity prompt;
}

/// Turned on in Settings: the phone's prompt first, so the parent shows
/// it's theirs and that it opens.
final class TurnLockOnIntent extends AppLockIntent {
  const TurnLockOnIntent(this.prompt);

  final UnlockPromptEntity prompt;
}

/// Turned off in Settings.
final class TurnLockOffIntent extends AppLockIntent {
  const TurnLockOffIntent();
}
