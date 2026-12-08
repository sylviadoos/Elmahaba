import 'package:clock/clock.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:al_mahhaba_school/core/base/base_bloc.dart';
import 'package:al_mahhaba_school/features/app_lock/domain/entities/unlock_result.dart';
import 'package:al_mahhaba_school/features/app_lock/domain/use_cases/get_app_lock_use_case.dart';
import 'package:al_mahhaba_school/features/app_lock/domain/use_cases/has_screen_lock_use_case.dart';
import 'package:al_mahhaba_school/features/app_lock/domain/use_cases/set_app_lock_use_case.dart';
import 'package:al_mahhaba_school/features/app_lock/domain/use_cases/unlock_app_use_case.dart';
import 'package:al_mahhaba_school/features/app_lock/presentation/bloc/app_lock_effect.dart';
import 'package:al_mahhaba_school/features/app_lock/presentation/bloc/app_lock_intent.dart';
import 'package:al_mahhaba_school/features/app_lock/presentation/bloc/app_lock_state.dart';

/// The app lock (MVI): one instance, above the router (see `app.dart`).
///
/// On for the parent who turned it on, the app is locked as it opens, and
/// on coming back to it after [lockAfter] away — not for a moment away
/// (picking a photo, the store, a call). Signing out turns it off.
@injectable
class AppLockBloc extends BaseBloc<AppLockIntent, AppLockState, AppLockEffect> {
  AppLockBloc(
    GetAppLockUseCase getAppLock,
    this._setAppLock,
    this._hasScreenLock,
    this._unlockApp,
  ) : _getAppLock = getAppLock,
      super(AppLockState(isSupported: getAppLock().isSupported)) {
    on<ParentSignedInIntent>(_onSignedIn);
    on<ParentSignedOutIntent>(_onSignedOut);
    on<AppLeftIntent>((_, _) => _leftAt ??= clock.now());
    on<AppBackIntent>(_onBack);
    on<UnlockAppIntent>(_onUnlock);
    on<TurnLockOnIntent>(_onTurnOn);
    on<TurnLockOffIntent>(_onTurnOff);
  }

  /// Away this long, the app is locked on coming back.
  static const Duration lockAfter = Duration(minutes: 5);

  final GetAppLockUseCase _getAppLock;
  final SetAppLockUseCase _setAppLock;
  final HasScreenLockUseCase _hasScreenLock;
  final UnlockAppUseCase _unlockApp;

  /// The parent signed in.
  int? _parentId;

  /// No parent was signed in yet since the app opened: the first one is
  /// the one kept on the phone, so the app opens locked.
  bool _opening = true;

  /// When the app went to the background; null while it's in front.
  DateTime? _leftAt;

  void _onSignedIn(ParentSignedInIntent intent, Emitter<AppLockState> emit) {
    _parentId = intent.parentId;
    final isOn =
        state.isSupported && _getAppLock().lockedFor == intent.parentId;
    emit(
      state.copyWith(isOn: isOn, isLocked: isOn && _opening, tryLater: false),
    );
    _opening = false;
  }

  Future<void> _onSignedOut(
    ParentSignedOutIntent intent,
    Emitter<AppLockState> emit,
  ) async {
    _parentId = null;
    _opening = false;
    emit(state.copyWith(isOn: false, isLocked: false, tryLater: false));
    if (_getAppLock().lockedFor != null) await _setAppLock(null);
  }

  void _onBack(AppBackIntent intent, Emitter<AppLockState> emit) {
    final leftAt = _leftAt;
    _leftAt = null;
    // Away for the phone's own prompt (its PIN screen): not "away".
    if (leftAt == null || !state.isOn || state.isLocked || state.isAsking) {
      return;
    }
    if (clock.now().difference(leftAt) >= lockAfter) {
      emit(state.copyWith(isLocked: true, tryLater: false));
    }
  }

  Future<void> _onUnlock(
    UnlockAppIntent intent,
    Emitter<AppLockState> emit,
  ) async {
    if (!state.isLocked || state.isAsking) return;
    emit(state.copyWith(isAsking: true, tryLater: false));
    switch (await _unlockApp(intent.prompt)) {
      case UnlockResult.unlocked:
        emit(state.copyWith(isLocked: false, isAsking: false));
      case UnlockResult.notUnlocked:
        emit(state.copyWith(isAsking: false));
      case UnlockResult.noScreenLock:
        // The phone's lock was taken off since: nothing to open it with,
        // and nothing more than the phone itself protects.
        emit(state.copyWith(isOn: false, isLocked: false, isAsking: false));
        await _setAppLock(null);
      case UnlockResult.tryLater:
        emit(state.copyWith(isAsking: false, tryLater: true));
    }
  }

  Future<void> _onTurnOn(
    TurnLockOnIntent intent,
    Emitter<AppLockState> emit,
  ) async {
    final parentId = _parentId;
    if (parentId == null || state.isOn || state.isAsking) return;
    emit(state.copyWith(isAsking: true));
    if (!await _hasScreenLock()) {
      emit(state.copyWith(isAsking: false));
      emitEffect(const NoScreenLockEffect());
      return;
    }
    final result = await _unlockApp(intent.prompt);
    // Signed out meanwhile: not for the next parent.
    if (_parentId != parentId) {
      emit(state.copyWith(isAsking: false));
      return;
    }
    switch (result) {
      case UnlockResult.unlocked:
        await _setAppLock(parentId);
        emit(state.copyWith(isOn: true, isAsking: false));
      case UnlockResult.notUnlocked:
        emit(state.copyWith(isAsking: false));
      case UnlockResult.noScreenLock:
        emit(state.copyWith(isAsking: false));
        emitEffect(const NoScreenLockEffect());
      case UnlockResult.tryLater:
        emit(state.copyWith(isAsking: false));
        emitEffect(const TryLaterEffect());
    }
  }

  Future<void> _onTurnOff(
    TurnLockOffIntent intent,
    Emitter<AppLockState> emit,
  ) async {
    if (!state.isOn) return;
    emit(state.copyWith(isOn: false));
    await _setAppLock(null);
  }
}
