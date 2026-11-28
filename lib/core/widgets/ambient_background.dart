import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';

/// The ambient background behind every screen, traced from Figma node
/// `103:572` ("splash screen") in `Matri App Design`.
///
/// The design is a white frame with three heavily blurred ellipses: one pink
/// glow at the top right and two lavender glows (top right and bottom left).
/// They are painted with [MaskFilter.blur] rather than baked into an image so
/// the composition stays sharp on any density and can be reused as a single
/// app-wide layer.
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
          const RepaintBoundary(child: _AmbientGlows()),
          if (child != null) child!,
        ],
      ),
    );
  }
}

class _AmbientGlows extends StatelessWidget {
  const _AmbientGlows();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (_, BoxConstraints constraints) {
          final Size size = constraints.biggest;
          final double scale = size.width / _Design.width;
          return CustomPaint(
            painter: _AmbientGlowPainter(scale: scale),
            child: const SizedBox.expand(),
          );
        },
      ),
    );
  }
}

/// Geometry below is in the 393×852 Figma frame, scaled by screen width.
abstract final class _Design {
  static const double width = 393;
  static const double height = 852;

  // Top-right pink ellipse (Ellipse 7).
  static const Offset pinkCenter = Offset(384.73, 189.91);
  static const Offset pinkRadius = Offset(41.75, 47.89);
  static const double pinkRotation = -133.87;
  static const double pinkSkew = 6.21;
  static const double pinkBlur = 42;

  // Bottom-left lavender ellipse (Ellipse 8).
  static const Offset lavenderBottomCenter = Offset(35.98, 543.15);
  // Top-right lavender ellipse (Ellipse 9).
  static const Offset lavenderTopCenter = Offset(368.98, 209.2);
  static const Offset lavenderRadius = Offset(74.25, 71.54);
  static const double lavenderRotation = -138.5;
  static const double lavenderSkew = -3.02;
  static const double lavenderBlur = 48;
}

class _AmbientGlowPainter extends CustomPainter {
  const _AmbientGlowPainter({required this.scale});

  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    // Offsets are anchored so the blobs stay in their Figma corners when the
    // device is taller or wider than the 393×852 reference frame.
    final Offset pinkCenter = Offset(
      size.width - (_Design.width - _Design.pinkCenter.dx) * scale,
      _Design.pinkCenter.dy * scale,
    );
    final Offset lavenderBottomCenter = Offset(
      _Design.lavenderBottomCenter.dx * scale,
      size.height - (_Design.height - _Design.lavenderBottomCenter.dy) * scale,
    );
    final Offset lavenderTopCenter = Offset(
      size.width - (_Design.width - _Design.lavenderTopCenter.dx) * scale,
      _Design.lavenderTopCenter.dy * scale,
    );

    _drawGlow(
      canvas,
      center: pinkCenter,
      radius: _Design.pinkRadius * scale,
      rotation: _Design.pinkRotation,
      skewSlope: math.tan(_Design.pinkSkew * math.pi / 180),
      blur: _Design.pinkBlur * scale,
      color: AppColors.glowPink,
    );

    for (final Offset center in <Offset>[
      lavenderBottomCenter,
      lavenderTopCenter,
    ]) {
      _drawGlow(
        canvas,
        center: center,
        radius: _Design.lavenderRadius * scale,
        rotation: _Design.lavenderRotation,
        skewSlope: math.tan(_Design.lavenderSkew * math.pi / 180),
        blur: _Design.lavenderBlur * scale,
        color: AppColors.glowLavender,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AmbientGlowPainter oldDelegate) =>
      oldDelegate.scale != scale;

  static void _drawGlow(
    Canvas canvas, {
    required Offset center,
    required Offset radius,
    required double rotation,
    required double skewSlope,
    required double blur,
    required Color color,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation * math.pi / 180);
    if (skewSlope != 0) {
      canvas.transform(Float64List.fromList(<double>[
        1, 0, 0, 0, //
        skewSlope, 1, 0, 0,
        0, 0, 1, 0,
        0, 0, 0, 1,
      ]));
    }
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: radius.dx * 2,
        height: radius.dy * 2,
      ),
      Paint()
        ..color = color
        ..style = PaintingStyle.fill
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
    );
    canvas.restore();
  }
}
