import 'package:injectable/injectable.dart';

import 'package:al_mahhaba_school/features/app_lock/domain/repos/app_lock_repo.dart';

/// Whether the phone has a screen lock (fingerprint, face, pattern, PIN…)
/// to lock the app with: `if (await hasScreenLock()) …`
@lazySingleton
class HasScreenLockUseCase {
  HasScreenLockUseCase(this._repo);

  final AppLockRepo _repo;

  Future<bool> call() => _repo.hasScreenLock();
}
