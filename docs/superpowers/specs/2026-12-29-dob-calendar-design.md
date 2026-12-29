# About You DOB Calendar Design (2026-12-29)

## Intent
Wire the Date of Birth field on About You (onboarding step 3/7) so tapping it opens a
calendar dialog with OK and Cancel. Only OK commits the selected date to the field and
onboarding state. Future dates (anything after today) cannot be selected.

## Decisions (confirmed with user via interview)
- **Package:** Use Flutter's built-in `showDatePicker`. Do **not** add `flutter_calenders`:
  every version requires Dart `^3.8.0` (even this repo's Flutter 3.22.3 SDK runs Dart 3.4.4),
  is an event/schedule widget, and cannot disable future days within the current month.
- **Range:** `firstDate = DateTime(1900, 1, 1)`, `lastDate = today` (date-only, so today is allowed).
- **Initial date & pre-selection:** When DOB is empty, open on today with today pre-selected
  (OK immediately enabled). When DOB is already set, open on the saved DOB highlighted.
- **OK / Cancel:** `confirmText = l10n.okLabel` ("OK"), `cancelText = l10n.cancelLabel` ("Cancel").
  Tapping a day only highlights it in the dialog. OK commits; Cancel, barrier tap (outside), and
  Android back dismiss without changing the previously confirmed DOB.
- **Scope:** DOB only on About You. Continue button behavior is unchanged (navigates to Period Pain).
  Period Pain Start/End calendars and Height/Weight pickers are out of scope.
- **Format & persistence:** Displayed and stored as `dd/MM/yyyy` (matches `DD/MM/YYYY` hint) in
  `OnboardingState.dateOfBirth` via `setDateOfBirth`, restored when returning to the screen.

## Approaches considered
1. **`flutter_calenders` dependency (rejected by user):** Fails pub resolution on Dart 3.4.4 and 3.1.0
   (needs `^3.8.0`); lacks a `lastDate`/max-day constraint; low adoption, hardcoded English labels.
2. **Upgrade Flutter to 3.32+ for `flutter_calenders` (rejected by user):** Large unrelated SDK/dependency
   migration and still needs custom code to block future days inside the current month.
3. **Built-in `showDatePicker` + `LabeledTextField` (chosen):** Zero new dependencies, native OK/Cancel
   and day-disabling via `lastDate`, built-in year dropdown for birth years, already themed in
   `AppTheme.light.datePickerTheme` (purple header, white surface). Uses the existing house field widget
   (`readOnly: true`, `onTap`, `semanticsButton: true`) so focus border and layout match Email/Full Name.

## Implementation notes
- Reuse `LabeledTextField` with `label: l10n.dateOfBirth`, `labelStyle: label16`, `height: s(50)`,
  `padding: EdgeInsets.fromLTRB(s(19), 0, s(14), 0)`, `readOnly: true`, `semanticsButton: true`,
  `onTap: _pickDateOfBirth`, `controller: _dobController`, and the existing `ic_calendar.png` suffix
  (icon tap also opens the picker).
- Parse saved `dateOfBirth` with `DateFormat('dd/MM/yyyy').parseStrict` guarded against invalid/out-of-range
  values; fall back to `today` for `initialDate` and `null` selection state.
- Localization: add `"okLabel": "OK"` and `"cancelLabel": "Cancel"` to `app_en.arb` and regenerate
  with `flutter gen-l10n` (no Hindi file until real translations exist). Use `context.l10n` or
  `AppLocalizations.of(context)` consistent with `about_you_screen.dart` (`AppLocalizations.of(context)`).
- Use Flutter 3.22.3 at `/Users/inceptorytech/Developer/flutter-3.22.3/bin/flutter` for all commands
  (the repo's active SDK per `~/.zshrc` and `.idea`; PATH default 3.13.1 conflicts with `intl ^0.19.0`).

## Test plan
- Existing baseline on Flutter 3.22.3: 52 pass, 20 pre-existing failures (pixel/style mismatches from
  uncommitted UI work, recorded before edits). No new failures allowed; no pre-existing test fixed silently.
- Update `test/about_you_fields_test.dart` so height and weight remain inert while DOB is interactive,
  and adjust the `TextField` count/indices affected by DOB becoming a read-only `LabeledTextField`.
- New widget tests covering: open dialog on tap (OK & Cancel visible), OK populates `dd/MM/yyyy` in both
  field and `onboardingProvider` (zero-padded), initial date today when empty and saved date when set,
  future dates not selectable (`lastDate` = today, next-month arrow disabled on current month, future day tap
  ignored), Cancel / outside-tap / system back discard unconfirmed day changes, pre-populated DOB restored
  when reopening screen, DOB field read-only (no keyboard input), min date 1900-01-01.
