import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matri/core/router/app_routes.dart';
import 'package:matri/core/router/onboarding_route_observer.dart';
import 'package:matri/core/theme/app_theme.dart';
import 'package:matri/core/widgets/lavender_button.dart';
import 'package:matri/core/widgets/otp_box_row.dart';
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
      tester.widget<LavenderButton>(find.byType(LavenderButton)).onPressed !=
      null;

  bool countdownVisible(WidgetTester tester) =>
      find.byKey(const ValueKey<String>('countdown')).evaluate().isNotEmpty;

  bool resendVisible(WidgetTester tester) =>
      find.byKey(const ValueKey<String>('resend')).evaluate().isNotEmpty;

  Future<void> finishCountdown(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 40));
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

  testWidgets(
      'matches Figma geometry, title, shield placeholder and number row',
      (WidgetTester tester) async {
    container.read(onboardingProvider.notifier)
      ..setCountryDialCode('+91')
      ..setPhoneNumber('1234567890');
    await pumpScreen(tester);

    expect(find.text('2/7'), findsOneWidget);
    expect(find.text(l10n.otpTitle), findsOneWidget);
    expect(find.text(l10n.otpSubtitle('+91 1234567890')), findsOneWidget);

    // Shield SVG and pencil icon sit in their Figma slots.
    final SvgPicture shield = tester.widget<SvgPicture>(find.descendant(
      of: find.byKey(const Key('otp-shield-placeholder')),
      matching: find.byType(SvgPicture),
    ));
    expect((shield.bytesLoader as SvgAssetLoader).assetName,
        'assets/svgs/36-otp-shield-gradient.svg');
    expect(
      tester.getSize(find.byKey(const Key('otp-shield-placeholder'))),
      const Size(223, 223),
    );
    expect(
      tester.getSize(find.descendant(
        of: find.byKey(const Key('otp-shield-placeholder')),
        matching: find.byType(SvgPicture),
      )),
      const Size(140, 140),
    );
    final SvgPicture pencil = tester.widget<SvgPicture>(
        find.byKey(const Key('otp-edit-number-icon')));
    expect((pencil.bytesLoader as SvgAssetLoader).assetName,
        'assets/svgs/17-edit-pencil.svg');
    // Coordinates are Figma y minus the 44px status bar (SafeArea).
    expect(
      tester.getTopLeft(find.byKey(const Key('otp-shield-placeholder'))).dy,
      139,
    );
    expect(tester.getTopLeft(find.text(l10n.otpTitle)).dy, 322);
    expect(
      tester.getTopLeft(find.text(l10n.otpSubtitle('+91 1234567890'))).dy,
      361,
    );
    expect(tester.getTopLeft(find.byType(OtpBoxRow)).dy, 400);
    expect(tester.getTopLeft(find.text('00:40 Sec')).dy, 482);
    expect(
      tester.getRect(find.byType(LavenderButton)),
      const Rect.fromLTRB(33, 660, 360, 708),
    );
    expect(find.text('-'), findsNWidgets(5));
    expect(
      tester.getSize(find.byKey(const Key('otp-edit-number-icon'))),
      const Size(16, 17),
    );

    // Number row is an accessible tappable button.
    expect(
      find.ancestor(
        of: find.text(l10n.otpSubtitle('+91 1234567890')),
        matching: find.bySemanticsLabel(l10n.editPhoneNumber),
      ),
      findsOneWidget,
    );

    // Five 45x42 boxes centered, 9px apart (Figma `468:4066`).
    final OtpBoxRow row = tester.widget<OtpBoxRow>(find.byType(OtpBoxRow));
    expect(row.maxBoxWidth, 45);
    expect(row.boxHeight, 42);
    expect(row.gap, 9);
    expect(tester.getSize(find.byType(OtpBoxRow)).height, 42);
  });

  testWidgets('countdown counts down from 00:40 Sec to a resend row',
      (WidgetTester tester) async {
    await pumpScreen(tester);

    expect(countdownVisible(tester), isTrue);
    expect(
      tester
          .widget<AnimatedSwitcher>(find.byKey(const Key('otp-status-stack')))
          .duration,
      const Duration(milliseconds: 200),
    );
    expect(find.text('00:40 Sec'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('00:39 Sec'), findsOneWidget);
    expect(find.text('00:40 Sec'), findsNothing);

    await finishCountdown(tester);

    expect(resendVisible(tester), isTrue);
    expect(countdownVisible(tester), isFalse);
    expect(find.textContaining(l10n.resendPrompt), findsOneWidget);
    final Text resend = tester.widget<Text>(find.text(l10n.resendAction));
    expect(resend.style?.fontWeight, FontWeight.w700);
  });

  testWidgets('resend restarts the 40-second countdown',
      (WidgetTester tester) async {
    await pumpScreen(tester);
    await finishCountdown(tester);
    expect(resendVisible(tester), isTrue);

    final GestureDetector resend = tester.widget<GestureDetector>(
      find
          .ancestor(
            of: find.text(l10n.resendAction),
            matching: find.byType(GestureDetector),
          )
          .first,
    );
    resend.onTap!();
    await tester.pumpAndSettle();

    expect(countdownVisible(tester), isTrue);
    expect(find.text('00:40 Sec'), findsOneWidget);
  });

  testWidgets('re-entering OTP does not restart the countdown',
      (WidgetTester tester) async {
    await pumpScreen(tester);
    await finishCountdown(tester);
    expect(resendVisible(tester), isTrue);

    activeStepPath.value = AppRoutes.mobileNumber;
    await tester.pump();
    activeStepPath.value = AppRoutes.otp;
    await tester.pump();

    expect(resendVisible(tester), isTrue);
    expect(find.text('00:40 Sec'), findsNothing);
  });

  testWidgets('tapping the number row pops back to edit the mobile number',
      (WidgetTester tester) async {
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
          home: Builder(
            builder: (BuildContext context) => TextButton(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(builder: (_) => const OtpScreen()),
              ),
              child: const Text('Mobile number'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Mobile number'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(l10n.editPhoneNumber));
    await tester.pumpAndSettle();
    expect(find.text('Mobile number'), findsOneWidget);
  });

  testWidgets('recreating the OTP screen does not restart the countdown',
      (WidgetTester tester) async {
    await pumpScreen(tester);
    await finishCountdown(tester);
    expect(resendVisible(tester), isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await pumpScreen(tester);

    expect(resendVisible(tester), isTrue);
    expect(find.text('00:40 Sec'), findsNothing);
  });
}
