import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:lottie/lottie.dart';

/// Base widget for the app's bundled Lottie animations.
///
/// Pass only the file name, e.g. `'mascot.lottie'`; the
/// `assets/animations/` directory is prepended here. Without [width] and
/// [height] the composition's own size is used.
class AppAnimation extends StatefulWidget {
  const AppAnimation({
    required this.animation,
    super.key,
    this.width,
    this.height,
    this.repeat = true,
    this.onCompleted,
  });

  final String animation;
  final double? width;
  final double? height;

  /// Whether the animation loops. When false, [onCompleted] fires after one play.
  final bool repeat;
  final VoidCallback? onCompleted;

  static const String assetDirectory = 'assets/animations/';

  @override
  State<AppAnimation> createState() => _AppAnimationState();
}

class _AppAnimationState extends State<AppAnimation> {
  Timer? _completionTimer;

  @override
  void dispose() {
    _completionTimer?.cancel();
    super.dispose();
  }

  void _onLoaded(LottieComposition composition) {
    if (widget.repeat ||
        widget.onCompleted == null ||
        _completionTimer != null) {
      return;
    }
    _completionTimer = Timer(composition.duration, () {
      if (mounted) widget.onCompleted?.call();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Lottie.asset(
      '${AppAnimation.assetDirectory}${widget.animation}',
      width: widget.width,
      height: widget.height,
      repeat: widget.repeat,
      onLoaded: _onLoaded,
      decoder: _decodeLottie,
    );
  }
}

/// dotLottie archives put a dotLottie `manifest.json` next to the Lottie JSON;
/// the upstream alpha decoder picks `manifest.json` first, so skip it here.
Future<LottieComposition?> _decodeLottie(List<int> bytes) {
  if (bytes.length > 1 && bytes[0] == 0x50 && bytes[1] == 0x4B) {
    return LottieComposition.decodeZip(
      bytes,
      filePicker: (files) {
        final jsonFiles = files.where((f) => f.name.endsWith('.json'));
        return jsonFiles.firstWhere(
          (f) => f.name != 'manifest.json',
          orElse: () => jsonFiles.first,
        );
      },
    );
  }
  return LottieComposition.fromBytes(bytes);
}
