import 'package:equatable/equatable.dart';

/// A total the school adds up on a month's sheet, e.g. "Total with
/// Languages": 178 out of 200.
class ResultTotalColumnEntity extends Equatable {
  const ResultTotalColumnEntity({
    required this.name,
    required this.subjects,
    this.total,
    required this.maxTotal,
  });

  /// As the school wrote it, e.g. "Total".
  final String name;

  /// The names of the subjects it adds up.
  final List<String> subjects;

  /// The student's; null while there are no marks yet.
  final double? total;
  final double maxTotal;

  @override
  List<Object?> get props => [name, subjects, total, maxTotal];
}
