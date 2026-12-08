import 'package:equatable/equatable.dart';

/// Whether a mobile number can sign up — it must be a parent's number in
/// the school records, with no account yet.
class RegisterEligibilityEntity extends Equatable {
  const RegisterEligibilityEntity({
    required this.phoneMasked,
    required this.eligible,
    required this.alreadyRegistered,
    this.otpRequired = true,
  });

  /// The number with its middle hidden, e.g. "0120****154" — shown on the
  /// OTP page.
  final String phoneMasked;
  final bool eligible;
  final bool alreadyRegistered;

  /// Whether it signs up with an SMS code. False for the numbers the
  /// school's SMS doesn't reach (011…): they sign up without one.
  final bool otpRequired;

  /// The same number, signing up with a code: the server asked for one.
  RegisterEligibilityEntity withOtpRequired() => RegisterEligibilityEntity(
    phoneMasked: phoneMasked,
    eligible: eligible,
    alreadyRegistered: alreadyRegistered,
  );

  @override
  List<Object?> get props => [
    phoneMasked,
    eligible,
    alreadyRegistered,
    otpRequired,
  ];
}
