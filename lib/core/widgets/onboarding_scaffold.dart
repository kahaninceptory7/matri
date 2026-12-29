import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import 'ambient_background.dart';

/// Shared onboarding shell: ambient background, optional progress header,
/// scroll-safe body and a pinned bottom action area.
///
/// [footer] is inset 16dp on all sides; [bottom] sits directly above it with
/// 16dp of bottom padding.
class OnboardingScaffold extends StatelessWidget {
  const OnboardingScaffold({
    required this.body,
    this.header,
    this.bottom,
    this.footer,
    this.background,
    this.overlay,
    this.horizontalPadding = AppSpacing.xxl,
    this.headerPadding = EdgeInsets.zero,
    this.footerHeight = 80,
    this.scrollableBody = true,
    super.key,
  });

  final Widget body;
  final Widget? header;
  final Widget? bottom;
  final Widget? footer;
  final EdgeInsets headerPadding;
  final double footerHeight;
  /// Positioned widget drawn behind the scaffold content (e.g. a Figma card).
  /// Its coordinates are relative to the top-left of [SafeArea].
  final Widget? background;

  /// Positioned widget drawn above the scaffold (e.g. the top mascot badge).
  /// Its coordinates are relative to the top-left of [SafeArea].
  final Widget? overlay;
  final double horizontalPadding;

  /// When `false`, [body] is placed directly in the [Expanded] slot without
  /// the default outer [SingleChildScrollView] or [horizontalPadding].
  final bool scrollableBody;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AmbientBackground(
        child: SafeArea(
          child: Stack(
            children: [
              if (background != null) background!,
              Column(
                children: [
                  if (header != null)
                    Padding(
                      padding: headerPadding,
                      child: header,
                    ),
                  Expanded(
                    child: scrollableBody
                        ? Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: horizontalPadding,
                            ),
                            child: SingleChildScrollView(
                              padding:
                                  const EdgeInsets.only(top: 24, bottom: 16),
                              child: body,
                            ),
                          )
                        : body,
                  ),
                  if (bottom != null)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        8,
                        horizontalPadding,
                        16,
                      ),
                      child: bottom!,
                    ),
                  if (footer != null)
                  SizedBox(
                    height: footerHeight,
                    child: Padding(
                      key: const Key('onboarding-footer'),
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: footer!,
                      ),
                    ),
                  ),
                    
                ],
              ),
              if (overlay != null) overlay!,
            ],
          ),
        ),
      ),
    );
  }
}
