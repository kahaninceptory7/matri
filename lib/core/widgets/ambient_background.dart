import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';

/// Ambient background shared by every screen, extracted from the Figma splash
/// frame (`393x852`): the top-right lavender-to-pink glow on white. System bars
/// and foreground content are excluded from the asset.
class AmbientBackground extends StatelessWidget {
  const AmbientBackground({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: AppColors.white),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const IgnorePointer(
            child: Image(
              image: AssetImage('assets/images/ambient_background.png'),
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.fill,
              excludeFromSemantics: true,
            ),
          ),
          if (child != null) child!,
        ],
      ),
    );
  }
}
