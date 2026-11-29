import 'package:injectable/injectable.dart';

import 'package:al_mahhaba_school/core/base/result.dart';
import 'package:al_mahhaba_school/features/excuses/domain/entities/excuse_type_entity.dart';
import 'package:al_mahhaba_school/features/excuses/domain/repos/excuses_repo.dart';

/// The kinds of excuse to pick from: `final result = await getTypes();`
@lazySingleton
class GetExcuseTypesUseCase {
  GetExcuseTypesUseCase(this._repo);

  final ExcusesRepo _repo;

  Future<Result<List<ExcuseTypeEntity>>> call() => _repo.getExcuseTypes();
}
