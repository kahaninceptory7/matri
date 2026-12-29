# Period & Pain Screen (`PeriodPainScreen`, Figma `468:4104`) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make onboarding step 4/7 (`PeriodPainScreen`) match Figma `468:4104` in text, typography, colors, shapes, and geometry, with tick-snapping sliders and dynamic level pills.

**Architecture:** Keep `OnboardingScaffold` (scrollable body, pinned `bottom` and `footer`) and `LavenderButton` (extended with optional style overrides so its 5 other callers do not change); update `LevelSlider` in place (this screen is its only caller). Figma positions live in screen-local widgets using exact Figma coordinates at 393×852 and proportional horizontal offsets (`sx = width / 350`) inside cards so narrower screens never overflow.

**Tech Stack:** Flutter 3.22.3, Dart, Riverpod, go_router, `flutter_svg: ^2.0.10+1`, `flutter gen-l10n` (`l10n.yaml` → `lib/l10n/generated/`).

**Spec:** `docs/superpowers/specs/2026-12-28-period-pain-figma-design.md`

## Global Constraints

(Amendment: screen `TextStyle.copyWith` calls set `letterSpacing: 0` because Figma letterSpacing is 0 and Material 3 `DefaultTextStyle` otherwise injects `0.25`, widening footer line 1 past 272px.)



- **Do NOT run `git commit` or `git add`:** the working tree on branch `onboarding_steps_ui` has 14 modified files of the user's uncommitted work (including `app_en.arb`, generated l10n, `app_typography.dart`, `onboarding_scaffold.dart`). Leave all changes uncommitted. "No commit step" replaces the usual commit step on every task.
- **Never revert or overwrite user edits:** `periodPainNote`, `heightPlaceholder`, `weightPlaceholder` in `app_en.arb` and generated l10n must keep their current values; do not touch `app_typography.dart` or `onboarding_scaffold.dart`.
- **Always run Flutter via `/Users/inceptorytech/Developer/flutter-3.22.3/bin/flutter` with `--no-pub` for `test` and `analyze`.** Plain `flutter` on PATH is 3.13.1 and fails dependency resolution.
- **Do not edit `pubspec.yaml` or `OnboardingState`.** `assets/images/` is already declared in `pubspec.yaml`. Synthetic italic only (no font file downloads).
- **No raw `Color` literals in `lib/` screens/widgets:** add tokens to `lib/core/theme/app_colors.dart` and reference `AppColors.*` (`LevelSlider` already imports `app_colors.dart`).
- **TDD order per task:** write/update test → run and confirm it fails for the expected reason (RED) → implement → run and confirm it passes (GREEN).

## Review Focus

Each failure mode below is pinned by a named test in the owning task:

1. Long dynamic labels (`Very Light`, `Very Severe`) overflowing the 74×19 pill or unanchoring its right edge → test `'pain slider snaps to 10 ticks with paired labels and growing pill'` and `'flow slider snaps to 5 ticks and updates its label'` (Task 4) assert pill width `>= 74`, unchanged `right` edge, text rect inside pill rect, and `tester.takeException()` isNull.
2. Repeated drags within the same tick firing redundant `onChanged` callbacks, or taps/drags outside the track bounds producing out-of-range values → test `'snaps tap and drag to tick indices and ignores no-op moves'` and `'clamps to ends and steps one tick in semantics'` (Task 2).
3. Slider labels colliding with the pill or badge when label changes size (`Medium`/`Severe` ↔ `Very Severe`/`Very Light`) → Task 4 slider tests assert title, pill, and badge rects stay non-overlapping in horizontal bands and `tester.takeException()` stays null across all 10 pain stops.
4. Narrow screen (`320×640`) with `1.3×` text scale causing horizontal `RenderFlex`/`Stack` overflow or pushing Continue off-screen → test `'fits 320x640 at 1.3x text with pinned reachable Continue'` (Task 4) asserts `tester.takeException()` isNull before and after scrolling, and Continue rect stays inside viewport width and above the bottom of the screen.
5. `LavenderButton` changes regressing the other 5 callers → test `'defaults unchanged for existing callers'` (Task 3) pins default color, weight, and text color.

---

### Task 1: Figma strings (`app_en.arb` + generated l10n) and `AppColors` tokens

**Files:**
- Modify: `lib/l10n/app_en.arb` (lines 75–80 area only; leave `periodPainNote` and all other lines untouched)
- Generated: `lib/l10n/generated/app_localizations.dart`, `lib/l10n/generated/app_localizations_en.dart` (via `gen-l10n`, never by hand)
- Modify: `lib/core/theme/app_colors.dart` (add 5 tokens in the `levelCardSurface` block)
- Test: `test/period_pain_screen_test.dart`

**Interfaces:**
- Consumes: existing `AppColors.lavender200`, `AppColors.lavender100`, `AppColors.brand`, `AppColors.levelCardSurface`, `AppColors.levelCardBorder`, `AppColors.placeholder`, `AppColors.black`, `AppColors.white`.
- Produces:
  - `AppColors.dateCardSurface` (`0x52C294EC`), `AppColors.flowCardSurface` (`0xFFF2E7FA`), `AppColors.continueButtonSurface` (`0xFFDDCAF0`), `AppColors.dateValueHint` (`0xCC000000`), `AppColors.flowLevelLabel` (`0xFF615E64`).
  - `AppLocalizations` getters: `flowVeryLight`, `flowLight`, `flowMedium`, `flowHeavy`, `flowVeryHeavy`, `painVeryMild`, `painMild`, `painModerate`, `painSevere`, `painVerySevere` (all `String get`).

- [ ] **Step 1: Add the failing strings/colors test**

In `test/period_pain_screen_test.dart`, add `import 'package:matri/core/theme/app_colors.dart';` and add this top-level test inside `main()`:

```dart
  test('Figma 468:4104 strings and color tokens', () {
    expect(l10n.periodPainTitle, 'What are your periods usually like?');
    expect(l10n.periodDateLabel, 'When do you usually get your period?');
    expect(l10n.crampsDateLabel, 'When do you usually get cramps?');
    expect(l10n.flowVeryLight, 'Very Light');
    expect(l10n.flowLight, 'Light');
    expect(l10n.flowMedium, 'Medium');
    expect(l10n.flowHeavy, 'Heavy');
    expect(l10n.flowVeryHeavy, 'Very Heavy');
    expect(l10n.painVeryMild, 'Very Mild');
    expect(l10n.painMild, 'Mild');
    expect(l10n.painModerate, 'Moderate');
    expect(l10n.painSevere, 'Severe');
    expect(l10n.painVerySevere, 'Very Severe');
    expect(l10n.periodPainNote,
        "Don't worry if you're not sure - this can\nbe updated anytime.");
    expect(AppColors.dateCardSurface, const Color(0x52C294EC));
    expect(AppColors.flowCardSurface, const Color(0xFFF2E7FA));
    expect(AppColors.continueButtonSurface, const Color(0xFFDDCAF0));
    expect(AppColors.dateValueHint, const Color(0xCC000000));
    expect(AppColors.flowLevelLabel, const Color(0xFF615E64));
  });
```

- [ ] **Step 2: Run to verify RED**

Run:
`/Users/inceptorytech/Developer/flutter-3.22.3/bin/flutter test --no-pub test/period_pain_screen_test.dart --plain-name "Figma 468:4104 strings and color tokens"`

Expected: FAIL to compile (`Getter isn't defined for the type 'AppLocalizations'` on `flowVeryLight`, and undefined `AppColors.dateCardSurface` etc.).

- [ ] **Step 3: Edit `app_en.arb`, regenerate l10n, add `AppColors`**

In `lib/l10n/app_en.arb` replace only:
```json
  "periodPainTitle": "What are your periods usually like?",
  "periodDateLabel": "When do you usually get your period?",
  "crampsDateLabel": "When do you usually get cramps?",
```
and immediately after `"levelSevere": "Severe",` insert:
```json
  "flowVeryLight": "Very Light",
  "flowLight": "Light",
  "flowMedium": "Medium",
  "flowHeavy": "Heavy",
  "flowVeryHeavy": "Very Heavy",
  "painVeryMild": "Very Mild",
  "painMild": "Mild",
  "painModerate": "Moderate",
  "painSevere": "Severe",
  "painVerySevere": "Very Severe",
```
Do not touch `"periodPainNote"` or `"levelLow"`/`"levelMedium"`/`"levelHigh"`.

Run from repo root:
`/Users/inceptorytech/Developer/flutter-3.22.3/bin/flutter gen-l10n`

Then verify with `git diff lib/l10n/generated/app_localizations_en.dart` that `heightPlaceholder` (`'ft  in'`), `weightPlaceholder` (`'lb'`), and `periodPainNote` still carry the user's values (only my 3 edited strings and 10 new getters change relative to the pre-task working tree).

In `lib/core/theme/app_colors.dart` right after `levelCardBorder` add:
```dart
  /// Period date card fill (`#C294EC` at 32% in Figma `468:4106`).
  static const Color dateCardSurface = Color(0x52C294EC);

  /// Flow level card fill (`#F2E7FA` in Figma `468:4133`).
  static const Color flowCardSurface = Color(0xFFF2E7FA);

  /// Period/pain Continue button fill (`#DDCAF0` in Figma `468:4113`).
  static const Color continueButtonSurface = Color(0xFFDDCAF0);

  /// `Start Date` / `End Date` placeholder text (black at 80% in Figma).
  static const Color dateValueHint = Color(0xCC000000);

  /// `Flow level` label (`#615E64` in Figma `468:4163`).
  static const Color flowLevelLabel = Color(0xFF615E64);
```

- [ ] **Step 4: Run to verify GREEN**

Run:
`/Users/inceptorytech/Developer/flutter-3.22.3/bin/flutter test --no-pub test/period_pain_screen_test.dart --plain-name "Figma 468:4104 strings and color tokens"`

Expected: PASS (`+1: All tests passed!` for the filtered test). No commit.

---

### Task 2: `LevelSlider` tick-snapping and Figma painter colors/geometry

**Files:**
- Modify: `lib/core/widgets/level_slider.dart`
- Test: `test/level_slider_test.dart` (create)

**Interfaces:**
- Consumes: `AppColors.white`, `AppColors.brand`, `AppColors.lavender100` (already exist).
- Produces: unchanged public constructor `LevelSlider({required double value, required double max, required int tickCount, required ValueChanged<double> onChanged, String? semanticLabel, Key? key})`. `value` is now an integer tick index in `0..max` (`max == tickCount - 1` for both screen sliders). Widget height remains `32`; ticks and thumb centers span local x `8 .. width - 8`; track spans local x `0 .. width`.

- [ ] **Step 1: Write `test/level_slider_test.dart` (RED)**

```dart
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matri/core/theme/app_colors.dart';
import 'package:matri/core/widgets/level_slider.dart';

void main() {
  testWidgets('snaps tap and drag to tick indices and ignores no-op moves',
      (WidgetTester tester) async {
    final List<double> flow = <double>[];
    await tester.pumpWidget(_host(
      max: 4,
      tickCount: 5,
      initial: 2,
      width: 304,
      onEmit: (double v) => flow.add(v),
    ));

    final Rect r = tester.getRect(find.byType(LevelSlider));
    expect(r.width, 304);
    expect(r.height, 32);

    // Tap near tick 1 (center at local x = 8 + 72 = 80, we tap 10px left of it).
    await tester.tapAt(Offset(r.left + 70, r.center.dy));
    await tester.pump();
    expect(flow, isNotEmpty);
    expect(flow.last, 1);
    expect(tester.widget<LevelSlider>(find.byType(LevelSlider)).value, 1);

    // Small drag around current thumb at tick 1 stays within its snap band.
    final int countAfterTap = flow.length;
    final TestGesture gesture =
        await tester.startGesture(Offset(r.left + 80, r.center.dy));
    await gesture.moveBy(const Offset(4, 0));
    await gesture.up();
    await tester.pump();
    expect(flow.length, countAfterTap);

    // Long drags clamp to ends and emit only integer indices.
    await tester.drag(find.byType(LevelSlider), const Offset(-400, 0));
    await tester.pump();
    expect(flow.last, 0);
    await tester.drag(find.byType(LevelSlider), const Offset(600, 0));
    await tester.pump();
    expect(flow.last, 4);
    for (final double v in flow) {
      expect(v % 1, 0);
      expect(v, inInclusiveRange(0, 4));
    }

    // 10-tick pain scale: tick centers at local 8 + 32*i.
    final List<double> pain = <double>[];
    await tester.pumpWidget(_host(
      max: 9,
      tickCount: 10,
      initial: 6,
      width: 304,
      onEmit: (double v) => pain.add(v),
    ));
    final Rect pr = tester.getRect(find.byType(LevelSlider));
    await tester.tapAt(Offset(pr.left + 8 + 32 * 5 + 3, pr.center.dy)); // near tick 5
    await tester.pump();
    expect(pain.last, 5);
    await tester.tapAt(Offset(pr.right - 1, pr.center.dy)); // near right end
    await tester.pump();
    expect(pain.last, 9);
    await tester.drag(find.byType(LevelSlider), const Offset(-600, 0));
    await tester.pump();
    expect(pain.last, 0);
  });

  testWidgets('clamps to ends and steps one tick in semantics',
      (WidgetTester tester) async {
    final List<double> out = <double>[];
    await tester.pumpWidget(_host(
      max: 4,
      tickCount: 5,
      initial: 4,
      width: 304,
      onEmit: (double v) => out.add(v),
    ));

    Semantics semanticsWidget() => tester.widget<Semantics>(find
        .byWidgetPredicate((Widget w) => w is Semantics && w.properties.slider == true));

    semanticsWidget().properties.onIncrease!();
    await tester.pump();
    expect(out, isEmpty); // already at max 4

    semanticsWidget().properties.onDecrease!();
    await tester.pump();
    expect(out, <double>[3]);

    out.clear();
    await tester.pumpWidget(_host(
      max: 9,
      tickCount: 10,
      initial: 6,
      width: 304,
      onEmit: (double v) => out.add(v),
    ));
    semanticsWidget().properties.onIncrease!();
    await tester.pump();
    expect(out, <double>[7]);
  });

  testWidgets('paints white track, brand active fill, contrast ticks and thumb',
      (WidgetTester tester) async {
    final GlobalKey key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: RepaintBoundary(
              key: key,
              child: SizedBox(
                width: 304,
                height: 32,
                child: LevelSlider(
                  value: 1,
                  max: 4,
                  tickCount: 5,
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.runAsync(() async {
      final RenderRepaintBoundary boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final ui.Image image = await boundary.toImage(pixelRatio: 1);
      final ByteData bytes =
          (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
      int argb(int x, int y) {
        final int o = (y * image.width + x) * 4;
        return (bytes.getUint8(o) << 24) |
            (bytes.getUint8(o + 1) << 16) |
            (bytes.getUint8(o + 2) << 8) |
            bytes.getUint8(o + 3);
      }

      // Tick centers at 8, 80, 152, 224, 296; thumb at tick 1 -> x=80.
      expect(argb(260, 16), AppColors.white.value); // inactive track
      expect(argb(296, 16), AppColors.brand.value); // dot after thumb: dark purple
      expect(argb(40, 16), AppColors.brand.value); // active track fill
      expect(argb(8, 16), AppColors.lavender100.value); // dot on active track: light
      expect(argb(80, 16), AppColors.brand.value); // thumb on top
      image.dispose();
    });
  });
}

Widget _host({
  required double initial,
  required double max,
  required int tickCount,
  required double width,
  required ValueChanged<double> onEmit,
}) {
  return MaterialApp(
    home: Scaffold(
      body: Center(
        child: _SliderHost(
          key: ValueKey<double>(initial),
          initial: initial,
          max: max,
          tickCount: tickCount,
          width: width,
          onEmit: onEmit,
        ),
      ),
    ),
  );
}

class _SliderHost extends StatefulWidget {
  const _SliderHost({
    super.key,
    required this.initial,
    required this.max,
    required this.tickCount,
    required this.width,
    required this.onEmit,
  });

  final double initial;
  final double max;
  final int tickCount;
  final double width;
  final ValueChanged<double> onEmit;

  @override
  State<_SliderHost> createState() => _SliderHostState();
}

class _SliderHostState extends State<_SliderHost> {
  late double value = widget.initial;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      child: LevelSlider(
        value: value,
        max: max,
        tickCount: widget.tickCount,
        onChanged: (double v) {
          widget.onEmit(v);
          setState(() => value = v);
        },
      ),
    );
  }
}
```

- [ ] **Step 2: Run to verify RED**

Run:
`/Users/inceptorytech/Developer/flutter-3.22.3/bin/flutter test --no-pub test/level_slider_test.dart`

Expected: FAIL — snapping test fails because current `_update` emits non-integer values (`flow` contains `0.97...` not `[1]`), and painter pixel test fails (`argb(40,16)` / `argb(8,16)` mismatch). Semantics test fails because `onIncrease` adds `max/10 = 0.4` not 1.

- [ ] **Step 3: Implement snapping and Figma painter in `lib/core/widgets/level_slider.dart`**

Update the class doc to:
```dart
/// Figma slider with a pill track, tick dots and a thumb that snaps to ticks.
///
/// Unlike Material [Slider] it has no value bubble; callers map the integer
/// tick value in `0..max` (with `max == tickCount - 1`) to a level label.
```

In `_LevelSliderState`? (It is stateless: `_LevelSlider` → `LevelSlider`.) Change `LevelSlider`:
- `_update`:
```dart
  void _update(double dx, double width) {
    final double usable = width - _thumbRadius * 2;
    if (usable <= 0 || max <= 0) return;
    final double fraction = ((dx - _thumbRadius) / usable).clamp(0.0, 1.0);
    final double next = (fraction * max).roundToDouble();
    if (next != value) onChanged(next);
  }
```
- In `build`, replace `step` with tick step and guard no-ops:
```dart
    final double step = tickCount > 1 ? max / (tickCount - 1) : max;
    final double increased = (value + step).clamp(0.0, max);
    final double decreased = (value - step).clamp(0.0, max);
```
and in `Semantics`:
```dart
      onIncrease: () {
        if (increased != value) onChanged(increased);
      },
      onDecrease: () {
        if (decreased != value) onChanged(decreased);
      },
```
- In `_LevelSliderPainter.paint`:
  - `track` RRect uses `Rect.fromLTRB(0, centerY - 4, size.width, centerY + 4)` with `Radius.circular(4)` (spans full widget width, matching Figma 304×8 track).
  - `left = thumbRadius` (8), `right = size.width - thumbRadius` (span = 288 at width 304); `thumbX = left + (right - left) * fraction` (unchanged formula, now over dot span).
  - Active fill rect: `Rect.fromLTRB(0, centerY - 4, thumbX, centerY + 4)` clipped to `track` with `AppColors.brand`.
  - Tick loop:
```dart
    for (int i = 0; i < ticks; i++) {
      final double tickFraction = i / (ticks - 1);
      final double x = left + (right - left) * tickFraction;
      canvas.drawCircle(
        Offset(x, centerY),
        2,
        Paint()
          ..color = tickFraction <= fraction + 1e-6
              ? AppColors.lavender100
              : AppColors.brand,
      );
    }
```
  - Thumb circle (radius `thumbRadius`, color `AppColors.brand`) unchanged and drawn last.

- [ ] **Step 4: Run to verify GREEN**

Run:
`/Users/inceptorytech/Developer/flutter-3.22.3/bin/flutter test --no-pub test/level_slider_test.dart`

Expected: `+3: All tests passed!`. No commit.

---

### Task 3: `LavenderButton` optional style overrides

**Files:**
- Modify: `lib/core/widgets/lavender_button.dart`
- Test: `test/lavender_button_test.dart` (create)

**Interfaces:**
- Consumes: `AppColors.lavender200`, `AppColors.brand`, `AppColors.black`, `AppColors.neutral950`.
- Produces: `LavenderButton({required String label, required VoidCallback? onPressed, double height = 48, double radius = 30, Color? color, FontWeight? fontWeight, Color? textColor, Key? key})` — new fields `final Color? color; final FontWeight? fontWeight; final Color? textColor;`. Defaults preserve current behavior.

- [ ] **Step 1: Write `test/lavender_button_test.dart` (RED)**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matri/core/theme/app_colors.dart';
import 'package:matri/core/widgets/lavender_button.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) {
    return tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(child: child))));
  }

  DecoratedBox box(WidgetTester tester) => tester.widget<DecoratedBox>(
        find.descendant(of: find.byType(LavenderButton), matching: find.byType(DecoratedBox)).first,
      );

  Text labelText(WidgetTester tester) => tester.widget<Text>(
        find.descendant(of: find.byType(LavenderButton), matching: find.byType(Text)),
      );

  testWidgets('defaults unchanged for existing callers', (WidgetTester tester) async {
    await pump(tester, LavenderButton(label: 'Go', onPressed: () {}));
    expect((box(tester).decoration as BoxDecoration).color,
        AppColors.lavender200.withAlpha(0xB8));
    expect(labelText(tester).style!.fontWeight, FontWeight.w600);
    expect(labelText(tester).style!.color, AppColors.neutral950);
  });

  testWidgets('honours optional color, fontWeight and textColor overrides',
      (WidgetTester tester) async {
    await pump(
      tester,
      LavenderButton(
        label: 'Continue',
        onPressed: () {},
        color: AppColors.brand,
        fontWeight: FontWeight.w500,
        textColor: AppColors.black,
      ),
    );
    expect((box(tester).decoration as BoxDecoration).color, AppColors.brand);
    expect(labelText(tester).style!.fontWeight, FontWeight.w500);
    expect(labelText(tester).style!.color, AppColors.black);
  });
}
```

- [ ] **Step 2: Run to verify RED**

Run:
`/Users/inceptorytech/Developer/flutter-3.22.3/bin/flutter test --no-pub test/lavender_button_test.dart`

Expected: FAIL to compile (`LavenderButton` named parameters `color`/`fontWeight`/`textColor` aren't defined).

- [ ] **Step 3: Add the three optional parameters in `lib/core/widgets/lavender_button.dart`**

Add to constructor: `this.color, this.fontWeight, this.textColor,` and fields:
```dart
  final Color? color;
  final FontWeight? fontWeight;
  final Color? textColor;
```
In `build`:
- `DecoratedBox` color: `color: _enabled ? (color ?? AppColors.lavender200.withAlpha(0xB8)) : null,`
- `Text` style `copyWith`:
```dart
                    fontWeight: fontWeight ?? FontWeight.w600,
                    color: _enabled
                        ? (textColor ?? AppColors.neutral950)
                        : AppColors.onDisabled,
```

- [ ] **Step 4: Run to verify GREEN**

Run:
`/Users/inceptorytech/Developer/flutter-3.22.3/bin/flutter test --no-pub test/lavender_button_test.dart`

Expected: `+2: All tests passed!`. No commit.

---

### Task 4: `PeriodPainScreen` exact Figma layout, SVGs, cards, pills and dynamic labels

**Files:**
- Create: `assets/images/figma_period_calendar.svg`, `assets/images/figma_period_arrow_down.svg`, `assets/images/figma_flow_level_icon.svg`, `assets/images/figma_pain_level_icon.svg`
- Modify: `lib/features/onboarding/presentation/screens/period_pain_screen.dart`
- Test: `test/period_pain_screen_test.dart`

**Interfaces:**
- Consumes:
  - `AppColors` tokens from Task 1; `l10n` getters from Task 1 (plus existing `periodPainTitle`, `periodDateLabel`, `crampsDateLabel`, `startDate`, `endDate`, `flowLevel`, `painIntensity`, `continueLabel`, `periodPainNote`, `backButtonLabel`).
  - `LevelSlider` from Task 2 (`value`, `max`, `tickCount`, `semanticLabel`, `onChanged` — value now integer tick index).
  - `LavenderButton` from Task 3 (`color: AppColors.continueButtonSurface`, `fontWeight: FontWeight.w500`, `textColor: AppColors.black`).
  - `OnboardingScaffold` existing params: `horizontalPadding: 19`, `footerHeight: 95`, `header`, `body`, `bottom`, `footer` (do not edit `onboarding_scaffold.dart`).
  - `SvgPicture.asset` from `package:flutter_svg/flutter_svg.dart`.
- Produces: widget keys used by tests: `'flow-level-card'`, `'pain-level-card'`, `'flow-level-pill'`, `'pain-level-pill'`. `PeriodPainScreen` public API unchanged (`const PeriodPainScreen({super.key})`).

- [ ] **Step 1: Update `test/period_pain_screen_test.dart` with Figma assertions (RED)**

Add imports: `import 'package:flutter_svg/flutter_svg.dart';` and `import 'package:matri/core/widgets/lavender_button.dart';`. Keep `pump(...)` helper, `l10n` local, and Task 1's `'Figma 468:4104 strings and color tokens'` test unchanged.

Add helper inside `main()`:
```dart
  Finder svgByAsset(String asset) => find.byWidgetPredicate(
        (Widget w) =>
            w is SvgPicture &&
            w.bytesLoader is SvgAssetLoader &&
            (w.bytesLoader as SvgAssetLoader).assetName == asset,
      );

  Text textOf(WidgetTester tester, String text) =>
      tester.widget<Text>(find.text(text));
```

Replace the `'matches Figma 468:4104 layout and labels'` test body (after `await pump(tester);`) with:

```dart
    expect(find.text('4/7'), findsOneWidget);
    expect(textOf(tester, l10n.periodPainTitle).style!.fontSize, 20);
    expect(textOf(tester, l10n.periodPainTitle).style!.fontWeight, FontWeight.w700);
    expect(textOf(tester, l10n.periodPainTitle).style!.height, 1.5);
    expect(textOf(tester, l10n.periodPainTitle).style!.color, AppColors.black);

    expect(find.text('Medium'), findsOneWidget);
    expect(find.text('Severe'), findsOneWidget);
    expect(find.text(l10n.startDate), findsNWidgets(2));
    expect(find.text(l10n.endDate), findsNWidgets(2));

    final Rect titleRect = tester.getRect(find.text(l10n.periodPainTitle));
    expect(titleRect.left, 34);
    expect(titleRect.top, 97);
    expect(titleRect.width, 335);
    expect(titleRect.height, 60);

    expect(tester.getRect(find.text(l10n.periodDateLabel)).left, 28);
    expect(tester.getRect(find.text(l10n.periodDateLabel)).top, 186);
    expect(tester.getRect(find.text(l10n.periodDateLabel)).height, 24);
    expect(tester.getRect(find.text(l10n.crampsDateLabel)).left, 24);
    expect(tester.getRect(find.text(l10n.crampsDateLabel)).top, 395);

    final List<Rect> dateCards = <Rect>[
      for (final int index in <int>[0, 1])
        tester.getRect(find.ancestor(
          of: find.text(l10n.startDate).at(index),
          matching: find.byType(InkWell),
        )),
    ];
    expect(dateCards, <Rect>[
      const Rect.fromLTRB(24, 217, 374, 271),
      const Rect.fromLTRB(24, 426, 374, 476),
    ]);

    for (int i = 0; i < 2; i++) {
      final Text start = tester.widget<Text>(find.text(l10n.startDate).at(i));
      expect(start.style!.fontSize, 15);
      expect(start.style!.fontWeight, FontWeight.w400);
      expect(start.style!.color, AppColors.dateValueHint);
      final Material mat = tester.widget<Material>(find.ancestor(
        of: find.text(l10n.startDate).at(i),
        matching: find.byType(Material),
      ).first);
      expect(mat.color, AppColors.dateCardSurface);
      final RoundedRectangleBorder shape = mat.shape! as RoundedRectangleBorder;
      final BorderRadiusGeometry br = shape.borderRadius;
      expect(br.resolve(TextDirection.ltr).topLeft,
          const Radius.elliptical(21.157266, 24.450363));
      expect(br.resolve(TextDirection.ltr).bottomLeft, Radius.zero);
    }

    expect(tester.getRect(find.byKey(const Key('flow-level-card'))),
        const Rect.fromLTRB(24, 281, 374, 375));
    expect(tester.getRect(find.byKey(const Key('pain-level-card'))),
        const Rect.fromLTRB(25, 489, 375, 583));
    expect(textOf(tester, l10n.flowLevel).style!.color, AppColors.flowLevelLabel);
    expect(textOf(tester, l10n.painIntensity).style!.color, AppColors.placeholder);

    expect(tester.getRect(find.byKey(const Key('flow-level-pill'))),
        const Rect.fromLTRB(290, 290, 364, 309));
    expect(tester.getRect(find.byKey(const Key('pain-level-pill'))),
        const Rect.fromLTRB(291, 501, 365, 520));
    for (final String label in <String>['Medium', 'Severe']) {
      final TextStyle style = textOf(tester, label).style!;
      expect(style.fontSize, 12);
      expect(style.fontWeight, FontWeight.w400);
      expect(style.fontStyle, FontStyle.italic);
      expect(style.color, AppColors.black);
    }

    final Rect flowBadge = tester.getRect(find.ancestor(
      of: svgByAsset('assets/images/figma_flow_level_icon.svg'),
      matching: find.byType(Container),
    ).first);
    expect(flowBadge, const Rect.fromLTRB(188, 315, 210, 334));
    final Rect painBadge = tester.getRect(find.ancestor(
      of: svgByAsset('assets/images/figma_pain_level_icon.svg'),
      matching: find.byType(Container),
    ).first);
    expect(painBadge, const Rect.fromLTRB(187, 518, 213, 539));
    expect(svgByAsset('assets/images/figma_period_calendar.svg'), findsNWidgets(2));
    expect(svgByAsset('assets/images/figma_period_arrow_down.svg'), findsNWidgets(2));

    final List<Rect> sliders = <Rect>[
      tester.getRect(find.byType(LevelSlider).first),
      tester.getRect(find.byType(LevelSlider).last),
    ];
    expect(sliders, <Rect>[
      const Rect.fromLTRB(45, 332, 349, 364),
      const Rect.fromLTRB(43, 541, 347, 573),
    ]);

    final LavenderButton button =
        tester.widget<LavenderButton>(find.byType(LavenderButton));
    expect(tester.getRect(find.byType(LavenderButton)),
        const Rect.fromLTRB(33, 693, 360, 741));
    expect(button.color, AppColors.continueButtonSurface);
    expect(button.fontWeight, FontWeight.w500);

    final Text note = textOf(tester, l10n.periodPainNote);
    expect(note.style!.fontWeight, FontWeight.w500);
    expect(note.style!.fontSize, 14);
    expect(note.style!.color, AppColors.black);
    expect(tester.getSize(find.text(l10n.periodPainNote)),
        const Size(272, 42));
```

Keep `'both date areas are tappable buttons'` unchanged. Replace `'level sliders drag continuously without snapping'` with these three tests:

```dart
  testWidgets('flow slider snaps to 5 ticks and updates its label',
      (WidgetTester tester) async {
    await pump(tester);
    final Finder flowSlider = find.byType(LevelSlider).first;
    expect(tester.widget<LevelSlider>(flowSlider).value, 2);

    final List<String> labels = <String>[
      l10n.flowVeryLight,
      l10n.flowLight,
      l10n.flowMedium,
      l10n.flowHeavy,
      l10n.flowVeryHeavy,
    ];
    final Rect r = tester.getRect(flowSlider);
    for (int i = 0; i < 5; i++) {
      await tester.tapAt(Offset(r.left + 8 + i * 72, r.center.dy));
      await tester.pump();
      expect(tester.widget<LevelSlider>(flowSlider).value, i.toDouble());
      expect(find.text(labels[i]), findsOneWidget);
      expect(tester.takeException(), isNull);
      final Rect pill = tester.getRect(find.byKey(const Key('flow-level-pill')));
      final Rect textRect = tester.getRect(find.text(labels[i]));
      expect(pill.width, greaterThanOrEqualTo(74));
      expect(pill.right, 364);
      expect(textRect.left, greaterThanOrEqualTo(pill.left));
      expect(textRect.right, lessThanOrEqualTo(pill.right));
      expect(pill.top, greaterThanOrEqualTo(tester.getRect(find.text(l10n.flowLevel)).bottom));
    }
  });

  testWidgets('pain slider snaps to 10 ticks with paired labels and growing pill',
      (WidgetTester tester) async {
    await pump(tester);
    final Finder painSlider = find.byType(LevelSlider).last;
    expect(tester.widget<LevelSlider>(painSlider).value, 6);

    final List<String> labels = <String>[
      l10n.painVeryMild,
      l10n.painMild,
      l10n.painModerate,
      l10n.painSevere,
      l10n.painVerySevere,
    ];
    final Rect r = tester.getRect(painSlider);
    for (int i = 0; i < 10; i++) {
      await tester.tapAt(Offset(r.left + 8 + i * 32, r.center.dy));
      await tester.pump();
      expect(tester.widget<LevelSlider>(painSlider).value, i.toDouble());
      expect(find.text(labels[i ~/ 2]), findsOneWidget);
      expect(tester.takeException(), isNull);
      final Rect pill = tester.getRect(find.byKey(const Key('pain-level-pill')));
      final Rect textRect = tester.getRect(find.text(labels[i ~/ 2]));
      expect(pill.width, greaterThanOrEqualTo(74));
      expect(pill.right, 365);
      expect(textRect.left, greaterThanOrEqualTo(pill.left));
      expect(textRect.right, lessThanOrEqualTo(pill.right));
      expect(pill.left,
          greaterThanOrEqualTo(tester.getRect(find.text(l10n.painIntensity)).right));
    }
  });

  testWidgets('fits 320x640 at 1.3x text with pinned reachable Continue',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pump(tester);

    expect(tester.takeException(), isNull);
    final Rect btn = tester.getRect(find.byType(LavenderButton));
    expect(btn.left, greaterThanOrEqualTo(0));
    expect(btn.right, lessThanOrEqualTo(320));
    expect(btn.bottom, lessThanOrEqualTo(640));

    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -300));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(tester.getRect(find.byType(LavenderButton)), btn);
  });
```

Note on flow pill `top >= flowLevel.bottom`: flow title is `Positioned(left: 14, top: 10)` height 24 → bottom = cardTop + 34 = 315; pill `top` = cardTop + 9 = 290 → `pill.top (290) >= flowLevel.bottom (315)` would FAIL! **Drop that `pill.top >= ...` line** — pill and `Flow level` sit side-by-side in Figma (`Flow level` x=38..116, pill x=290..364), so assert **horizontal** separation instead:
`expect(pill.left, greaterThanOrEqualTo(tester.getRect(find.text(l10n.flowLevel)).right));`

- [ ] **Step 2: Run to verify RED**

Run:
`/Users/inceptorytech/Developer/flutter-3.22.3/bin/flutter test --no-pub test/period_pain_screen_test.dart`

Expected: FAIL — layout test fails on label/pill/title geometry; `'flow slider snaps...'` fails on initial value (`_flow` is currently `1`, expected `2`); `'pain slider...'` fails on initial value (`_pain` is `2`, expected `6`); `'fits 320x640...'` fails with overflow exceptions.

- [ ] **Step 3: Write the 4 Figma SVG assets**

Create each file with **exact** content (single SVG, no XML header needed — matches repo's existing `.svg` files):

`assets/images/figma_period_calendar.svg`:
```xml
<svg width="21" height="24" viewBox="0 0 21 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M9.205 22.75H11.3056C15.285 22.75 17.28 22.75 18.515 21.4421C19.75 20.123 19.75 18.0213 19.75 13.8069V11.5935C19.75 7.37906 19.75 5.26626 18.515 3.95833C17.28 2.65041 15.285 2.65041 11.3056 2.65041H9.19445C5.215 2.65041 3.22 2.65041 1.985 3.95833C0.75 5.26626 0.75 7.37906 0.75 11.5935V13.8069C0.75 18.0213 0.75 20.123 1.985 21.4421C3.22 22.7612 5.215 22.75 9.19445 22.75M5.70056 0.75V4.55081M14.8628 0.75V4.55081M19.2961 8.50813H1.62611" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" stroke="#6A4F92"/>
</svg>
```

`assets/images/figma_period_arrow_down.svg`:
```xml
<svg width="25" height="26" viewBox="0 0 25 26" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.29175 10.8334L12.5001 16.25L17.7084 10.8334H7.29175Z" fill="black"/>
</svg>
```

`assets/images/figma_flow_level_icon.svg`:
```xml
<svg width="17" height="16" viewBox="0 0 17 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M13.5417 9.1875C13.5417 11.1205 10.8902 14 8.33333 14C5.77646 14 3.125 11.1205 3.125 9.1875C3.125 7.2545 5.77646 7 8.33333 7C10.8902 7 13.5417 7.2545 13.5417 9.1875Z" fill="#FF6C7B"/>
<path d="M13.5417 9C13.5417 4.5 8.33333 1 8.33333 1C8.33333 1 3.125 4.5 3.125 9C3.125 10.3261 3.67373 11.5979 4.65049 12.5355C5.62724 13.4732 6.952 14 8.33333 14C9.71467 14 11.0394 13.4732 12.0162 12.5355C12.9929 11.5979 13.5417 10.3261 13.5417 9Z" stroke-width="0.5" stroke-linecap="round" stroke-linejoin="round" stroke="#464646"/>
<path d="M8.86206 11.9511C9.49911 11.8471 10.0868 11.5558 10.544 11.1174C11.0012 10.6791 11.3054 10.1152 11.4145 9.50378" stroke-width="0.5" stroke-linecap="round" stroke-linejoin="round" stroke="#464646"/>
</svg>
```

`assets/images/figma_pain_level_icon.svg`:
```xml
<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M5.29126 8.62303L6.95751 7.37334L5.29126 6.12366M11.9563 8.62303L10.29 7.37334L11.9563 6.12366M11.9563 12.1638L10.8457 11.3307L9.73432 12.1638L8.62376 11.3307L7.5132 12.1638L6.40182 11.3307L5.29126 12.1638" stroke-linecap="round" stroke-linejoin="round" stroke="#6A4F92"/>
<path d="M16.1212 8.62312C16.1212 9.60779 15.9273 10.5828 15.5505 11.4925C15.1737 12.4022 14.6214 13.2288 13.9251 13.9251C13.2288 14.6214 12.4022 15.1737 11.4925 15.5505C10.5828 15.9273 9.60779 16.1212 8.62312 16.1212C7.63846 16.1212 6.66343 15.9273 5.75372 15.5505C4.844 15.1737 4.01742 14.6214 3.32115 13.9251C2.62488 13.2288 2.07258 12.4022 1.69576 11.4925C1.31894 10.5828 1.125 9.60779 1.125 8.62312C1.125 6.6345 1.91498 4.72732 3.32115 3.32115C4.72732 1.91498 6.6345 1.125 8.62312 1.125C10.6118 1.125 12.5189 1.91498 13.9251 3.32115C15.3313 4.72732 16.1212 6.6345 16.1212 8.62312Z" stroke-linecap="round" stroke-linejoin="round" stroke="#6A4F92"/>
</svg>
```

Note: flow drop test finder wraps icon SVG's nearest `Container` ancestor — so `_LevelCard`'s badge widget must be a `Container` directly wrapping `Center`/`SvgPicture` (or `Container(... child: SvgPicture.asset(...))` directly with no intermediate `Container` between badge `Container` and SVG: `Container(width: badgeWidth, height: badgeHeight, alignment: Alignment.center, decoration: ..., child: SvgPicture.asset(iconAsset, width: iconWidth, height: iconHeight, excludeFromSemantics: true))`). Use that exact single `Container` with `alignment: Alignment.center` so `find.ancestor(..., matching: find.byType(Container)).first` returns the badge box itself.

- [ ] **Step 4: Rewrite `period_pain_screen.dart` to Figma geometry**

Imports: keep existing ones, add `import 'package:flutter_svg/flutter_svg.dart';`, drop unused `app_typography` import only if unused (keep `AppTypography` — we use it for base `copyWith` styles).

State fields:
```dart
  double _flow = 2;
  double _pain = 6;
```

`build` structure (`OnboardingPopScope` → `OnboardingScaffold`):
- `horizontalPadding: 19`, `footerHeight: 95`.
- `header`: unchanged `OnboardingProgressBar` block.
- Styles inside `build`:
  - `titleStyle`: `AppTypography.heading24.copyWith(fontFamily: AppTypography.poppins, fontSize: 20, height: 1.5, fontWeight: FontWeight.w700, color: AppColors.black)`
  - `labelStyle`: `AppTypography.fieldLabel16.copyWith(fontFamily: AppTypography.poppins, fontSize: 16, height: 1.5, fontWeight: FontWeight.w500, color: AppColors.black)`
- `body`: `Padding(padding: const EdgeInsets.only(left: 5), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [...]))` — content origin `(24, 72)`:
  1. `const SizedBox(height: 25)`
  2. `Padding(padding: const EdgeInsets.only(left: 10), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 335), child: Text(l10n.periodPainTitle, maxLines: 2, style: titleStyle)))`
  3. `const SizedBox(height: 29)`
  4. `Padding(padding: const EdgeInsets.only(left: 4), child: Text(l10n.periodDateLabel, style: labelStyle))`
  5. `const SizedBox(height: 7)`
  6. `_DateRangeCard(height: 54, semanticsLabel: l10n.periodDateLabel)` (no fixed width wrapper needed — its root uses `width: double.infinity` inside tight `Column`? `Column` gives loose width, so give `_DateRangeCard` root `SizedBox(width: double.infinity, height: height, ...)` which resolves to `350` at `Column`'s `0..350` max constraint).
  7. `const SizedBox(height: 10)`
  8. Flow `_LevelCard(cardKey: const Key('flow-level-card'), pillKey: const Key('flow-level-pill'), title: l10n.flowLevel, titleColor: AppColors.flowLevelLabel, valueLabel: flowLabels[_flow.round().clamp(0, 4)], value: _flow, max: 4, tickCount: 5, cardColor: AppColors.flowCardSurface, borderColor: AppColors.lavender200, iconAsset: 'assets/images/figma_flow_level_icon.svg', iconWidth: 17, iconHeight: 16, badgeWidth: 22, badgeHeight: 19, badgeTop: 34, titleLeft: 14, titleTop: 10, pillTop: 9, sliderLeft: 21, sliderTop: 51, onChanged: (double v) => setState(() => _flow = v))` where `flowLabels` is a local list built in `build` before `return`:
     `final List<String> flowLabels = <String>[l10n.flowVeryLight, l10n.flowLight, l10n.flowMedium, l10n.flowHeavy, l10n.flowVeryHeavy];`
     and `painLabels` = `[l10n.painVeryMild, l10n.painMild, l10n.painModerate, l10n.painSevere, l10n.painVerySevere]`.
  9. `const SizedBox(height: 20)`
  10. `Text(l10n.crampsDateLabel, style: labelStyle)`
  11. `const SizedBox(height: 7)`
  12. `_DateRangeCard(height: 50, semanticsLabel: l10n.crampsDateLabel)`
  13. `const SizedBox(height: 13)`
  14. `Padding(padding: const EdgeInsets.only(left: 1), child: _LevelCard(cardKey: const Key('pain-level-card'), pillKey: const Key('pain-level-pill'), title: l10n.painIntensity, titleColor: AppColors.placeholder, valueLabel: painLabels[_pain.round().clamp(0, 9) ~/ 2], value: _pain, max: 9, tickCount: 10, cardColor: AppColors.levelCardSurface, borderColor: AppColors.levelCardBorder, iconAsset: 'assets/images/figma_pain_level_icon.svg', iconWidth: 18, iconHeight: 18, badgeWidth: 26, badgeHeight: 21, badgeTop: 29, titleLeft: 9, titleTop: 4, pillTop: 12, sliderLeft: 18, sliderTop: 52, onChanged: (double v) => setState(() => _pain = v)))`
- `bottom`:
  ```dart
  bottom: Center(
    child: SizedBox(
      width: 327,
      child: LavenderButton(
        label: l10n.continueLabel,
        color: AppColors.continueButtonSurface,
        fontWeight: FontWeight.w500,
        textColor: AppColors.black,
        onPressed: () => context.push(AppRoutes.questionOne),
      ),
    ),
  ),
  ```
- `footer`:
  ```dart
  footer: SizedBox(
    width: 272,
    child: Text(
      l10n.periodPainNote,
      textAlign: TextAlign.center,
      style: AppTypography.subtitle14.copyWith(
        fontFamily: AppTypography.poppins,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 21 / 14,
        color: AppColors.black,
      ),
    ),
  ),
  ```

`_DateRangeCard`:
- Root:
  ```dart
  Semantics(
    button: true,
    excludeSemantics: true,
    label: semanticsLabel,
    child: SizedBox(
      width: double.infinity,
      height: height,
      child: Material(
        color: AppColors.dateCardSurface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: const BorderSide(color: AppColors.lavender200),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {},
          borderRadius: radius,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double sx = constraints.maxWidth / 350;
              ...
            },
          ),
        ),
      ),
    ),
  )
  ```
  where `static const BorderRadius radius = BorderRadius.vertical(top: Radius.elliptical(21.157266, 24.450363));` — note `const BorderRadius.vertical(top: Radius.elliptical(21.157266, 24.450363))` is a valid const expression. Pass `customBorder`? `InkWell(borderRadius: radius)` is enough.
- `Stack(fit: StackFit.expand, children: [...])` inside `LayoutBuilder`:
  - `Positioned(left: 18 * sx, top: 0, bottom: 0, child: Center(child: SvgPicture.asset('assets/images/figma_period_calendar.svg', width: 21, height: 24, excludeFromSemantics: true)))`
  - Start `Positioned(left: 61 * sx, top: 0, bottom: 0, width: 85 * sx, child: Align(alignment: Alignment.centerLeft, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(l10n.startDate, maxLines: 1, style: style))))`
  - `Positioned(left: 150 * sx, top: 0, bottom: 0, child: Center(child: Container(width: 28 * sx, height: 1, color: AppColors.black)))`
  - End `Positioned(left: 200 * sx, top: 0, bottom: 0, width: 85 * sx, child: Align(alignment: Alignment.centerLeft, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(l10n.endDate, maxLines: 1, style: style))))`
  - Arrow `Positioned(left: 308 * sx, top: 0, bottom: 0, child: Center(child: SvgPicture.asset('assets/images/figma_period_arrow_down.svg', width: 25, height: 26, excludeFromSemantics: true)))`
  - `style`: `AppTypography.subtitle14.copyWith(fontFamily: AppTypography.poppins, fontSize: 15, fontWeight: FontWeight.w400, height: 1.5, color: AppColors.dateValueHint)`.

  Important for `Material` finder in test: `find.ancestor(of: find.text(l10n.startDate), matching: find.byType(Material)).first` — `Material` from `Scaffold` is above card `Material`; `.first` in `find.ancestor` is the **closest** ancestor (innermost = card `Material`) ✓ (`find.ancestor` returns innermost-first order).

`_LevelCard` fields:
`cardKey`, `pillKey` (`Key?`), `title` (`String`), `titleColor` (`Color`), `valueLabel` (`String`), `value` (`double`), `max` (`double`), `tickCount` (`int`), `cardColor` (`Color`), `borderColor` (`Color`), `iconAsset` (`String`), `iconWidth`, `iconHeight`, `badgeWidth`, `badgeHeight`, `badgeTop`, `titleLeft`, `titleTop`, `pillTop`, `sliderLeft`, `sliderTop` (`double`), `onChanged` (`ValueChanged<double>`).

`_LevelCard.build`:
```dart
    return SizedBox(
      key: cardKey,
      width: double.infinity,
      height: 94,
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
          border: Border.all(color: borderColor),
        ),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double sx = constraints.maxWidth / 350;
            return Stack(
              children: [
                Positioned(
                  left: titleLeft * sx,
                  top: titleTop,
                  child: Text(
                    title,
                    style: AppTypography.fieldLabel16.copyWith(
                      fontFamily: AppTypography.poppins,
                      fontSize: 16,
                      height: 1.5,
                      fontWeight: FontWeight.w500,
                      color: titleColor,
                    ),
                  ),
                ),
                Positioned(
                  right: 10 * sx,
                  top: pillTop,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 74),
                    child: Container(
                      key: pillKey,
                      height: 19,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: AppColors.lavender200, width: 0.5),
                      ),
                      child: Text(
                        valueLabel,
                        textAlign: TextAlign.center,
                        style: AppTypography.subtitle14.copyWith(
                          fontFamily: AppTypography.poppins,
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          fontStyle: FontStyle.italic,
                          height: 18 / 12,
                          color: AppColors.black,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: badgeTop,
                  child: Center(
                    child: Container(
                      width: badgeWidth,
                      height: badgeHeight,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: AppColors.lavender200, width: 0.5),
                      ),
                      child: SvgPicture.asset(
                        iconAsset,
                        width: iconWidth,
                        height: iconHeight,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: sliderLeft * sx,
                  top: sliderTop,
                  width: 304 * sx,
                  child: LevelSlider(
                    value: value,
                    max: max,
                    tickCount: tickCount,
                    semanticLabel: title,
                    onChanged: onChanged,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
```
Note: `key: cardKey` on `SizedBox` (outside `Container`) means `tester.getRect(find.byKey(Key('flow-level-card')))` is 350×94 ✓, and `key: pillKey` on inner pill `Container` gives exact pill rect (note `Container` with `padding` + `alignment` + `height: 19` + `ConstrainedBox(minWidth: 74)` builds an outer `ConstrainedBox` → `Padding`? Flutter `Container` widget order is: `Container` render tree wraps padding inside decoration (`DecoratedBox` → `Padding` → `Align`/`Center` → `Text`), and `key` is attached to the outermost widget `Container.build` returns — `tester.getRect` on a widget key uses its `RenderObject` (for `Container`, `findRenderObject()` finds the first render object descendant, which is the outer `ConstrainedBox`/`DecoratedBox` representing the **full 74×19 pill box including border and padding**) ✓. Let's double-check: `tester.getRect` calls `tester.getRect(finder)` → `_getElementPoint` uses `renderObject` of `element` — `Element.renderObject` walks down first render-object descendant. For `Container`, `build` returns `ConstrainedBox` (when constraints) or `DecoratedBox` — both are RenderObjects wrapping the full pill box (constraints/padding apply outward on size for `DecoratedBox`+`Padding`? Careful: in `Container`, `Padding` is **inside** `DecoratedBox` (`DecoratedBox(decoration: ..., child: Padding(padding: ..., child: ...))`), so `DecoratedBox` render size IS the full pill size including padding and border ✓!). Good.

- [ ] **Step 5: Run to verify GREEN (and inspect any exact-pixel mismatch)**

Run:
`/Users/inceptorytech/Developer/flutter-3.22.3/bin/flutter test --no-pub test/period_pain_screen_test.dart`

Expected: all tests pass (`+7: All tests passed!`: Task 1 strings test + layout + tappable buttons + 3 slider/responsive tests = 6 tests total — confirm exact count from output). If a geometry rect is off by a constant offset, trace `OnboardingScaffold` padding/height math rather than loosening assertions to non-Figma values.

Also run `analyze` on touched files:
`/Users/inceptorytech/Developer/flutter-3.22.3/bin/flutter analyze --no-pub lib/features/onboarding/presentation/screens/period_pain_screen.dart lib/core/widgets/level_slider.dart lib/core/widgets/lavender_button.dart lib/core/theme/app_colors.dart test/period_pain_screen_test.dart test/level_slider_test.dart test/lavender_button_test.dart`
Expected: `No issues found!` (or only pre-existing info-level lints, reported verbatim).

No commit.

---

### Task 5: Full-suite regression check against baseline

**Files:**
- None modified (verification only; fix only regressions caused by my tasks, never pre-existing baseline failures).

**Interfaces:**
- Consumes: `/private/var/folders/pb/7nc602dd6d725hvpt2__2wwh0000gn/T/opencode/baseline_failures.txt` (14 pre-existing failures, one of which is `test/period_pain_screen_test.dart: matches Figma 468:4104 layout and labels`).

- [ ] **Step 1: Run the full test suite with Flutter 3.22.3**

Run:
`/Users/inceptorytech/Developer/flutter-3.22.3/bin/flutter test --no-pub > /private/var/folders/pb/7nc602dd6d725hvpt2__2wwh0000gn/T/opencode/final_test.log 2>&1; tail -5 /private/var/folders/pb/7nc602dd6d725hvpt2__2wwh0000gn/T/opencode/final_test.log`

- [ ] **Step 2: Verify zero new failures and period-pain suite green**

Extract failing test names and diff against baseline (excluding `period_pain_screen_test.dart` which must now pass). Use a python one-liner reading ANSI-stripped lines matching `\[E\]` (cleaner than `grep -oE` on progress lines):
```bash
python3 - <<'EOF'
import re
log = open('/private/var/folders/pb/7nc602dd6d725hvpt2__2wwh0000gn/T/opencode/final_test.log', errors='replace').read()
log = re.sub(r'\x1b\[[0-9;]*m', '', log)
fails = sorted(set(m.group(1).strip() for m in re.finditer(r'(test/[^\n\[]+?)\s*\[E\]', log)))
# Normalize away progress counters like '00:04 +6 -2: /abs/path/test/'
norm = []
for f in fails:
    f = re.sub(r'^\d\d:\d\d \+\d+( -\d+)?: \S*/(test/)', r'\2', f)
    norm.append(f)
base = open('/private/var/folders/pb/7nc602dd6d725hvpt2__2wwh0000gn/T/opencode/baseline_failures.txt').read().splitlines()
b = set(re.sub(r'^\S*/(test/)', r'\1', re.sub(r'.*?(\d\d:\d\d \+\d+( -\d+)?): \S*/test/', '', x)) for x in base if x.strip())
# Compare on (file, test-name-suffix) basis
def key(s):
    s = s.split(': ')[-1] if s.startswith('test/') and s.count(': ') > 1 else s
    if '/' in s and s.startswith('test/') is False:
        s = 'test/' + s.split('/test/')[-1]
    return s
# Simplest robust comparison: normalize each line to '<file>: <test name>'
def parse(s):
    m = re.search(r'(test/[^:\s]+): (.*)', s)
    return f'{m.group(1)}: {m.group(2).strip()}' if m else s
cur = {parse(x) for x in norm}
bs = {parse(x) for x in base}
allowed = bs - {'test/period_pain_screen_test.dart: matches Figma 468:4104 layout and labels'}
print('current failures:', len(cur))
print('unexpected new failures:', sorted(cur - allowed))
print('unexpectedly fixed outside scope (info only):', sorted(allowed - cur))
assert not (cur - allowed), 'NEW FAILURES INTRODUCED'
assert not any('period_pain_screen_test' in x for x in cur), 'PERIOD PAIN TEST STILL FAILING'
EOF
```

Expected: `unexpected new failures: []` and no assertion errors; `period_pain_screen_test.dart` has zero failures; total failures = 13 pre-existing ones in `about_you_fields_test.dart`, `onboarding_layout_test.dart`, `otp_screen_test.dart`.

Also confirm `git status --short` touches only expected files and none of user's unrelated files gained new edits (`app_typography.dart`, `onboarding_scaffold.dart`, `pubspec.yaml` unchanged from session start).
