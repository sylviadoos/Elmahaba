import 'package:equatable/equatable.dart';

import 'package:al_mahhaba_school/core/base/base_state.dart';
import 'package:al_mahhaba_school/features/excuses/domain/entities/excuse_details_entity.dart';
import 'package:al_mahhaba_school/features/excuses/domain/entities/excuse_type_entity.dart';

/// Two things at once, so the types stay on screen while sending.
class NewExcuseState extends Equatable {
  const NewExcuseState({
    this.types = const BaseState.initial(),
    this.sending = const BaseState.initial(),
  });

  /// The kinds of excuse to pick from.
  final BaseState<List<ExcuseTypeEntity>> types;

  /// The last send; on success, the excuse as the school has it.
  final BaseState<ExcuseDetailsEntity> sending;

  NewExcuseState copyWith({
    BaseState<List<ExcuseTypeEntity>>? types,
    BaseState<ExcuseDetailsEntity>? sending,
  }) => NewExcuseState(
    types: types ?? this.types,
    sending: sending ?? this.sending,
  );

  @override
  List<Object?> get props => [types, sending];
}
