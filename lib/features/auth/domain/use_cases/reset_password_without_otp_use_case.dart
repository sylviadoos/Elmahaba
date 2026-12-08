import 'package:injectable/injectable.dart';

import 'package:al_mahhaba_school/core/base/result.dart';
import 'package:al_mahhaba_school/features/auth/domain/entities/national_id_reset_request_entity.dart';
import 'package:al_mahhaba_school/features/auth/domain/repos/auth_repo.dart';

/// Sets a new password with the parent's national ID, for a number the
/// school texts no code to:
/// `final result = await resetPasswordWithoutOtp(request);`
@lazySingleton
class ResetPasswordWithoutOtpUseCase {
  ResetPasswordWithoutOtpUseCase(this._repo);

  final AuthRepo _repo;

  Future<Result<void>> call(NationalIdResetRequestEntity request) =>
      _repo.resetPasswordWithoutOtp(request);
}
