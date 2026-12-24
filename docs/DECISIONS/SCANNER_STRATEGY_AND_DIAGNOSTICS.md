# Scanner Strategy, Developer Validation and Diagnostics

**Status:** Approved; initial implementation and Windows runtime validation completed 14.12.2026.  
**Scope:** Full, Light and Incremental scan strategies; Automatic policy; developer validation; playback-aware resource scheduling; diagnostic logging.

**Implementation status (14.12.2026):** Full, Light and Incremental are implemented and manually selectable in developer/test UI. Automatic policy selects Full for missing/invalid Full baseline, failed previous Full, invalidated change history, or due 30-day reconciliation; otherwise it selects Incremental. Light is intentionally excluded from automatic selection. The shared FIFO scheduler limits heavy file processing to one operation across Sources and defers new work while Playback is loading/buffering. Focused tests and Windows runtime results are recorded in `docs/VALIDATION_HISTORY.md` and `docs/TESTING.md`.

### Unique Track ID diagnostics

The ScanRun summary reports the number of distinct logical Track IDs successfully
associated with Source files during that run. It is calculated from persisted
Source associations whose `last_scan_id` equals the ScanRun ID, joined to
`audio_files`, using SQL `COUNT(DISTINCT track_id)`. Multiple physical files
mapped to one Track count once; files without a resolved Track ID and failed
registrations do not count. This is separate from discovered-file and
successful file-registration counters and does not claim that the identity
resolver can automatically recognize duplicate recordings.

## 1. Product decision

Full, Light and Incremental are application capabilities, not permanent user-facing choices.

During development and verification, all three modes remain manually selectable in the current developer/test UI. This is intentional: the developer must be able to invoke each strategy independently, reproduce its behaviour, validate edge cases and compare resource usage.

Do not remove, delete or rewrite a scan strategy merely because its manual UI control is later hidden. The implementations remain part of the application.

## 1.1 Agreed operational contract for the three strategies

The strategy names have the following concrete behaviour. These are product requirements, not assumptions inferred from the names.

| Strategy | New path | Known path with unchanged signature | Known path with changed signature | Known path with incomplete/unknown signature | Missing paths |
|---|---|---|---|---|---|
| **Light** | Process and register | Skip file processing | Skip file processing; Light does not refresh known-file metadata | Skip file processing | Never reconcile or mark `not_seen` |
| **Incremental** | Process and register | Skip only when a successful processing checkpoint exists and both signature fields match | Reprocess and register updated observations | Process conservatively; do not skip on incomplete evidence or when no successful checkpoint exists | Never reconcile or mark `not_seen` |
| **Full** | Process | Process | Process | Process | Reconcile only after complete, successful enumeration coverage |

Additional requirements:

- "Known" means that the current Source is already associated with the discovered normalized resource URI in persisted state. A path/name match alone is insufficient.
- Light is an **add-new-files pass**. It discovers new paths but intentionally does not refresh/reprocess already-known paths, even when size or modification time differs. Users/developer tooling must be able to request Incremental or Full when known-file changes need to be picked up.
- Incremental compares the available cheap signature (size and modified time) only when the Source association has a non-null `last_scan_id`, proving that some prior processing completed successfully. A null `last_scan_id` means the previous processing/registration did not establish a successful checkpoint; process the file again even if saved size and modification time happen to match.
- If either required signature value is unavailable on either side, the comparison is inconclusive and the file must be processed rather than skipped. A matching signature without a successful checkpoint is never sufficient evidence to skip.
- Size + modification time is a performance heuristic, not content identity proof. Same-size replacement with a preserved timestamp can remain undetected by Incremental; periodic Full scans remain necessary.
- The initial implementation of Light and Incremental still enumerates the selected Source and obtains discovery metadata. Their immediate optimization is to avoid unnecessary file opening, parsing and registration, not to promise zero-cost or journal-based discovery.
- Light and Incremental never infer absence from an enumeration and never update Full reconciliation state. Only Full with complete coverage may reconcile missing Source associations.
- The durable `last_scan_id` checkpoint is for safely resuming the **same ScanRun**. It must not be used as evidence that a file can be skipped in a new run. New-run Light/Incremental decisions must use the persisted Source/location association and signature rules above.
- Preserve the developer/test controls for all three strategies until the strategy acceptance criteria in Section 5 are satisfied. Do not remove the strategies or their tests when ordinary UI selection is eventually simplified.

## 2. Staged delivery

### Stage A — complete and verify each strategy

- Keep Full, Light and Incremental available through the developer/test interface.
- Define the exact contract and expected side effects of each strategy.
- Complete each implementation and its automated tests.
- Exercise success, partial coverage, access loss, processing errors, cancellation, pause/resume and recovery cases as applicable.
- Record enough diagnostics to explain what the Scanner did and why.
- Do not consider a strategy complete merely because its button starts a ScanRun.

### Stage B — implement and verify automatic policy

#### Stage B.1 — research-backed automatic strategy rules

The automatic policy follows the established media-library pattern of change-triggered scans plus periodic reconciliation, rather than inventing a fourth scanning algorithm:

- A normal library scan checks for new/changed content and performs expensive metadata work only when needed. Plex documents filesystem-triggered automatic scans and periodic scans as complementary mechanisms; it also distinguishes a normal scan from a forced metadata refresh. AIMP's inspected Android implementation similarly combines scan-on-launch, a filesystem traversal/processing queue, and debounced MediaStore change notifications.
- Filesystem notifications are hints that work may be needed, not a durable source of truth. Windows documents that `ReadDirectoryChangesW` can discard the notification buffer on overflow and explicitly requires the caller to enumerate the directory/tree to recover the changes. A persistent volume change journal is a separate, more advanced mechanism.
- Where Android uses MediaStore-backed collections, its generation values can identify added/modified items more reliably than timestamps; a MediaStore version change invalidates the generation baseline and requires a full synchronization. This does not apply to arbitrary SAF document providers or every LMP Source. (Android Developers: [MediaStore generation and version](https://developer.android.com/reference/android/provider/MediaStore#getGeneration(android.content.Context,java.lang.String)); [checking for MediaStore updates](https://developer.android.com/training/data-storage/shared/media#check-for-updates-to-the-media-store).)
- Plex documents the same complementary pattern of filesystem-triggered automatic scans plus periodic scans, and distinguishes normal discovery from forced metadata refresh: [Scanning vs Refreshing a Library](https://support.plex.tv/articles/200289306-scanning-vs-refreshing-a-library/).
- Windows explicitly documents that a `ReadDirectoryChangesW` buffer overflow discards all accumulated notifications and requires directory/tree enumeration to recover the changes: [ReadDirectoryChangesW](https://learn.microsoft.com/en-us/windows/win32/api/winbase/nf-winbase-readdirectorychangesw).

**Automatic selection contract (initial policy):**

| Condition | Automatic strategy | Stable reason |
|---|---|---|
| Source has no persisted completed Full baseline (`lastFullScanAt == null`) | Full | `FULL_BASELINE_MISSING` |
| The persisted Full timestamp is in the future relative to the injected clock | Full | `FULL_BASELINE_CLOCK_INVALID` |
| The latest Full attempt failed after the previous completed Full baseline | Full | `FULL_PREVIOUS_ATTEMPT_FAILED` |
| The completed Full baseline is at least the configured reconciliation interval old | Full | `FULL_RECONCILIATION_DUE` |
| The in-memory filesystem watcher history is unknown or invalid (including every process restart, any observed change, watcher loss, or Source access loss) | Full | `CHANGE_HISTORY_INVALID` |
| A watcher has remained alive and quiet since a successful complete Full baseline | Incremental | `INCREMENTAL_DEFAULT` |

The initial reconciliation interval is **30 days**, exposed as a policy configuration value rather than embedded in scanner orchestration. This is an LMP safety-net default, not a claimed industry-wide standard; it must be revisited using measured Full-scan duration, library size and missed-change reports. The interval is measured from the last Full run that completed complete enumeration and reconciliation. Per-file processing errors do not invalidate that coverage timestamp: Incremental will retry files whose successful processing checkpoint was not written.

**Light is intentionally not selected by the automatic policy.** Under the already-approved contract, Light skips every known path even when its size or modification time changed. That is useful as an explicit add-new-files-only operation, but it is not a safe default for automatic library maintenance because it can leave changed known files stale. Keep Light fully implemented and manually selectable in developer/test tooling.

**Recovery and safety rules:**

- A failed or incomplete Full run does not advance `lastFullScanAt`; the next automatic decision selects Full again. The policy also checks the latest persisted Full ScanRun and explicitly retries when that attempt failed after the last completed Full baseline.
- A completed Full run with per-file errors does advance `lastFullScanAt` after complete coverage/reconciliation. The next Incremental run retries files without successful processing checkpoints; it must not force another expensive Full solely because those individual files failed.
- Failed Incremental processing is retried by the existing per-file checkpoint rules. It does not by itself require a Full reconciliation.
- Paused runs are never automatically resumed. Resume remains an explicit lifecycle action; strategy selection must not bypass that rule.
- Incomplete enumeration, access loss, cancellation or pause never authorizes Full reconciliation.
- When no reliable watcher is available (or the app was not running while files changed), a normal Incremental scan on the next scheduled/startup/user-triggered scan still checks the Source. Periodic Full is the safety net for changes that size + modification time cannot detect.
- A strategy decision does not itself start a scan or create a background schedule. Triggering scans (startup, watcher debounce, periodic wake-up, user action) belongs to orchestration/scheduling and is a separate deliverable.


Strategy selection and resource scheduling remain separate: the Policy decides what work is required; a scheduler decides when and how intensively to run it, with bounded concurrency and playback priority.

### Initial resource-scheduling implementation

The first scheduling increment is implemented in `ScanWorkScheduler`:

- One application-wide work lease serializes expensive per-file processing across concurrently running Sources. A second Source cannot start another processor operation until the current lease is released.
- The Windows App Core supplies Playback Core state. New processing waits while playback is `loading` or `buffering`; it may continue while playback is stably `playing`, but remains globally serialized.
- An in-flight processor operation is allowed to reach its normal safe boundary. Pause/cancel interrupts a ScanRun waiting for a work lease or for playback to stabilize, and the lease is released on every path.
- The scheduler is injected through App Core and remains independent of Playback Core and platform APIs inside Scanner. Tests can supply a scheduler or use the default serialized implementation.
- This is a conservative first resource policy, not a claim that playback impact has been measured or eliminated. It does not yet adapt processing intensity to CPU, memory, battery, device class, audio underruns or measured playback latency. Runtime profiling during active playback is required before tuning the policy.

The scheduler has six focused tests covering cross-Source serialization, playback-critical deferral, stop interruption, diagnostics and idempotent lease release. The user also completed a Windows Full scan while music was playing; playback remained smooth without noticeable interruptions. The runtime log confirmed sequential lease acquisition with maxConcurrentFileProcessing=1. The log did not capture a distinct loading/buffering deferral event, so that exact runtime condition remains verified by automated tests rather than by this manual run.


### Stage C — simplify ordinary user experience

Only after all three strategies are verified and automatic selection is implemented and validated:

- Replace the ordinary user's mode selector with one **Scan** action.
- The application chooses the strategy internally.
- Keep the Full, Light and Incremental implementations in the codebase.
- Disable manual strategy selection for the ordinary release configuration; do not delete the implementations or their tests.
- Preserve a developer-only way to re-enable manual strategy selection through an explicit build/runtime configuration or code-controlled developer setting. It must not require recreating the tooling or rewriting the strategies.

The transition is therefore a change in who selects the strategy, not removal of the strategies themselves.

## 3. Diagnostics and logging

Scanner diagnostics are required during development so that each strategy can be verified and performance/resource decisions can be evidence-based.

Diagnostics should record, using stable event names/reason codes where practical:

- ScanRun and Source correlation identifiers, requested/selected strategy and policy decision reason.
- Start, pause, resume, cancellation, terminal status and duration.
- Enumeration coverage and terminal outcome.
- Discovered, accepted, skipped, new, changed, unsupported and failed file counts.
- Why a file was processed or skipped (for example, extension filter or valid resume checkpoint).
- Processing/registration outcomes and stable issue/failure codes.
- Whether Full reconciliation was eligible and whether it ran; never report reconciliation as successful when coverage is incomplete.
- Resource scheduling decisions and measured duration/concurrency where available.

Keep logs useful and bounded. Avoid logging secrets, raw platform exceptions, unnecessary absolute paths, or unbounded high-frequency noise. Prefer Source-relative paths only where they are genuinely useful and safe.

Use the existing Scanner diagnostic logging facility and its established log destination rather than creating a parallel logging subsystem. The current Windows implementation writes scan diagnostics under the user's Desktop in `LocalMusicPlayer/ScanLogs`. Current records include requested/selected strategy and reason, per-file decisions and outcomes, progress/summary, Full reconciliation, unique Track ID count and resource lease events. More advanced telemetry (for example CPU/memory, playback latency and adaptive load measurements) remains future work.

Logging must be configurable. Development/test builds may enable detailed diagnostics. Ordinary Release builds should be able to disable detailed logging or retain only a minimal level, so diagnostic I/O does not create unnecessary overhead. Disabling logs must not disable scanning, alter scan correctness, or remove error handling.

## 4. Invariants

- Full, Light and Incremental remain distinct backend capabilities.
- UI visibility is not the source of truth for whether a strategy exists.
- Automatic selection must not bypass the safety rules for enumeration coverage, Source access, checkpoints, or Full reconciliation.
- Incomplete/failed enumeration, lost access, pause or cancellation must never cause unseen-file reconciliation.
- Per-file processing errors and enumeration coverage remain distinct concepts.
- Strategy selection and resource scheduling remain separate decisions.
- Diagnostic logging is observational only; logging failure must not corrupt or falsely fail a scan.
- Developer controls are opt-in and must not accidentally leak into the ordinary release experience.

## 5. Acceptance criteria before hiding manual controls

Manual mode selection may be hidden from the ordinary user only when all of the following are true:

1. Full, Light and Incremental each have an agreed behavioural contract.
2. Each strategy passes focused unit/orchestration tests and relevant Database integration tests.
3. Runtime tests confirm the expected behaviour on supported platforms.
4. Diagnostics make the selected strategy, key decisions, coverage and final outcome inspectable.
5. Scanner Policy has deterministic, tested strategy-selection rules and selects the correct strategy for representative Source states.
6. Automatic policy and resource scheduling have been tested independently.
7. Developer-only manual controls can be re-enabled without source-code reconstruction or recreating test tooling.

Until then, retain all three manual controls in the development interface.
