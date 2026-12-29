# Period & Pain Screen (`PeriodPainScreen`, Figma `468:4104`) Design

Approved by the user on 2026-12-28. Source of truth for geometry and colors: Figma frame
`468:4104` (`"period & pain details"`, 393×852, Poppins `lineHeight: AUTO` = 1.5× font size,
letterSpacing 0). SafeArea-relative y used below is `figmaY - 44` (status bar 44px).

## User decisions (interview)

- Footer copy (`periodPainNote`): leave user's manual ARB edit untouched
  (`"Don't worry if you're not sure - this can\nbe updated anytime."`).
- Sliders: **snap to ticks + dynamic labels**.
  - Flow (5 ticks, `max: 4`): labels `[Very Light, Light, Medium, Heavy, Very Heavy]`,
    initial index **2** (`Medium`, thumb on center dot).
  - Pain (10 ticks, `max: 9`): paired labels `[Very Mild, Very Mild, Mild, Mild, Moderate, Moderate, Severe, Severe, Very Severe, Very Severe]` (`labels[i ~/ 2]`), initial index **6** (`Severe`).
  - Badge pill: **min 74×19, grows leftward if needed** (right edge anchored).
- Date fields: **stay tappable placeholders** (`InkWell` + button `Semantics`, empty `onTap`), no `OnboardingState` changes.
- Pill italic: **synthetic italic** (`fontStyle: FontStyle.italic`, no new TTF, no `pubspec.yaml` change).
- Responsive layout: **scrollable body, pinned bottom** via existing `OnboardingScaffold` (`footerHeight: 95`), shared scaffold/progress bar defaults untouched.

## Copy (ARB `app_en.arb`)

Change 3 keys:
- `periodPainTitle` → `"What are your periods usually like?"`
- `periodDateLabel` → `"When do you usually get your period?"`
- `crampsDateLabel` → `"When do you usually get cramps?"`

Add 10 keys: `flowVeryLight` (`Very Light`), `flowLight` (`Light`), `flowMedium` (`Medium`),
`flowHeavy` (`Heavy`), `flowVeryHeavy` (`Very Heavy`), `painVeryMild` (`Very Mild`),
`painMild` (`Mild`), `painModerate` (`Moderate`), `painSevere` (`Severe`),
`painVerySevere` (`Very Severe`).

Do not touch `periodPainNote`, existing `level*` keys, `heightPlaceholder`, `weightPlaceholder`,
or any other user edit. Regenerate `lib/l10n/generated/` with Flutter 3.22.3 `gen-l10n`.

## Colors (`AppColors` additions — no raw `Color` literals in screens)

- `dateCardSurface` = `Color(0x52C294EC)` (`#C294EC` @ 32%)
- `flowCardSurface` = `Color(0xFFF2E7FA)`
- `continueButtonSurface` = `Color(0xFFDDCAF0)`
- `dateValueHint` = `Color(0xCC000000)` (black 80%)
- `flowLevelLabel` = `Color(0xFF615E64)`
- Reuse existing: `lavender200` (`#D3BCEC`), `lavender100` (`#E9E1FD`), `brand` (`#6A4F92`),
  `levelCardSurface` (`#F3EAFB`), `levelCardBorder` (`#E4D6F3`), `placeholder` (black 60%), `black`, `white`.

## Geometry & styles at 393×852 (test SafeArea inset = 0)

`OnboardingProgressBar` is 48px; `SingleChildScrollView` top pad is 24 → body starts at y=72.
Screen uses `horizontalPadding: 19` and body `Padding(left: 5)` → content origin `(24, 72)`, width 350.

| Element | Test rect / position (L, T, R, B) | Style / decoration |
|---|---|---|
| Title (`periodPainTitle`) | left 34 (via `Padding(left: 10)` after `SizedBox(height: 25)`), top 97, maxWidth 335, height 60, `maxLines: 2` | Poppins w700 20, height 1.5, `AppColors.black` |
| Period label | left 28 (`Padding(left: 4)`), top 186, natural h 24 (`SizedBox(height: 7)` below) | Poppins w500 16, height 1.5, `black` |
| Period date card | `Rect.fromLTRB(24, 217, 374, 271)` (h 54) | see date card below |
| Flow level card | `Rect.fromLTRB(24, 281, 374, 375)` (350×94, `10` gap above) | fill `flowCardSurface`, border `lavender200` 1px, radius bottom-only 20 |
| Cramps label | left 24, top 395, natural h 24 (`20` gap above flow card, `7` below) | same as period label |
| Cramps date card | `Rect.fromLTRB(24, 426, 374, 476)` (h 50, `7` below label) | see date card below |
| Pain level card | `Rect.fromLTRB(24, 489, 374, 583)` (350×94, aligned with flow card at x=24 rather than Figma's 1px hand offset, `13` gap above) | fill `levelCardSurface`, border `levelCardBorder` 1px, radius bottom-only 20 |
| Continue (`LavenderButton`) | `Rect.fromLTRB(33, 693, 360, 741)` (`Center` + `SizedBox(width: 327)`, `footerHeight: 95` → real-phone SafeArea-rel top 615 = Figma y 659−44, 32px below pain card) | color `continueButtonSurface` (solid), `fontWeight` w500, `textColor` `black`, default height 48 radius 30 |
| Footer note (`periodPainNote`) | `SizedBox(width: 272, child: Text(..., textAlign: center))`, w500 style | `subtitle14.copyWith(fontWeight: w500, fontSize: 14, height: 21/14, color: black)` → 2 lines = 42px |

### Date card internals

Shape: `BorderRadius.vertical(top: Radius.elliptical(21.157266, 24.450363))` (exact match to Figma
vector `468:4106` cubic bezier), square bottom. `Material(color: AppColors.dateCardSurface, shape:
RoundedRectangleBorder(borderRadius: ..., side: BorderSide(color: AppColors.lavender200)),
clipBehavior: Clip.antiAlias)` + `InkWell(onTap: () {}, borderRadius: ..., child: Stack(fit: StackFit.expand, ...))`
wrapped in `Semantics(button: true, excludeSemantics: true, label: semanticsLabel)`.

Text style: Poppins w400 **15**, height 1.5, `AppColors.dateValueHint`.
Horizontal positions multiplied by `sx = cardWidth / 350` (`sx = 1` at Figma width, so exact at 393):
calendar SVG (21×24) `left: 18*sx` vertically centered (center x 28.5); `Start Date`
`left: 61*sx, width: 85*sx` in `FittedBox(scaleDown, Alignment.centerLeft)`; black line 1px high
`left: 150*sx, width: 28*sx` vertically centered; `End Date` `left: 200*sx, width: 85*sx` same as Start;
arrow SVG (25×26) `left: 308*sx` vertically centered.

### Level card internals (`Stack` inside 350×94 container, `sx = cardWidth / 350`)

Shared: title Poppins w500 16 height 1.5; pill `ConstrainedBox(BoxConstraints(minWidth: 74))` wrapping
`Container(height: 19, padding: horizontal 6, alignment: center, decoration: white fill, radius 5, border lavender200 0.5)`,
text `valueLabel` Poppins w400 **12**, `fontStyle: FontStyle.italic`, height 18/12, color `black`, centered.
Pill `Positioned(right: 10*sx, top: pillTop)` anchors right edge so wider labels grow left.

| Param | Flow | Pain |
|---|---|---|
| titleLeft / titleTop | 14 / 10 | 9 / 4 |
| titleColor | `flowLevelLabel` | `placeholder` |
| pillTop | 9 | 12 |
| badgeTop / size | 34 / 22×19 | 29 / 26×21 |
| icon SVG / size | `figma_flow_level_icon.svg` 17×16 | `figma_pain_level_icon.svg` 18×18 |
| sliderLeft / sliderTop / width | 21 / 51 / 304 | 18 / 52 / 304 |

Badge is horizontally centered (`Positioned(left: 0, right: 0, top: badgeTop, child: Center(child: ...))`),
white box, radius 5, 0.5px `lavender200` border. `LevelSlider` is last in the `Stack` (topmost for hit tests).

## `LevelSlider` (only caller is `PeriodPainScreen`)

- Track drawn from x=0 to `width` (8px tall at `centerY`, white, radius 4); active fill `#6A4F92` clipped to track RRect.
- Thumb & tick span: `left = 8`, `right = width - 8`, `span = right - left` (`= 288` at width 304 → ticks 72px apart for 5, 32px apart for 10).
- Tick dots (radius 2): `#E9E1FD` (`lavender100`) at/before thumb (`tickFraction <= fraction + 1e-6`), `#6A4F92` (`brand`) after thumb. Thumb 16px `#6A4F92` drawn last.
- `_update`: `fraction = ((dx - 8) / (width - 16)).clamp(0.0, 1.0)`; `next = (fraction * max).roundToDouble()`; call `onChanged(next)` only if `next != value`. Because `max == tickCount - 1`, integer values align exactly on tick dots.
- Semantics: `onIncrease`/`onDecrease` step by `max / (tickCount - 1)` (=1), no-op when clamped at `0`/`max`.
- Slider widget height stays 32 (`centerY = 16`).

## `LavenderButton` additions (defaults unchanged for its 5 other callers)

Add optional `Color? color`, `FontWeight? fontWeight`, `Color? textColor`.
Enabled background uses `color ?? AppColors.lavender200.withAlpha(0xB8)`; text uses
`fontWeight ?? FontWeight.w600` and `_enabled ? (textColor ?? AppColors.neutral950) : AppColors.onDisabled`.

## Figma SVG assets (exact `exportAsync(SVG)` output, verified mask-free)

Saved to `assets/images/` (directory already declared in `pubspec.yaml`):
- `figma_period_calendar.svg` (21×24 viewBox, `#6A4F92` stroke 1.5) — from `468:4124`
- `figma_period_arrow_down.svg` (25×26 viewBox, black filled triangle) — from `468:4126`
- `figma_flow_level_icon.svg` (17×16 viewBox, `#FF6C7B` fill / `#464646` 0.5 stroke blood drop) — from `468:4170`
- `figma_pain_level_icon.svg` (18×18 viewBox, `#6A4F92` cringing-face circle icon) — from `468:4185`

Replaces PNG stand-ins on this screen only (`ic_calendar.png`, `ic_chevron_down.png`,
`ic_symptom_cramps.png`, `ic_symptom_back_pain.png` stay on disk).

## Intentional Figma cleanups (approved)

- Inner icons of cramps date card share period card's clean alignment (≤3px from Figma's hand-nudged icons).
- Pain card aligned at x=24 like flow card (omits Figma's 1px hand offset).
- Pain slider ticks symmetric 8px inset (uniform 1px offset from Figma's 7px/9px hand placement); Figma's duplicate overlapping 11th pain dot omitted.
- Initial thumb positions reflect the chosen initial labels (`Medium` at dot 3/5, `Severe` at dot 7/10), not Figma's static mismatched thumbs.

## Continue navigation & tests

Continue pushes `AppRoutes.questionOne` (existing behavior). No `OnboardingState` changes.
Run tests with `/Users/inceptorytech/Developer/flutter-3.22.3/bin/flutter test --no-pub`.
Baseline pre-existing suite failures (13 unrelated files/tests) must not grow; `period_pain_screen_test.dart`
goes from 1 failure to 0.
