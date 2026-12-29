# DOB Calendar Implementation Plan

> **For agentic workers:** Executed inline by the session agent with TDD (`executing-plans`).

**Goal:** Wire About You Date of Birth to a modal calendar popup with OK/Cancel and `lastDate = today`.

**Architecture:** Built-in `showDatePicker` inside `AboutYouScreen`; DOB rendered with house `LabeledTextField` (`readOnly: true`); confirmed value stored as `dd/MM/yyyy` in `OnboardingState.dateOfBirth`.

**Tech Stack:** Flutter 3.22.3, Riverpod (`NotifierProvider`), `intl` `DateFormat`, existing ARB l10n.

**Spec:** `docs/superpowers/specs/2026-12-29-dob-calendar-design.md`

## Global Constraints
- Do not add `flutter_calenders` or modify dependency versions in `pubspec.yaml`.
- Do not commit to git (working tree has user's uncommitted changes).
- Use `export PATH="$HOME/Developer/flutter-3.22.3/bin:$PATH"` for every `flutter` command.
- No hardcoded user-facing strings: add `okLabel` ("OK") and `cancelLabel` ("Cancel") to `app_en.arb` and run `flutter gen-l10n`.

## Task 1: Localized OK/Cancel strings
- [x] Add `"okLabel": "OK"` and `"cancelLabel": "Cancel"` to `lib/l10n/app_en.arb`, run `flutter gen-l10n`, verify generated getters exist.

## Task 2: DOB calendar behavior (TDD)
- [x] Update `pumpScreen` in `test/about_you_fields_test.dart` to use a `ProviderContainer` (`UncontrolledProviderScope`) so tests can read `onboardingProvider`, and support injecting `MaterialApp.router` or a simple route push if needed (simple `Navigator` pop works: push `MaterialPageRoute` or use `Navigator.of(context).pop`).
- [x] Replace inert-placeholder test for DOB: height & weight stay inert; adjust `TextField` count 2 → 3 and `.last` → `.at(1)` for Full Name where Full Name geometry/border is asserted.
- [x] Write failing tests in `test/about_you_fields_test.dart`:
  1. Tapping DOB field (and calendar icon) opens `DatePickerDialog` with OK and Cancel; `initialDate` is today, `firstDate` is `1900-01-01`, `lastDate` is today, field is `readOnly`.
  2. Tapping day `'1'` and OK populates field and `onboardingProvider.dateOfBirth` with `01/${MM}/${yyyy}` (today remains pre-selected so OK without tapping a day writes today's `dd/MM/yyyy` — test that in its own assertion or flow). Format expectation built with `DateFormat('dd/MM/yyyy')` from `intl` or manual zero-pad helper independent of production helper? Use explicit `'01/' + two-digit month + '/' + year` so zero-padding is genuinely asserted.
  3. Future dates blocked: on current month, next-month arrow `IconButton` with `Icons.chevron_right` has `onPressed == null`; if `today.day < daysInCurrentMonth`, tapping tomorrow's day number leaves header selected date unchanged (or assert tapping tomorrow's `InkResponse` is disabled via `tester.widget<InkResponse>` `onTap` — use `Semantics`/selection header unchanged check).
  4. Cancel discards: confirm a date first, reopen (assert `initialDate` == saved date), navigate to previous month via `Icons.chevron_left`, tap day `'15'`, tap Cancel → dialog closes, field and provider still hold first confirmed date.
  5. Outside tap discards: reopen, change day, `tester.tapAt(Offset.zero)` (or tap `ModalBarrier`), pumpAndSettle → value unchanged.
  6. System back discards: reopen, change day, `tester.binding.handlePopRoute()`, pumpAndSettle → dialog closed, value unchanged.
  7. Persistence: create new `AboutYouScreen` state (pump fresh screen reading same provider container) → DOB text shows saved value.
- [x] Run tests to confirm they fail (field doesn't open dialog / OK & Cancel absent).
- [x] Implement `_pickDateOfBirth`, `_dobController` (init/dispose), and `LabeledTextField` replacement in `lib/features/onboarding/presentation/screens/about_you_screen.dart`; update doc comments saying DOB is an inert placeholder.
- [x] Run `flutter test test/about_you_fields_test.dart` and confirm new tests pass and pre-existing failures are unchanged (`editable fields...` — note: that test loops `i < 2` on `.at(i)` and taps `.first`/`.at(1)` which remain Email & Full Name, so it fails only at its pre-existing line-161+ geometry or color check? Verify its failure reason matches baseline; baseline failure for it was `Expected: Color:<Color(0xffc0a3e8)> Actual: Color:<Color(0xffdcc6f2)>` or fontSize — compare log lines to baseline log).

## Task 3: Full verification & self-review
- [x] Run `flutter analyze` on touched files (`lib/features/onboarding/presentation/screens/about_you_screen.dart`, `test/about_you_fields_test.dart`, `lib/l10n/...` via `flutter analyze lib test` to compare).
- [x] Run full `flutter test --reporter expanded` and diff `[E]` entries against `/private/var/folders/pb/7nc602dd6d725hvpt2__2wwh0000gn/T/opencode/dob_baseline.txt`.
- [x] Check ARB keys present in `app_en.arb` and generated files, no `app_hi.arb` or `app_bn.arb` created, no hardcoded strings in touched UI code.
