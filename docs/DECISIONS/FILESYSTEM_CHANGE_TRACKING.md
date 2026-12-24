# Filesystem change tracking — Issue #9

## Scope and safety contract

Windows-first, app-lifetime observation. Storage owns platform APIs; Media Library consumes platform-independent change notifications and history validity. No OS background service or Android SAF watcher is implied.

A filesystem watcher is not a durable journal. Events can be lost while the app is closed, during startup, on overflow, on access loss, or when the watcher stops. A newly started watcher cannot prove that the interval before subscription was observed. Therefore an existing persisted Full baseline alone is not proof of valid incremental history.

## Implemented contract

- Storage exposes an optional `StorageChangeMonitorProvider`; platforms without it remain conservative and always report invalid history.
- Windows uses `Directory.watch(recursive: true)` for folders and watches the parent directory for a selected single file. Create, modify, delete and move observations are normalized into platform-independent events.
- The current policy is deliberately invalidation-only: every observed event invalidates the Source history. Events are not used to selectively skip or directly mutate Media Library records; duplicate notifications are harmless.
- History is in-memory and starts invalid after every app restart. A Source watcher is started before Automatic Strategy selection. Missing watcher capability, access failure, watcher error, unexpected stream completion, or changed Source resource keeps history invalid.
- Automatic Strategy receives `changeHistoryInvalidated`; invalid or unknown continuity selects Full.
- A successful Full scan can establish a new in-memory baseline only if the same watcher remained alive and its event generation did not change from the beginning of that scan through successful reconciliation. A change during Full, failed/partial/cancelled Full, or lost watcher cannot be cleared by that scan.
- A lost watcher is recreated on the next scan attempt, but remains invalid until a later uninterrupted successful Full. No persistent watcher journal or Android SAF watcher is claimed.

## Validation

Test normal events, rename, duplicate events, overflow, reconnect, restart, source disable/dispose and changes during Full. Test that incomplete or cancelled Full cannot restore validity. Verify Windows runtime behavior separately. Existing periodic Full remains a safety net, not proof of complete change history.
