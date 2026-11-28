---
name: new-feature
description: Use when adding a new feature area to Matri (a screen or a domain capability). Creates the feature-first Clean Architecture folder with domain, data and presentation layers, Riverpod providers and a go_router route. Not for edits inside an existing feature.
---

# New feature

Read `AGENTS.md` first. Features live in `lib/features/<feature>/` and **never import
each other**.

## Steps

1. **Name and scope it.** Pick a snake_case feature name (`cycle`, `for_you`, `device`).
   List the entities, the one repository interface, and the screens it owns. If it needs
   another feature's data, that dependency belongs in `core/`, not an import.

2. **Create the folders:**
   ```
   lib/features/<feature>/
     domain/entities/<entity>.dart
     domain/repositories/<feature>_repository.dart
     domain/usecases/<action>.dart        # only if reused or worth isolating
     data/dto/<entity>_dto.dart
     data/<feature>_tables.dart           # Drift table(s), if local
     data/<feature>_dao.dart              # if local
     data/<feature>_remote_data_source.dart
     data/<feature>_repository_impl.dart
     data/mappers/<entity>_mapper.dart
     presentation/screens/<name>_screen.dart
     presentation/widgets/                # screen-local widgets only
     presentation/providers/              # @riverpod controllers/providers
   ```

3. **Domain first (pure Dart).** Immutable freezed entity, repository interface returning
   `Result<T>`, `AppException` for failures. No Flutter, Drift or dio imports.

4. **Data layer.** Add the Drift table with `id` (client UUID), `serverId`, `updatedAt`,
   `deletedAt` and sync state for syncable data. DTO for the wire shape, explicit mappers
   in both directions. Repository impl writes locally and enqueues the outbox entry in the
   same transaction (see `sync-outbox-entity`). Never leak DTOs or rows upward.

5. **Providers.** `@riverpod` repository provider (overridden at bootstrap or wired to the
   DB/API), then a controller/provider that exposes `AsyncValue<Entity>` from the DB
   stream. No service locator, no globals. `riverpod_generator` is not declared yet (the
   auth scaffold uses hand-written providers), and neither is Drift; adding a feature that
   needs one means adding that §18 package in the same change. Keep new packages on
   versions that support Dart 3.1 (see "Current state" in `AGENTS.md`).

6. **Presentation.** One public screen widget per file, `const` constructor, all strings
   via `context.l10n` (see `add-localized-string`), all colors/spacing from
   `Theme.of(context)` or tokens. No network or Drift call in `build()`.

7. **Route.** Register it in `lib/app/router/app_router.dart` with a named constant; add
   any redirect/guard there, not in the screen.

8. **Generate and verify:**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   flutter analyze
   ```

## Done when

- `flutter analyze` is clean.
- The feature folder has all three layers; no import crosses into another feature.
- The screen renders from local state and matches the Figma frame (theme tokens only).
- `docs/SESSION_LOG.md` has an entry listing the new files.
