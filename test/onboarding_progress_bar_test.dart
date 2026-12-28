import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matri/core/router/onboarding_route_observer.dart';
import 'package:matri/core/theme/app_theme.dart';
import 'package:matri/core/widgets/onboarding_progress_bar.dart';

void main() {
  setUp(() {
    lastDisplayedProgress.value = 0;
    activeStepPath.value = null;
  });

  Widget buildHeader({required int step, required String routePath}) =>
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: OnboardingProgressBar(
            step: step,
            totalSteps: 8,
            routePath: routePath,
            onBack: () {},
            backSemanticsLabel: 'Back',
          ),
        ),
      );

  double progressValue(WidgetTester tester) =>
      tester
          .widget<Align>(find.byKey(const Key('progress-wave-fill')))
          .widthFactor! *
      (336.3 / 302);

  double counterOpacity(WidgetTester tester) =>
      tester.widget<FadeTransition>(find.byType(FadeTransition)).opacity.value;

  Offset incomingNumberOffset(WidgetTester tester) => tester
      .widget<SlideTransition>(find.byKey(const Key('step-number-incoming')))
      .position
      .value;

  Offset outgoingNumberOffset(WidgetTester tester) => tester
      .widget<SlideTransition>(find.byKey(const Key('step-number-outgoing')))
      .position
      .value;

  testWidgets('progress track is the Figma lavender wave with purple fill',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildHeader(step: 5, routePath: '/about-you'));

    expect(
      tester.getCenter(find.byType(SvgPicture)).dx,
      tester.getCenter(find.byType(IconButton)).dx,
    );
    expect(
      tester
          .widgetList<Image>(find.byType(Image))
          .map((Image image) => (image.image as AssetImage).assetName),
      containsAll(<String>[
        'assets/images/figma_lavender_wave.png',
        'assets/images/figma_purple_wave.png',
      ]),
    );
    expect(
      tester
          .widget<Align>(find.byKey(const Key('progress-wave-fill')))
          .widthFactor,
      0,
    );
  });

  testWidgets('progress fills after a delay and fades the counter in',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildHeader(step: 5, routePath: '/about-you'));

    expect(progressValue(tester), 0);
    expect(counterOpacity(tester), 0);

    await tester.pump(const Duration(milliseconds: 149));
    expect(progressValue(tester), 0);

    await tester.pump(const Duration(milliseconds: 2));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final double middle = progressValue(tester);
    expect(middle, greaterThan(0));
    expect(middle, lessThan(5 / 8));

    await tester.pumpAndSettle();
    expect(progressValue(tester), closeTo(5 / 8, 0.001));
    expect(counterOpacity(tester), closeTo(1, 0.001));
    expect(lastDisplayedProgress.value, closeTo(5 / 8, 0.001));
  });

  testWidgets('mascot moves with the wave forward and backward',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildHeader(step: 5, routePath: '/about-you'));
    final Finder mascot = find.byKey(const Key('progress-mascot'));
    final double start = tester.getTopLeft(mascot).dx;

    await tester.pump(const Duration(milliseconds: 151));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final double middle = tester.getTopLeft(mascot).dx;
    expect(middle, greaterThan(start));

    await tester.pumpAndSettle();
    final double forward = tester.getTopLeft(mascot).dx;
    expect(forward, greaterThan(middle));
    expect(find.text('5/8'), findsOneWidget);

    await tester.pumpWidget(buildHeader(step: 4, routePath: '/mobile-number'));
    expect(tester.getTopLeft(mascot).dx, closeTo(forward, 0.01));

    await tester.pump(const Duration(milliseconds: 151));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.getTopLeft(mascot).dx, lessThan(forward));

    await tester.pumpAndSettle();
    expect(tester.getTopLeft(mascot).dx,
        closeTo(start + (forward - start) * 4 / 5, 0.01));
  });

  testWidgets('returning from a later step animates the bar down',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildHeader(step: 8, routePath: '/question_three'));
    await tester.pump(const Duration(milliseconds: 151));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(progressValue(tester), closeTo(1, 0.001));

    await tester.pumpWidget(buildHeader(step: 7, routePath: '/question_two'));
    expect(progressValue(tester), closeTo(1, 0.001));

    await tester.pump(const Duration(milliseconds: 151));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(progressValue(tester), closeTo(7 / 8, 0.001));
  });

  testWidgets('step number rolls up when advancing',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildHeader(step: 4, routePath: '/about-you'));
    await tester.pump(const Duration(milliseconds: 151));
    await tester.pump();
    await tester.pumpAndSettle();

    await tester.pumpWidget(buildHeader(step: 5, routePath: '/question_one'));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(incomingNumberOffset(tester).dy, greaterThan(0));
    expect(outgoingNumberOffset(tester).dy, lessThan(0));

    await tester.pumpAndSettle();
    expect(incomingNumberOffset(tester).dy, 0);
    expect(outgoingNumberOffset(tester).dy, -24);
  });

  testWidgets('step number rolls down when going back',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildHeader(step: 5, routePath: '/question_one'));
    await tester.pump(const Duration(milliseconds: 151));
    await tester.pump();
    await tester.pumpAndSettle();

    await tester.pumpWidget(buildHeader(step: 4, routePath: '/about-you'));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(incomingNumberOffset(tester).dy, lessThan(0));
    expect(outgoingNumberOffset(tester).dy, greaterThan(0));

    await tester.pumpAndSettle();
    expect(incomingNumberOffset(tester).dy, 0);
    expect(outgoingNumberOffset(tester).dy, 24);
  });
}
