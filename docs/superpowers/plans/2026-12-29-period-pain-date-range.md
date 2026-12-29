# Period & Pain Date-Range Picker Implementation Plan

> **For agentic workers:** Executed inline by the session agent with TDD (`executing-plans`). Steps use checkbox (`- [ ]`) syntax.

**Goal:** Wire both date bars on `PeriodPainScreen` (Period and Cramps/Pain) to a built-in date-range calendar that commits `DD/MM/YYYY` start/end values on OK and discards on Cancel/back.

**Architecture:** Add four `String` fields + two range setters to `OnboardingState`/`OnboardingNotifier`; render existing `_DateRangeCard` with provider-backed `startText`/`endText` and `onTap`; call `showDateRangePicker` (`calendarOnly`, `saveText: l10n.okLabel`, `firstDate` = today − 2 years, `lastDate` = today); add `rangePicker*` colors to `AppTheme.light.datePickerTheme`.

**Tech Stack:** Flutter 3.22.3 (`~/Developer/flutter-3.22.3/bin/flutter`), Dart 3.4.4, Riverpod `NotifierProvider`, `intl` `DateFormat`.

**Spec:** `docs/superpowers/specs/2026-12-29-period-pain-date-range-design.md`

## Global Constraints
- Use `export PATH="$HOME/Developer/flutter-3.22.3/bin:$PATH"` for all `flutter` commands.
- Do NOT modify `pubspec.yaml` or add packages.
- Do NOT `git commit` (working tree holds user's uncommitted work).
- Keep `_DateRangeCard` Figma geometry, `Semantics(button: true)` + `InkWell` structure, and existing style unchanged.
- No new ARB keys; reuse `l10n.okLabel`, `l10n.startDate`, `l10n.endDate`.

## Interfaces
- `OnboardingState`: `periodStartDate`, `periodEndDate`, `crampsStartDate`, `crampsEndDate` (`String`, default `''`), plus same-named `copyWith` named parameters.
- `OnboardingNotifier`:
  - `void setPeriodDateRange(String start, String end)`
  - `void setCrampsDateRange(String start, String end)`
- `_DateRangeCard` constructor: `required Key cardKey, required double height, required String semanticsLabel, required String startText, required String endText, required VoidCallback onTap`. `cardKey` is placed on `InkWell(key: cardKey, ...)`.
  - Callers pass `cardKey: const Key('period-date-card')` and `cardKey: const Key('cramps-date-card')`.
- `_PeriodPainScreenState`:
  - `Future<void> _pickPeriodRange()` → calls shared helper with current period strings and `setPeriodDateRange`.
  - `Future<void> _pickCrampsRange()` → calls shared helper with current cramps strings and `setCrampsDateRange`.

## Review Focus (spec-implied failure modes pinned by tests)
1. Stored start/end strings that are malformed or outside `[firstDate, lastDate]` (or `start > end`) trigger `showDateRangePicker` assertions → guard parse and fall back to `initialDateRange: null` (test in Task 2).
2. Range crossing a month boundary (or `today.day < 5` underflow) must format real calendar dates and keep `start <= end` → test uses `DateTime(y, m, day - 4)` / `day - 2` and asserts exact zero-padded strings (Task 2).
3. Partial re-selection after an already-saved range: tapping one new day clears end and must disable OK so a stale end cannot be committed → asserted before ✕ cancel in reopen test (Task 2).
4. Rapid double tap on a bar while route transition is running must not push two pickers → single-flight guard + test (Task 2).
5. Saved Period range must never leak into Cramps/Pain fields and vice versa → cross-section independence test (Task 2).

## Task 1: State fields & theme tokens (TDD)
- [ ] **Step 1: Write failing tests** in `test/period_pain_date_range_test.dart`:
  - `OnboardingNotifier` initial `periodStartDate`/`periodEndDate`/`crampsStartDate`/`crampsEndDate` are `''`; `setPeriodDateRange('01/02/2025', '05/02/2025')` sets only period fields and survives `copyWith`/`setCrampsDateRange('03/03/2025', '04/03/2025')` without overwriting each other.
  - `AppTheme.light.datePickerTheme` has `rangePickerHeaderBackgroundColor == AppColors.brand`, `rangePickerHeaderForegroundColor == AppColors.onBrand`, `rangePickerBackgroundColor == AppColors.white`, `rangeSelectionBackgroundColor == AppColors.lavender100`, and DOB `headerBackgroundColor` unchanged.
- [ ] **Step 2: Run** `flutter test test/period_pain_date_range_test.dart` → confirm RED (compile failure: missing getters/setters and null theme fields).
- [ ] **Step 3: Implement** four fields + `copyWith` in `lib/features/onboarding/application/onboarding_state.dart`, two setters in `onboarding_notifier.dart`, and four `rangePicker*` entries in `lib/core/theme/app_theme.dart`.
- [ ] **Step 4: Run** `flutter test test/period_pain_date_range_test.dart` → state & theme tests PASS.

## Task 2: Range picker UI wiring (TDD)
- [ ] **Step 1: Update `test/period_pain_screen_test.dart`** `both date areas are tappable buttons`: after `await tester.tap(button); await tester.pumpAndSettle();`, expect `find.byType(DateRangePickerDialog)` `findsOneWidget`, tap `find.byIcon(Icons.close)`, `pumpAndSettle()`, expect gone. Leave test name and semantics assertion unchanged. Run to confirm RED.
- [ ] **Step 2: Write failing widget tests** in `test/period_pain_date_range_test.dart` (using `dayCell(tester, date)` finder on `Semantics` label `'${ml.formatDecimal(date.day)}, ${ml.formatFullDate(date)}'` + `scrollUntilVisible` when offscreen, `periodBar` = `find.byKey(const Key('period-date-card'))`, `crampsBar` = `find.byKey(const Key('cramps-date-card'))`):
  - Opens on Start text, End text, and bar tap for both cards; `initialEntryMode == calendarOnly`, `firstDate == DateTime(now.year - 2, now.month, now.day)`, `lastDate == today`, `initialDateRange == null`, `OK` `TextButton` present with `onPressed == null`, `Icons.close` present, `Icons.edit`/`Icons.edit_outlined` absent.
  - Start-only tap keeps OK disabled and leaves provider `''` and background placeholders `find.text(l10n.startDate, skipOffstage: false)` `findsNWidgets(2)`; end tap enables OK; OK commits exact `dd/MM/yyyy` strings to `periodStartDate`/`periodEndDate`, populates both field texts, leaves cramps fields `''`, and updates fields/provider on fresh re-pump.
  - Cramps bar selection writes `crampsStartDate`/`crampsEndDate` and leaves period fields untouched.
  - Single-day range: tap today twice → OK enabled → saves `formatDate(today)` to both slots.
  - Reopen saved range → `initialDateRange` matches saved dates, OK enabled immediately; tap one new day (OK becomes disabled) then tap another new day (OK enabled, different range), tap ✕ (`Icons.close`) → provider and fields still hold original saved range. Also Cancel from empty state leaves `''`.
  - Android back (`tester.binding.handlePopRoute()`) after picking a range discards and keeps previous values.
  - Tomorrow's cell: scroll to `dayCell(tester, tomorrow)`, tap it → OK still disabled and nothing saved.
  - Malformed (`'abc'`) and future (`'01/01/2999'` / `'02/01/2999'`) stored values open picker without throwing and with `initialDateRange == null`.
  - Rapid double tap on `periodBar` (`tester.tap` twice with only `pump()` between) yields `findsOneWidget` for `DateRangePickerDialog` after `pumpAndSettle()`.
- [ ] **Step 3: Run** both test files → confirm new tests FAIL for missing wiring (dialog not found / keys missing).
- [ ] **Step 4: Implement** in `lib/features/onboarding/presentation/screens/period_pain_screen.dart`:
  - Import `intl/intl.dart`; `static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');`; `bool _isPickingRange = false;`.
  - `initState` is unchanged (fields come from `ref.watch` in `build`, no controllers needed since `Text` displays provider strings directly).
  - `_pickDateRange` helper: guard `_isPickingRange`; compute `today`, `firstDate = DateTime(now.year - 2, now.month, now.day)`; parse `startText`/`endText` with `parseStrict` in try/catch, accept `DateTimeRange` only if `!start.isBefore(firstDate) && !start.isAfter(end) && !end.isAfter(today)`; call `showDateRangePicker(context: context, initialDateRange: initialRange, firstDate: firstDate, lastDate: today, initialEntryMode: DatePickerEntryMode.calendarOnly, saveText: l10n.okLabel)`; on `mounted && picked != null` call `onSave(_dateFormat.format(picked.start), _dateFormat.format(picked.end))`; reset `_isPickingRange` in `finally`.
  - `_pickPeriodRange` / `_pickCrampsRange` read `ref.read(onboardingProvider)` and pass corresponding strings and notifier callbacks.
  - In `build`: `ref.watch(onboardingProvider.select((s) => (s.periodStartDate, s.periodEndDate, s.crampsStartDate, s.crampsEndDate)))` (or watch whole `onboardingProvider` — `PeriodPainScreen` already watches nothing and rebuilds cheaply; use `select` on a record of the 4 strings to avoid rebuilds on slider/other steps).
  - Update `_DateRangeCard` to take `cardKey`, `startText`, `endText`, `onTap`; put `key: cardKey` and `onTap: onTap` on `InkWell`; `Text(startText.isEmpty ? l10n.startDate : startText, ...)` and `Text(endText.isEmpty ? l10n.endDate : endText, ...)`; update class doc comment (lines 18–20) so it no longer says popups will be wired later.
- [ ] **Step 5: Run** `flutter test test/period_pain_date_range_test.dart test/period_pain_screen_test.dart` → all new tests PASS; only pre-existing failures in `period_pain_screen_test.dart` remain, failing at identical lines/values as baseline.

## Task 3: Full verification & self-review
- [ ] Run `flutter analyze` → no new issues beyond the 7 pre-existing ones recorded after DOB task.
- [ ] Run full `flutter test --reporter expanded` → diff `[E]` failure set against baseline (the 20 pre-existing failures saved in `dob_baseline.txt`) → identical set, 0 new failures, 0 hidden fixes.
- [ ] Verify `pubspec.yaml` untouched, no `git commit` made, no hardcoded user-facing strings added.
