import 'package:equatable/equatable.dart';

/// A heading the school groups a month's subjects under, e.g. "اللغات".
class ResultSectionEntity extends Equatable {
  const ResultSectionEntity({required this.name, required this.subjects});

  /// As the school wrote it.
  final String name;

  /// Its subjects' names, in the sheet's order.
  final List<String> subjects;

  @override
  List<Object?> get props => [name, subjects];
}
