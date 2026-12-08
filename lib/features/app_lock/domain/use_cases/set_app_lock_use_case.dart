import 'package:injectable/injectable.dart';

import 'package:al_mahhaba_school/features/app_lock/domain/repos/app_lock_repo.dart';

/// Turns the app lock on for a parent, or off:
/// `await setAppLock(parent.id);` / `await setAppLock(null);`
@lazySingleton
class SetAppLockUseCase {
  SetAppLockUseCase(this._repo);

  final AppLockRepo _repo;

  Future<void> call(int? parentId) => _repo.lockFor(parentId);
}
