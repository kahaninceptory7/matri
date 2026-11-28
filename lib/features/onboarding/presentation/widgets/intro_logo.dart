import 'package:flutter/widgets.dart';

/// The Matri wordmark exported from Figma (295x168 at 3x).
class IntroLogo extends StatelessWidget {
  const IntroLogo({super.key, this.height = 56});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      height: height,
      filterQuality: FilterQuality.medium,
    );
  }
}
