import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import 'package:al_mahhaba_school/core/constants/app_assets.dart';

/// A phone downloading the update, looping; [size] square. Decoration only:
/// still when the phone asks for less motion.
class UpdateAnimation extends StatelessWidget {
  const UpdateAnimation({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Lottie.asset(
        AppLottie.update,
        width: size,
        height: size,
        fit: BoxFit.contain,
        animate: !MediaQuery.disableAnimationsOf(context),
      ),
    );
  }
}
