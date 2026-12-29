import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matri/core/theme/app_colors.dart';
import 'package:matri/core/theme/app_radii.dart';
import 'package:matri/core/theme/app_theme.dart';
import 'package:matri/core/widgets/lavender_button.dart';
import 'package:matri/features/onboarding/application/onboarding_notifier.dart';
import 'package:matri/features/onboarding/presentation/screens/about_you_screen.dart';
import 'package:matri/l10n/generated/app_localizations.dart';

void main() {
  final AppLocalizations l10n = lookupAppLocalizations(const Locale('en'));

  Future<ProviderContainer> pumpScreen(
    WidgetTester tester, {
    ProviderContainer? container,
    Key? screenKey,
  }) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final ProviderContainer c = container ?? ProviderContainer();
    if (container == null) {
      addTearDown(c.dispose);
    }
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AboutYouScreen(key: screenKey),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return c;
  }

  const Key dobFieldKey = Key('dob-field');

  Finder dobTextField() => find.descendant(
        of: find.byKey(dobFieldKey),
        matching: find.byType(TextField),
      );

  Finder pickerDay(String day) => find.descendant(
        of: find.byType(DatePickerDialog),
        matching: find.text(day),
      );

  Finder monthArrow(IconData icon) => find.widgetWithIcon(IconButton, icon);

  String formatDob(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> openDobDialog(WidgetTester tester) async {
    await tester.tap(find.byKey(dobFieldKey));
    await tester.pumpAndSettle();
  }

  Future<String> saveDayFromPreviousMonth(
    WidgetTester tester,
    ProviderContainer container,
    String day,
  ) async {
    await openDobDialog(tester);
    await tester.tap(monthArrow(Icons.chevron_left));
    await tester.pumpAndSettle();
    await tester.tap(pickerDay(day));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.okLabel));
    await tester.pumpAndSettle();
    final DateTime now = DateTime.now();
    final String formatted = formatDob(DateTime(now.year, now.month - 1, int.parse(day)));
    expect(container.read(onboardingProvider).dateOfBirth, formatted);
    return formatted;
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
    expect(fields, hasLength(3));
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
    expect(fieldBox(tester, find.byType(TextField).at(1)).top, 313);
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
      find.byType(TextField).at(1),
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

  testWidgets('weight placeholder is inert', (WidgetTester tester) async {
    await pumpScreen(tester);
    final int fieldCount =
        tester.widgetList<TextField>(find.byType(TextField)).length;

    await tester.tap(find.text(l10n.weightPlaceholder));
    await tester.pump();
    expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
    expect(find.byType(TextField), findsNWidgets(fieldCount));
    expect(find.byType(Dialog), findsNothing);
    expect(find.byType(DatePickerDialog), findsNothing);
  });

  testWidgets('DOB field is read-only and tapping it opens calendar with OK and Cancel',
      (WidgetTester tester) async {
    final ProviderContainer container = await pumpScreen(tester);
    expect(tester.widget<TextField>(dobTextField()).readOnly, isTrue);
    expect(container.read(onboardingProvider).dateOfBirth, '');

    await openDobDialog(tester);

    expect(find.byType(DatePickerDialog), findsOneWidget);
    expect(find.text(l10n.okLabel), findsOneWidget);
    expect(find.text(l10n.cancelLabel), findsOneWidget);

    final DatePickerDialog dialog =
        tester.widget<DatePickerDialog>(find.byType(DatePickerDialog));
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    expect(dialog.firstDate, DateTime(1900, 1, 1));
    expect(dialog.lastDate, today);
    expect(dialog.initialDate, today);
  });

  testWidgets('tapping calendar icon opens a single date picker dialog',
      (WidgetTester tester) async {
    await pumpScreen(tester);

    await tester.tap(
      find.image(const AssetImage('assets/images/ic_calendar.png')),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DatePickerDialog), findsOneWidget);
  });

  testWidgets('tapping inner text area opens only one dialog without keyboard',
      (WidgetTester tester) async {
    await pumpScreen(tester);

    await tester.tap(dobTextField());
    await tester.pumpAndSettle();

    expect(find.byType(DatePickerDialog), findsOneWidget);
    expect(tester.testTextInput.hasAnyClients, isFalse);
  });

  testWidgets('OK without changing selection saves today as dd/MM/yyyy',
      (WidgetTester tester) async {
    final ProviderContainer container = await pumpScreen(tester);
    final DateTime now = DateTime.now();
    final String expected = formatDob(DateTime(now.year, now.month, now.day));

    await openDobDialog(tester);
    await tester.tap(find.text(l10n.okLabel));
    await tester.pumpAndSettle();

    expect(find.byType(DatePickerDialog), findsNothing);
    expect(container.read(onboardingProvider).dateOfBirth, expected);
    expect(find.text(expected), findsOneWidget);
    expect(tester.widget<TextField>(dobTextField()).controller?.text, expected);
    expect(
      tester
          .widget<AnimatedOpacity>(
            find
                .ancestor(
                  of: find.text(l10n.dateOfBirthHint),
                  matching: find.byType(AnimatedOpacity),
                )
                .first,
          )
          .opacity,
      0.0,
    );
  });

  testWidgets('day selection commits only on OK and survives returning to screen',
      (WidgetTester tester) async {
    final ProviderContainer container = await pumpScreen(tester);
    final String saved = await saveDayFromPreviousMonth(tester, container, '15');

    expect(find.text(saved), findsOneWidget);

    await pumpScreen(tester,
        container: container, screenKey: const ValueKey<String>('re-entry'));
    expect(find.text(saved), findsOneWidget);

    await openDobDialog(tester);
    final DateTime now = DateTime.now();
    final DatePickerDialog dialog =
        tester.widget<DatePickerDialog>(find.byType(DatePickerDialog));
    expect(dialog.initialDate, DateTime(now.year, now.month - 1, 15));
    await tester.tap(find.text(l10n.cancelLabel));
    await tester.pumpAndSettle();
    expect(container.read(onboardingProvider).dateOfBirth, saved);
  });

  testWidgets('future dates cannot be selected',
      (WidgetTester tester) async {
    final ProviderContainer container = await pumpScreen(tester);
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final int daysInMonth = DateTime(now.year, now.month + 1, 0).day;

    await openDobDialog(tester);

    final IconButton nextMonth =
        tester.widget<IconButton>(monthArrow(Icons.chevron_right));
    expect(nextMonth.onPressed, isNull);

    if (now.day < daysInMonth) {
      await tester.tap(pickerDay('${now.day + 1}'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text(l10n.okLabel));
    await tester.pumpAndSettle();

    expect(container.read(onboardingProvider).dateOfBirth, formatDob(today));
  });

  testWidgets('Cancel discards selection and keeps previous DOB',
      (WidgetTester tester) async {
    final ProviderContainer container = await pumpScreen(tester);
    final String saved = await saveDayFromPreviousMonth(tester, container, '15');

    await openDobDialog(tester);
    await tester.tap(monthArrow(Icons.chevron_left));
    await tester.pumpAndSettle();
    await tester.tap(pickerDay('10'));
    await tester.pumpAndSettle();

    expect(container.read(onboardingProvider).dateOfBirth, saved);
    await tester.tap(find.text(l10n.cancelLabel));
    await tester.pumpAndSettle();

    expect(find.byType(DatePickerDialog), findsNothing);
    expect(container.read(onboardingProvider).dateOfBirth, saved);
    expect(find.text(saved), findsOneWidget);
  });

  testWidgets('tapping outside dialog discards unconfirmed selection',
      (WidgetTester tester) async {
    final ProviderContainer container = await pumpScreen(tester);
    final String saved = await saveDayFromPreviousMonth(tester, container, '15');

    await openDobDialog(tester);
    await tester.tap(monthArrow(Icons.chevron_left));
    await tester.pumpAndSettle();
    await tester.tap(pickerDay('10'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(find.byType(DatePickerDialog), findsNothing);
    expect(container.read(onboardingProvider).dateOfBirth, saved);
    expect(find.text(saved), findsOneWidget);
  });

  testWidgets('Android system back discards unconfirmed selection',
      (WidgetTester tester) async {
    final ProviderContainer container = await pumpScreen(tester);
    final String saved = await saveDayFromPreviousMonth(tester, container, '15');

    await openDobDialog(tester);
    await tester.tap(monthArrow(Icons.chevron_left));
    await tester.pumpAndSettle();
    await tester.tap(pickerDay('10'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(DatePickerDialog), findsNothing);
    expect(container.read(onboardingProvider).dateOfBirth, saved);
    expect(find.text(saved), findsOneWidget);
  });
}
