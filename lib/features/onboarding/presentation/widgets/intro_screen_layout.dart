import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/ambient_background.dart';
import 'intro_logo.dart';

/// Welcome intro layout: the logo uses the same top gap and size as the
/// "Let's get you started" screen, while the horizontal column keeps the
/// Figma Welcome metrics (345px wide at x=29).
///
/// The illustration, title and subtitle are one block, centred in the space
/// between the logo and the pinned bottom actions. The artwork keeps its
/// design size; on shorter screens the middle area scrolls while the actions
/// stay at the bottom.
class IntroScreenLayout extends StatelessWidget {
  const IntroScreenLayout({
    required this.illustration,
    required this.title,
    required this.subtitle,
    required this.actions,
    super.key,
  });

  final Widget illustration;
  final String title;
  final String subtitle;
  final List<Widget> actions;

  /// Same values as Get Started: 24px gap below the safe area + 56px logo.
  static const double _logoGap = 24;
  static const double _logoHeight = 56;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AmbientBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints outer) {
              final double viewportWidth = outer.maxWidth;

              // Figma places the 345px column at x=29. Keep that column on
              // Welcome while the frame itself stays centred on wider screens.
              final double contentWidth = math.min(
                345.0,
                math.max(287.0, viewportWidth - 48),
              );
              final double frameLeft =
                  math.max(0.0, (viewportWidth - 393) / 2);
              final double leftInset = frameLeft + 29;
              final double rightInset =
                  math.max(0.0, viewportWidth - leftInset - contentWidth);

              return Column(
                children: [
                  Expanded(
                    child: LayoutBuilder(
                      builder: (BuildContext context, BoxConstraints inner) {
                        final double middleHeight = math.max(
                          0.0,
                          inner.maxHeight - _logoGap - _logoHeight,
                        );
                        // The art, title and subtitle are one block centred
                        // in the middle area. Its size never changes; if it
                        // is too tall the scroll view handles the overflow.

                        return SingleChildScrollView(
                          child: ConstrainedBox(
                            constraints:
                                BoxConstraints(minHeight: inner.maxHeight),
                            child: Padding(
                              padding: EdgeInsets.only(
                                left: leftInset,
                                right: rightInset,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const SizedBox(height: _logoGap),
                                  const IntroLogo(),
                                  ConstrainedBox(
                                    constraints:
                                        BoxConstraints(minHeight: middleHeight),
                                    child: Center(
                                      child: SizedBox(
                                        width: contentWidth,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            illustration,
                                            const SizedBox(height: 36),
                                            SizedBox(
                                              width:
                                                  math.min(271.0, contentWidth),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    title,
                                                    textAlign: TextAlign.center,
                                                    style: AppTypography
                                                        .display28,
                                                  ),
                                                  const SizedBox(height: 8),
                                                  Text(
                                                    subtitle,
                                                    textAlign: TextAlign.center,
                                                    style: AppTypography
                                                        .tagline14,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(leftInset, 16, rightInset, 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (int i = 0; i < actions.length; i++) ...[
                          if (i > 0) const SizedBox(height: 8),
                          actions[i],
                        ],
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
