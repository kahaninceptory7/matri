---
name: leak-and-anr-check
description: Use when reviewing a Matri change for memory leaks, undisposed resources, provider lifetime mistakes, leaked build contexts, and Android/iOS main-thread work that can cause ANRs. Gives the grep patterns, the dispose audit, and the DevTools memory and ANR triage steps.
---

# Leak and ANR check

Read `AGENTS.md` and `docs/ENGINEERING_STANDARDS.md` (sections A and B3) first. A leak in a
health app is a correctness bug: a disposed screen that keeps a subscription alive keeps writing.

## Part 1 — Leaks

Run these from the repo root. Only `lib/app`, `lib/core/{errors,result,theme}` and
`lib/features/{auth,onboarding,welcome}` exist today (see "Current state" in `AGENTS.md`);
globs for folders that do not exist yet print "No such file or directory". Skip them, and do
not read that as a clean result.

### 1. Inventory every disposable

```bash
grep -rnE "AnimationController\(|TextEditingController\(|ScrollController\(|PageController\(|TabController\(|FocusNode\(|TransformationController\(|SearchController\(" lib/
grep -rnE "Timer\(|Timer\.periodic\(" lib/
grep -rnE "StreamSubscription|StreamController|Sink<|\.listen\(" lib/
grep -rnE "addListener\(|ValueNotifier\(|ChangeNotifier\(" lib/
grep -rnE "ImageStream|ImageStreamListener|ui\.Image" lib/
```

For **each** hit, answer in the review:

- Who creates it? (the widget/State or a provider)
- Where is it released? (`dispose()`, `ref.onDispose`, explicit `cancel()`/`close()`)
- Is the creator also the disposer? A widget that receives a controller must not dispose it.
- Is it created in `build()`? That is a bug — move to `initState()` or a provider.

Check the dispose blocks themselves:

```bash
grep -rnE -A 12 "void dispose\(\)" lib/
```

- Every disposable created in `initState` appears, in reverse creation order, before
  `super.dispose()`.
- No `await` inside `dispose()`.
- `cancel()`/`close()` called even on the failure path (try/finally if cleanup can throw).

### 2. Async gaps and context capture

```bash
grep -rnE -A 6 "await " lib/features lib/core
grep -rnE "late .*BuildContext|BuildContext\?? .*(controller|notifier|repository|service)" lib/
grep -rnE "class .*Notifier|class .*Controller" lib/
```

- After an `await`, `mounted`/`context.mounted` is checked before `context`, `setState`, a
  controller or a `Navigator` call. `use_build_context_synchronously` catches most, not all.
- No `BuildContext` or `Ref` stored in a repository, notifier, isolate message, timer callback
  or any object that can outlive the widget.
- No closure scheduled with `Timer`/`Future.delayed`/`scheduleMicrotask` that captures `State`
  or `setState` without a `mounted` guard.

### 3. Riverpod lifetimes

```bash
grep -rnE "@Riverpod\(keepAlive: true\)|ref\.keepAlive\(\)|Provider<" lib/
grep -rnE "autoDispose|@riverpod" lib/
grep -rnE "ref\.onDispose" lib/
grep -rnE "ref\.watch\(" lib/features
```

- Default is `@riverpod`/`autoDispose`. Each `keepAlive` is app-lifetime infrastructure
  (database, dio, secure storage, repositories, sync engine) **with a one-line comment** saying
  why it survives and who tears it down.
- Anything holding a subscription, timer, stream controller, platform listener or BLE connection
  registers `ref.onDispose`.
- Streams exposed to the UI come through `AsyncValue`, not a raw `Stream` the widget subscribes
  to itself.
- `ref.watch` is narrowed with `.select(...)` where only one field is used; no `ref.watch`
  inside list-item builders or loops.
- No provider caches unbounded data; caches have a lifetime and eviction rule.

### 4. Global state and images

```bash
grep -rnE '^\s*static' lib/       # review hits: static const/final are fine, mutable is not
grep -rnE "Image\.(asset|network|file|memory)" lib/
grep -rnE "cacheWidth|cacheHeight|ResizeImage" lib/
```

- No `static` mutable fields, top-level mutable variables or singletons outside the provider
  graph.
- Every `Image` decodes at display size; no `ImageProvider`/decoded buffer held in a field that
  outlives the screen; the image cache is bounded in bootstrap.

### 5. Lists

```bash
grep -rnE "ListView\(|GridView\(|Column\(" lib/features
grep -rnE "children:\s*.*\.map\(" lib/features
grep -rnE "itemExtent|prototypeItem|itemExtentBuilder" lib/features
```

`ListView.builder`/slivers for data-driven lists, with `itemExtent`/`prototypeItem` where the
layout allows; no eager `.map().toList()` into a `Column`; no large sort in `build()`.

### 6. Manual leak check with DevTools (profile mode, real device)

```bash
flutter run --profile --flavor dev -t lib/main_dev.dart -d <device-id>
```

1. DevTools → **Memory**. Snapshot after the app settles.
2. Repeat the feature flow 20× (open screen, interact, navigate back).
3. Force GC, snapshot again: retained instances of the screen `State`, controllers, notifiers and
   route classes must return to baseline.
4. Watch the timeline during the loop; a monotonic rise with no plateau is a leak even without a
   single large jump.
5. Check `imageCache.currentSizeBytes` and `currentSize` after the flow.
6. Record the device, build mode, flow, before/after counts and any anomaly in
   `docs/SESSION_LOG.md`.

## Part 2 — ANR risks

An ANR is a Play vitals failure: zero is the target.

### 1. Dart main isolate

```bash
grep -rnE "jsonDecode|jsonEncode|\.sort\(|\.reduce\(|\.fold\(" lib/
grep -rnE "File\(|readAsString|writeAsBytes|Directory\(" lib/
grep -rnE "Isolate\.run|compute\(" lib/
```

- Large JSON, crypto, predictions, aggregation, sorting and file IO go through `Isolate.run`/a
  worker isolate; entries are top-level/static functions and send only plain data.
- Drift/SQLCipher opens and migrates in the background (`NativeDatabase.createInBackground`).
- No synchronous plugin call on the first frame; startup work is deferred after
  `addPostFrameCallback`.

### 2. Kotlin / platform channels

```bash
grep -rnE "setMethodCallHandler|runBlocking|Thread\.sleep|GlobalScope|Dispatchers\.Main|\.await\(\)" android/app/src
grep -rnE "override fun onCreate" android/app/src/main
grep -rnE "WorkManager|CoroutineWorker|override suspend fun doWork" android/app/src
grep -rnE "BroadcastReceiver|onReceive\(" android/app/src
grep -rnE "SharedPreferences|Keystore|openOrCreateDatabase|FileInputStream|HttpURLConnection" android/app/src
```

- Channel handlers that touch disk, network, Keystore, health data or the DB launch on
  `Dispatchers.IO`/`Default` and reply asynchronously — never `runBlocking` on the main thread,
  never `.await()` on `Dispatchers.Main`.
- `Application.onCreate` stays minimal: no DB open, no health/BLE init, no SDK that reads disk.
- `CoroutineWorker` runs its work off the main thread, checks `isStopped`/cancellation between
  steps, and is safe to cancel and re-run (sync is idempotent).
- Receivers do nothing heavy in `onReceive`; hand off to a worker.
- No synchronous `SharedPreferences` reads or Keystore work in a frame callback.

### 3. iOS

```bash
grep -rnE "DispatchQueue\.main|sync" ios/Runner
```

IO on `DispatchQueue.global(qos: .userInitiated)`, hop to main only to deliver results; never
`.sync` onto the main queue from a background thread.

### 4. Verify

- `flutter run --profile` and repeat each flow 10×; the UI must stay responsive (no skipped
  input, no frozen frame).
- `adb logcat | grep -nE "ANR in|Slow dispatch|Slow operation|Input dispatching timed out"` while
  running the flow; zero ANR lines.
- Check Play vitals / `adb shell dumpsys activity anr` after a device run if available.
- Record what was checked, the device, and the result — including the greps that came back
  clean — in `docs/SESSION_LOG.md`.

## Report

Use a short table:

| Check | Result | Evidence |
| --- | --- | --- |
| Disposables | ok / issue | n created, n released |
| Subscriptions/sinks | ok / issue | grep output |
| Provider lifetimes | ok / issue | keepAlive list + justifications |
| Context capture | ok / issue | affected files |
| Lists/images | ok / issue | builder + cacheWidth audit |
| Dart main isolate | ok / issue | heavy work moved to isolates |
| Android/iOS main thread | ok / issue | handlers/providers checked |
| ANR evidence | ok / issue | logcat, vitals |

A failure here blocks the merge under checklist item E in `docs/ENGINEERING_STANDARDS.md`.
