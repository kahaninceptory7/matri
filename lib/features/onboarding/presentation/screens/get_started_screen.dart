import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/router/onboarding_navigation.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/ambient_background.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../widgets/intro_logo.dart';

/// Screen 2 — "Let's get you started".
class GetStartedScreen extends StatelessWidget {
  const GetStartedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return OnboardingPopScope(
      child: Scaffold(
        body: AmbientBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.introInset,
                      ),
                      child: ConstrainedBox(
                        constraints:
                            BoxConstraints(minHeight: constraints.maxHeight),
                        child: IntrinsicHeight(
                          child: Column(
                            children: [
                              const SizedBox(height: AppSpacing.xxl),
                              const IntroLogo(),
                              const Spacer(),
                              SizedBox(
                                height: 289,
                                child: Image.asset(
                                  'assets/images/intro_sofa.png',
                                  filterQuality: FilterQuality.medium,
                                  excludeFromSemantics: true,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Text(
                                l10n.letsGetStartedTitle,
                                textAlign: TextAlign.center,
                                style: AppTypography.display24,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                l10n.letsGetStartedSubtitle,
                                textAlign: TextAlign.center,
                                style: AppTypography.tagline14,
                              ),
                              const Spacer(),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.introInset,
                  AppSpacing.lg,
                  AppSpacing.introInset,
                  AppSpacing.xxl,
                ),
                child: PrimaryButton(
                  label: l10n.continueLabel,
                  onPressed: () => context.go(AppRoutes.mobileNumber),
                ),
              ),
            ],
          ),
        ),
      ),
    )
    );
  }
}
