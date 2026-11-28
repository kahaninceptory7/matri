---
name: add-localized-string
description: Use when adding or changing any user-facing text in Matri. Adds the key to the English ARB template, optionally adds a Hindi translation, regenerates localizations, and replaces hardcoded strings.
---

# Add localized string

Matri ships in **English**. Hindi is optional and may be partial. There is no Bengali
locale. English is never allowed to be incomplete — a user-facing string that exists only
in code is a bug. Read `AGENTS.md` for the localization rule.

## Files

- `lib/l10n/app_en.arb` — template, and the only file that carries metadata (`@key`).
  It currently holds every key the screens use.
- `lib/l10n/app_hi.arb` — optional Hindi. Keys may be missing; they fall back to English.
  **The file does not exist yet**; create it only when the first real Hindi translation
  lands, never as an empty mirror of English.
- `lib/l10n/generated/` — checked-in output of `l10n.yaml` (do not edit by hand).
- `lib/l10n/l10n.dart` — the `context.l10n` extension; it re-exports
  `generated/app_localizations.dart`.
- Generated accessor: `context.l10n.<key>` (do not edit generated files).

There is **no `app_bn.arb`**; do not create one and do not add a `bn` locale.

## Steps

1. **Find every hardcoded string** in the code you are touching:
   ```bash
   rg "Text\(['\"]|label:\s*['\"]|hintText:\s*['\"]|tooltip:\s*['\"]" lib
   ```
   Also check `SnackBar`, `Semantics`, dialogs and error messages.

2. **Choose a key**: lowerCamelCase, prefixed by area when ambiguous —
   `homeGreetingMorning`, `cycleLogSymptomSaveCta`, `errorNetworkOffline`.

3. **Add to `app_en.arb`** with metadata when it takes placeholders:
   ```json
   "cycleLogSymptomSaveCta": "Save symptom",
   "cycleDaysUntilPeriod": "Period in {days} days",
   "@cycleDaysUntilPeriod": {
     "description": "Shown on the home card before the next predicted period.",
     "placeholders": { "days": { "type": "int" } }
   }
   ```

4. **Hindi is optional.** Add the key to `app_hi.arb` only when a real Hindi translation
   exists, and add it in the same change as the English key. If there is no translation,
   leave the key out entirely — do not paste the English text in as a placeholder, do not
   leave a `TODO(hi)`, and do not gate the change on it. When you do translate, keep the
   ICU shape identical to English (`plural`/`select` branches must match).

5. **Regenerate:**
   ```bash
   flutter gen-l10n
   ```
   (or `flutter pub get` if generation is wired into it). `l10n.yaml` sets
   `synthetic-package: false` and `lib/l10n/generated/` is checked in, so commit the ARB
   change **and** the regenerated files together.

6. **Use it** in widgets: `context.l10n.cycleLogSymptomSaveCta` and
   `context.l10n.cycleDaysUntilPeriod(days)`. No literals left in `Text`/`label`/`hint`.

7. **Verify:**
   ```bash
   flutter analyze
   ```
   Then check the ARB files by hand: every key used in code exists in `app_en.arb`, and every
   key in `app_hi.arb` also exists in `app_en.arb` (no orphans). There is no `app_bn.arb`;
   never create one. Hindi is allowed to lag behind English, so do not force key parity with it.

## Done when

- The key exists in `app_en.arb`, with `@key` metadata when it takes placeholders.
- Keys were checked by hand: English covers every key used in code, and `app_hi.arb` has no
  orphan keys.
- `app_hi.arb` contains the key only if a real Hindi translation was supplied; no English
  text and no TODOs are left there.
- No `app_bn.arb` exists and no Bengali locale is registered.
- No hardcoded user-facing string remains in the touched code.
- Any Hindi string that was added is checked for overflow in the Figma-matched layout.
