import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matri/core/theme/app_colors.dart';
import 'package:matri/core/widgets/lavender_button.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) {
    return tester
        .pumpWidget(MaterialApp(home: Scaffold(body: Center(child: child))));
  }

  DecoratedBox box(WidgetTester tester) => tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(LavenderButton),
          matching: find.byType(DecoratedBox),
        ),
      );

  Text labelText(WidgetTester tester) => tester.widget<Text>(
        find.descendant(
          of: find.byType(LavenderButton),
          matching: find.byType(Text),
        ),
      );

  testWidgets('defaults unchanged for existing callers',
      (WidgetTester tester) async {
    await pump(tester, LavenderButton(label: 'Go', onPressed: () {}));
    expect((box(tester).decoration as BoxDecoration).color,
        AppColors.lavender200.withAlpha(0xB8));
    expect(labelText(tester).style!.fontWeight, FontWeight.w600);
    expect(labelText(tester).style!.color, AppColors.neutral950);
  });

  testWidgets('honours optional color, fontWeight and textColor overrides',
      (WidgetTester tester) async {
    await pump(
      tester,
      LavenderButton(
        label: 'Continue',
        onPressed: () {},
        color: AppColors.brand,
        fontWeight: FontWeight.w500,
        textColor: AppColors.black,
      ),
    );
    expect((box(tester).decoration as BoxDecoration).color, AppColors.brand);
    expect(labelText(tester).style!.fontWeight, FontWeight.w500);
    expect(labelText(tester).style!.color, AppColors.black);
  });
}
