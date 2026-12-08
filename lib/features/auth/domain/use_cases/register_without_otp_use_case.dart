import 'package:injectable/injectable.dart';

import 'package:al_mahhaba_school/core/base/result.dart';
import 'package:al_mahhaba_school/features/auth/domain/entities/auth_session_entity.dart';
import 'package:al_mahhaba_school/features/auth/domain/entities/register_request_entity.dart';
import 'package:al_mahhaba_school/features/auth/domain/repos/auth_repo.dart';

/// Creates the account of a number the school texts no code to, and signs
/// in: `final result = await registerWithoutOtp(request);`
@lazySingleton
class RegisterWithoutOtpUseCase {
  RegisterWithoutOtpUseCase(this._repo);

  final AuthRepo _repo;

  Future<Result<AuthSessionEntity>> call(RegisterRequestEntity request) =>
      _repo.registerWithoutOtp(request);
}
