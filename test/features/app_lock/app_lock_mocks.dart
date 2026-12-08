// What the app lock feature uses, mocked once for its tests. Regenerate
// with `dart run build_runner build`. (mockito reads the annotation on an
// import, not on `library`.)
@GenerateNiceMocks([
  MockSpec<AppLockLocalDataSource>(),
  MockSpec<DeviceLockDataSource>(),
  MockSpec<GetAppLockUseCase>(),
  MockSpec<SetAppLockUseCase>(),
  MockSpec<HasScreenLockUseCase>(),
  MockSpec<UnlockAppUseCase>(),
  MockSpec<ParentViewModel>(),
])
import 'package:mockito/annotations.dart';

import 'package:al_mahhaba_school/features/app_lock/data/data_sources/app_lock_local_data_source.dart';
import 'package:al_mahhaba_school/features/app_lock/data/data_sources/device_lock_data_source.dart';
import 'package:al_mahhaba_school/features/app_lock/domain/use_cases/get_app_lock_use_case.dart';
import 'package:al_mahhaba_school/features/app_lock/domain/use_cases/has_screen_lock_use_case.dart';
import 'package:al_mahhaba_school/features/app_lock/domain/use_cases/set_app_lock_use_case.dart';
import 'package:al_mahhaba_school/features/app_lock/domain/use_cases/unlock_app_use_case.dart';
import 'package:al_mahhaba_school/features/auth/presentation/view_model/parent_view_model.dart';
