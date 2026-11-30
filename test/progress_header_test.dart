import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matri/core/router/onboarding_route_observer.dart';
import 'package:matri/core/theme/app_radii.dart';
import 'package:matri/core/theme/app_theme.dart';
import 'package:matri/core/widgets/progress_header.dart';

void main() {
  setUp(() {
    lastDisplayedProgress.value = 0;
    activeStepPath.value = null;
  });

  Widget buildHeader({required int step, required String routePath}) =>
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: ProgressHeader(
            step: step,
            totalSteps: 8,
            routePath: routePath,
            onBack: () {},
            backSemanticsLabel: 'Back',
          ),
        ),
      );

  double progressValue(WidgetTester tester) =>
      tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value!;

  double counterOpacity(WidgetTester tester) => tester
      .widget<FadeTransition>(find.byType(FadeTransition))
      .opacity
      .value;

  Offset incomingNumberOffset(WidgetTester tester) => tester
      .widget<SlideTransition>(find.byKey(const Key('step-number-incoming')))
      .position
      .value;

  Offset outgoingNumberOffset(WidgetTester tester) => tester
      .widget<SlideTransition>(find.byKey(const Key('step-number-outgoing')))
      .position
      .value;

  testWidgets('progress track is a pill and the back arrow shares its tap center',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildHeader(step: 5, routePath: '/about-you'));

    expect(
      tester.getCenter(find.byType(Icon)),
      tester.getCenter(find.byType(IconButton)),
    );

    final LinearProgressIndicator progress =
        tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(progress.borderRadius, AppRadii.barAll);
    expect(tester.getSize(find.byType(LinearProgressIndicator)).height, 8);
    expect(find.byType(ClipRRect), findsNothing);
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

  testWidgets('step number rolls up when advancing', (WidgetTester tester) async {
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

  testWidgets('step number rolls down when going back', (WidgetTester tester) async {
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
