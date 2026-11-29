import 'package:equatable/equatable.dart';

/// A kind of excuse the school takes, e.g. "Illness".
class ExcuseTypeEntity extends Equatable {
  const ExcuseTypeEntity({
    required this.id,
    required this.nameEn,
    required this.nameAr,
  });

  final int id;
  final String nameEn;
  final String nameAr;

  @override
  List<Object?> get props => [id, nameEn, nameAr];
}
