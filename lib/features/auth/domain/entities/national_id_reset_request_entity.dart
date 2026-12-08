import 'package:equatable/equatable.dart';

/// Sets a new password for a number the school texts no code to: the
/// parent's national ID, as the school has it, proves the account is
/// theirs.
class NationalIdResetRequestEntity extends Equatable {
  const NationalIdResetRequestEntity({
    required this.phone,
    required this.nationalId,
    required this.password,
    required this.passwordConfirmation,
  });

  /// Local Egyptian mobile, e.g. "01101234154".
  final String phone;

  /// The parent's own, 14 digits.
  final String nationalId;
  final String password;
  final String passwordConfirmation;

  @override
  List<Object?> get props => [
    phone,
    nationalId,
    password,
    passwordConfirmation,
  ];
}
