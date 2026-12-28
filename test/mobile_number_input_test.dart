import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matri/core/theme/app_colors.dart';
import 'package:matri/core/theme/app_theme.dart';
import 'package:matri/core/widgets/lavender_button.dart';
import 'package:matri/features/onboarding/presentation/screens/mobile_number_screen.dart';
import 'package:matri/l10n/generated/app_localizations.dart';

void main() {
  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MobileNumberScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  bool verifyEnabled(WidgetTester tester) =>
      tester.widget<LavenderButton>(find.byType(LavenderButton)).onPressed !=
      null;

  testWidgets('phone field uses 16sp for the dial code and entered number',
      (WidgetTester tester) async {
    await pumpScreen(tester);

    final TextField field = tester.widget<TextField>(find.byType(TextField));
    expect(field.style?.fontSize, 16);
    expect(
      tester.widget<Text>(find.text('+91')).style?.fontSize,
      16,
    );
  });

  testWidgets('Verify enables only when all ten digits are entered',
      (WidgetTester tester) async {
    await pumpScreen(tester);
    expect(verifyEnabled(tester), isFalse);

    await tester.enterText(find.byType(TextField), '987654321');
    await tester.pumpAndSettle();
    expect(verifyEnabled(tester), isFalse);

    await tester.enterText(find.byType(TextField), '9876543210');
    await tester.pumpAndSettle();
    expect(verifyEnabled(tester), isTrue);

    await tester.enterText(find.byType(TextField), '987654321');
    await tester.pumpAndSettle();
    expect(verifyEnabled(tester), isFalse);
  });

  testWidgets('phone field rejects an eleventh digit',
      (WidgetTester tester) async {
    await pumpScreen(tester);
    await tester.enterText(find.byType(TextField), '98765432101');
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '9876543210',
    );
  });

  testWidgets('Verify is a lavender pill with a disabled gradient',
      (WidgetTester tester) async {
    await pumpScreen(tester);

    DecoratedBox disabled = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(LavenderButton),
        matching: find.byType(DecoratedBox),
      ),
    );
    expect(disabled.decoration, isA<BoxDecoration>());
    expect((disabled.decoration! as BoxDecoration).gradient, isNotNull);
    expect(tester.getSize(find.byType(LavenderButton)).height, 48);

    await tester.enterText(find.byType(TextField), '9876543210');
    await tester.pumpAndSettle();

    disabled = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(LavenderButton),
        matching: find.byType(DecoratedBox),
      ),
    );
    expect((disabled.decoration! as BoxDecoration).gradient, isNull);
    expect(
      (disabled.decoration! as BoxDecoration).color,
      AppColors.lavender200.withAlpha(0xB8),
    );
  });
}
