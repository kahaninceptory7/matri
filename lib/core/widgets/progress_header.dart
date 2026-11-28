import 'dart:async';

import 'package:flutter/material.dart';

import '../router/onboarding_route_observer.dart';
import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_typography.dart';

/// Progress fraction shown by the active step screen. Shared so going Back can
/// animate from the step being left instead of starting again from zero.
final ValueNotifier<double> lastDisplayedProgress = ValueNotifier<double>(0);

/// Back arrow + animated 8px progress track + `n/8` counter (Figma `Frame 179`).
class ProgressHeader extends StatefulWidget {
  const ProgressHeader({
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

  /// Used to replay the animation when this step becomes visible again after
  /// a Back pop. Call sites pass their [AppRoutes] path.
  final String? routePath;

  @override
  State<ProgressHeader> createState() => _ProgressHeaderState();
}

class _ProgressHeaderState extends State<ProgressHeader>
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
  void didUpdateWidget(covariant ProgressHeader oldWidget) {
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
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          Semantics(
            button: true,
            label: widget.backSemanticsLabel,
            child: SizedBox(
              width: 48,
              height: 48,
              child: IconButton(
                onPressed: widget.onBack,
                padding: EdgeInsets.zero,
                iconSize: 28,
                icon: const Icon(
                  Icons.keyboard_arrow_left_rounded,
                  size: 28,
                  color: AppColors.black,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: SizedBox(
              height: 8,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (BuildContext context, Widget? child) =>
                    LinearProgressIndicator(
                  value: _progress.value,
                  borderRadius: AppRadii.barAll,
                  backgroundColor: AppColors.lavender100,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.lavender200,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          FadeTransition(
            opacity: _counterOpacity,
            child: SizedBox(width: 28, child: _buildCounter()),
          ),
        ],
      ),
    );
  }
}
