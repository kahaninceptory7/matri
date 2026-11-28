import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matri/core/theme/app_colors.dart';
import 'package:matri/core/theme/app_radii.dart';
import 'package:matri/core/theme/app_theme.dart';
import 'package:matri/features/onboarding/presentation/screens/about_you_screen.dart';
import 'package:matri/l10n/generated/app_localizations.dart';

void main() {
  final AppLocalizations l10n = lookupAppLocalizations(const Locale('en'));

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
          home: const AboutYouScreen(),
        ),
      ),
    );
    await tester.pump();
  }

  BoxDecoration fieldDecoration(WidgetTester tester, int index) {
    final Container container = tester.widget<Container>(
      find.ancestor(
        of: find.byType(TextField).at(index),
        matching: find.byWidgetPredicate(
          (Widget widget) =>
              widget is Container &&
              widget.decoration is BoxDecoration &&
              (widget.decoration! as BoxDecoration).border != null,
        ),
      ),
    );
    return container.decoration! as BoxDecoration;
  }

  testWidgets('header is semibold and every field uses 16px type',
      (WidgetTester tester) async {
    await pumpScreen(tester);

    final Text header = tester.widget<Text>(find.text(l10n.aboutYouTitle));
    expect(header.style?.fontSize, 24);
    expect(header.style?.fontWeight, FontWeight.w600);

    for (final String label in <String>[
      l10n.emailAddress,
      l10n.fullName,
      l10n.dateOfBirth,
      l10n.location,
    ]) {
      expect(
        tester.widget<Text>(find.text(label)).style?.fontSize,
        16,
        reason: '$label label',
      );
    }

    final List<TextField> fields =
        tester.widgetList<TextField>(find.byType(TextField)).toList();
    expect(fields, hasLength(4));
    for (final TextField field in fields) {
      expect(field.style?.fontSize, 16);
      expect(field.decoration?.hintStyle?.fontSize, 16);
    }
  });

  testWidgets('all fields have 8px grey outlines that turn purple on focus',
      (WidgetTester tester) async {
    await pumpScreen(tester);

    for (int i = 0; i < 4; i++) {
      expect(fieldDecoration(tester, i).borderRadius, AppRadii.mdAll);
      expect(
        fieldDecoration(tester, i).border?.top.color,
        AppColors.neutral500,
      );
    }

    await tester.tap(find.byType(TextField).first);
    await tester.pump();
    expect(fieldDecoration(tester, 0).border?.top.color, AppColors.brand);

    await tester.tap(find.byType(TextField).at(1));
    await tester.pump();
    expect(fieldDecoration(tester, 0).border?.top.color, AppColors.neutral500);
    expect(fieldDecoration(tester, 1).border?.top.color, AppColors.brand);
  });
}
