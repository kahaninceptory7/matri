import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import 'ambient_background.dart';

/// Shared onboarding shell: ambient background, optional progress header,
/// scroll-safe body and a pinned bottom action area.
class OnboardingScaffold extends StatelessWidget {
  const OnboardingScaffold({
    required this.body,
    this.header,
    this.bottom,
    this.horizontalPadding = AppSpacing.stepInset,
    super.key,
  });

  final Widget body;
  final Widget? header;
  final Widget? bottom;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AmbientBackground(
        child: SafeArea(
          child: Column(
            children: [
              if (header != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 23, 0),
                  child: header,
                ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(top: 24, bottom: 16),
                    child: body,
                  ),
                ),
              ),
              if (bottom != null)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    8,
                    horizontalPadding,
                    16,
                  ),
                  child: bottom,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
