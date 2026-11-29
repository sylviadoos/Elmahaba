import 'package:al_mahhaba_school/core/utils/json_values.dart';
import 'package:al_mahhaba_school/features/excuses/domain/entities/excuse_type_entity.dart';

class ExcuseTypeModel extends ExcuseTypeEntity {
  const ExcuseTypeModel({
    required super.id,
    required super.nameEn,
    required super.nameAr,
  });

  /// { "id": 1, "name": "Illness", "name_en": "Illness", "name_ar": "مرض" }
  ///
  /// `name` is in the language asked for; the app picks from the other two
  /// by its own, so a change of language needs no new request.
  factory ExcuseTypeModel.fromJson(Map<String, dynamic> json) =>
      ExcuseTypeModel(
        id: json['id'] as int? ?? 0,
        nameEn: jsonText(json['name_en']),
        nameAr: jsonText(json['name_ar']),
      );
}
