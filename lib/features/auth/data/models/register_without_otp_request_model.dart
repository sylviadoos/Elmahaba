import 'package:al_mahhaba_school/features/auth/data/models/client_info_model.dart';
import 'package:al_mahhaba_school/features/auth/domain/entities/register_request_entity.dart';

/// [RegisterRequestEntity] as sent to `POST mobile/register/without-otp`.
class RegisterWithoutOtpRequestModel extends RegisterRequestEntity {
  const RegisterWithoutOtpRequestModel({
    required super.phone,
    required super.password,
    required super.passwordConfirmation,
    required this.client,
  });

  factory RegisterWithoutOtpRequestModel.fromEntity(
    RegisterRequestEntity entity, {
    required ClientInfoModel client,
  }) => RegisterWithoutOtpRequestModel(
    phone: entity.phone,
    password: entity.password,
    passwordConfirmation: entity.passwordConfirmation,
    client: client,
  );

  final ClientInfoModel client;

  Map<String, dynamic> toJson() => {
    'phone_number': phone,
    'password': password,
    'password_confirmation': passwordConfirmation,
    ...client.toJson(),
  };
}
