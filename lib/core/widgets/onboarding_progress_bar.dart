import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../router/onboarding_route_observer.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Progress fraction shown by the active step screen. Shared so going Back can
/// animate from the step being left instead of starting again from zero.
final ValueNotifier<double> lastDisplayedProgress = ValueNotifier<double>(0);

/// Back chevron + animated Figma wavy ribbon with a riding mascot + `n/7`
/// counter (Figma `468:3650`).
class OnboardingProgressBar extends StatefulWidget {
  const OnboardingProgressBar({
    required this.step,
    required this.totalSteps,
    required this.onBack,
    required this.backSemanticsLabel,
    this.routePath,
    super.key,
  });

  final int step;
  final int totalSteps;
  final VoidCallback onBack;
  final String backSemanticsLabel;

  /// Used to replay the animations when this step becomes visible again after
  /// a Back pop. Call sites pass their [AppRoutes] path.
  final String? routePath;

  @override
  State<OnboardingProgressBar> createState() => _OnboardingProgressBarState();
}

class _OnboardingProgressBarState extends State<OnboardingProgressBar>
    with SingleTickerProviderStateMixin {
  static const Duration startDelay = Duration(milliseconds: 150);
  static const Duration animationDuration = Duration(milliseconds: 600);
  static const Curve animationCurve = Curves.easeOut;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: animationDuration,
  );
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _controller,
    curve: animationCurve,
  );
  late Animation<double> _progress;
  late Animation<double> _counterOpacity =
      const AlwaysStoppedAnimation<double>(1);
  int _generation = 0;
  Timer? _startTimer;

  double get _target => (widget.step / widget.totalSteps).clamp(0.0, 1.0);

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener(_onStatusChanged);
    activeStepPath.addListener(_onActiveStepChanged);
    _prepare();
    _controller.addListener(_onProgressTick);
    _schedule();
  }

  @override
  void didUpdateWidget(covariant OnboardingProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.step != widget.step ||
        oldWidget.totalSteps != widget.totalSteps ||
        oldWidget.routePath != widget.routePath) {
      _prepare();
      _schedule();
    }
  }

  @override
  void dispose() {
    _generation++;
    _startTimer?.cancel();
    activeStepPath.removeListener(_onActiveStepChanged);
    _controller.removeListener(_onProgressTick);
    _controller.removeStatusListener(_onStatusChanged);
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onProgressTick() {
    lastDisplayedProgress.value = _progress.value;
  }

  void _onStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      lastDisplayedProgress.value = _target;
    }
  }

  void _onActiveStepChanged() {
    final String? path = widget.routePath;
    if (path == null || activeStepPath.value != path) return;
    _prepare();
    _schedule();
  }

  void _prepare() {
    final double from = lastDisplayedProgress.value;
    _progress = Tween<double>(begin: from, end: _target).animate(_curve);
    _counterOpacity = Tween<double>(begin: 0, end: 1).animate(_curve);
  }

  void _schedule() {
    final int generation = ++_generation;
    _startTimer?.cancel();
    _controller.reset();
    _startTimer = Timer(startDelay, () {
      if (!mounted || generation != _generation) return;
      unawaited(_controller.forward());
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double scale = constraints.maxWidth / 393;
        final double mascotWidth = 59 * scale;
        final double mascotHeight = 46 * scale;
        final double waveHeight = 13 * scale;
        final double barHeight = math.max(48.0, mascotHeight);
        final double startPadding = 8 * scale;
        final double topPadding = 8 * scale;
        final double endPadding = 22 * scale;
        final double gap = 4 * scale;

        return Padding(
          padding: EdgeInsets.only(
            left: startPadding,
            top: topPadding,
            right: endPadding,
          ),
          child: SizedBox(
            height: barHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Figma `468:3701` — chevron centered in a 48dp circular hit/ripple.
                SizedBox(
                  width: 48,
                  height: 48,
                  child: Semantics(
                    button: true,
                    label: widget.backSemanticsLabel,
                    excludeSemantics: true,
                    child: Material(
                      type: MaterialType.circle,
                      color: AppColors.transparent,
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: widget.onBack,
                        child: Center(
                          child: SvgPicture.asset(
                            'assets/images/figma_back_arrow.svg',
                            width: 7.5 * scale,
                            height: 12.5 * scale,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: gap),
                // Stretch the wavy progress bar and mascot across the space
                // between the back button and the `n/7` counter.
                Expanded(
                  child: LayoutBuilder(
                    builder: (BuildContext context,
                        BoxConstraints trackConstraints) {
                      final double waveWidth = trackConstraints.maxWidth;
                      final double waveImageWidth = waveWidth * (336.3 / 302);
                      final double mascotTravel =
                          math.max(0.0, waveWidth - mascotWidth);

                      return SizedBox(
                        height: barHeight,
                        child: AnimatedBuilder(
                          animation: _controller,
                          builder: (BuildContext context, Widget? child) =>
                              Stack(
                            alignment: Alignment.centerLeft,
                            children: [
                            // Figma `468:3704` / `468:3705`.
                            SizedBox(
                              width: waveWidth,
                              height: waveHeight,
                              child: ClipRect(
                                child: Stack(
                                  children: [
                                    Positioned(
                                      left: 0,
                                      top: -0.09 * scale,
                                      width: waveImageWidth,
                                      height: 13.18 * scale,
                                      child: Image.asset(
                                        'assets/images/figma_lavender_wave.png',
                                        fit: BoxFit.fill,
                                        excludeFromSemantics: true,
                                      ),
                                    ),
                                    Positioned(
                                      left: 0,
                                      top: -0.09 * scale,
                                      child: ClipRect(
                                        child: Align(
                                          key: const Key('progress-wave-fill'),
                                          alignment: Alignment.topLeft,
                                          widthFactor:
                                              (_progress.value * waveWidth) /
                                                  waveImageWidth,
                                          child: SizedBox(
                                            width: waveImageWidth,
                                            height: 13.18 * scale,
                                            child: Image.asset(
                                              'assets/images/figma_purple_wave.png',
                                              fit: BoxFit.fill,
                                              excludeFromSemantics: true,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            // Figma `468:3703` — mascot rides the leading edge.
                            Positioned(
                              key: const Key('progress-mascot'),
                              left: _progress.value * mascotTravel,
                              top: (barHeight - mascotHeight) / 2,
                              width: mascotWidth,
                              height: mascotHeight,
                              child: Image.asset(
                                'assets/images/pink_mascot.png',
                                fit: BoxFit.cover,
                                excludeFromSemantics: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                    },
                  ),
                ),
                SizedBox(width: gap),
                FadeTransition(
                  opacity: _counterOpacity,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: 32 * scale),
                    child: Align(
                      alignment: Alignment.centerRight,
                      widthFactor: 1,
                      child: Text(
                        '${widget.step}/${widget.totalSteps}',
                        style: AppTypography.progressLabel,
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
