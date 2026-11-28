import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matri/core/router/app_routes.dart';
import 'package:matri/core/router/onboarding_route_observer.dart';
import 'package:matri/core/theme/app_theme.dart';
import 'package:matri/core/widgets/otp_box_row.dart';
import 'package:matri/core/widgets/primary_button.dart';
import 'package:matri/features/onboarding/application/onboarding_notifier.dart';
import 'package:matri/features/onboarding/presentation/screens/otp_screen.dart';
import 'package:matri/l10n/generated/app_localizations.dart';

void main() {
  final AppLocalizations l10n = lookupAppLocalizations(const Locale('en'));

  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    activeStepPath.value = AppRoutes.otp;
  });

  tearDown(() {
    activeStepPath.value = null;
    container.dispose();
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const OtpScreen(),
        ),
      ),
    );
    await tester.pump();
  }

  bool continueEnabled(WidgetTester tester) =>
      tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed != null;

  bool autoFetchVisible(WidgetTester tester) =>
      find.byKey(const ValueKey<String>('auto-fetch')).evaluate().isNotEmpty;

  bool resendVisible(WidgetTester tester) =>
      find.byKey(const ValueKey<String>('resend')).evaluate().isNotEmpty;

  Future<void> finishAutoFetch(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 30));
    await tester.pump(const Duration(milliseconds: 250));
  }

  testWidgets('OTP field does not take focus until its boxes are tapped',
      (WidgetTester tester) async {
    await pumpScreen(tester);

    expect(
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isFalse,
    );

    await tester.tap(find.byType(OtpBoxRow));
    await tester.pump();

    expect(
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isTrue,
    );
  });

  testWidgets('Continue enables only when all five OTP digits are entered',
      (WidgetTester tester) async {
    await pumpScreen(tester);
    expect(continueEnabled(tester), isFalse);

    await tester.enterText(find.byType(TextField), '1234');
    await tester.pump();
    expect(continueEnabled(tester), isFalse);

    await tester.enterText(find.byType(TextField), '12345');
    await tester.pump();
    expect(continueEnabled(tester), isTrue);

    await tester.enterText(find.byType(TextField), '1234');
    await tester.pump();
    expect(continueEnabled(tester), isFalse);
  });

  testWidgets('subtitle masks the number and shows only the last 3 digits',
      (WidgetTester tester) async {
    container.read(onboardingProvider.notifier)
      ..setCountryDialCode('+91')
      ..setPhoneNumber('9876543210');
    await pumpScreen(tester);

    expect(find.textContaining('*******210'), findsOneWidget);
    expect(find.textContaining('+91'), findsNothing);
    expect(find.textContaining('9876543210'), findsNothing);
  });

  testWidgets('auto-fetch row counts down from 00:30 to a resend row',
      (WidgetTester tester) async {
    await pumpScreen(tester);

    expect(autoFetchVisible(tester), isTrue);
    expect(
      tester
          .widget<AnimatedSwitcher>(find.byKey(const Key('otp-status-stack')))
          .duration,
      const Duration(milliseconds: 200),
    );
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('00:30'), findsOneWidget);
    expect(find.text(l10n.autoFetchingOtp), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('00:29'), findsOneWidget);
    expect(find.text('00:30'), findsNothing);

    await finishAutoFetch(tester);

    expect(resendVisible(tester), isTrue);
    expect(autoFetchVisible(tester), isFalse);
    final Text resend = tester.widget<Text>(find.text(l10n.resendAction));
    expect(resend.style?.fontWeight, FontWeight.w700);
  });

  testWidgets('resend restarts the 30-second countdown',
      (WidgetTester tester) async {
    await pumpScreen(tester);
    await finishAutoFetch(tester);
    expect(resendVisible(tester), isTrue);

    final GestureDetector resend = tester.widget<GestureDetector>(
      find.ancestor(
        of: find.text(l10n.resendAction),
        matching: find.byType(GestureDetector),
      ).first,
    );
    resend.onTap!();
    await tester.pumpAndSettle();

    expect(autoFetchVisible(tester), isTrue);
    expect(find.text('00:30'), findsOneWidget);
  });

  testWidgets('re-entering OTP does not restart the countdown',
      (WidgetTester tester) async {
    await pumpScreen(tester);
    await finishAutoFetch(tester);
    expect(resendVisible(tester), isTrue);

    activeStepPath.value = AppRoutes.mobileNumber;
    await tester.pump();
    activeStepPath.value = AppRoutes.otp;
    await tester.pump();

    expect(resendVisible(tester), isTrue);
    expect(find.text('00:30'), findsNothing);
  });

  testWidgets('recreating the OTP screen does not restart the countdown',
      (WidgetTester tester) async {
    await pumpScreen(tester);
    await finishAutoFetch(tester);
    expect(resendVisible(tester), isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await pumpScreen(tester);

    expect(resendVisible(tester), isTrue);
    expect(find.text('00:30'), findsNothing);
  });
}
