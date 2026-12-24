# Filesystem change tracking — Issue #9

## Scope and safety contract

Windows-first, app-lifetime observation. Storage owns platform APIs; Media Library consumes platform-independent change notifications and history validity. No OS background service or Android SAF watcher is implied.

A filesystem watcher is not a durable journal. Events can be lost while the app is closed, during startup, on overflow, on access loss, or when the watcher stops. A newly started watcher cannot prove that the interval before subscription was observed. Therefore an existing persisted Full baseline alone is not proof of valid incremental history.

## Implementation plan

1. Introduce a platform-independent observation contract: normalized resource changes plus explicit loss-of-history notifications. Keep paths and platform exceptions inside Storage.
2. Implement Windows observation using the platform filesystem watcher. Handle create, modify, delete and rename; coalesce duplicates. Treat overflow, stream errors and unexpected termination as loss of history.
3. Track validity per Source. Start invalid on process restart or reconnect. Invalidate immediately on loss; do not silently restore validity merely because a watcher reconnects.
4. Connect validity to automatic strategy selection (changeHistoryInvalidated). Unknown or invalid history requires Full. Only establish a new baseline after complete successful physical enumeration with uninterrupted observation across the relevant boundary. A change or loss during reconciliation must not be erased by a stale completion.
5. Define and test the synchronization boundary between baseline completion and observed changes. Until that boundary is implemented, do not claim history is trustworthy or use watcher events to skip necessary checks.

## Validation

Test normal events, rename, duplicate events, overflow, reconnect, restart, source disable/dispose and changes during Full. Test that incomplete or cancelled Full cannot restore validity. Verify Windows runtime behavior separately. Existing periodic Full remains a safety net, not proof of complete change history.
