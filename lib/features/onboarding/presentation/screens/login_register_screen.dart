import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/ambient_background.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../widgets/intro_logo.dart';

/// Screen 2 — login or register.
class LoginRegisterScreen extends StatelessWidget {
  const LoginRegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Scaffold(
      body: AmbientBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    // The logo keeps its Login Register position; the art, title
                    // and subtitle are one block centred in what remains.
                    const double logoBlockHeight =
                        AppSpacing.xxl + 56; // gap + IntroLogo height
                    final double middleHeight =
                    constraints.maxHeight > logoBlockHeight
                        ? constraints.maxHeight - logoBlockHeight
                        : 0;

                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.introInset,
                      ),
                      child: ConstrainedBox(
                        constraints:
                        BoxConstraints(minHeight: constraints.maxHeight),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(height: AppSpacing.xxl),
                            const IntroLogo(),
                            ConstrainedBox(
                              constraints:
                              BoxConstraints(minHeight: middleHeight),
                              child: Center(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      height: 500,
                                      child: SvgPicture.asset(
                                        'assets/images/icon.svg',
                                        height: 200,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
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
                                      l10n.loginRegisterTitle,
                                      textAlign: TextAlign.center,
                                      style: AppTypography.display24,
                                    ),
                                    const SizedBox(height: AppSpacing.md),
                                    Text(
                                      l10n.loginRegisterSubtitle,
                                      textAlign: TextAlign.center,
                                      style: AppTypography.tagline14,
                                    ),

                                  ],
                                ),
                              ),
                            ),
                          ],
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
                  onPressed: () => context.push(AppRoutes.mobileNumber),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
