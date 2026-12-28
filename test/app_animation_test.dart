import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';
import 'package:matri/core/widgets/app_animation.dart';

void main() {
  testWidgets('applies asset directory, size and plays mascot.lottie once',
      (WidgetTester tester) async {
    bool completed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: AppAnimation(
            animation: 'mascot.lottie',
            width: 200,
            height: 180,
            repeat: false,
            onCompleted: () => completed = true,
          ),
        ),
      ),
    );
    await tester.pump();
    for (int i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }

    final LottieBuilder builder = tester.widget(find.byType(LottieBuilder));
    expect(builder.width, 200);
    expect(builder.height, 180);
    expect(find.byType(Lottie), findsOneWidget);
    expect(completed, isFalse);

    // mascot.lottie is a 320-frame, 100fps composition (~3.2s).
    await tester.pump(const Duration(seconds: 3));
    expect(completed, isFalse);
    await tester.pump(const Duration(milliseconds: 300));
    expect(completed, isTrue);
  });

  testWidgets('uses composition size when width/height are omitted',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: AppAnimation(animation: 'mascot.lottie'),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    final LottieBuilder builder = tester.widget(find.byType(LottieBuilder));
    expect(builder.width, isNull);
    expect(builder.height, isNull);
    expect(tester.takeException(), isNull);
  });
}
