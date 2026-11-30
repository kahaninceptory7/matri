import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_text_button.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../widgets/intro_screen_layout.dart';
import '../widgets/welcome_illustration.dart';

/// Screen 1 — "Welcome To Matri".
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return IntroScreenLayout(
      illustration: const WelcomeIllustration(),
      title: l10n.welcomeTitle,
      subtitle: l10n.welcomeTagline,
      actions: [
        PrimaryButton(
          label: l10n.turnOnNotification,
          // Permissions are deliberately not requested yet.
          onPressed: () => context.push(AppRoutes.loginRegister),
        ),
        AppTextButton(
          label: l10n.anotherTime,
          onPressed: () => context.push(AppRoutes.loginRegister),
        ),
      ],
    );
  }
}
