---
name: drift-migration
description: Use when changing the Matri Drift/SQLCipher schema. Bumps the schema version, adds a versioned migration step, and checks an in-place upgrade from an old build keeps data.
---

# Drift migration

The local DB is the source of truth for health data. A migration that loses a row is a
release blocker. Read `AGENTS.md` and the migration rules below before editing tables.

## Rules

- **Never edit a released migration step.** Ship a new `schemaVersion` and a new step.
- **No destructive changes** to user data: use `ALTER TABLE ADD COLUMN` with a default,
  or create-new-table → copy → drop-old. Do not drop or rename columns in place.
- Every migration keeps the encrypted database encrypted; never open it plaintext.
- Migrations run on a background isolate where possible and must be idempotent-safe.

## Steps

1. **Capture the current schema before changing code** (this is the version users are on):
   ```bash
   dart run drift_dev schema dump lib/core/db/app_db.dart driftschemas/
   ```
   Commit the generated `driftschemas/drift_schema_v<N>.json`.

2. **Edit the tables** in `lib/core/db/tables/` and bump the version in
   `lib/core/db/app_db.dart`:
   ```dart
   @override
   int get schemaVersion => <N+1>;
   ```

3. **Add the step** in `MigrationStrategy.onUpgrade` (or the generated step file):
   ```dart
   if (from < <N+1>) {
     // additive or copy-based migration only
     await m.addColumn(myTable, myTable.newColumn);
   }
   ```
   Handle every version in `[1, N+1)`, not just the previous one.

4. **Regenerate and verify:**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   flutter analyze
   ```
   On a device, install an old build first and upgrade it in place — confirm the existing rows
   survive and the new column/table works. A fresh install proves nothing about migration.

## Done when

- `schemaVersion` is bumped and a step exists for every older version.
- `driftschemas/` has the new snapshot.
- No existing data is dropped or renamed in place.
- An in-place upgrade from an old build on a real device kept the data (record device and
  versions).
- `docs/SESSION_LOG.md` records the new version and any irreversible change.
