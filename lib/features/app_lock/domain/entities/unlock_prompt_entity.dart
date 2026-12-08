import 'package:equatable/equatable.dart';

/// What the phone's unlock prompt says, in the app's language.
class UnlockPromptEntity extends Equatable {
  const UnlockPromptEntity({
    required this.title,
    required this.reason,
    required this.cancel,
  });

  /// "Unlock Al Mahabbah" (Android shows it as the prompt's title).
  final String title;

  /// Under the title (Android), or the prompt's only text (iOS).
  final String reason;

  /// The prompt's button that closes it.
  final String cancel;

  @override
  List<Object?> get props => [title, reason, cancel];
}
