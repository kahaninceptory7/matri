import 'package:flutter/widgets.dart';

/// Figma `82:1582`: the woman with the phone plus the three floating avatars.
///
/// The art is drawn at its design size (287x265, inside the 393x852 frame) so
/// it matches the supplied Figma screen instead of shrinking with the space
/// left over by the layout. Positions are the exact offsets from the frame.
class WelcomeIllustration extends StatelessWidget {
  const WelcomeIllustration({super.key});

  static const double _width = 287;
  static const double _height = 265;

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: _width,
      height: _height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Illustrator 1 — 184x265 at x=40.
          Positioned(
            left: 40,
            top: 0,
            width: 184,
            height: 265,
            child: _IllustrationImage('assets/images/welcome_woman.png'),
          ),
          // Avatar Image (purple) — 59x59 at (228, 133).
          Positioned(
            left: 228,
            top: 133,
            width: 59,
            height: 59,
            child: _IllustrationImage('assets/images/welcome_avatar_purple.png'),
          ),
          // Pink avatar — 73.485x73.485 at (-6.74, 21.26).
          Positioned(
            left: -6.74,
            top: 21.26,
            width: 73.485,
            height: 73.485,
            child: _IllustrationImage('assets/images/welcome_avatar_pink.png'),
          ),
          // Grey avatar — 36x36 at (206, 39).
          Positioned(
            left: 206,
            top: 39,
            width: 36,
            height: 36,
            child: _IllustrationImage('assets/images/welcome_avatar_grey.png'),
          ),
        ],
      ),
    );
  }
}

class _IllustrationImage extends StatelessWidget {
  const _IllustrationImage(this.asset);

  final String asset;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
  }
}
