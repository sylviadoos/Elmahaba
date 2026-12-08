import 'package:al_mahhaba_school/features/auth/domain/entities/national_id_reset_request_entity.dart';

/// [NationalIdResetRequestEntity] as sent to
/// `POST mobile/forgot-password/without-otp`.
class NationalIdResetRequestModel extends NationalIdResetRequestEntity {
  const NationalIdResetRequestModel({
    required super.phone,
    required super.nationalId,
    required super.password,
    required super.passwordConfirmation,
  });

  factory NationalIdResetRequestModel.fromEntity(
    NationalIdResetRequestEntity entity,
  ) => NationalIdResetRequestModel(
    phone: entity.phone,
    nationalId: entity.nationalId,
    password: entity.password,
    passwordConfirmation: entity.passwordConfirmation,
  );

  Map<String, dynamic> toJson() => {
    'phone_number': phone,
    'national_id': nationalId,
    'password': password,
    'password_confirmation': passwordConfirmation,
  };
}
