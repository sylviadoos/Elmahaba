import 'package:injectable/injectable.dart';

import 'package:al_mahhaba_school/features/app_lock/domain/repos/app_lock_repo.dart';

/// Who the app lock is on for, and whether there can be one here:
/// `final lock = getAppLock(); lock.lockedFor == parent.id`
@lazySingleton
class GetAppLockUseCase {
  GetAppLockUseCase(this._repo);

  final AppLockRepo _repo;

  ({bool isSupported, int? lockedFor}) call() =>
      (isSupported: _repo.isSupported, lockedFor: _repo.lockedFor);
}
