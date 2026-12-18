# Scanner Automatic Launch Coordinator

**Status:** Implemented on the working branch; focused and full automated tests pass, static analysis reports info-only findings, and Windows Debug build succeeds. Windows runtime validation remains pending.

## Responsibility boundary

`ScanLaunchCoordinator` belongs to App Core orchestration. It decides when a Source should be submitted to Scanner; it does not enumerate files, reconcile library records, or choose Full/Incremental strategy. The existing `ScanStrategyPolicy` continues to choose the strategy for `ScanRequest.automatic`.

## Launch triggers

- After startup recovery has completed, inspect active Sources and request an automatic scan for each enabled Source whose access status is `available`.
- After a Source is added, enabled, or its access is restored, request the same eligibility check.
- Disabled, unavailable, and permission-denied Sources are not launched.
- Removing or disabling a Source cancels its currently active session.
- A paused ScanRun is durable user state and is not replaced by a fresh automatic run. The user can resume it from Sources.

## Duplicate and conflict handling

Operations are serialized per Source. Repeated startup/Source events therefore converge on one active session. The Scanner's existing Source session registry remains the final concurrency guard.

A user-requested scan takes priority over an automatic session: the coordinator requests cancellation, waits for the session result (the Scanner's safe persistence boundary), and only then submits the manual request. A second manual run for an already active Source is rejected. Resumed sessions are launched through the coordinator's per-Source serialization, so they cannot race automatic or manual launches. Shutdown first cancels owned sessions, then waits for in-flight per-Source launch operations before Scanner/database disposal.

## Lifecycle

Startup ordering is:

1. Recover interrupted ScanRuns in `AppDependencies`.
2. Mark Scanner dependencies ready.
3. Ask the coordinator to inspect eligible Sources.
4. Expose the initialized app shell.

Disposal marks the coordinator closed, cancels sessions it owns, waits for their terminal results, then the managed Scanner is disposed and the database is closed.

## Validation scope

Unit tests cover startup eligibility, repeated events, paused-run preservation, manual-over-automatic priority, Source disable, per-Source startup failure isolation, serialized resume, rejection of conflicting resume, and shutdown while a manual takeover is waiting. The suite currently contains ten test cases. Local validation on commit `f36668b2e6a4b617a035f9e42d2cf694623050ee` is confirmed: the ten-case coordinator suite passed (10/10), the full Flutter suite passed (916/916), `flutter analyze` reported 52 info-level issues with no warnings or errors, and `flutter build windows --debug` succeeded. Windows runtime observations remain pending and must be recorded after the app is exercised.
