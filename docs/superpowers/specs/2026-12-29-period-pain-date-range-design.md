# Period & Pain Date-Range Picker Design (2026-12-29)

## Intent
On onboarding step 4/7 (`PeriodPainScreen`), wire both date bars — the Period section
("When do you usually get your period?") and the Pain/Cramps section ("When do you usually
get cramps?") — so tapping a bar opens a date-range calendar and OK populates both the
Start Date and End Date slots with the selected range.

## Decisions (confirmed with user via interview)
- **Picker & buttons:** Flutter's built-in `showDateRangePicker` (no new package/skill).
  Full-screen calendar page with Matri brand-purple header, `saveText: l10n.okLabel` ("OK")
  top-right, and ✕ close (`Icons.close`) top-left for Cancel. `initialEntryMode:
  DatePickerEntryMode.calendarOnly` (calendar grid only, no manual-typing pencil icon).
  Cancel via ✕ or Android system back pops `null` and discards unconfirmed changes.
- **Tap target:** The whole bar (Start text, End text, dash, calendar icon, chevron) is one
  tap target (`InkWell`). Tapping the Period bar opens the Period range picker and fills
  Period Start & End; tapping the Cramps/Pain bar opens its own range picker and fills
  Cramps Start & End independently.
- **Allowed range:** `firstDate = DateTime(now.year - 2, now.month, now.day)` (today − 2
  years), `lastDate` = today (date-only). Future dates cannot be selected.
- **Initial selection & OK:** Nothing pre-selected on first open (`initialDateRange: null`)
  → nothing highlighted and OK disabled until the user picks start and end (tapping the
  same day twice yields a 1-day range `start == end`). When a range is already saved and
  valid, pass it as `initialDateRange` → highlighted on open and OK enabled immediately.
- **Discard semantics:** Picking days in the dialog never touches onboarding state or the
  underlying fields until OK returns a non-null `DateTimeRange`. ✕, Android back, or a
  non-null check failure leave previous saved values (or empty placeholders) unchanged.

## Builder defaults (stated to user, not objected to)
- Format: `DD/MM/YYYY` (`DateFormat('dd/MM/yyyy')`), identical to DOB.
- State fields on `OnboardingState`: `periodStartDate`, `periodEndDate`, `crampsStartDate`,
  `crampsEndDate` (`String`, default `''`) with `copyWith` entries. Notifier methods:
  `setPeriodDateRange(String start, String end)` and
  `setCrampsDateRange(String start, String end)`.
- Display: `_DateRangeCard` keeps its exact Figma `Stack` geometry, `54` height, shape,
  color, `Semantics(button: true)` wrapper, and `InkWell`. It receives `cardKey`,
  `startText`, `endText`, `onTap`. Each `Text` shows the saved date when non-empty, else
  `l10n.startDate` / `l10n.endDate`, using the existing style (`fontSize: 15`,
  `AppColors.dateValueHint`, `FittedBox` scale-down).
- Theme (`lib/core/theme/app_theme.dart` `datePickerTheme` — additive `rangePicker*` keys
  only, DOB dialog tokens unchanged):
  - `rangePickerHeaderBackgroundColor: AppColors.brand`
  - `rangePickerHeaderForegroundColor: AppColors.onBrand`
  - `rangePickerBackgroundColor: AppColors.white`
  - `rangeSelectionBackgroundColor: AppColors.lavender100`
  Selected day circles already come from `colorScheme.primary` (`AppColors.brand`) in M3.
- Localization: reuse `l10n.okLabel` (already added) and existing `l10n.startDate`,
  `l10n.endDate`. Help text defaults to localized `MaterialLocalizations.dateRangePickerHelpText`.
  No new ARB keys needed.
- Defensive `initialDateRange` parsing: `parseStrict` guarded for `FormatException` and
  range bounds (`firstDate <= start <= end <= lastDate`) because `showDateRangePicker`
  asserts all of these; malformed/out-of-bounds stored values open with `null` selection.
- Single-flight guard (`_isPickingRange`) prevents stacked pickers on rapid double taps.
- Continue button behavior unchanged; no cross-section validation (cramps range does not
  have to be inside period range); no range-duration cap.

## Approaches considered
1. **Built-in `showDateRangePicker` full-screen with OK/✕ (chosen):** Native range painting,
   month scrolling, bounds enforcement, and haptics; ~40 lines of wiring. Trade-off accepted
   by user: full-screen layout, ✕ icon rather than literal "Cancel" text button.
2. **Built-in with manual-input toggle:** Same calendar plus pencil icon to type dates;
   rejected by user in favor of calendar-only.
3. **Custom centered popup with literal Cancel/OK text buttons (rejected):** Flutter 3.22
   keeps its range calendar grid (`_CalendarDateRangePicker`) private, so a modal popup
   requires ~200+ lines of custom month-grid painting and selection logic.

## Test plan
- Baseline before changes: 61 pass / 20 pre-existing fail (saved in
  `/private/var/folders/pb/7nc602dd6d725hvpt2__2wwh0000gn/T/opencode/dob_baseline.txt`).
  Zero new failing tests allowed; pre-existing failure points must stay identical.
- Keep `period_pain_screen_test.dart` existing tests passing, updating only
  `both date areas are tappable buttons` to close each opened picker via ✕ before tapping
  the next card (using `pumpAndSettle()`).
- New `test/period_pain_date_range_test.dart` covering:
  - Theme range tokens (`rangePickerHeader*`, `rangePickerBackgroundColor`,
    `rangeSelectionBackgroundColor`).
  - Open on period bar (Start text, End text, icon, chevron / bar key) and cramps bar;
    `firstDate`/`lastDate` values, `calendarOnly` entry mode (no pencil icon), `OK` present
    and disabled when `initialDateRange` is null, ✕ close present.
  - Picking start only keeps OK disabled and leaves fields/provider unchanged; picking end
    enables OK; OK writes `dd/MM/yyyy` to both fields and provider (zero-padded) without
    touching the other section.
  - Single-day range (tap same day twice) saves start == end.
  - Reopening a saved range pre-selects it and enables OK immediately; changing selection
    (including tapping one day so end clears and OK disables) then ✕ discards changes.
  - Android system back discards unconfirmed changes (both from saved and empty state).
  - Future day (tomorrow) cannot be selected (OK remains disabled).
  - Cross-month range and persistence when re-entering `PeriodPainScreen` with same provider.
  - Malformed or out-of-range stored dates do not crash (fall back to `initialDateRange: null`).
  - Rapid double tap opens only one `DateRangePickerDialog`.
