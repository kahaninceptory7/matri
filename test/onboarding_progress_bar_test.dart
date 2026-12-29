import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matri/core/router/app_routes.dart';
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

  testWidgets('progress track is the Figma lavender wave with purple fill',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildHeader(step: 5, routePath: '/about-you'));

    expect(find.bySemanticsLabel('Back'), findsOneWidget);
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

  testWidgets('back button is a 48dp circle with centered chevron and tap',
      (WidgetTester tester) async {
    int taps = 0;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: OnboardingProgressBar(
          step: 4,
          totalSteps: 7,
          routePath: AppRoutes.periodPain,
          onBack: () => taps++,
          backSemanticsLabel: 'Back',
        ),
      ),
    ));

    final Finder button = find.bySemanticsLabel('Back');
    expect(button, findsOneWidget);
    expect(tester.getSize(button), const Size(48, 48));
    expect(tester.getRect(button).left, greaterThan(0));
    expect(tester.getRect(button).top, greaterThan(0));
    expect(tester.widget<Semantics>(button).properties.button, isTrue);
    expect(
      find.descendant(
        of: button,
        matching: find.byWidgetPredicate(
            (Widget w) => w is Material && w.type == MaterialType.circle),
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<InkWell>(find.descendant(
            of: button,
            matching: find.byType(InkWell),
          ))
          .customBorder,
      isA<CircleBorder>(),
    );
    expect(tester.getRect(find.byType(SvgPicture)).center,
        tester.getRect(button).center);

    await tester.tap(button);
    expect(taps, 1);
  });

  testWidgets('back circle, mascot and counter keep non-overlapping padding',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(buildHeader(step: 1, routePath: '/mobile-number'));
    final Finder back = find.bySemanticsLabel('Back');
    final Finder mascot = find.byKey(const Key('progress-mascot'));
    expect(tester.getRect(back), const Rect.fromLTRB(8, 8, 56, 56));
    expect(tester.getRect(mascot).center.dy,
        closeTo(tester.getRect(back).center.dy, 0.5));
    expect(tester.getRect(find.text('1/8')).center.dy,
        closeTo(tester.getRect(back).center.dy, 0.5));
    expect(tester.getRect(find.text('1/8')).right, closeTo(371, 0.5));
    expect(tester.getRect(mascot).left,
        greaterThanOrEqualTo(tester.getRect(back).right + 10));
    expect(tester.getRect(find.text('1/8')).left,
        greaterThanOrEqualTo(tester.getRect(mascot).right + 10));

    await tester.pumpAndSettle();
    await tester.pumpWidget(buildHeader(step: 8, routePath: '/question_three'));
    await tester.pump(const Duration(milliseconds: 151));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(tester.getRect(mascot).center.dy,
        closeTo(tester.getRect(back).center.dy, 0.5));
    expect(tester.getRect(find.text('8/8')).right, closeTo(371, 0.5));
    expect(tester.getRect(find.text('8/8')).left,
        greaterThanOrEqualTo(tester.getRect(mascot).right + 10));

    // Scaled narrow screen keeps the same positive gaps.
    tester.view.physicalSize = const Size(320, 640);
    await tester.pumpWidget(buildHeader(step: 8, routePath: '/question_three'));
    await tester.pumpAndSettle();
    const double scale = 320 / 393;
    expect(
      tester.getRect(mascot).right,
      lessThanOrEqualTo(tester.getRect(find.text('8/8')).left - 10 * scale),
    );
  });

  testWidgets('counter uses fade instead of slide transitions',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildHeader(step: 4, routePath: '/about-you'));
    expect(find.byType(SlideTransition), findsNothing);
    expect(counterOpacity(tester), 0);

    await tester.pump(const Duration(milliseconds: 151));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(counterOpacity(tester), greaterThan(0));
    expect(counterOpacity(tester), lessThan(1));

    await tester.pumpAndSettle();
    expect(counterOpacity(tester), closeTo(1, 0.001));
    expect(find.text('4/8'), findsOneWidget);
  });

  test('observer tracks /period-pain as a step route', () {
    final OnboardingRouteObserver observer = OnboardingRouteObserver();
    final Route<dynamic> periodPain = MaterialPageRoute<dynamic>(
      settings: const RouteSettings(name: AppRoutes.periodPain),
      builder: (_) => const SizedBox(),
    );
    final Route<dynamic> aboutYou = MaterialPageRoute<dynamic>(
      settings: const RouteSettings(name: AppRoutes.aboutYou),
      builder: (_) => const SizedBox(),
    );

    observer.didPush(periodPain, aboutYou);
    expect(activeStepPath.value, AppRoutes.periodPain);

    observer.didPop(periodPain, aboutYou);
    expect(activeStepPath.value, AppRoutes.aboutYou);
  });

  testWidgets('progress starts from the visible value on rapid navigation',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildHeader(step: 5, routePath: '/about-you'));
    expect(lastDisplayedProgress.value, 0);

    await tester.pump(const Duration(milliseconds: 151));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final double visible = progressValue(tester);
    expect(visible, greaterThan(0));
    expect(visible, lessThan(5 / 8));
    expect(lastDisplayedProgress.value, closeTo(visible, 0.001));

    await tester.pumpWidget(
        buildHeader(step: 4, routePath: AppRoutes.periodPain));
    expect(progressValue(tester), closeTo(visible, 0.001));
  });

  testWidgets('route observer replay on /period-pain animates down',
      (WidgetTester tester) async {
    await tester.pumpWidget(
        buildHeader(step: 4, routePath: AppRoutes.periodPain));
    await tester.pump(const Duration(milliseconds: 151));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(progressValue(tester), closeTo(4 / 8, 0.001));

    // Step 5 pushed on top, then popped back to step 4.
    activeStepPath.value = AppRoutes.questionOne;
    lastDisplayedProgress.value = 5 / 8;
    activeStepPath.value = AppRoutes.periodPain;

    await tester.pump(const Duration(milliseconds: 151));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final double middle = progressValue(tester);
    expect(middle, lessThan(5 / 8));
    expect(middle, greaterThan(4 / 8));

    await tester.pumpAndSettle();
    expect(progressValue(tester), closeTo(4 / 8, 0.001));
  });
}
