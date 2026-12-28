import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// The app-wide navigation transition: a quiet horizontal slide with a light
/// fade, identical on Android and iOS.
///
/// The incoming page slides in from the right while the outgoing page drifts
/// slightly left and dims (the same parallax feel as a platform push). Popping
/// simply runs the animations backwards, so back navigation looks the same.
class AppSlidePage<T> extends CustomTransitionPage<T> {
  const AppSlidePage({
    required super.child,
    required super.key,
    required String name,
  }) : super(
          name: name,
          transitionDuration: const Duration(milliseconds: 300),
          reverseTransitionDuration: const Duration(milliseconds: 300),
          transitionsBuilder: _buildTransition,
        );

  static const Duration duration = Duration(milliseconds: 300);
  static const Curve curve = Curves.easeInOut;

  static Widget _buildTransition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final Animatable<double> curved = CurveTween(curve: curve);

    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).chain(curved).animate(animation),
      child: FadeTransition(
        opacity: Tween<double>(begin: 0.85, end: 1)
            .chain(curved)
            .animate(animation),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: Offset.zero,
            end: const Offset(-0.25, 0),
          ).chain(curved).animate(secondaryAnimation),
          child: FadeTransition(
            opacity: Tween<double>(begin: 1, end: 0.9)
                .chain(curved)
                .animate(secondaryAnimation),
            child: child,
          ),
        ),
      ),
    );
  }
}
