import 'package:equatable/equatable.dart';

/// The app lock, for the parent signed in.
final class AppLockState extends Equatable {
  const AppLockState({
    this.isSupported = false,
    this.isOn = false,
    this.isLocked = false,
    this.isAsking = false,
    this.tryLater = false,
  });

  /// The app can be locked here (Android, iOS): Settings shows the switch.
  final bool isSupported;

  /// The parent turned the lock on.
  final bool isOn;

  /// The lock screen is over the app.
  final bool isLocked;

  /// The phone's prompt is open.
  final bool isAsking;

  /// The phone didn't ask, for now (too many tries…): said on the lock
  /// screen.
  final bool tryLater;

  AppLockState copyWith({
    bool? isOn,
    bool? isLocked,
    bool? isAsking,
    bool? tryLater,
  }) => AppLockState(
    isSupported: isSupported,
    isOn: isOn ?? this.isOn,
    isLocked: isLocked ?? this.isLocked,
    isAsking: isAsking ?? this.isAsking,
    tryLater: tryLater ?? this.tryLater,
  );

  @override
  List<Object?> get props => [isSupported, isOn, isLocked, isAsking, tryLater];
}
