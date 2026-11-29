import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:al_mahhaba_school/core/extensions/context_extensions.dart';
import 'package:al_mahhaba_school/core/network/child_not_available_notifier.dart';
import 'package:al_mahhaba_school/features/children/presentation/view_model/children_event.dart';
import 'package:al_mahhaba_school/features/children/presentation/view_model/children_view_model.dart';

/// Over the whole app (`MaterialApp.router`'s `builder`, see `app.dart`),
/// keeps the children as the school has them:
/// - a request about a child the school withdrew, from any page: the
///   school's words to the parent, once, and the child shown as withdrawn
///   (see [ChildNotAvailableEvent]) — every page moves to an enrolled one;
/// - back in the app after leaving it: the list asked for again, so a
///   child withdrawn or enrolled again meanwhile shows so. (Opening the
///   app asks for it too, on the splash.)
class ChildNotAvailableListener extends StatefulWidget {
  const ChildNotAvailableListener({
    super.key,
    required this.notifier,
    required this.child,
  });

  final ChildNotAvailableNotifier notifier;
  final Widget child;

  @override
  State<ChildNotAvailableListener> createState() =>
      _ChildNotAvailableListenerState();
}

class _ChildNotAvailableListenerState extends State<ChildNotAvailableListener>
    with WidgetsBindingObserver {
  late final StreamSubscription<ChildNotAvailable> _reports;

  /// When the parent was last told about a child the request didn't name:
  /// a page's requests sent together say it once.
  DateTime? _toldAt;

  /// The app was left (not only covered by a dialog or the share sheet).
  bool _wasAway = false;

  @override
  void initState() {
    super.initState();
    _reports = widget.notifier.reports.listen(_onReport);
    WidgetsBinding.instance.addObserver(this);
  }

  void _onReport(ChildNotAvailable report) {
    if (!mounted) return;
    final children = context.read<ChildrenViewModel>();
    final studentId = report.studentId;
    if (studentId != null) {
      // Already shown withdrawn: the parent was told.
      final known = children.state.children.data ?? const [];
      if (known.any((c) => c.studentId == studentId && c.isWithdrawn)) return;
    } else {
      final now = DateTime.now();
      final toldAt = _toldAt;
      if (toldAt != null && now.difference(toldAt) < _sameMoment) return;
      _toldAt = now;
    }
    context.showSnackBar(
      report.exception.localizedMessage(context),
      isError: true,
    );
    children.doAction(ChildNotAvailableEvent(studentId));
  }

  static const _sameMoment = Duration(seconds: 3);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused || AppLifecycleState.hidden:
        _wasAway = true;
      case AppLifecycleState.resumed when _wasAway:
        _wasAway = false;
        final children = context.read<ChildrenViewModel>();
        // Signed in: a visitor, or a parent logged out, has none.
        if (children.state.children.data != null) {
          children.doAction(const LoadChildrenEvent());
        }
      case _:
        break;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_reports.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
