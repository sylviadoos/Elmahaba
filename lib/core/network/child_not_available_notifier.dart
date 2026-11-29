import 'dart:async';

import 'package:injectable/injectable.dart';

import 'package:al_mahhaba_school/core/error/app_exception.dart';

/// A request about a child the school withdrew
/// (`ServerException.isChildNotAvailable`).
class ChildNotAvailable {
  const ChildNotAvailable({required this.studentId, required this.exception});

  /// The child it was about; null when the request didn't say.
  final int? studentId;

  /// With the school's words for it, to show the parent.
  final ServerException exception;
}

/// Every request refused because its child was withdrawn, whichever page
/// asked — so the app marks the child withdrawn once, and every page moves
/// to an enrolled one (see `ChildNotAvailableListener`).
@lazySingleton
class ChildNotAvailableNotifier {
  final _reports = StreamController<ChildNotAvailable>.broadcast();

  Stream<ChildNotAvailable> get reports => _reports.stream;

  void report(ChildNotAvailable report) => _reports.add(report);

  @disposeMethod
  void dispose() => _reports.close();
}
