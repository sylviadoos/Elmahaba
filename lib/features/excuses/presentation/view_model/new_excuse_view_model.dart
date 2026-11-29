import 'package:injectable/injectable.dart';

import 'package:al_mahhaba_school/core/base/base_cubit.dart';
import 'package:al_mahhaba_school/core/base/base_state.dart';
import 'package:al_mahhaba_school/features/excuses/domain/use_cases/get_excuse_types_use_case.dart';
import 'package:al_mahhaba_school/features/excuses/domain/use_cases/submit_excuse_use_case.dart';
import 'package:al_mahhaba_school/features/excuses/presentation/view_model/new_excuse_event.dart';
import 'package:al_mahhaba_school/features/excuses/presentation/view_model/new_excuse_state.dart';

/// Drives the medical excuse form: the types to pick from, and sending it.
/// One per page. The page leaves itself once it's sent, hence `void`.
@injectable
class NewExcuseViewModel
    extends BaseCubit<NewExcuseState, NewExcuseEvent, void> {
  NewExcuseViewModel(this._getTypes, this._submitExcuse)
    : super(const NewExcuseState());

  final GetExcuseTypesUseCase _getTypes;
  final SubmitExcuseUseCase _submitExcuse;

  @override
  Future<void> doAction(NewExcuseEvent event) async {
    switch (event) {
      case LoadExcuseTypesEvent():
        await _loadTypes();
      case SubmitExcuseEvent(:final childId, :final excuse):
        if (state.sending.state == StateType.loading) return;
        emit(state.copyWith(sending: const BaseState.loading()));
        final result = await _submitExcuse(childId, excuse);
        if (isClosed) return;
        emit(
          state.copyWith(
            sending: result.when(
              success: BaseState.success,
              failure: BaseState.error,
            ),
          ),
        );
    }
  }

  Future<void> _loadTypes() async {
    if (state.types.state == StateType.loading) return;
    emit(state.copyWith(types: const BaseState.loading()));
    final result = await _getTypes();
    if (isClosed) return;
    emit(
      state.copyWith(
        types: result.when(
          success: BaseState.success,
          failure: BaseState.error,
        ),
      ),
    );
  }
}
