import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:matri/core/router/app_router.dart';
import 'package:matri/core/router/app_routes.dart';
import 'package:matri/core/theme/app_theme.dart';
import 'package:matri/core/widgets/pop_scope.dart';
import 'package:matri/features/onboarding/application/onboarding_notifier.dart';
import 'package:matri/features/onboarding/application/onboarding_state.dart';
import 'package:matri/features/onboarding/domain/onboarding_step.dart';
import 'package:matri/features/onboarding/presentation/screens/about_you_screen.dart';
import 'package:matri/features/onboarding/presentation/screens/mobile_number_screen.dart';
import 'package:matri/features/onboarding/presentation/screens/otp_screen.dart';
import 'package:matri/features/onboarding/presentation/screens/welcome_screen.dart';
import 'package:matri/l10n/generated/app_localizations.dart';

void main() {
  late ProviderContainer container;
  late GoRouter router;
  late AppLocalizations l10n;

  setUp(() {
    container = ProviderContainer();
    router = createAppRouter();
    l10n = lookupAppLocalizations(const Locale('en'));
  });

  tearDown(() => container.dispose());

  Widget buildApp() => UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      );

  /// Run at the design frame size (393x852).
  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildApp());
    await tester.pump(); // splash
    // Lottie decodes its dotLottie archive and images with real async work.
    for (int i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    await tester.pump(const Duration(seconds: 4)); // mascot Lottie finishes
    await tester.pumpAndSettle();
  }

  /// Sends the same `popRoute` notification the Android back button sends.
  Future<void> systemBack(WidgetTester tester) async {
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.navigation.name,
      SystemChannels.navigation.codec.encodeMethodCall(
        const MethodCall('popRoute'),
      ),
      (_) {},
    );
    await tester.pump();
    await tester.pumpAndSettle();
  }

  Future<void> reachMobileNumber(WidgetTester tester) async {
    await tester.tap(find.text(l10n.letsGetStarted));
    await tester.pumpAndSettle();
    expect(find.byType(MobileNumberScreen), findsOneWidget);
  }

  Future<void> reachAboutYou(WidgetTester tester) async {
    await reachMobileNumber(tester);
    await tester.enterText(find.byType(TextField), '9876543210');
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.verify));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '12345');
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.continueLabel));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(find.byType(AboutYouScreen), findsOneWidget);
  }

  Future<void> continuePastPeriodPain(WidgetTester tester) async {
    expect(find.text('4/7'), findsOneWidget);
    await tester.tap(find.text(l10n.continueLabel));
    await tester.pumpAndSettle();
  }

  testWidgets('system back between steps keeps selections and updates 5→6→7',
      (WidgetTester tester) async {
    await pumpApp(tester);
    await reachAboutYou(tester);

    await tester.tap(find.text(l10n.continueLabel));
    await tester.pumpAndSettle();
    await continuePastPeriodPain(tester);
    expect(find.text('5/7'), findsOneWidget);
    await tester.tap(find.text(l10n.symptomCramps));
    await tester.pumpAndSettle();

    await tester.tap(find.text(l10n.continueLabel));
    await tester.pumpAndSettle();
    expect(find.text('6/7'), findsOneWidget);
    await tester.tap(find.text(l10n.medicationEmergencyPills));
    await tester.pumpAndSettle();

    await tester.tap(find.text(l10n.continueLabel));
    await tester.pumpAndSettle();
    expect(find.text('7/7'), findsOneWidget);
    await tester.tap(find.text(l10n.conditionLowIron));
    await tester.pumpAndSettle();

    await systemBack(tester);
    expect(find.text('6/7'), findsOneWidget);
    OnboardingState state = container.read(onboardingProvider);
    expect(state.step, 6);
    expect(state.symptoms, <String>{'cramps'});
    expect(state.medications, <String>{'emergencyPills'});
    expect(state.conditions, <String>{'lowIron'});

    await systemBack(tester);
    expect(find.text('5/7'), findsOneWidget);
    state = container.read(onboardingProvider);
    expect(state.step, 5);
    expect(state.symptoms, <String>{'cramps'});
    expect(state.medications, <String>{'emergencyPills'});
    expect(state.conditions, <String>{'lowIron'});

    // The in-app arrow runs the same handler as system back.
    await tester.tap(find.bySemanticsLabel(l10n.backButtonLabel));
    await tester.pumpAndSettle();
    expect(find.text('4/7'), findsOneWidget);
    state = container.read(onboardingProvider);
    expect(state.step, 4);
    expect(state.symptoms, <String>{'cramps'});
    expect(state.medications, <String>{'emergencyPills'});
    expect(state.conditions, <String>{'lowIron'});
  });

  testWidgets('OTP system back returns to mobile number and clears the OTP',
      (WidgetTester tester) async {
    await pumpApp(tester);
    await reachMobileNumber(tester);

    await tester.enterText(find.byType(TextField), '9876543210');
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.verify));
    await tester.pumpAndSettle();
    expect(find.byType(OtpScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField), '12345');
    await tester.pumpAndSettle();
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      '12345',
    );

    await systemBack(tester);
    expect(find.byType(MobileNumberScreen), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '9876543210',
    );
    expect(
        container.read(onboardingProvider).step, OnboardingSteps.mobileNumber);

    await tester.tap(find.text(l10n.verify));
    await tester.pumpAndSettle();
    expect(find.byType(OtpScreen), findsOneWidget);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      isEmpty,
    );

    await systemBack(tester); // OTP -> mobile number
    await systemBack(tester); // mobile number -> welcome
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });

  testWidgets('About You system back returns to verification and keeps data',
      (WidgetTester tester) async {
    await pumpApp(tester);
    await reachAboutYou(tester);

    await tester.enterText(find.byType(TextField).first, 'me@example.com');
    await tester.pumpAndSettle();
    expect(container.read(onboardingProvider).email, 'me@example.com');

    await systemBack(tester);
    expect(find.byType(OtpScreen), findsOneWidget);
    expect(container.read(onboardingProvider).step, OnboardingSteps.otp);
    expect(container.read(onboardingProvider).email, 'me@example.com');

    await systemBack(tester);
    expect(find.byType(MobileNumberScreen), findsOneWidget);
    expect(container.read(onboardingProvider).email, 'me@example.com');
  });

  testWidgets('Welcome system back is not intercepted',
      (WidgetTester tester) async {
    await pumpApp(tester);

    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.byType(PopScope, skipOffstage: false), findsNothing);

    await systemBack(tester);
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      AppRoutes.welcome,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('system back walks the flow back to Welcome without exiting',
      (WidgetTester tester) async {
    await pumpApp(tester);
    await reachAboutYou(tester);

    for (final Type screen in <Type>[
      OtpScreen,
      MobileNumberScreen,
      WelcomeScreen,
    ]) {
      await systemBack(tester);
      expect(find.byType(screen), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });
}
