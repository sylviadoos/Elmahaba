import 'package:injectable/injectable.dart';

import 'package:al_mahhaba_school/features/children/domain/repos/children_repo.dart';

/// The school says a child was withdrawn (`child_not_available`): kept on
/// the phone as withdrawn, without anything else of theirs:
/// `await markChildWithdrawn(studentId);`
@lazySingleton
class MarkChildWithdrawnUseCase {
  MarkChildWithdrawnUseCase(this._repo);

  final ChildrenRepo _repo;

  Future<void> call(int studentId) => _repo.markChildWithdrawn(studentId);
}
