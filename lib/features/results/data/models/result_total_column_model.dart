import 'package:al_mahhaba_school/core/utils/json_values.dart';
import 'package:al_mahhaba_school/features/results/domain/entities/result_total_column_entity.dart';

class ResultTotalColumnModel extends ResultTotalColumnEntity {
  const ResultTotalColumnModel({
    required super.name,
    required super.subjects,
    super.total,
    required super.maxTotal,
  });

  /// { "name": "Total", "subjects": ["Arabic", "Math"], "total": 110,
  ///   "max_total": 120 } — `total` null while there are no marks yet.
  factory ResultTotalColumnModel.fromJson(Map<String, dynamic> json) =>
      ResultTotalColumnModel(
        name: jsonText(json['name']),
        subjects: jsonTexts(json['subjects']),
        total: jsonDouble(json['total']),
        maxTotal: jsonDouble(json['max_total']) ?? 0,
      );
}
