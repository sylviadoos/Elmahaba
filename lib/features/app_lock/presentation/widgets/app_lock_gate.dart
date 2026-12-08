import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:al_mahhaba_school/features/app_lock/presentation/bloc/app_lock_bloc.dart';
import 'package:al_mahhaba_school/features/app_lock/presentation/bloc/app_lock_intent.dart';
import 'package:al_mahhaba_school/features/app_lock/presentation/bloc/app_lock_state.dart';
import 'package:al_mahhaba_school/features/app_lock/presentation/widgets/app_lock_view.dart';
import 'package:al_mahhaba_school/features/auth/presentation/view_model/parent_state.dart';
import 'package:al_mahhaba_school/features/auth/presentation/view_model/parent_view_model.dart';

/// Over the whole app (`MaterialApp.router`'s `builder`, see `app.dart`):
/// the lock screen over it while it's locked — the pages stay as they
/// were under it, and a notification tapped meanwhile opens its page there,
/// seen once unlocked.
///
/// Tells `AppLockBloc` who's signed in and when the app goes away and
/// comes back. Only while a parent is signed in.
class AppLockGate extends StatefulWidget {
  const AppLockGate({super.key, required this.router, required this.child});

  /// The app's: this sits above it, so it can't be found from here.
  final GoRouter router;
  final Widget child;

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final parent = context.read<ParentViewModel>().state.data;
    if (parent != null) _lock.add(ParentSignedInIntent(parent.id));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  AppLockBloc get _lock => context.read<AppLockBloc>();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        _lock.add(const AppLeftIntent());
      case AppLifecycleState.resumed:
        _lock.add(const AppBackIntent());
      default:
    }
  }

  @override
  Widget build(BuildContext context) {
    final signedIn = context.select<ParentViewModel, bool>(
      (viewModel) => viewModel.state.data != null,
    );

    return BlocListener<ParentViewModel, ParentState>(
      listenWhen: (previous, current) => previous.data?.id != current.data?.id,
      listener: (_, state) {
        final parent = state.data;
        _lock.add(
          parent == null
              ? const ParentSignedOutIntent()
              : ParentSignedInIntent(parent.id),
        );
      },
      child: BlocConsumer<AppLockBloc, AppLockState>(
        // Nothing typed under the lock screen, its keyboard closed.
        listenWhen: (previous, current) =>
            !previous.isLocked && current.isLocked,
        listener: (_, _) => FocusManager.instance.primaryFocus?.unfocus(),
        buildWhen: (previous, current) => previous.isLocked != current.isLocked,
        builder: (context, lock) {
          final locked = lock.isLocked && signedIn;
          // The app always first in the same Stack: locking doesn't
          // rebuild the pages open under it.
          return Stack(
            fit: StackFit.expand,
            children: [
              ExcludeSemantics(excluding: locked, child: widget.child),
              if (locked) AppLockView(router: widget.router),
            ],
          );
        },
      ),
    );
  }
}
