# Media Library Scanner — Orchestration Design

**Project:** Local Music Player (LMP)  
**Status:** Scanner orchestration v1, Full/Light/Incremental strategies, Automatic policy, diagnostics and initial playback-aware resource scheduling implemented and validated on Windows. Remaining work is listed in the current project state.  
**Date:** 14.12.2026  
**Branch:** `main` (implementation checkpoint `0a6d75d`)  
**Scope:** Scanner v1 orchestration over the existing Storage and Local Database contracts

## 1. Purpose

This document defines the first implementation boundary for Media Library Scanner. It deliberately does not introduce a second file-system layer, a second database layer, or Track identity rules.

Scanner coordinates the existing capabilities:

- Storage selects, checks, enumerates and opens physical resources.
- Media Library inspects discovered audio files and decides the Audio File identity supplied to persistence.
- Local Database validates persisted state and atomically registers one processed file.
- ScanRepository owns ScanRun lifecycle, counters, durable scan state and atomic successful Full Scan finalization.

Scanner does not decide Track identity. That belongs to the future Identity Resolver and registration workflow.

## 2. Existing contracts that Scanner must use

The current branch already provides:

- `StorageService.access.checkAccess()`, `StorageService.reader.enumerate()` and `StorageService.fileReader.openRead()`.
- `StorageFileDiscovered`, `StorageFileMetadataError`, `StorageSubtreeError` and exactly one `StorageEnumerationFinished` event for a non-cancelled enumeration.
- `AudioFileInspector` for technical properties and `AudioMetadataReader` for embedded descriptive metadata.
- `SourceAudioFilesRepository.getScanStateForLocation()` for an addressable per-Source/location checkpoint and previous file signature.
- `AudioFileLocationRepository.getCurrentLocationByNormalizedUri()` and `getCurrentLocation()` for current Location lookups.
- `AudioFileRegistrationRepository.registerFile()` for one atomic Audio File + Location + metadata + Source association + per-file checkpoint transaction.
- `ScanRepository` for ScanRun lifecycle, progress, state snapshots, recovery and atomic successful Full Scan completion.

Scanner must not chain standalone AudioFile, Location, Metadata or Source-association writes. A discovered file is persisted through `registerFile()` only.

## 3. Module boundary

Proposed location:

`app/lib/features/media_library/scanner/`

Implemented public API:

- `MediaLibraryScanner`: starts a new scan or resumes a paused ScanRun.
- `ScanSession`: operation handle exposing the ScanRun ID, broadcast event stream, terminal result Future, and cooperative pause/cancel requests.
- `ScanRequest`: Source ID and requested scan type.
- `ScanProgress`: immutable snapshot of ScanRun status and counters.
- `ScanEvent`: progress/status/error events for the future UI or diagnostics consumer.
- `ScanResult`: final outcome and immutable issue-code snapshot.
- `DefaultMediaLibraryScanner`: orchestration implementation; depends only on public Storage, Media Library processing and Database Repository contracts.

No UI state, Drift type, DAO, SQL, platform file API or playback implementation belongs in this module.

App Core constructs the implementation and injects dependencies. Scanner must not be constructed by a widget or access `AppDatabase` directly.

## 4. Responsibilities and non-responsibilities

### Scanner owns

- ScanRun creation/start/resume/pause/cancel/finalization.
- One active orchestration task per Source at a time.
- Access validation before enumeration and safe response to access loss.
- Consuming Storage enumeration events and interpreting terminal coverage.
- Filtering supported audio files.
- Per-file checkpoint lookup and cheap-signature comparison.
- Calling the file-processing abstraction and mapping its result to a registration request.
- Calling `registerFile()` once per observed audio file that requires processing.
- Updating ScanRun counters and error count.
- Persisting the resume checkpoint and deciding whether the run may finish successfully.
- Disposing subscriptions and in-flight resources on pause, cancellation or failure.

### Scanner does not own

- File-system traversal, Windows paths, SAF URIs or native handles (Storage owns these).
- Metadata parsing implementation or codec-specific parsing (file-processing adapters own these).
- Track matching, fingerprint identity, merge, duplicate deletion or user decisions.
- Direct SQLite/Drift access.
- Playback state or priority decisions inside Playback Core.

## 5. Per-file processing boundary

The current `AudioFileInspector.inspect(String path)` and `AudioMetadataReader.readMetadata(String path)` contracts are path-based and their default implementations use `dart:io File`. They are suitable for the current Windows implementation, but they are not a platform-neutral abstraction for Android SAF.

Therefore Scanner orchestration must not read `StorageFileRef.locator` as a path or pass it directly to those services.

Before Scanner implementation, introduce one explicit processing boundary, for example:

```dart
abstract interface class AudioFileProcessor {
  Future<AudioFileProcessingResult> process(StorageFileEntry entry);
}
```

The Windows adapter may use the current path-based inspector and metadata reader behind that boundary. The future Android adapter must use SAF-compatible access and must not assume that a document URI is a normal file-system path. Whether Android parsing uses stream-capable parsers or bounded temporary staging is a separate implementation decision; it must not leak into Scanner orchestration.

The processing result must distinguish:
- successfully inspected technical properties;
- successfully read embedded metadata (metadata may be absent without being an error);
- a recoverable per-file processing failure;
- an unsupported/non-audio file.

Do not silently treat an inspection exception as an empty successful metadata snapshot.

## 6. Source eligibility and access

Before starting enumeration:

1. Load the Source through `MusicSourceRepository`.
2. Reject a missing or soft-deleted Source.
3. Reject a disabled Source for user-initiated scans. This policy must be enforced by Scanner because the current composite registration contract intentionally does not gate on `is_enabled`.
4. Reconstruct the typed Storage resource from the persisted Source type and URI.
5. Call `StorageAccess.checkAccess()`.
6. If access is unavailable, update persisted Access Status through the existing Source Management/Repository boundary and do not enumerate.
7. Do not mark any association `not_seen` because a Source is unavailable or access was denied.

The exact persisted mapping from each Storage access result to Source access status should reuse the existing Source Management mapping rather than introducing a second mapping table in Scanner.

## 7. Scan lifecycle

### New run

1. Validate Source eligibility and requested scan type.
2. Create a queued ScanRun.
3. Mark it running.
4. Enumerate the Source from its root.
5. Process each discovered audio file.
6. Observe the terminal enumeration coverage.
7. Finalize using the rules in Section 10.

### Resume

1. Load the existing ScanRun and verify it is paused.
2. Revalidate Source existence, enabled state and Storage access.
3. Resume the same ScanRun ID; do not create a new ScanRun. Refresh the persisted `started_at` for the resumed run's current execution metadata. It is not an enumeration identity or reconciliation boundary; the current attempt is identified by its connection-local TEMP observation set.
4. Re-enumerate from the beginning.
5. For each discovered supported audio file, persist its physical observation (`last_seen_at` and `presence_status = present`) before checkpoint evaluation. This also applies when the file is skipped.
6. Record the normalized location in the durable per-ScanRun discovery ledger. Increment `filesDiscovered` only when `(scan_id, normalized_uri)` is first inserted; a repeated discovery after a processing error or Resume does not increment it again. This ledger is separate from the connection-local TEMP observation set and from the successful `last_scan_id` checkpoint.
7. Skip only files whose Source association has `last_scan_id == current scanId` and whose available cheap signature fields (size and modified time) are both known and unchanged.
8. Reprocess files without a durable successful checkpoint, with missing signature values, or with changed signatures.

Re-enumerating from the beginning is intentional for v1. It avoids treating a folder traversal cursor as a durable identity and works with Storage implementations that cannot guarantee stable directory ordering. The per-file checkpoint makes completed work idempotently skippable.

### Pause

Pause is cooperative:

- Stop accepting new files.
- Cancel the Storage enumeration subscription so traversal stops.
- Allow the currently active file operation to reach a safe boundary. If registration has started, await its transaction result; never interrupt a Database transaction.
- Persist the ScanRun as paused.
- Do not mark unvisited files `not_seen`.
- Do not clear successful per-file checkpoints already committed for this ScanRun.

A pause request must not be represented as a file-processing error.

### Cancel

- Stop enumeration and stop scheduling new files.
- Close any opened Storage file handle.
- Mark the ScanRun cancelled.
- Preserve already committed file registrations and checkpoints.
- Do not run Full Scan reconciliation.

### Application interruption

At application startup, App Core must await `ScanRepository.recoverInterruptedRuns()` before exposing Scanner resume actions. The method is idempotent and changes only persisted `running` runs to `paused`.

The current `AppDependencies` constructor is synchronous. Startup recovery therefore needs an explicit asynchronous initialization phase; do not hide an unawaited recovery Future in a constructor.

## 8. File selection, signature and checkpoint rules

Storage enumeration is generic and may discover non-audio files. Scanner applies AudioFileFilter before invoking audio parsers. The v1 extension allow-list is .mp3, .flac, .mp4, .m4a, .ape, .ogg, .opus, .wav, .webm, .mkv, .aif, .aiff, .aifc and .mov; it follows the extensions recognized by the project's pinned audio_metadata_reader 1.8.1 dependency. This is a candidate filter only: the processor must still determine whether the resource is actually processable as audio. Matching is case-insensitive and uses the Storage display name; MIME type is not authoritative. See https://pub.dev/packages/audio_metadata_reader#supported-file-extensions.

Unsupported files are ignored, not counted as processing errors.

For a discovered supported audio file:

1. Call `SourceAudioFilesRepository.markDiscovered(scanId, sourceId, normalizedUri, observedAt)`. For an existing current Source association, this advances `last_seen_at` and sets `presence_status = present` without changing `last_scan_id`. The operation is guarded by the persisted ScanRun running state and Source ownership. A new association is still created only by atomic registration.
2. Query `getScanStateForLocation(sourceId, normalizedUri)`.
3. If this association's `last_scan_id` equals the current ScanRun ID, skip only when both `sizeBytes` and `modifiedAt` are non-null and exactly match the persisted signature.
3. Otherwise process the file again.
4. A missing size or modified timestamp means the file is not eligible for checkpoint skip.
5. A changed signature requires reprocessing.

This skip rule is for resuming the same ScanRun. A new ScanRun has a new ID and must not reuse the previous run's checkpoint as proof that the new run processed the file.

The existing contract does not establish a general content-identity or moved-file detection algorithm. A changed path must not be treated as a confirmed move based only on name, size, modified time or URI. Until Identity Resolver is implemented, a file at a new normalized URI must be treated conservatively; Scanner must not silently reassign an old Audio File ID to it.

## 9. Per-file persistence and counters

For every supported audio file that requires processing:

1. Obtain the current Source association and current Location information.
2. Obtain technical properties and embedded metadata through `AudioFileProcessor`.
3. Determine the Audio File ID only from established persisted URI/association evidence. If no current Audio File is associated with the normalized URI, allocate a new Audio File ID and Location ID. Do not infer identity from fingerprint or filename.
4. Build `AudioFileRegistrationRequest` with:
   - the Source and current ScanRun IDs;
   - Storage locator and normalized locator;
   - expected current Location ID (including explicit null);
   - a new Location ID only when the transaction needs to create a Location;
   - relative path and observation timestamps;
   - complete technical snapshot;
   - optional metadata snapshot;
   - `processingCompleted` set true only when required processing succeeded.
5. Call `registerFile()` and map its typed result.

A successful registration is the only point at which the per-file checkpoint can be considered committed. A typed rejection or conflict is not success and must be handled without pretending the file was processed.

For an incomplete processing attempt, Scanner must still record the observation with `processingCompleted: false` when the request can be safely constructed; this clears the checkpoint atomically. It must increment `error_count`. If registration itself is rejected or fails, increment the error count through `updateProgress()` and leave the prior durable checkpoint unchanged unless the registration transaction explicitly cleared it.

Counters must have one documented meaning:
- `filesDiscovered`: number of unique supported audio-file normalized locations discovered during the entire ScanRun, including files later skipped by a valid resume checkpoint and files whose processing fails. A persistent `source_scan_discovered_locations` ledger keyed by `(scan_id, normalized_uri)` makes discovery idempotent across retries, Pause/Resume and process recovery. The ledger insert and counter increment are one Database transaction. It is cleared only when the ScanRun reaches a terminal state.
- `filesNew`: successful registrations that create a new Audio File record.
- `filesChanged`: successful registrations that update an existing Audio File or move its Location.
- `errorCount`: per-file processing/persistence failures plus Storage metadata/subtree errors relevant to the requested scan scope.

Non-audio files do not affect these counters. Counter updates must be serialized or accumulated and periodically persisted; they must never be allowed to overwrite a terminal ScanRun because Database rejects progress updates outside `running`.

## 10. Enumeration coverage and finalization

The terminal Storage event is authoritative for traversal coverage:

- `complete`: the requested Source scope was fully enumerated.
- `partial`: some subtree/resource could not be enumerated.
- `failed`: enumeration could not produce a usable result.

A Full Scan may call `finishSuccessfulFullScan()` only when all of the following hold:
- Storage emitted `StorageEnumerationFinished(complete)`;
- the enumeration stream ended normally after that terminal event;
- every discovered supported audio file reached a handled outcome (checkpoint skip, successful registration, or a recorded per-file issue), and every physical discovery observation was durably recorded;
- Source remains active and available;
- ScanRun remains running.

The Database operation is the final guard and performs completion, `not_seen` reconciliation and Source scan-state persistence atomically. A complete Full Scan always advances `lastFullScanAt`; it advances `lastSuccessfulScanAt` only when `errorCount == 0`. Thus per-file errors do not invalidate physical coverage, but they do prevent the run from being recorded as an error-free successful scan. Each enumeration attempt records discovered normalized URIs in the connection-local SQLite TEMP table `source_scan_seen_locations`. Reconciliation marks a current Source/location association `not_seen` only when its normalized URI is absent from that attempt's observation set; it does not compare `last_seen_at` with `started_at`. `last_scan_id` remains a successful-processing checkpoint and is never used as proof of physical discovery. Starting or resuming a ScanRun clears its observation set; pause, interruption recovery and terminal completion also clear it. Checkpoint-skipped files still persist their physical observation before being skipped. If `markDiscovered()` returns false or throws, Scanner must fail the run and must not reconcile because complete coverage alone cannot compensate for a missing observation record.

If coverage is partial/failed, access was lost, or the run was cancelled/paused, Scanner must not call successful Full Scan finalization. Per-file metadata, processing and registration errors are recorded in errorCount and issue details, but do not invalidate a complete enumeration or block not_seen reconciliation. The Database operation requires an explicit coverageComplete confirmation and still validates that the ScanRun is Full, running, and its Source is active and available.

For Light and Incremental scans, Scanner uses the atomic `finishNonFullScan()` path only after the requested work has ended. ScanRun completion and Source scan-state persistence share one Database transaction. A successful Light Scan updates only `lastLightCheckAt`; a successful Incremental Scan updates only `lastSuccessfulScanAt`. Both preserve `lastFullScanAt`, set `lastScanId` and clear `resumeCheckpoint`. Non-Full scans may complete with a non-zero error count, but such a run does not advance successful timestamps or replace the last successful Source scan state. Non-Full scans never reconcile associations to `not_seen`.

## 11. Concurrency and resource limits

Initial implementation should use one active scan per Source and process one audio file at a time.

Reasons:
- prevents two runs from racing on the same Source association;
- keeps memory bounded when embedded artwork is present;
- limits disk contention and metadata parser isolates;
- reduces impact on foreground playback.

A later bounded worker count may be introduced only after profiling on representative Windows and Android devices. Scanner must never introduce a dependency from Playback Core to Media Library or Database.

Every opened Storage file handle must be closed in `finally`, including parser failure, cancellation and pause. Storage enumeration subscription must be cancelled when the run stops.

## 12. Required integration tests

Before declaring Scanner v1 complete, tests must cover at least:

1. Full scan with complete enumeration and all files successful calls atomic Full Scan finalization exactly once.
2. Partial or failed enumeration never marks unseen associations `not_seen`.
3. A subtree error prevents successful Full Scan finalization.
4. A per-file processing error increments error count, preserves a failed per-file checkpoint state, and does not by itself block Full Scan finalization when enumeration coverage is complete.
5. A metadata error after discovery preserves the discovered file observation, does not create a false successful checkpoint, and does not by itself block Full Scan finalization when coverage is complete.
6. Resume reuses the same ScanRun ID and skips only files with matching durable checkpoint and complete unchanged signatures.
7. Resume reprocesses a file when either signature field is null or changed.
8. Pause stops enumeration, waits for the active registration boundary and preserves completed checkpoints.
9. Cancel stops enumeration and does not reconcile `not_seen`; this is verified by a Drift-backed Full Scan cancellation test.
10. Source deletion, disablement or access loss prevents new work and successful finalization; finalization transactions independently require an enabled, non-deleted, available Source.
11. Two concurrent start requests for the same Source cannot create overlapping active runs.
12. A registration conflict or typed rejection increments the error count and does not increment success counters.
13. Storage handles and subscriptions are closed on success, error, pause and cancellation.
14. Startup recovery runs before Scanner resume is offered and changes only interrupted `running` runs.
15. Light and Incremental scans never invoke Full Scan reconciliation or update Full Scan timestamps.

## 13. Implementation sequence

1. Resolve the file-processing adapter boundary so Scanner never assumes a Storage locator is a local path.
2. Define public Scanner request, event, progress and result models.
3. [x] Implement the centralized v1 extension filter (AudioFileFilter) and its focused tests. Deterministic ID/time providers remain part of the orchestration implementation.
4. [x] Implement the per-Source serialized orchestration service with injected Repository contracts and Storage capabilities.
5. [x] Implement per-file processing and atomic registration mapping.
6. [x] Implement cooperative pause/resume/cancel and same-ScanRun checkpoint skip.
7. [x] Implement coverage-aware finalization and separate enumeration coverage from per-file error accounting.
8. Add asynchronous App Core startup recovery (next integration stage; not part of this orchestration implementation block).
9. [x] Add fake Storage, fake file processor and fake Repository orchestration tests; extend Drift-backed coverage for complete/failed Full enumeration, physical reconciliation, cancellation, disabled Source guards and atomic timestamps.
10. Run focused tests, full `flutter test`, `flutter analyze`, Windows debug build and manual runtime checks.
11. Orchestration status is implemented and locally verified. Do not mark the complete application Scanner flow as integrated until App Core wiring, startup recovery and the remaining Drift-backed integration checks are finished.

## 14. Decisions to confirm during implementation

The following details must be explicit in code and tests, not left as accidental behavior:

- Deterministic ID/time providers for orchestration tests.
- Whether user-triggered Light/Incremental scans are allowed for disabled Sources (recommended: no).
- Exact Light vs Incremental success timestamp semantics.
- Whether Full Scan with complete enumeration coverage but non-zero per-file error count should finish as `completed` with issues (current implementation: yes; coverage, not per-file success, gates `not_seen` reconciliation).
- Android metadata parsing strategy for SAF-backed resources.
- How to report typed registration conflicts to diagnostics without exposing SQL or platform exception details.

No decision here authorizes changing the Local Database schema. Add schema only when a concrete invariant cannot be represented by the existing schema v5.

## 15.1. First implementation increment — audio processing boundary

The first code increment introduces:

- `AudioFileProcessor`, a platform-neutral contract that accepts the complete `StorageFileEntry` rather than a path or locator string;
- `AudioFileProcessingResult` with explicit `completed`, `failed` and `unsupported` outcomes;
- typed failure reasons and optional partial technical/metadata data for failed processing;
- `WindowsAudioFileProcessor`, which adapts the existing path-based inspector and metadata reader behind the platform-neutral contract;
- unit tests for result-state semantics and the Windows adapter's success/failure mapping.

The Windows adapter is platform-specific; its App Core composition and Android SAF-compatible counterpart remain integration tasks. It deliberately contains the only conversion from a Windows Storage locator to the local path expected by the existing parsers. Scanner orchestration is implemented in section 15.9; App Core startup recovery and the complete end-to-end scan flow are not yet wired.


### 15.2. Centralized audio-file filter

The next increment adds scanner/AudioFileFilter and focused tests. The filter uses the extension list recognized by the pinned audio_metadata_reader 1.8.1 package and matches case-insensitively against StorageFileEntry.displayName. It deliberately does not rely on MIME type, which may be absent or generic for platform resources.

This filter identifies parser candidates only; an extension match does not prove that the resource contains a playable audio stream. Content validation remains the responsibility of the processing adapter.

The user verified the focused filter tests locally (6 passed) and the full Flutter suite at that earlier checkpoint (709 passed). Scanner orchestration was subsequently implemented in section 15.9.


### 15.3. Public Scanner models

The next increment defines the first public, platform-neutral Scanner model layer:

- `ScanRequest` identifies an existing Source and requested Light, Incremental or Full mode.
- `ScanProgress` exposes the ScanRun ID, Source ID, mode, lifecycle status and persisted counters. It intentionally does not expose a percentage because the total eligible-file count is unknown until enumeration ends.
- `ScanEvent` carries progress snapshots and stable issue codes. It does not expose raw platform exceptions, stack traces or filesystem paths.
- `ScanResult` represents the terminal operation outcome and retains an immutable snapshot of issue codes.

These models do not depend on Drift records, Storage platform resource implementations or UI state. Their focused tests were included in later successful full-suite runs. Scanner orchestration and lifecycle coordination are implemented; App Core wiring remains pending.


### 15.4. Scanner operation contract

The public operation boundary adds `MediaLibraryScanner` and `ScanSession`:

- `start(ScanRequest)` returns a session immediately; validation and processing continue asynchronously.
- `resume(scanId)` creates a new session for the same paused ScanRun ID and must revalidate Source/access before enumeration.
- A session exposes a broadcast event stream, a single terminal `ScanResult` Future, and cooperative `pause()` / `cancel()` requests.
- Pause is not considered complete until any in-flight atomic registration has reached a safe boundary and the ScanRun is persisted as paused.
- Cancellation preserves committed per-file registrations and never invokes successful Full Scan reconciliation.
- One active session per Source is enforced by the implementation.

These are public contracts only. The orchestration implementation, session state machine, per-Source serialization, repository wiring and App Core construction are still pending. No runtime behavior is claimed by this interface-only increment.

### 15.4. Isolated session lifecycle coordinator

The next increment adds an internal, in-memory `ScanSessionLifecycle` helper and focused unit tests. It deliberately does not implement `ScanSession`, emit events, complete result Futures, persist ScanRun state, enumerate Storage resources or call repositories.

The helper enforces these rules:

- A new session moves from `queued` to `running` once.
- At most one per-file operation may be in flight in a session.
- A pause/cancel request prevents another file operation from starting.
- A pending pause or cancellation is applied only after the active file operation has reached its safe boundary; the orchestration layer must persist the matching ScanRun transition before applying the in-memory stop.
- Cancellation may supersede a pending pause; a pause cannot downgrade cancellation.
- A queued session may be cancelled before it starts.
- Successful completion and failure are rejected while a file operation or stop request is pending.
- A stopped session cannot transition again. A resumed ScanRun will be represented by a new session/lifecycle instance while retaining the persisted ScanRun ID.

The helper is now owned by `DefaultScanSession`, which implements bounded progress replay, live event delivery and single result-Future completion. Per-Source serialization, actual repository persistence, Storage enumeration and end-to-end orchestration still need to be implemented and tested.


### 15.5. Concrete ScanSession state and event channel

The next increment adds `DefaultScanSession`, a concrete implementation of the existing `ScanSession` contract and a bounded in-memory coordination layer for one operation:

- Owns the per-session `ScanSessionLifecycle`, the result Future and the event channel; it does not access Storage, repositories or Drift.
- Emits progress snapshots on start, counter updates and finalization. Counter values are monotonic within one session.
- Accepts cooperative pause/cancel requests. A running stop is completed only after the orchestration layer has reached the file-operation boundary and persisted the matching ScanRun status. A queued cancellation likewise does not complete the result until persistence is confirmed.
- Completes the result exactly once with completed, paused, cancelled or failed outcome, and closes the event stream after the final progress event.
- Each new event subscriber first receives the latest progress snapshot and then live broadcast events. Only the latest snapshot is retained; the session does not accumulate an unbounded event history. Issue events are live notifications and are not replayed to late subscribers.

This is still a session primitive, not the Scanner orchestration service. It does not create or update ScanRuns, enumerate Storage, process files, serialize sessions per Source, or call repository persistence methods. The orchestration layer is responsible for those actions and must call the explicit post-persistence completion methods only after persistence succeeds. Focused tests cover initial/latest snapshot delivery, live events, safe-stop completion, queued cancellation, immutable results, terminal stream closure and monotonic counters. The new implementation and tests await local verification.


### 15.6. Resume checkpoint eligibility policy

The isolated ScanCheckpointPolicy implements the conservative file-skip rule used by resume orchestration:

- The association checkpoint must belong to the same persisted ScanRun ID being resumed.
- Both the current Storage observation and persisted checkpoint must contain a file size and modification timestamp.
- Both signature values must match exactly.
- If the checkpoint is absent, belongs to another ScanRun, either signature value is unavailable, or either value differs, the file must be processed again.

The policy does not infer file identity from names, paths, fingerprints or other metadata. It only decides whether an already-addressed Source association has a sufficiently complete unchanged observation to skip reprocessing. The policy is pure and does not access Storage or Database.


### 15.7. Per-Source session reservation primitive

The next isolated Scanner increment adds `ScanSourceSessionRegistry`, a synchronous in-memory lease registry:

- A Source can be reserved by only one ScanRun at a time.
- Different Sources can be reserved concurrently.
- A second session is rejected even when it presents the same ScanRun ID; a resumed operation must acquire a fresh lease only after the prior session has persisted its paused state and released its lease.
- A lease can be released only by its owning ScanRun ID, preventing a late callback from an older session from releasing a newer reservation.
- Empty Source/Scan IDs are rejected.

This is a concurrency primitive only. It does not create ScanRuns, perform persistence, own session objects, or enumerate/process files. The upcoming `DefaultMediaLibraryScanner` must acquire the lease synchronously before its first asynchronous operation and release it only after a persisted terminal or paused transition. Focused tests cover ownership, concurrent Sources, duplicate acquisition, release and reacquisition.


### 15.8. Source access validation primitive

The next Scanner increment adds `ScanSourceAccessValidator` for the common preflight used by new and resumed scans:

- Rejects missing, soft-deleted and disabled Sources before calling Storage.
- Reconstructs the typed folder/file Storage reference from the persisted Source URI fields.
- Checks current Storage access and fails closed for an unknown result.
- Persists definitive access-status changes (available, unavailable or permission denied) through the public `MusicSourceRepository` contract.
- Returns a typed platform-neutral failure reason; it does not expose platform exceptions or paths in Scanner events.

The validator is deliberately non-interactive: it does not invoke a picker or silently repick a Source. User-mediated access restoration remains the responsibility of Source Management. Focused tests cover Source eligibility, resource type, access-status synchronization and access races. It is wired into `DefaultMediaLibraryScanner` for preflight and finalization revalidation.


### 15.9. Первый рабочий слой DefaultMediaLibraryScanner

Первый оркестрационный слой добавляет DefaultMediaLibraryScanner и соединяет уже существующие публичные компоненты:

- start() синхронно резервирует Source, затем асинхронно проверяет доступ, создаёт ScanRun и переводит его в running.
- resume() возвращает Future<ScanSession>: сначала загружает paused ScanRun, чтобы начальный progress snapshot содержал реальные Source ID и сохранённые счётчики, затем резервирует Source и возобновляет тот же ScanRun ID. Это уточнение публичного контракта необходимо, поскольку Source ID нельзя получить из одного ScanRun ID без асинхронного Repository lookup.
- Storage enumeration обрабатывается последовательно. Scanner использует AudioFileFilter, учитывает discovery/metadata/subtree/terminal events и требует нормального закрытия потока после terminal event.
- Для resume применяется ScanCheckpointPolicy; пропускается только association того же ScanRun с известными и неизменившимися size и modified time.
- Обработка делегируется AudioFileProcessor. Существующие Audio File и технические поля сохраняются при частичном результате; новые записи и изменения передаются в Database только через атомарный registerFile().
- Progress сохраняется через ScanRepository.updateProgress(); per-Source lease освобождается после завершения или persisted stop.
- Pause и cancel останавливают дальнейшую обработку и завершаются только после соответствующего Database перехода. Уже выполненная регистрация сохраняется.
- Full Scan вызывает finishSuccessfulFullScan() только после complete enumeration, нормального завершения потока и повторной проверки Source. Per-file errors остаются в errorCount/issues, но не отменяют coverage; partial/failed coverage и subtree errors не запускают reconciliation.
- Light и Incremental используют атомарный finishNonFullScan(): завершение ScanRun и обновление успешного Source scan state выполняются в одной транзакции. При ошибках non-Full ScanRun может завершиться, но успешные timestamp/state не обновляются.

Это реализованный и локально проверенный orchestration layer, но не заявление о завершённом end-to-end Scanner в приложении: App Core construction/startup recovery, Android SAF processor и расширенные Drift-backed integration tests остаются следующими интеграционными задачами. Pause/resume/cancel имеют отдельный Drift-backed lifecycle test; orchestration tests также покрывают Full/Light/Incremental, per-file errors и coverage.


### 15.10. MVP Track assignment integration — 12.12.2026

Scanner delegates Track identity to the injected TrackIdentityResolver; it does not compare metadata, fingerprints or paths to merge records. The MVP resolver keeps an existing Audio File's Track ID and allocates a new Track ID when a successfully processed Audio File has no assignment. The decision is passed to the composite registration request, where Track creation, Audio File assignment, embedded Track title/year and the Source checkpoint commit in one Database transaction. Failed identity resolution is recorded as a per-file issue and the observation is registered without a successful checkpoint so it can be retried.


## 16. Strategy selection and developer diagnostics

The product decision for the lifecycle of Full, Light and Incremental is recorded in [Scanner Strategy, Developer Validation and Diagnostics](../DECISIONS/SCANNER_STRATEGY_AND_DIAGNOSTICS.md).

In short: keep all three modes manually selectable in the development/test UI until each strategy and its edge cases are verified. Then implement and validate a backend policy that chooses among the retained strategies automatically. Only after that policy is proven should the ordinary user interface be simplified to one Scan action. The strategy implementations, tests and a developer-only way to re-enable manual selection remain in the codebase.

The strategy policy and resource scheduling are separate: the former decides what work is required; the latter controls intensity/concurrency and protects foreground playback. Scanner diagnostics must make decisions, reason codes, coverage, per-file outcomes and finalization observable. Detailed logging is configurable and may be disabled or reduced in Release; logging must remain observational and must not affect scan correctness.

See `docs/DECISIONS/SCANNER_STRATEGY_AND_DIAGNOSTICS.md` for the staged acceptance criteria and logging requirements.
