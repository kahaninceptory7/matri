---
name: performance-review
description: Use when reviewing a changed Matri feature against the performance, startup, rendering and app-size bar in docs/ENGINEERING_STANDARDS.md sections B and C. Greps for main-isolate work and expensive widgets, profiles in profile mode on a real device, and compares a release size analysis with the recorded baseline.
---

# Performance review

Read `AGENTS.md` and `docs/ENGINEERING_STANDARDS.md` (sections B and C) first. A review without
numbers from a **profile build on a real device** is not a review — say so instead of approving.

## Inputs

- The changed feature or diff to review (feature name, screens, providers, tables touched).
- The reference device from `docs/SESSION_LOG.md`. If there is no recorded baseline yet, record
  one during this review and mark the budgets "PROPOSED" in the entry.
- The current size baseline (date, commit, download size) from `docs/SESSION_LOG.md`.

## 1. Static sweep — what to grep for

Run from the repo root and read every hit in the diff's blast radius, not just the count.
`lib/app`, `lib/core/{errors,result,theme}` and `lib/features/{auth,onboarding,welcome}`
exist (see "Current state" in `AGENTS.md`); everything else — `lib/core/db`, `lib/core/sync`, cycle,
history, insights, For You, the BLE features — does not, so those globs print "No such file or
directory". Skip them, and do not treat that message as a clean result.

**Main-isolate work**

```bash
grep -rnE "jsonDecode|jsonEncode" lib/
grep -rnE "Isolate\.run|compute\(" lib/
grep -rnE "\.sort\(|\.reduce\(|\.fold\(" lib/
grep -rnE "File\(|readAsString|readAsBytes|writeAsString|writeAsBytes" lib/
grep -rnE "encrypt|decrypt|deriveKey|sha256|Random\.secure" lib/
```

Expected: JSON of large payloads, crypto, prediction math, sorting/aggregation and file IO sit
behind `Isolate.run`/a worker isolate. Anything on the UI isolate is a finding.

**Database and startup**

```bash
grep -rnE "NativeDatabase|DriftIsolate|open\(|migrat" lib/core/db
grep -rnE "runApp\(|ensureInitialized|\.get\(|await " lib/main*.dart lib/app
grep -rnE "\.get\(|\.watch\(|select\(|query" lib/features/*/presentation
```

- DB open/migration/key derivation must be off the first-frame path (`createInBackground`).
- No query in `build()` or a widget constructor; presentation must consume providers, not DAOs.
- No network on the startup path to Home/History.

**Rendering**

```bash
grep -rnE "Opacity\(|ClipRRect\(|BackdropFilter\(|ShaderMask\(|saveLayer" lib/
grep -rnE "Image\.(asset|network|file|memory)" lib/
grep -rnE "ListView\(|GridView\(|Column\(" lib/features
grep -rnE "children:\s*.*\.map\(" lib/features
grep -rnE "setState\(" lib/
grep -rnE "Timer\.periodic" lib/
grep -rnE "RepaintBoundary" lib/
```

- `Opacity`/`ClipRRect`/`saveLayer` inside lists, scrollables or animations → replace with
  `AnimatedOpacity`, `FadeTransition`, precomputed colours, or a clip outside the animated path.
- `Image.*` without `cacheWidth`/`cacheHeight` → decodes at full asset size.
- `ListView(...)`/`Column(children: items.map(...))` for data-driven content → builder/slivers.
- `RepaintBoundary` only where a profile shows a repaint win; otherwise it is memory cost.
- `Timer.periodic` driving `setState` → `AnimationController`/implicit animation instead.

**Android main thread**

```bash
grep -rnE "runBlocking|Thread\.sleep|GlobalScope|Dispatchers\.Main" android/app/src
grep -rnE "setMethodCallHandler" android/app/src
grep -rnE "override fun onCreate|doWork\(|Worker" android/app/src/main
grep -rnE "SharedPreferences|Keystore|openOrCreateDatabase" android/app/src/main
```

Every channel handler doing IO must launch on `Dispatchers.IO`/`Default` and reply
asynchronously; `Application.onCreate` initialises nothing that touches disk or the DB;
`CoroutineWorker` work runs off the main thread and checks cancellation.

**Provider lifetimes** — see the `leak-and-anr-check` skill; do not duplicate the sweep here.

## 2. Profile on a real device (profile mode only)

```bash
flutter devices
flutter run --profile --flavor dev -t lib/main_dev.dart -d <device-id>
```

1. Open DevTools from the run output (or `flutter pub global run devtools`), **Performance** tab.
2. Keep "Track widget builds" off for the first recording; enable it only to locate a rebuild.
3. Script one flow at a time and record: cold start → Home interactive, Home idle, History
   scroll, log entry submit, insights scroll, For You scroll.
4. In the frame chart read **UI** and **Raster** separately. At 60 Hz the budget is 16.7 ms; note
   the device's refresh rate (90/120 Hz devices have smaller budgets, so the 16 ms/32 ms
   thresholds in the standards are 60 Hz assumptions — state the assumption).
5. For jank, click the slow frame and expand the trace; name the phase (build, layout, paint,
   raster) and the widget/plugin responsible.
6. Cold start: force-stop and measure from `adb`, repeated 5×, not from a hot restart:

   ```bash
   adb shell am force-stop <package>          # read applicationId from android/app/build.gradle
   adb shell am start -W -n <package>/.MainActivity
   ```

   Drop the first run, report the median/p95 of the rest.
7. Memory: **Memory** tab — snapshot, run the flow 20×, force GC, snapshot again. A rising
   retained count is a leak; check `imageCache.currentSizeBytes` in the same session.
8. Record device model, API level, refresh rate, build mode, commit and every number in
   `docs/SESSION_LOG.md`. Compare with the budgets; PROPOSED budgets are a comparison, not an
   enforced limit, until a baseline is confirmed.

**Never** draw conclusions from debug mode or an emulator. If the only available device is an
emulator, mark the numbers "indicative, not a gate" and say why.

## 3. Release size

```bash
flutter build appbundle --release --flavor release -t lib/main_release.dart \
  --obfuscate --split-debug-info=build/symbols --analyze-size
```

1. Read the printed breakdown (Dart snapshot, native libs, assets, fonts); save the JSON output
   under `build/size/` (gitignored) if the SDK writes one — record its path.
2. Compare with the baseline in `docs/SESSION_LOG.md`: download size, then the top three
   contributors. Diff the two tables, not just the total.
3. Attribute every increase to a dependency, asset, font or code change in the diff. If the
   change did not touch deps/assets, a jump is a finding.
4. There is no confirmed size budget yet (PROPOSED: set after the first baseline). Until then,
   any noticeable growth needs a written justification in the PR and the session log.
5. Confirm `build/symbols` is gitignored and the symbols were uploaded to Crashlytics (or the
   CI artifact store) — obfuscation without the symbol file makes crashes unreadable.

## 4. Verdict

Finish with a short table in the session log:

| Area | Result | Evidence |
| --- | --- | --- |
| Main-isolate work | ok / issue | grep hits + where the work moved |
| Startup / first frame | ok / issue | cold-start numbers, device |
| Jank | ok / issue | frame counts by budget, trace reference |
| Memory | ok / issue | peak MB, leak trend |
| Size | ok / issue | baseline → new, delta explained |

An issue is not "note it for later": fix it, or escalate the budget change explicitly with the
measurement attached. Do not approve on debug-mode numbers.
