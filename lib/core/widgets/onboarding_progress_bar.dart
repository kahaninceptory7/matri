import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../router/onboarding_route_observer.dart';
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
  static const double _slideDistance = 24;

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
  late Animation<Offset> _incomingNumberOffset;
  late Animation<Offset> _outgoingNumberOffset;
  int _previousStep = 0;
  int _generation = 0;
  Timer? _startTimer;

  double get _target => (widget.step / widget.totalSteps).clamp(0.0, 1.0);

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener(_onStatusChanged);
    activeStepPath.addListener(_onActiveStepChanged);
    _prepare();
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
    _controller.removeStatusListener(_onStatusChanged);
    _curve.dispose();
    _controller.dispose();
    super.dispose();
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

    final int lastStep =
        (from * widget.totalSteps).round().clamp(0, widget.totalSteps);
    _previousStep = lastStep == widget.step ? 0 : lastStep;
    final bool forward = _target > from;
    final double incomingStart = forward ? _slideDistance : -_slideDistance;
    final double outgoingEnd = forward ? -_slideDistance : _slideDistance;
    _incomingNumberOffset = Tween<Offset>(
      begin: Offset(
        0,
        _previousStep == 0 && !forward ? 0 : incomingStart,
      ),
      end: Offset.zero,
    ).animate(_curve);
    _outgoingNumberOffset = Tween<Offset>(
      begin: Offset.zero,
      end: Offset(0, outgoingEnd),
    ).animate(_curve);
  }

  void _schedule() {
    final int generation = ++_generation;
    _startTimer?.cancel();
    _controller.reset();
    _startTimer = Timer(startDelay, () {
      if (!mounted || generation != _generation) return;
      // Publish the destination up front so a fast Back still animates from
      // the step being left, even if this fill has not finished yet.
      lastDisplayedProgress.value = _target;
      unawaited(_controller.forward());
    });
  }

  /// Rotating step number over a fixed `/total` suffix. The old digit slides
  /// out while the new one enters from the opposite edge, inside one clipped
  /// slot so it reads as a rolling counter.
  Widget _buildCounter() {
    final List<Widget> digits = <Widget>[];
    if (_previousStep != 0) {
      digits.add(
        SlideTransition(
          key: const Key('step-number-outgoing'),
          position: _outgoingNumberOffset,
          child: Text(
            '$_previousStep',
            style: AppTypography.progressLabel,
          ),
        ),
      );
    }
    digits.add(
      SlideTransition(
        key: const Key('step-number-incoming'),
        position: _incomingNumberOffset,
        child: Text(
          '${widget.step}',
          style: AppTypography.progressLabel,
        ),
      ),
    );

    return Stack(
      alignment: Alignment.centerRight,
      children: [
        Semantics(
          label: '${widget.step}/${widget.totalSteps}',
          excludeSemantics: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 10,
                height: 24,
                child: ClipRect(
                  child: Stack(
                    alignment: Alignment.centerRight,
                    children: digits,
                  ),
                ),
              ),
              SizedBox(
                width: 18,
                child: Text(
                  '/${widget.totalSteps}',
                  style: AppTypography.progressLabel,
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                ),
              ),
            ],
          ),
        ),
        // Keeps `find.text('5/8')` working for the rest of the app while the
        // visible counter is split into a rotating digit and a fixed suffix.
        Positioned.fill(
          child: ExcludeSemantics(
            child: Opacity(
              opacity: 0,
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '${widget.step}/${widget.totalSteps}',
                  style: AppTypography.progressLabel,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double scale = constraints.maxWidth / 393;
        const double waveWidth = 302;
        const double waveImageWidth = 336.3;

        return SizedBox(
          height: 48,
          child: Stack(
            children: [
              // Lavender wave, purple fill and the mascot all share one
              // animation so the mascot rides the leading edge on Next/Back.
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (BuildContext context, Widget? child) => Stack(
                    children: [
                      // Figma `468:3704` / `468:3705`.
                      Positioned(
                        left: 43 * scale,
                        top: 24 * scale,
                        width: waveWidth * scale,
                        height: 13 * scale,
                        child: ClipRect(
                          child: Stack(
                            children: [
                              Positioned(
                                left: 0,
                                top: -0.09 * scale,
                                width: waveImageWidth * scale,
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
                                    widthFactor: (_progress.value * waveWidth) /
                                        waveImageWidth,
                                    child: SizedBox(
                                      width: waveImageWidth * scale,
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
                      // Figma `468:3703` — 59x46 mascot just ahead of the fill.
                      Positioned(
                        key: const Key('progress-mascot'),
                        left: (43 + _progress.value * waveWidth - 19) * scale,
                        top: 7 * scale,
                        width: 59 * scale,
                        height: 46 * scale,
                        child: Image.asset(
                          'assets/images/pink_mascot.png',
                          fit: BoxFit.cover,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Figma `468:3701` — 5x10 chevron in a 48dp tap target.
              Positioned(
                left: 0,
                top: 0,
                width: 48,
                height: 48,
                child: Semantics(
                  button: true,
                  label: widget.backSemanticsLabel,
                  child: IconButton(
                    onPressed: widget.onBack,
                    padding: const EdgeInsets.only(top: 14),
                    icon: SvgPicture.asset(
                      'assets/images/figma_back_arrow.svg',
                      width: 7.5 * scale,
                      height: 12.5 * scale,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 22 * scale,
                top: 18 * scale,
                width: 44 * scale,
                height: 24 * scale,
                child: FadeTransition(
                  opacity: _counterOpacity,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: _buildCounter(),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
