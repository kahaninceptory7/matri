import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matri/core/theme/app_colors.dart';
import 'package:matri/core/theme/app_theme.dart';
import 'package:matri/core/widgets/matri_date_range_picker_dialog.dart';
import 'package:matri/features/onboarding/application/onboarding_notifier.dart';
import 'package:matri/features/onboarding/application/onboarding_state.dart';
import 'package:matri/features/onboarding/presentation/screens/period_pain_screen.dart';
import 'package:matri/l10n/generated/app_localizations.dart';

void main() {
  final AppLocalizations l10n = lookupAppLocalizations(const Locale('en'));

  test('onboarding state holds period and cramps ranges independently', () {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final OnboardingNotifier notifier =
        container.read(onboardingProvider.notifier);
    final OnboardingState initial = container.read(onboardingProvider);

    expect(initial.periodStartDate, '');
    expect(initial.periodEndDate, '');
    expect(initial.crampsStartDate, '');
    expect(initial.crampsEndDate, '');

    notifier.setPeriodDateRange('01/02/2025', '05/02/2025');
    OnboardingState s = container.read(onboardingProvider);
    expect(s.periodStartDate, '01/02/2025');
    expect(s.periodEndDate, '05/02/2025');
    expect(s.crampsStartDate, '');
    expect(s.crampsEndDate, '');

    notifier.setCrampsDateRange('03/03/2025', '04/03/2025');
    s = container.read(onboardingProvider);
    expect(s.periodStartDate, '01/02/2025');
    expect(s.periodEndDate, '05/02/2025');
    expect(s.crampsStartDate, '03/03/2025');
    expect(s.crampsEndDate, '04/03/2025');

    notifier.setDateOfBirth('10/10/2000');
    s = container.read(onboardingProvider);
    expect(s.crampsStartDate, '03/03/2025');
    expect(s.crampsEndDate, '04/03/2025');
  });

  test('range picker theme uses Matri brand header and lavender range fill',
      () {
    final DatePickerThemeData theme = AppTheme.light.datePickerTheme;
    expect(theme.rangePickerHeaderBackgroundColor, AppColors.brand);
    expect(theme.rangePickerHeaderForegroundColor, AppColors.onBrand);
    expect(theme.rangePickerBackgroundColor, AppColors.white);
    expect(theme.rangeSelectionBackgroundColor, AppColors.lavender100);
    expect(theme.headerBackgroundColor, AppColors.brand);
  });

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
          home: PeriodPainScreen(key: screenKey),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return c;
  }

  final Finder periodBar = find.byKey(const Key('period-date-card'));
  final Finder crampsBar = find.byKey(const Key('cramps-date-card'));
  final Finder pickerFinder = find.byType(MatriDateRangePickerDialog);

  DateTime dateOnlyNow() {
    final DateTime now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  String formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Finder okButton() => find.descendant(
        of: pickerFinder,
        matching: find.widgetWithText(TextButton, l10n.okLabel),
      );

  Finder cancelButton() => find.descendant(
        of: pickerFinder,
        matching: find.widgetWithText(TextButton, l10n.cancelLabel),
      );

  bool isOkEnabled(WidgetTester tester) =>
      tester.widget<TextButton>(okButton()).onPressed != null;

  Finder dayCell(WidgetTester tester, DateTime date) {
    final MaterialLocalizations ml = MaterialLocalizations.of(
      tester.element(pickerFinder),
    );
    final String full = ml.formatFullDate(date);
    return find.byWidgetPredicate(
      (Widget w) =>
          w is Semantics && (w.properties.label?.contains(full) ?? false),
    );
  }

  Future<void> tapDay(WidgetTester tester, DateTime date) async {
    Finder cell = dayCell(tester, date);
    if (cell.evaluate().isEmpty) {
      final MaterialLocalizations ml = MaterialLocalizations.of(
        tester.element(pickerFinder),
      );
      final String targetMonthYear = ml.formatMonthYear(date);
      final Finder prev = find.byKey(const Key('range-picker-prev-month'));
      final Finder next = find.byKey(const Key('range-picker-next-month'));

      // Walk backwards first (most dates are <= today), then forwards.
      for (int i = 0; i < 25; i++) {
        if (find
            .descendant(
              of: pickerFinder,
              matching: find.text(targetMonthYear),
            )
            .evaluate()
            .isNotEmpty) {
          break;
        }
        final IconButton btn = tester.widget<IconButton>(prev);
        if (btn.onPressed == null) break;
        await tester.tap(prev);
        await tester.pumpAndSettle();
      }
      if (find
          .descendant(
            of: pickerFinder,
            matching: find.text(targetMonthYear),
          )
          .evaluate()
          .isEmpty) {
        for (int i = 0; i < 25; i++) {
          if (find
              .descendant(
                of: pickerFinder,
                matching: find.text(targetMonthYear),
              )
              .evaluate()
              .isNotEmpty) {
            break;
          }
          final IconButton btn = tester.widget<IconButton>(next);
          if (btn.onPressed == null) break;
          await tester.tap(next);
          await tester.pumpAndSettle();
        }
      }
      cell = dayCell(tester, date);
    }
    expect(cell, findsOneWidget, reason: 'day cell for $date should be built');
    await tester.tap(cell);
    await tester.pumpAndSettle();
  }

  Future<void> openPeriod(WidgetTester tester) async {
    await tester.tap(periodBar);
    await tester.pumpAndSettle();
  }

  Future<void> closeViaCancel(WidgetTester tester) async {
    await tester.tap(cancelButton());
    await tester.pumpAndSettle();
    expect(pickerFinder, findsNothing);
  }

  Future<void> saveRange(
    WidgetTester tester,
    Finder bar,
    DateTime start,
    DateTime end,
  ) async {
    await tester.tap(bar);
    await tester.pumpAndSettle();
    await tapDay(tester, start);
    await tapDay(tester, end);
    await tester.tap(okButton());
    await tester.pumpAndSettle();
    expect(pickerFinder, findsNothing);
  }

  testWidgets(
      'period bar opens rounded range picker with bottom Cancel and OK',
      (WidgetTester tester) async {
    final ProviderContainer container = await pumpScreen(tester);
    final DateTime today = dateOnlyNow();

    await tester.tap(
        find.descendant(of: periodBar, matching: find.text(l10n.startDate)));
    await tester.pumpAndSettle();

    expect(pickerFinder, findsOneWidget);
    final MatriDateRangePickerDialog dialog =
        tester.widget<MatriDateRangePickerDialog>(pickerFinder);
    expect(dialog.initialDateRange, isNull);
    expect(dialog.firstDate, DateTime(today.year - 2, today.month, today.day));
    expect(dialog.lastDate, today);
    expect(dialog.confirmText, l10n.okLabel);
    expect(dialog.cancelText, l10n.cancelLabel);

    final Dialog materialDialog = tester.widget<Dialog>(
      find.descendant(of: pickerFinder, matching: find.byType(Dialog)),
    );
    expect(
      materialDialog.shape,
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    );

    expect(cancelButton(), findsOneWidget);
    expect(okButton(), findsOneWidget);
    expect(isOkEnabled(tester), isFalse);
    expect(find.byIcon(Icons.close), findsNothing);
    expect(find.byIcon(Icons.edit), findsNothing);
    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    expect(find.byKey(const Key('range-picker-prev-month')), findsOneWidget);
    expect(find.byKey(const Key('range-picker-next-month')), findsOneWidget);
    expect(
      find.byKey(const Key('range-picker-month-year-toggle')),
      findsOneWidget,
    );

    await closeViaCancel(tester);
    expect(container.read(onboardingProvider).periodStartDate, '');

    await tester
        .tap(find.descendant(of: periodBar, matching: find.text(l10n.endDate)));
    await tester.pumpAndSettle();
    expect(pickerFinder, findsOneWidget);
    await closeViaCancel(tester);
  });

  testWidgets('month-year dropdown toggles year picker and switches year',
      (WidgetTester tester) async {
    await pumpScreen(tester);
    await openPeriod(tester);

    expect(find.byType(YearPicker), findsNothing);
    await tester.tap(find.byKey(const Key('range-picker-month-year-toggle')));
    await tester.pumpAndSettle();
    expect(find.byType(YearPicker), findsOneWidget);

    final int prevYear = dateOnlyNow().year - 1;
    await tester.tap(find.text('$prevYear'));
    await tester.pumpAndSettle();
    expect(find.byType(YearPicker), findsNothing);
    expect(find.textContaining('$prevYear'), findsWidgets);

    await closeViaCancel(tester);
  });

  testWidgets('cramps bar opens its own range picker via start and end text',
      (WidgetTester tester) async {
    await pumpScreen(tester);

    await tester.tap(
        find.descendant(of: crampsBar, matching: find.text(l10n.startDate)));
    await tester.pumpAndSettle();
    expect(pickerFinder, findsOneWidget);
    await closeViaCancel(tester);

    await tester
        .tap(find.descendant(of: crampsBar, matching: find.text(l10n.endDate)));
    await tester.pumpAndSettle();
    expect(pickerFinder, findsOneWidget);
    await closeViaCancel(tester);
  });

  testWidgets('OK commits range in DD/MM/yyyy and survives returning to screen',
      (WidgetTester tester) async {
    final ProviderContainer container = await pumpScreen(tester);
    final DateTime today = dateOnlyNow();
    final DateTime start = DateTime(today.year, today.month, today.day - 4);
    final DateTime end = DateTime(today.year, today.month, today.day - 2);
    final String expectedStart = formatDate(start);
    final String expectedEnd = formatDate(end);

    await openPeriod(tester);
    await tapDay(tester, start);

    expect(isOkEnabled(tester), isFalse,
        reason: 'OK must stay disabled until both start and end are chosen');
    expect(container.read(onboardingProvider).periodStartDate, '');
    expect(find.text(l10n.startDate, skipOffstage: false), findsNWidgets(2));

    await tapDay(tester, end);
    expect(isOkEnabled(tester), isTrue);
    expect(container.read(onboardingProvider).periodStartDate, '',
        reason: 'tapping days must not write state before OK');

    await tester.tap(okButton());
    await tester.pumpAndSettle();

    expect(pickerFinder, findsNothing);
    OnboardingState state = container.read(onboardingProvider);
    expect(state.periodStartDate, expectedStart);
    expect(state.periodEndDate, expectedEnd);
    expect(state.crampsStartDate, '');
    expect(state.crampsEndDate, '');
    expect(find.text(expectedStart), findsOneWidget);
    expect(find.text(expectedEnd), findsOneWidget);
    expect(find.text(l10n.startDate), findsOneWidget);
    expect(find.text(l10n.endDate), findsOneWidget);

    final DateTime cStart = DateTime(today.year, today.month, today.day - 8);
    final DateTime cEnd = DateTime(today.year, today.month, today.day - 6);
    await saveRange(tester, crampsBar, cStart, cEnd);
    state = container.read(onboardingProvider);
    expect(state.crampsStartDate, formatDate(cStart));
    expect(state.crampsEndDate, formatDate(cEnd));
    expect(state.periodStartDate, expectedStart);
    expect(state.periodEndDate, expectedEnd);

    await pumpScreen(tester,
        container: container, screenKey: const ValueKey<String>('re-entry'));
    expect(find.text(expectedStart), findsOneWidget);
    expect(find.text(expectedEnd), findsOneWidget);
    expect(find.text(formatDate(cStart)), findsOneWidget);
    expect(find.text(formatDate(cEnd)), findsOneWidget);
    expect(find.text(l10n.startDate), findsNothing);
    expect(find.text(l10n.endDate), findsNothing);
  });

  testWidgets('range crossing a month boundary saves both months',
      (WidgetTester tester) async {
    final ProviderContainer container = await pumpScreen(tester);
    final DateTime today = dateOnlyNow();
    final DateTime start = DateTime(today.year, today.month - 1, 28);
    final DateTime end = DateTime(today.year, today.month, 1);

    await saveRange(tester, periodBar, start, end);

    final OnboardingState s = container.read(onboardingProvider);
    expect(s.periodStartDate, formatDate(start));
    expect(s.periodEndDate, formatDate(end));
    expect(find.text(formatDate(start)), findsOneWidget);
    expect(find.text(formatDate(end)), findsOneWidget);
  });

  testWidgets('single-day range saves when tapping the same day twice',
      (WidgetTester tester) async {
    final ProviderContainer container = await pumpScreen(tester);
    final DateTime today = dateOnlyNow();

    await openPeriod(tester);
    await tapDay(tester, today);
    expect(isOkEnabled(tester), isFalse);
    await tapDay(tester, today);
    expect(isOkEnabled(tester), isTrue);
    await tester.tap(okButton());
    await tester.pumpAndSettle();

    final OnboardingState s = container.read(onboardingProvider);
    expect(s.periodStartDate, formatDate(today));
    expect(s.periodEndDate, formatDate(today));
    expect(find.text(formatDate(today)), findsNWidgets(2));
  });

  testWidgets('reopening saved range pre-selects it and Cancel discards changes',
      (WidgetTester tester) async {
    final ProviderContainer container = await pumpScreen(tester);
    final DateTime today = dateOnlyNow();
    final DateTime start = DateTime(today.year, today.month, today.day - 10);
    final DateTime end = DateTime(today.year, today.month, today.day - 8);
    container
        .read(onboardingProvider.notifier)
        .setPeriodDateRange(formatDate(start), formatDate(end));
    await tester.pumpAndSettle();

    expect(find.text(formatDate(start)), findsOneWidget);
    await openPeriod(tester);

    final MatriDateRangePickerDialog dialog =
        tester.widget<MatriDateRangePickerDialog>(pickerFinder);
    expect(dialog.initialDateRange, DateTimeRange(start: start, end: end));
    expect(isOkEnabled(tester), isTrue);

    final DateTime newStart = DateTime(today.year, today.month, today.day - 20);
    await tapDay(tester, newStart);
    expect(isOkEnabled(tester), isFalse,
        reason:
            'after a full range, one tap starts a new range and clears end');
    await tapDay(tester, newStart.add(const Duration(days: 2)));
    expect(isOkEnabled(tester), isTrue);

    await closeViaCancel(tester);
    final OnboardingState s = container.read(onboardingProvider);
    expect(s.periodStartDate, formatDate(start));
    expect(s.periodEndDate, formatDate(end));
    expect(find.text(formatDate(start)), findsOneWidget);
    expect(find.text(formatDate(end)), findsOneWidget);
    expect(find.text(formatDate(newStart)), findsNothing);
  });

  testWidgets('Cancel from empty state keeps both slots empty',
      (WidgetTester tester) async {
    final ProviderContainer container = await pumpScreen(tester);
    final DateTime today = dateOnlyNow();

    await openPeriod(tester);
    await tapDay(tester, DateTime(today.year, today.month, today.day - 3));
    await tapDay(tester, DateTime(today.year, today.month, today.day - 1));
    expect(isOkEnabled(tester), isTrue);
    await closeViaCancel(tester);

    final OnboardingState s = container.read(onboardingProvider);
    expect(s.periodStartDate, '');
    expect(s.periodEndDate, '');
    expect(find.text(l10n.startDate), findsNWidgets(2));
  });

  testWidgets('Android system back discards unconfirmed range',
      (WidgetTester tester) async {
    final ProviderContainer container = await pumpScreen(tester);
    final DateTime today = dateOnlyNow();
    final DateTime start = DateTime(today.year, today.month, today.day - 9);
    final DateTime end = DateTime(today.year, today.month, today.day - 7);
    container
        .read(onboardingProvider.notifier)
        .setCrampsDateRange(formatDate(start), formatDate(end));
    await tester.pumpAndSettle();

    await tester.tap(crampsBar);
    await tester.pumpAndSettle();
    final DateTime newStart = DateTime(today.year, today.month, today.day - 30);
    await tapDay(tester, newStart);
    await tapDay(tester, newStart.add(const Duration(days: 3)));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(pickerFinder, findsNothing);
    final OnboardingState s = container.read(onboardingProvider);
    expect(s.crampsStartDate, formatDate(start));
    expect(s.crampsEndDate, formatDate(end));
    expect(find.text(formatDate(start)), findsOneWidget);
  });

  testWidgets('future dates cannot be selected', (WidgetTester tester) async {
    final ProviderContainer container = await pumpScreen(tester);
    final DateTime today = dateOnlyNow();
    final DateTime tomorrow = DateTime(today.year, today.month, today.day + 1);

    await openPeriod(tester);
    // Only tap tomorrow if it is visible in the current month grid.
    if (tomorrow.month == today.month) {
      await tapDay(tester, tomorrow);
    }

    expect(isOkEnabled(tester), isFalse);
    await tester.tap(okButton(), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(pickerFinder, findsOneWidget);
    expect(container.read(onboardingProvider).periodStartDate, '');
    await closeViaCancel(tester);
  });

  testWidgets('malformed or out-of-range stored dates do not crash picker',
      (WidgetTester tester) async {
    final ProviderContainer container = await pumpScreen(tester);
    final OnboardingNotifier notifier =
        container.read(onboardingProvider.notifier);
    final DateTime today = dateOnlyNow();
    final DateTime validStart =
        DateTime(today.year, today.month, today.day - 5);
    final DateTime validEnd = DateTime(today.year, today.month, today.day - 3);

    notifier.setPeriodDateRange('abc', '99/99/9999');
    await tester.pumpAndSettle();
    await openPeriod(tester);
    expect(tester.takeException(), isNull);
    expect(
      tester
          .widget<MatriDateRangePickerDialog>(pickerFinder)
          .initialDateRange,
      isNull,
    );
    await closeViaCancel(tester);

    notifier.setPeriodDateRange('01/01/2999', '05/01/2999');
    await tester.pumpAndSettle();
    await openPeriod(tester);
    expect(tester.takeException(), isNull);
    expect(
      tester
          .widget<MatriDateRangePickerDialog>(pickerFinder)
          .initialDateRange,
      isNull,
    );
    await closeViaCancel(tester);

    notifier.setPeriodDateRange(formatDate(validEnd), formatDate(validStart));
    await tester.pumpAndSettle();
    await openPeriod(tester);
    expect(tester.takeException(), isNull);
    expect(
      tester
          .widget<MatriDateRangePickerDialog>(pickerFinder)
          .initialDateRange,
      isNull,
    );
    await closeViaCancel(tester);
  });

  testWidgets('rapid double tap opens only one range picker',
      (WidgetTester tester) async {
    await pumpScreen(tester);

    await tester.tap(periodBar);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(periodBar, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(pickerFinder, findsOneWidget);
  });
}
