import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matri/core/theme/app_colors.dart';
import 'package:matri/core/theme/app_radii.dart';
import 'package:matri/core/theme/app_theme.dart';
import 'package:matri/core/widgets/lavender_button.dart';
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
    await tester.pumpAndSettle();
  }

  BoxDecoration fieldDecoration(WidgetTester tester, Finder content) {
    final Container container = tester.widget<Container>(
      find.ancestor(
        of: content,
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

  Rect fieldBox(WidgetTester tester, Finder content) {
    return tester.getRect(
      find.ancestor(
        of: content,
        matching: find.byWidgetPredicate(
          (Widget widget) =>
              widget is Container &&
              widget.decoration is BoxDecoration &&
              (widget.decoration! as BoxDecoration).border != null,
        ),
      ),
    );
  }

  testWidgets('Figma layout and typography for Basic details',
      (WidgetTester tester) async {
    await pumpScreen(tester);

    final Text header = tester.widget<Text>(find.text(l10n.aboutYouTitle));
    expect(header.style?.fontSize, 24);
    expect(header.style?.fontWeight, FontWeight.w700);
    expect(find.text('3/7'), findsOneWidget);
    expect(find.byKey(const Key('progress-mascot')), findsOneWidget);

    for (final String label in <String>[
      l10n.emailAddress,
      l10n.fullName,
      l10n.dateOfBirth,
      l10n.height,
      l10n.weight,
    ]) {
      expect(
        tester.widget<Text>(find.text(label)).style?.fontSize,
        label == l10n.emailAddress ? 16 : 20,
        reason: '$label label',
      );
    }

    final List<TextField> fields =
        tester.widgetList<TextField>(find.byType(TextField)).toList();
    expect(fields, hasLength(2));
    for (final TextField field in fields) {
      expect(field.style?.fontSize, 16);
      expect(field.decoration?.hintStyle?.fontSize, 16);
    }

    for (final String placeholder in <String>[
      l10n.dateOfBirthHint,
      l10n.heightPlaceholder,
      l10n.weightPlaceholder,
    ]) {
      expect(tester.widget<Text>(find.text(placeholder)).style?.fontSize, 16);
      expect(
        tester.widget<Text>(find.text(placeholder)).style?.color,
        AppColors.placeholder,
      );
    }

    expect(find.image(const AssetImage('assets/images/ic_google.png')),
        findsOneWidget);
    expect(find.image(const AssetImage('assets/images/ic_calendar.png')),
        findsOneWidget);

    expect(fieldBox(tester, find.byType(TextField).first).top, 208);
    expect(fieldBox(tester, find.byType(TextField).last).top, 313);
    expect(fieldBox(tester, find.text(l10n.dateOfBirthHint)).top, 413);
    expect(fieldBox(tester, find.text(l10n.heightPlaceholder)).top, 507);
    expect(fieldBox(tester, find.text(l10n.weightPlaceholder)).top, 507);
    expect(tester.getRect(find.byType(LavenderButton)),
        const Rect.fromLTRB(33, 660, 360, 708));

    // Figma `468:3758` lavender card and white field skin.
    final DecoratedBox card = tester.widget<DecoratedBox>(
      find.byWidgetPredicate(
        (Widget widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration! as BoxDecoration).color ==
                AppColors.surfaceLavender,
      ),
    );
    final BoxDecoration cardDecoration = card.decoration! as BoxDecoration;
    expect(cardDecoration.borderRadius, AppRadii.fieldAll);
    expect(cardDecoration.border?.top.color, AppColors.surfaceBorder);
    expect(tester.getRect(find.byWidget(card)),
        const Rect.fromLTRB(12, 161, 381, 852));

    for (final Finder content in <Finder>[
      find.byType(TextField).first,
      find.byType(TextField).last,
      find.text(l10n.dateOfBirthHint),
      find.text(l10n.heightPlaceholder),
      find.text(l10n.weightPlaceholder),
    ]) {
      final BoxDecoration decoration = fieldDecoration(tester, content);
      expect(decoration.color, AppColors.white);
      expect(decoration.borderRadius, AppRadii.fieldAll);
      expect(decoration.border?.top.color, AppColors.lavender200);
    }

    final LavenderButton button =
        tester.widget<LavenderButton>(find.byType(LavenderButton));
    expect(button.height, 48);
    expect(button.radius, 26);
  });

  testWidgets(
      'editable fields have white fills and lavender outlines that turn purple on focus',
      (WidgetTester tester) async {
    await pumpScreen(tester);

    for (int i = 0; i < 2; i++) {
      final Finder field = find.byType(TextField).at(i);
      expect(fieldDecoration(tester, field).borderRadius, AppRadii.fieldAll);
      expect(
        fieldDecoration(tester, field).border?.top.color,
        AppColors.lavender200,
      );
    }

    await tester.tap(find.byType(TextField).first);
    await tester.pump();
    expect(
      fieldDecoration(tester, find.byType(TextField).first).border?.top.color,
      AppColors.brand,
    );

    await tester.tap(find.byType(TextField).at(1));
    await tester.pump();
    expect(
      fieldDecoration(tester, find.byType(TextField).first).border?.top.color,
      AppColors.lavender200,
    );
    expect(
      fieldDecoration(tester, find.byType(TextField).at(1)).border?.top.color,
      AppColors.brand,
    );
  });

  testWidgets('date, height and weight placeholders are inert',
      (WidgetTester tester) async {
    await pumpScreen(tester);

    for (final String placeholder in <String>[
      l10n.dateOfBirthHint,
      l10n.heightPlaceholder,
      l10n.weightPlaceholder,
    ]) {
      await tester.tap(find.text(placeholder));
      await tester.pump();
      expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.byType(Dialog), findsNothing);
    }
  });
}
