import 'package:flutter/widgets.dart';

import 'package:al_mahhaba_school/core/extensions/context_extensions.dart';
import 'package:al_mahhaba_school/features/app_lock/domain/entities/unlock_prompt_entity.dart';

extension UnlockPrompt on BuildContext {
  /// The phone's unlock prompt, in the app's language.
  UnlockPromptEntity get unlockPrompt => UnlockPromptEntity(
    title: l10n.unlockAppPromptTitle,
    reason: l10n.unlockAppPromptReason,
    cancel: l10n.cancel,
  );
}
