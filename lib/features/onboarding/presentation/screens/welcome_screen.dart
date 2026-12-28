import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/ambient_background.dart';
import '../../../../core/widgets/lavender_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../widgets/welcome_illustration.dart';

/// Welcome screen (Figma 468:3605).
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Scaffold(
      body: AmbientBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double scale = constraints.maxWidth / 393;
              double s(double v) => v * scale;

              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: SizedBox(
                    width: constraints.maxWidth,
                    child: Column(
                      children: [
                        SizedBox(height: s(61)),
                        Image.asset(
                          'assets/images/logo.png',
                          width: s(128.1),
                          height: s(46.21),
                          filterQuality: FilterQuality.medium,
                        ),
                        SizedBox(height: s(54.79)),
                        SizedBox(
                          width: s(287),
                          height: s(265),
                          child: const FittedBox(
                            fit: BoxFit.contain,
                            alignment: Alignment.topCenter,
                            child: WelcomeIllustration(),
                          ),
                        ),
                        SizedBox(height: s(21)),
                        SizedBox(
                          width: s(345),
                          child: Column(
                            children: [
                              SizedBox(
                                width: s(271),
                                child: Text(
                                  l10n.welcomeTitle,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.display28.copyWith(
                                    fontSize: 24 * scale,
                                    height: 40 / 24,
                                  ),
                                ),
                              ),
                              SizedBox(height: s(8)),
                              SizedBox(
                                width: s(271),
                                child: Text(
                                  l10n.welcomeTagline,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.tagline14.copyWith(
                                    fontSize: 14 * scale,
                                    height: 20 / 14,
                                    color: AppColors.placeholder,
                                  ),
                                ),
                              ),
                              SizedBox(height: s(16)),
                              SizedBox(
                                width: s(345),
                                child: LavenderButton(
                                  label: l10n.letsGetStarted,
                                  onPressed: () =>
                                      context.push(AppRoutes.mobileNumber),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: s(24)),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
