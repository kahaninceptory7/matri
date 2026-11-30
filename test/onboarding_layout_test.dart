import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matri/core/theme/app_theme.dart';
import 'package:matri/features/onboarding/presentation/screens/about_you_screen.dart';
import 'package:matri/features/onboarding/presentation/screens/login_register_screen.dart';
import 'package:matri/features/onboarding/presentation/screens/mobile_number_screen.dart';
import 'package:matri/features/onboarding/presentation/screens/otp_screen.dart';
import 'package:matri/features/onboarding/presentation/screens/question_one_screen.dart';
import 'package:matri/features/onboarding/presentation/screens/question_three_screen.dart';
import 'package:matri/features/onboarding/presentation/screens/question_two_screen.dart';
import 'package:matri/features/onboarding/presentation/screens/welcome_screen.dart';
import 'package:matri/features/onboarding/presentation/widgets/intro_logo.dart';
import 'package:matri/features/onboarding/presentation/widgets/welcome_illustration.dart';
import 'package:matri/l10n/generated/app_localizations.dart';

void main() {
  final Map<String, Widget> screens = <String, Widget>{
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
    testWidgets('${entry.key} fits 320x640 at 1.3x text', (WidgetTester tester) async {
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

      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('welcome keeps the centred illustration block and Figma size',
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

    expect(
      tester.getSize(find.byType(WelcomeIllustration)),
      const Size(287, 265),
    );
    expect(
      tester.getTopLeft(find.byType(WelcomeIllustration)),
      const Offset(58, 155.5),
    );
    expect(tester.getTopLeft(find.byType(IntroLogo)).dy, 24);
    expect(tester.getSize(find.byType(IntroLogo)).height, 56);
  });
}
