import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matri/core/theme/app_theme.dart';
import 'package:matri/core/widgets/lavender_button.dart';
import 'package:matri/features/onboarding/presentation/screens/about_you_screen.dart';
import 'package:matri/features/onboarding/presentation/screens/login_register_screen.dart';
import 'package:matri/features/onboarding/presentation/screens/mobile_number_screen.dart';
import 'package:matri/features/onboarding/presentation/screens/otp_screen.dart';
import 'package:matri/features/onboarding/presentation/screens/question_one_screen.dart';
import 'package:matri/features/onboarding/presentation/screens/question_three_screen.dart';
import 'package:matri/features/onboarding/presentation/screens/question_two_screen.dart';
import 'package:matri/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:matri/features/onboarding/presentation/screens/welcome_screen.dart';
import 'package:matri/features/onboarding/presentation/widgets/welcome_illustration.dart';
import 'package:matri/l10n/generated/app_localizations.dart';

void main() {
  final Map<String, Widget> screens = <String, Widget>{
    'splash': const SplashScreen(),
    'welcome': const WelcomeScreen(),
    'loginRegister': const LoginRegisterScreen(),
    'mobile': const MobileNumberScreen(),
    'otp': const OtpScreen(),
    'aboutYou': const AboutYouScreen(),
    'symptoms': const QuestionOneScreen(),
    'medications': const QuestionTwoScreen(),
    'conditions': const QuestionThreeScreen(),
  };

  for (final MapEntry<String, Widget> entry in screens.entries) {
    testWidgets('${entry.key} fits 320x640 at 1.3x text',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: entry.value,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      if (entry.key == 'splash') {
        await tester
            .pump(const Duration(seconds: 2)); // drain auto-advance timer
      }

      expect(tester.takeException(), isNull);
    });
  }

  for (final MapEntry<String, Widget> entry in screens.entries.where(
    (MapEntry<String, Widget> e) => <String>[
      'mobile',
      'otp',
      'aboutYou',
      'symptoms',
      'medications',
      'conditions',
    ].contains(e.key),
  )) {
    testWidgets('${entry.key} places the bottom button 16dp above the footer',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: entry.value,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final Finder button = find.byType(LavenderButton);
      final Finder footer = find.byKey(const Key('onboarding-footer'));
      if (footer.evaluate().isNotEmpty) {
        expect(
          tester.widget<Padding>(footer).padding,
          const EdgeInsets.all(16),
        );
        expect(
          tester
              .getBottomRight(
                find.descendant(of: footer, matching: find.byType(Align)),
              )
              .dy,
          852 - 16,
        );
        expect(
          tester.getBottomLeft(button).dy + 16,
          tester.getTopLeft(footer).dy,
        );
      } else {
        expect(tester.getBottomLeft(button).dy, 852 - 16);
      }
    });
  }

  testWidgets('welcome matches Figma layout at 393x852',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const WelcomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = lookupAppLocalizations(const Locale('en'));
    expect(find.text(l10n.welcomeTitle), findsOneWidget);
    expect(find.text(l10n.letsGetStarted), findsOneWidget);
    expect(
        tester.getSize(find.byType(WelcomeIllustration)), const Size(287, 265));
  });
}
