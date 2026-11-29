import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import 'package:al_mahhaba_school/core/error/app_exception.dart';

/// Why the server stopped taking the parent's session — it ended, the
/// account was logged in on another phone, or it was closed — the first
/// time a signed-in request says so; null while it takes it.
///
/// One for the whole app, so every page shows it at once (see
/// `SessionEndedGate`), not only the one whose request was refused.
@lazySingleton
class SessionEndedNotifier extends ValueNotifier<AppException?> {
  SessionEndedNotifier() : super(null);

  /// The first reason is kept: the requests refused after it say the same.
  void report(AppException exception) => value ??= exception;

  /// Signed out, or in again.
  void clear() => value = null;
}
