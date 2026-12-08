import 'package:injectable/injectable.dart';

import 'package:al_mahhaba_school/features/app_lock/domain/entities/unlock_prompt_entity.dart';
import 'package:al_mahhaba_school/features/app_lock/domain/entities/unlock_result.dart';
import 'package:al_mahhaba_school/features/app_lock/domain/repos/app_lock_repo.dart';

/// Asks the phone's fingerprint, face or screen lock who's holding it:
/// `switch (await unlockApp(prompt)) { … }`
@lazySingleton
class UnlockAppUseCase {
  UnlockAppUseCase(this._repo);

  final AppLockRepo _repo;

  Future<UnlockResult> call(UnlockPromptEntity prompt) => _repo.unlock(prompt);
}
