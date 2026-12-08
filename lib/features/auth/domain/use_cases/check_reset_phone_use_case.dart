import 'package:injectable/injectable.dart';

import 'package:al_mahhaba_school/core/base/result.dart';
import 'package:al_mahhaba_school/features/auth/domain/repos/auth_repo.dart';

/// Forgot password: whether the number gets a code, or its parent's
/// national ID is asked instead:
/// `final otpRequired = await checkResetPhone(phone);`
@lazySingleton
class CheckResetPhoneUseCase {
  CheckResetPhoneUseCase(this._repo);

  final AuthRepo _repo;

  Future<Result<bool>> call(String phone) => _repo.checkResetPhone(phone);
}
