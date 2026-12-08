import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:al_mahhaba_school/features/app_lock/data/data_sources/app_lock_local_data_source_impl.dart';

void main() {
  test('off until turned on; kept with the parent\'s id; forgotten', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final local = AppLockLocalDataSourceImpl(prefs);

    expect(local.lockedFor, isNull);

    await local.saveLockedFor(42);
    expect(local.lockedFor, 42);
    expect(prefs.getInt('app_lock_parent_id'), 42);

    await local.saveLockedFor(null);
    expect(local.lockedFor, isNull);
    expect(prefs.containsKey('app_lock_parent_id'), isFalse);
  });
}
