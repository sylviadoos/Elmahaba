import 'package:al_mahhaba_school/core/utils/json_values.dart';
import 'package:al_mahhaba_school/features/results/domain/entities/result_section_entity.dart';

class ResultSectionModel extends ResultSectionEntity {
  const ResultSectionModel({required super.name, required super.subjects});

  /// { "name": "اللغات", "subjects": ["English A.L", "German"] }
  factory ResultSectionModel.fromJson(Map<String, dynamic> json) =>
      ResultSectionModel(
        name: jsonText(json['name']),
        subjects: jsonTexts(json['subjects']),
      );
}
