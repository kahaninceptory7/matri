import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/ambient_background.dart';
import 'intro_logo.dart';

/// Shared Figma intro layout (`82:1575`): logo at y=68, content column at
/// y=223 with 36px gaps, and 345px-wide buttons.
///
/// The metrics are fixed to the 393x852 design frame rather than flexed, so
/// the illustration keeps its design size. On shorter screens the content
/// scrolls instead of being squeezed.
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AmbientBackground(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double viewportWidth = constraints.maxWidth;
            final double viewportHeight = constraints.maxHeight;
            final double systemTop = MediaQuery.paddingOf(context).top;

            // The illustration is 287 wide, so never make the content column
            // narrower than that on small phones.
            final double contentWidth = math.min(
              345.0,
              math.max(287.0, viewportWidth - 48),
            );
            // Figma places the 345px column at x=29 (not perfectly centred).
            // On wider screens the whole 393px design frame stays centred.
            final double frameLeft = math.max(0.0, (viewportWidth - 393) / 2);
            final double leftInset = frameLeft + 29;
            final double rightInset =
                math.max(0.0, viewportWidth - leftInset - contentWidth);

            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: viewportHeight),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    leftInset,
                    // Figma logo starts at y=68; the body begins below the
                    // status bar, so subtract the system inset here.
                    math.max(0.0, 68 - systemTop),
                    rightInset,
                    // Figma content ends at y=720, leaving 132 to the bottom
                    // of the frame (including the home indicator area).
                    132,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const IntroLogo(height: 56),
                      const SizedBox(height: 99),
                      SizedBox(
                        width: contentWidth,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            illustration,
                            const SizedBox(height: 36),
                            SizedBox(
                              width: math.min(271.0, contentWidth),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    title,
                                    textAlign: TextAlign.center,
                                    style: AppTypography.display28,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    subtitle,
                                    textAlign: TextAlign.center,
                                    style: AppTypography.tagline14,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 36),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (int i = 0; i < actions.length; i++) ...[
                                  if (i > 0) const SizedBox(height: 8),
                                  actions[i],
                                ],
                              ],
                            ),
                          ],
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
    );
  }
}
