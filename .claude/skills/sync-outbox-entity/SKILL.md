---
name: sync-outbox-entity
description: Use when making a Matri entity syncable through the offline-first outbox. Adds the sync columns, writes the row and outbox entry in one transaction, and registers an idempotent sync handler with conflict and failure handling.
---

# Sync an entity through the outbox

The DB is the source of truth; the outbox is the only way data leaves the device. Read
the offline-first rules in `AGENTS.md` before starting.

## Model

- Syncable row: `id` (client UUIDv4, primary key), `serverId` (nullable, set after the
  first push), `updatedAt` (UTC), `deletedAt` (soft delete), `syncState`
  (`pending | syncing | synced | failed`), `version` (bumped per local write).
- Outbox row: `id`, `entityType`, `entityId`, `operation` (`upsert | delete`),
  `payloadJson`, `version`, `attempts`, `nextAttemptAt`, `lastError`, `createdAt`.
- Idempotency key: `entityType:entityId:version`. The server must treat a repeated key
  as a no-op.

## Steps

1. **Add the sync columns** to the Drift table (see `drift-migration` for the schema bump)
   and create/confirm `lib/core/db/tables/outbox_table.dart`. Index
   `(entityType, entityId)` and `nextAttemptAt`.

2. **Write through the outbox.** In the repository impl, do row + outbox in one
   transaction:
   ```dart
   await db.transaction(() async {
     await db.into(db.<entityTable>).insertOnConflictUpdate(row);
     await db.into(db.outboxTable).insert(OutboxCompanion.insert(
       entityType: '<feature>.<entity>',
       entityId: row.id,
       operation: Operation.upsert,
       payloadJson: jsonEncode(mapper.toDto(row).toJson()),
       version: row.version,
       createdAt: DateTime.now().toUtc(),
     ));
   });
   ```
   Soft-delete enqueues `operation: delete`, never a real `DELETE`.

3. **Register the handler** in `lib/core/sync/sync_processor.dart`:
   ```dart
   handlers['<feature>.<entity>'] = (entry) => <feature>Api.upsert(
     idempotencyKey: '${entry.entityType}:${entry.entityId}:${entry.version}',
     body: entry.payloadJson,
   );
   ```
   The handler returns the server id/updatedAt; the processor writes them back to the row.
   Handlers must be idempotent and must not touch the DB directly.

4. **Drain rules.** Process oldest first, one entity at a time per feature, exponential
   backoff **with jitter**; retry counts, intervals and backoff caps are **TBD** in the
   proposal — do not invent them. Mark `failed` after the agreed max attempts (TBD) and
   stop on auth errors until re-auth. Never delete a local row because a push failed.

5. **Conflicts.** Send `updatedAt` and `version`; server wins only if its `updatedAt` is
   newer, otherwise the local edit is resent. On an explicit conflict response, keep
   both and surface it — do not silently drop the local edit.

6. **Trigger** the processor on: app open, connectivity regained, successful sign-in, and
   opportunistically via WorkManager (Android, ~15 min minimum, not guaranteed) /
   background refresh (iOS, OS-controlled). Foreground sync always runs on open. Never
   from `build()`.

7. **Verify:**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   flutter analyze
   ```

## Done when

- Every local write to the entity is transactional with an outbox entry.
- The handler is registered and idempotent with a stable idempotency key.
- Conflict and failure paths keep the local row and outbox entry; no data is lost on failed sync.
- `docs/SESSION_LOG.md` lists the new syncable entity.
