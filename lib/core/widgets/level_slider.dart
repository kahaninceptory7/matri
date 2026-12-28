import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Continuous slider with Figma's pill track, thumb and tick dots.
///
/// Unlike Material [Slider] it has no value bubble and never snaps; the callers
/// keep the displayed label fixed.
class LevelSlider extends StatelessWidget {
  const LevelSlider({
    required this.value,
    required this.max,
    required this.tickCount,
    required this.onChanged,
    this.semanticLabel,
    super.key,
  });

  /// Current value in `0..max`.
  final double value;
  final double max;

  /// Total tick marks including both ends (5 for flow, 10 for pain).
  final int tickCount;
  final ValueChanged<double> onChanged;
  final String? semanticLabel;

  static const double _thumbRadius = 8;

  double get _fraction => max <= 0 ? 0 : (value / max).clamp(0.0, 1.0);

  void _update(double dx, double width) {
    final double usable = width - _thumbRadius * 2;
    if (usable <= 0) return;
    final double fraction = ((dx - _thumbRadius) / usable).clamp(0.0, 1.0);
    onChanged(fraction * max);
  }

  @override
  Widget build(BuildContext context) {
    final double step = max / 10;
    final double increased = (value + step).clamp(0.0, max);
    final double decreased = (value - step).clamp(0.0, max);
    String percent(double v) => '${max <= 0 ? 0 : (v / max * 100).round()}%';
    return Semantics(
      slider: true,
      label: semanticLabel,
      value: percent(value),
      increasedValue: percent(increased),
      decreasedValue: percent(decreased),
      onIncrease: () => onChanged(increased),
      onDecrease: () => onChanged(decreased),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double width = constraints.maxWidth;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (TapDownDetails d) => _update(d.localPosition.dx, width),
            onPanDown: (DragDownDetails d) =>
                _update(d.localPosition.dx, width),
            onPanUpdate: (DragUpdateDetails d) =>
                _update(d.localPosition.dx, width),
            child: SizedBox(
              width: double.infinity,
              height: 32,
              child: CustomPaint(
                painter: _LevelSliderPainter(
                  fraction: _fraction,
                  tickCount: tickCount,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LevelSliderPainter extends CustomPainter {
  const _LevelSliderPainter({required this.fraction, required this.tickCount});

  final double fraction;
  final int tickCount;

  @override
  void paint(Canvas canvas, Size size) {
    const double thumbRadius = LevelSlider._thumbRadius;
    final double centerY = size.height / 2;
    final double left = thumbRadius;
    final double right = size.width - thumbRadius;
    if (right <= left) return;

    final RRect track = RRect.fromRectAndRadius(
      Rect.fromLTRB(left, centerY - 4, right, centerY + 4),
      const Radius.circular(4),
    );
    canvas.drawRRect(track, Paint()..color = AppColors.white);

    final double thumbX = left + (right - left) * fraction;
    canvas.save();
    canvas.clipRRect(track);
    canvas.drawRect(
      Rect.fromLTRB(left, centerY - 4, thumbX, centerY + 4),
      Paint()..color = AppColors.brand,
    );
    canvas.restore();

    final int ticks = tickCount < 2 ? 2 : tickCount;
    for (int i = 0; i < ticks; i++) {
      final double tickFraction = i / (ticks - 1);
      final double x = left + (right - left) * tickFraction;
      canvas.drawCircle(
        Offset(x, centerY),
        2,
        Paint()
          ..color = tickFraction <= fraction + 1e-6
              ? AppColors.white
              : AppColors.lavender200,
      );
    }

    canvas.drawCircle(
      Offset(thumbX, centerY),
      thumbRadius,
      Paint()..color = AppColors.brand,
    );
  }

  @override
  bool shouldRepaint(covariant _LevelSliderPainter oldDelegate) =>
      oldDelegate.fraction != fraction || oldDelegate.tickCount != tickCount;
}
