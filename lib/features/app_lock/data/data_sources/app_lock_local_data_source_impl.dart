import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:al_mahhaba_school/features/app_lock/data/data_sources/app_lock_local_data_source.dart';

@LazySingleton(as: AppLockLocalDataSource)
class AppLockLocalDataSourceImpl implements AppLockLocalDataSource {
  AppLockLocalDataSourceImpl(this._prefs);

  final SharedPreferences _prefs;

  /// Kept with the parent's id, not as a yes/no: a lock left on by
  /// someone else never locks the next parent who logs in here.
  static const String _key = 'app_lock_parent_id';

  @override
  int? get lockedFor => _prefs.getInt(_key);

  @override
  Future<void> saveLockedFor(int? parentId) =>
      parentId == null ? _prefs.remove(_key) : _prefs.setInt(_key, parentId);
}
