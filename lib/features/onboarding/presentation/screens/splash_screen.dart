import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/ambient_background.dart';
import '../../../../core/widgets/app_animation.dart';

/// Splash screen (Figma 468:3633) — mascot Lottie, then auto-advances to Welcome.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  void _goNext() {
    if (!mounted) return;
    final GoRouter? router = GoRouter.maybeOf(context);
    if (router != null) router.go(AppRoutes.welcome);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AmbientBackground(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double scale = constraints.maxWidth / 393;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 143.7 * scale,
                  top: 85 * scale,
                  width: 119.2 * scale,
                  height: 47.1 * scale,
                  child: Image.asset(
                    'assets/images/logo.png',
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.medium,
                  ),
                ),
                // Mascot size and position measured from the Figma 393x852 frame.
                Positioned(
                  left: -275.26 * scale,
                  top: 159.24 * scale,
                  width: 1007.519 * scale,
                  height: 1007.519 * scale,
                  child: Center(
                    child: Transform.rotate(
                      angle: -25.16 * 3.141592653589793 / 180,
                      child: AppAnimation(
                        animation: 'mascot.lottie',
                        width: 750 * scale,
                        height: 750 * scale,
                        repeat: false,
                        onCompleted: _goNext,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
