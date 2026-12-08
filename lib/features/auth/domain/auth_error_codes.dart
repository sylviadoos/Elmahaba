/// The `code` of the auth errors the app reacts to.
abstract final class AuthErrorCodes {
  // School API (`ServerException.code`).

  /// Not an Egyptian mobile number (422, no `errors`).
  static const String invalidPhone = 'invalid_phone';

  /// Not a parent's number in the school records; the body has the school's
  /// `school_contact`.
  static const String registrationNotEligible = 'registration_not_eligible';

  /// The school changed the parent's number in the child's record: the old
  /// one no longer logs in (404), the new one does — same account, same
  /// password, same children. From Log in, sending a code and the phone
  /// checks; its `message` (in the app's language) shows as sent, and the
  /// body has the school's `school_contact`.
  static const String phoneNoLongerRegistered = 'phone_no_longer_registered';

  /// Signing up a number that already has an account.
  static const String alreadyRegistered = 'already_registered';

  /// Resetting a password: too long since the code was checked.
  static const String resetVerificationExpired = 'reset_verification_expired';

  /// Firebase's proof of the number didn't check out: ask for a new code.
  static const String firebaseTokenInvalid = 'firebase_token_invalid';

  /// Firebase verified another number than the one typed.
  static const String firebasePhoneMismatch = 'firebase_phone_mismatch';

  /// Resetting the password of a number with no account.
  static const String accountNotFound = 'account_not_found';

  /// Logging in: too many wrong passwords, so the number is locked for a
  /// while (429); the body's `retry_after` is the seconds left.
  static const String loginLocked = 'login_locked';

  /// Signing up without a code a number the school does text codes to
  /// (403): it signs up with one.
  static const String otpRequired = 'otp_required';

  /// Resetting the password without a code: the parent's national ID typed
  /// isn't the one the school has (422). Locked after 5 (`login_locked`).
  static const String nationalIdIncorrect = 'national_id_incorrect';

  /// Resetting the password without a code: the school has no national ID
  /// for this parent (422), so only the school can help.
  static const String nationalIdNotOnFile = 'national_id_not_on_file';

  /// Changing the password: the current one typed is wrong.
  static const String currentPasswordIncorrect = 'current_password_incorrect';

  /// The school's SMS code (sent when Firebase couldn't) is wrong (422,
  /// with `attempts_left`).
  static const String otpIncorrect = 'otp_incorrect';

  /// The school's SMS code is too old, or was used already: ask for
  /// another.
  static const String otpExpired = 'otp_expired';

  /// Too many wrong school codes: the number is locked for a while (429,
  /// with `locked_until`).
  static const String otpLocked = 'otp_locked';

  /// The school couldn't send its SMS (SMS Misr down, or set up wrong:
  /// 503).
  static const String otpSendFailed = 'otp_send_failed';

  // Firebase phone auth (`PhoneVerificationException.code`).

  static const String wrongCode = 'invalid-verification-code';
  static const String codeExpired = 'session-expired';
  static const String tooManyRequests = 'too-many-requests';
  static const String quotaExceeded = 'quota-exceeded';

  /// Verifying before a code was sent.
  static const String noCodeSent = 'missing-verification-id';

  /// Firebase won't take the number as a mobile.
  static const String invalidPhoneNumber = 'invalid-phone-number';

  /// Firebase couldn't send the SMS for reasons of its own setup — none
  /// the parent can fix but by trying again later.
  static const Set<String> codeNotSent = {
    'billing-not-enabled',
    'app-not-authorized',
    'captcha-check-failed',
    'missing-client-identifier',
    'operation-not-allowed',
    'internal-error',
    'web-context-cancelled',
  };
}
