import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:al_mahhaba_school/core/constants/app_assets.dart';
import 'package:al_mahhaba_school/core/extensions/context_extensions.dart';
import 'package:al_mahhaba_school/core/widgets/bloc_effect_listener.dart';
import 'package:al_mahhaba_school/features/app_lock/presentation/bloc/app_lock_bloc.dart';
import 'package:al_mahhaba_school/features/app_lock/presentation/bloc/app_lock_effect.dart';
import 'package:al_mahhaba_school/features/app_lock/presentation/bloc/app_lock_intent.dart';
import 'package:al_mahhaba_school/features/app_lock/presentation/bloc/app_lock_state.dart';
import 'package:al_mahhaba_school/features/app_lock/presentation/extensions/unlock_prompt.dart';
import 'package:al_mahhaba_school/features/profile/presentation/widgets/settings_row.dart';

/// "Fingerprint unlock" in Settings, with its switch: on only once the
/// phone's prompt passed. Not shown where the app can't be locked (the web,
/// a desktop).
class AppLockSettingsRow extends StatelessWidget {
  const AppLockSettingsRow({super.key});

  void _onEffect(BuildContext context, AppLockEffect effect) {
    final l10n = context.l10n;
    context.showSnackBar(switch (effect) {
      NoScreenLockEffect() => l10n.appLockNoScreenLock,
      TryLaterEffect() => l10n.appLockTryLater,
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocEffectListener<AppLockBloc, AppLockEffect>(
      listener: _onEffect,
      child: BlocBuilder<AppLockBloc, AppLockState>(
        builder: (context, lock) {
          if (!lock.isSupported) return const SizedBox.shrink();

          void turn(bool on) => context.read<AppLockBloc>().add(
            on
                ? TurnLockOnIntent(context.unlockPrompt)
                : const TurnLockOffIntent(),
          );
          final onChanged = lock.isAsking ? null : turn;

          return SettingsRow(
            icon: AppIcons.fingerprint,
            label: context.l10n.appLock,
            onTap: onChanged == null ? null : () => turn(!lock.isOn),
            trailing: Switch(value: lock.isOn, onChanged: onChanged),
          );
        },
      ),
    );
  }
}
