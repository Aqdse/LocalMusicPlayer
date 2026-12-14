# Audio File Atomic Registration — Database Contract and Scanner Boundary

**Project:** Local Music Player (LMP)  
**Status:** Per-file atomic registration and successful Full Scan finalization are implemented and locally verified. The latest full Flutter test run passed 694 tests. Scanner orchestration and Scanner-level integration invariants remain pending.  
**Applies to:** Local Database schema v5 and Media Library Scanner v1  
**Branch:** `fix/scan-progress-running-only`

## 1. Purpose

Scanner must persist the result of processing one discovered audio file as one atomic database operation. The operation covers the Audio File Object, its current Location, its embedded text metadata snapshot, and the association between the Location and the Source that discovered it.

The durable per-file resume marker, `source_audio_files.last_scan_id`, is part of this same transaction. It must never indicate successful processing unless all required registration writes have succeeded.

This design adds a composite public Repository contract. It does not change the SQLite schema and does not implement Scanner orchestration.

## 2. Responsibility boundary

- **Storage** enumerates and reads physical resources. It supplies the location URI, normalized URI, relative path, file signature and inspected metadata.
- **Media Library / Scanner** decides which Audio File ID is being registered, whether the file's processing completed, and which metadata snapshot is available.
- **Media Library / Identity Resolver** alone decides Track identity and whether an Audio File should be associated with a Track.
- **Local Database** validates relational ownership and persisted state, then atomically writes the supplied registration data. It does not identify music, calculate fingerprints, merge Audio Files, or assign Track IDs.
- **App Core** constructs and injects the Repository implementation.

Playback Core remains independent of this operation.

## 3. Public API placement

Add the following under `app/lib/core/database/`:

- `contracts/audio_file_registration_repository.dart`
- `models/audio_file_registration_request.dart`
- `models/audio_file_registration_result.dart`
- `models/audio_file_technical_snapshot.dart`
- `models/audio_file_metadata_snapshot.dart`
- `daos/audio_file_registration_dao.dart`
- `repositories/drift_audio_file_registration_repository.dart`

The public contract must use plain Dart models only. Drift rows, companions, exceptions and generated table types must not escape the Database implementation.

Proposed entry point:

```dart
abstract interface class AudioFileRegistrationRepository {
  Future<AudioFileRegistrationResult> registerFile(
    AudioFileRegistrationRequest request,
  );
}
```

The result variants and validation error taxonomy are defined in the public plain-Dart models. Their behavior and SQLite constraint mapping must be verified by the focused transaction tests.

## 4. Request data

### 4.1 AudioFileTechnicalSnapshot

Contains the current values corresponding to the existing `audio_files` columns:

- `fileSize`
- `modifiedAt`
- `format`
- `codec`
- `durationMs`
- `bitrate`
- `sampleRate`
- `channels`
- `bitDepth`

A supplied snapshot replaces all technical properties; nullable values explicitly clear the corresponding columns. Updating technical properties must not modify `track_id`, fingerprint fields or `created_at`.

### 4.2 AudioFileMetadataSnapshot

Contains the Scanner v1 embedded text fields from the existing `audio_file_metadata` table:

- `title`
- `artist`
- `album`
- `trackNumber`
- `trackTotal`
- `year`
- `extraMetadataJson`
- `readAt`

Artwork fields (`artwork_asset_id`, `cover_mime_type`, `cover_type`) are deliberately excluded. Updating this text snapshot must preserve any existing Artwork references and values. If no metadata snapshot is supplied, the existing metadata row remains unchanged.

When a snapshot is supplied, it replaces the Scanner-owned text fields; null fields in that snapshot clear their previous values.

### 4.3 AudioFileRegistrationRequest

The request carries:

- `audioFileId`: decided by Media Library before calling Database.
- `sourceId` and `scanId`: the Source and running ScanRun that discovered the file.
- `locationUri` and `normalizedUri`: values supplied by Storage.
- `expectedCurrentLocationId`: the current Location ID Media Library observed before processing. Null explicitly means that no current Location was observed.
- `newLocationId`: nullable ID used only if a new current Location must be created (first registration or a confirmed move). It is not required when the current Location is reused. If a new Location is required and this value is null or blank, return an invalid-request rejection.
- `relativePath`: path relative to the Source, when available.
- `observedAt`: UTC Unix milliseconds for this physical observation; it is used for Location validity and Source association timestamps.
- `updatedAt`: UTC Unix milliseconds for the Audio File database update timestamp. For a newly inserted Audio File, `created_at` is set to `observedAt`. On update, persist the greater of the existing `updated_at` and request `updatedAt`, so an older observation cannot move the record's update timestamp backwards.
- `technicalSnapshot`: current technical properties.
- `metadataSnapshot`: optional embedded text metadata snapshot.
- `processingCompleted`: whether processing of this file completed successfully enough to establish the resume checkpoint.

IDs and timestamps are supplied by the caller; SQLite does not generate them.

The request does not contain `trackId` or fingerprint data. Registration must preserve any existing Track assignment and fingerprint unchanged.

The `AudioFileMetadataSnapshot.readAt` value is the metadata-read timestamp and remains distinct from `observedAt` and `updatedAt`.

## 5. Atomic transaction

One call to `registerFile` performs all database work inside one `AppDatabase.transaction()`. It must not compose existing DAO methods that start their own independent transactions.

The transaction performs these logical steps:

1. Verify the Source exists, is not soft-deleted, and has `access_status = available`. The current `recordSeen()` implementation does not gate scanning on `is_enabled`; any future enabled/disabled scan policy must be explicitly specified at the Media Library boundary and applied consistently, rather than silently introduced by this repository contract.
2. Verify that the ScanRun exists, belongs to the supplied Source and has persisted status `running`.
3. Read the Audio File and its current Location.
4. Compare the actual current Location ID (including null) with `expectedCurrentLocationId`. A mismatch is a stale-state conflict; do not overwrite a newer Location decision.
5. Create the Audio File if it does not exist, or update its technical snapshot if it exists. Preserve `track_id`, fingerprint fields and `created_at`.
6. Resolve the Location:
   - If the existing current Location already has the supplied `normalizedUri`, reuse that Location ID; do not create a duplicate. Refresh its `location_uri` from the supplied current locator while preserving its `valid_from` and Location ID.
   - If no current Location exists, create the first Location using `newLocationId`.
   - If the current Location differs, close the previous row and create the new current row using `newLocationId`, preserving location history.
   - A normalized URI already current for another Audio File is a typed conflict.
7. Upsert the Source association for the resolved current Location. Preserve `first_seen_at`; update `last_seen_at`, `relative_path` and `presence_status = present`. Reject an observation timestamp earlier than the existing `last_seen_at`; also reject a timestamp earlier than the Location's `valid_from`.
8. Update metadata only when a metadata snapshot is supplied. Preserve Artwork columns. If no snapshot is supplied, do not modify or delete existing metadata.
9. Set `last_scan_id = scanId` when `processingCompleted == true`; set `last_scan_id = NULL` when `processingCompleted == false`.
10. Commit only after every required operation succeeds. Any failure rolls back every change from this registration attempt.

The `last_scan_id` update is in the same transaction as the Audio File, Location, metadata and Source association writes.

## 6. Checkpoint and retry semantics

The resume checkpoint is per Source association, not global to an Audio File.

- Successful processing writes the current `scanId` to that Source association's `last_scan_id`.
- Incomplete or failed processing explicitly clears `last_scan_id` to SQL NULL, even if it previously contained the same ScanRun ID. This ensures a file that fails during a later retry in the same ScanRun is not incorrectly skipped on the next resume.
- The association can still record that the file was observed (`last_seen_at`, `presence_status = present`) when inspection was incomplete. The checkpoint alone determines whether it can be skipped as successfully processed.
- Every discovered supported audio file is recorded as a physical observation independently of processing: an existing current Source association is marked `present` and its `last_seen_at` is advanced before checkpoint skip or file processing. This observation does not modify the successful `last_scan_id` checkpoint.
- An incomplete or failed file operation increments `error_count` and must not create a successful checkpoint. It does not erase the physical observation and does not by itself block Full Scan reconciliation.
- Full Scan reconciliation is gated by complete Storage enumeration coverage, normal stream termination and active Source access—not by `error_count` or `last_scan_id`. The current enumeration attempt records each discovered normalized URI in a connection-local SQLite TEMP table. Reconciliation marks a current Source/location association `not_seen` only when its normalized URI is absent from that attempt's observation set. No wall-clock timestamp is used as an attempt identifier.
- Starting or resuming a ScanRun clears that ScanRun's TEMP observation set. Pausing, interruption recovery and terminal completion also clear it. A process restart destroys TEMP state; an interrupted run is recovered as paused and starts with a fresh observation set when resumed.
- The caller skips a file only when its association's `last_scan_id` equals the current ScanRun and all available cheap signature fields (size and modified time) are known and unchanged.
- Missing or changed signature data requires reprocessing.

## 7. Location concurrency and identity

`expectedCurrentLocationId` is an optimistic concurrency guard. It prevents a registration request based on an outdated read from silently replacing a Location changed by another operation.

The Database does not infer a move from a URI alone and does not prove physical file identity. Media Library must decide that the observed resource belongs to the supplied `audioFileId`. The unique current-URI index and foreign keys remain final integrity guards.

When the URI is unchanged for the same Audio File, the existing Location row and ID are reused. A new Location ID is required only for initial registration or a confirmed move.

## 8. Existing contracts and checkpoint ownership

`SourceAudioFilesRepository` no longer exposes the historical `recordSeen()` write path. Its `markDiscovered()` operation records physical discovery in the current ScanRun's TEMP observation set and, when a current Source association already exists, updates `last_seen_at` and `presence_status = present` without changing `last_scan_id`. It returns `false` when the ScanRun is not running or does not belong to the supplied Source; Scanner must treat that result as a fatal observation-persistence failure and must not attempt successful Full Scan reconciliation.

A new Source association is still created only by `AudioFileRegistrationRepository.registerFile()`. Successful per-file checkpoint updates remain owned exclusively by that atomic registration transaction. Presence reconciliation is owned by `ScanRepository.finishSuccessfulFullScan()`, which atomically completes an eligible Full Scan and marks current associations `not_seen` only when their normalized URI is absent from the current complete enumeration attempt's TEMP observation set.

The standalone AudioFile, Location and Metadata Repository operations remain available for non-Scanner use cases. Scanner must use the composite registration contract rather than chaining those independent operations.

## 9. Typed outcomes and error boundary

`registerFile()` returns a sealed `AudioFileRegistrationResult` hierarchy. It does not use booleans or nullable values to represent a failed registration, and it does not expose Drift or SQLite types.

### 9.1 Success

`AudioFileRegistrationSuccess` contains:

- `audioFileId` and the resolved `locationId`.
- `audioFileCreated`: whether the Audio File row was inserted.
- `locationAction`: `created`, `reused` or `moved`.
- `associationCreated`: whether the Source association row was inserted.
- `metadataAction`: `notProvided`, `inserted` or `updated`.
- `checkpoint`: `recorded` or `cleared`, reflecting `processingCompleted`.

This gives Scanner enough information to update counters without another database read.

### 9.2 Rejection

`AudioFileRegistrationRejected` represents a request that cannot be accepted under current persisted state or supplied data. It carries a stable `AudioFileRegistrationRejectionReason`:

- `sourceNotFound` or `sourceDeleted`.
- `sourceUnavailable` (including permission-denied access).
- `scanNotFound`.
- `scanNotRunning`.
- `scanSourceMismatch`.
- `invalidRequest` (blank IDs/URIs, missing new Location ID when a new row is required, or invalid timestamp values).
- `invalidTechnicalSnapshot` (values violating existing schema checks, such as negative file size/duration or non-positive bitrate/sample rate/channel count/bit depth).
- `invalidMetadataSnapshot` (non-positive track number/total/year).
- `observationTooEarly` (earlier than the previous association `last_seen_at` or current Location `valid_from`).

The result may include safe context fields such as `sourceId`, `scanId` and conflicting timestamp values. It must not include raw SQL or exception text.

### 9.3 Conflict

`AudioFileRegistrationConflict` represents a valid request that conflicts with a concurrently changed or uniquely owned database resource. It carries a stable `AudioFileRegistrationConflictReason`:

- `currentLocationChanged`: actual current Location ID differs from `expectedCurrentLocationId` (including null-vs-non-null).
- `normalizedUriOwnedByAnotherAudioFile`: the requested normalized URI is already the current Location of another Audio File. Include the owning Audio File ID when it can be safely determined.
- `audioFileIdCollision` or `locationIdCollision`: a supplied identifier is already occupied by an incompatible row.
- `sourceAssociationMismatch`: the Source/Location association already exists with an incompatible Audio File relationship.

The result may include expected/actual Location IDs and the owning Audio File ID. It must not expose SQL constraint strings.

### 9.4 Persistence failure

`AudioFileRegistrationFailure` represents an unexpected database/persistence failure that is not one of the defined rejections or conflicts. It carries only a stable generic code such as `unexpectedPersistenceFailure` and, if useful, a non-sensitive operation correlation ID.

The Repository translates known SQLite/Drift constraint failures into the rejection/conflict variants above. It catches and wraps persistence exceptions at the public boundary, but must not catch fatal Dart `Error` conditions or disguise programming defects as ordinary conflicts. Raw exception objects, SQL text and Drift-generated types are never returned.

### 9.5 Transaction guarantee

Every non-success result means the transaction made no persistent changes. Expected state is validated before writes where possible; any later failure rolls back the transaction. A `processingCompleted = false` request is not a rejection: it is a successful observation registration with the checkpoint explicitly cleared.

The result variants and low-level constraint-to-result mapping have initial focused coverage. The current local test suite passes, but the complete 21-item checklist below is not yet fully covered; see the verification record in Section 13.
## 10. Schema impact

No schema migration is required for this contract:

- `audio_files` already stores technical properties, Track assignment and fingerprint.
- `audio_file_locations` already stores current and historical Locations and enforces one current Location per Audio File and one owner per current normalized URI.
- `source_audio_files` already stores Source association, observation timestamps, presence and `last_scan_id`.
- `audio_file_metadata` already stores embedded text metadata and Artwork references.

The contract uses the existing schema v5 constraints. A schema change is considered only if implementation discovers a concrete invariant that cannot be represented by the current schema.

## 11. Required tests

The implementation must cover:

1. First registration creates Audio File, Location, metadata when supplied, Source association and checkpoint atomically.
2. Re-registration updates technical properties and preserves Track assignment, fingerprint and creation time.
3. Same current URI reuses the existing Location ID.
4. Confirmed move preserves the old Location as history and creates exactly one new current Location.
5. A stale `expectedCurrentLocationId` is rejected without writes.
6. A normalized URI owned by another current Audio File is a typed conflict.
7. Multiple Sources may associate with the same Location independently.
8. `first_seen_at` is preserved; `last_seen_at` and relative path are updated.
9. Missing metadata snapshot preserves the existing metadata row.
10. A supplied metadata snapshot replaces text fields, clears supplied-null fields and preserves Artwork columns.
11. A running ScanRun belonging to another Source is rejected.
12. Missing, deleted or unavailable Source is rejected.
13. A non-running ScanRun is rejected.
14. Successful processing sets `last_scan_id` to the current ScanRun.
15. Incomplete processing clears `last_scan_id`, including when it previously equaled the same ScanRun.
16. A failure at a late transaction step rolls back Audio File, Location, metadata, association and checkpoint changes.
17. An observation earlier than the previous `last_seen_at` or the current Location's `valid_from` is rejected as a typed outcome.
18. Invalid technical and metadata snapshot values are rejected before writes with stable typed reasons.
19. Each expected state conflict maps to its documented typed result, including uniqueness races.
20. An incomplete or failed file contributes to the ScanRun error count and must not receive a successful per-file checkpoint. If enumeration coverage is complete, the stream ends normally, every discovery observation was persisted, and Source access remains available, the Full Scan may still complete with issues and reconcile `not_seen` (B7 policy). If coverage is partial/failed or an observation could not be persisted, successful Full Scan finalization and reconciliation must not run.
21. No public method other than composite registration can independently mark a per-file association successfully processed.

## 12. Implementation sequence

1. Finalize public request, snapshot and typed result models.
2. Add the composite DAO and Repository implementation using one transaction.
3. Add focused transaction and rollback tests.
4. Remove `SourceAudioFilesRepository.recordSeen()` and its DAO implementation; replace its tests with composite registration coverage and update the Database module documentation.
5. Register the new Repository in App Core / `AppDependencies`.
6. Run targeted tests, full `flutter test`, and `flutter analyze`.
7. Update the Database and Media Library status documents with actual implementation and test results. Do not mark Scanner implemented until its orchestration exists.


## 13. Verification record — 08.12.2026

The implementation is present on `fix/scan-progress-running-only`. The user ran the following checks locally after pulling commit `d6abf66` and formatting the affected test files:

- Focused registration and Source-association tests: **32 passed**.
- Full Flutter test suite: **682 passed**.
- `flutter analyze`: no errors or warnings; 6 existing `info` diagnostics, all `prefer_initializing_formals` in unrelated constructors:
  - `lib/app/audio_file_preparation_service.dart` (2)
  - `lib/features/media_library/data/default_source_management.dart` (2)
  - `lib/features/player/core/playback_core.dart` (2)

The formatting-only test changes were committed as `33f5708` (`style(database): format atomic registration tests`) and pushed to the same branch.

### Coverage status

The focused registration tests currently exercise first registration, Location reuse and move history, preservation of Track/fingerprint/creation time, Artwork preservation, normalized-URI and Location-ID conflicts, independent Source associations, incomplete-processing checkpoint clearing, stale Location detection, rollback after a late metadata write failure, absent metadata snapshots, timestamp ordering, non-running ScanRun rejection, unavailable Source rejection, and invalid technical snapshots.

The 21-item list in Section 11 remains the target checklist, not a claim that every item already has a dedicated test. In particular, add focused tests for missing/deleted Source, missing ScanRun, ScanRun/Source mismatch, invalid metadata snapshot, timestamp/request edge cases, preservation of `first_seen_at` and update of `relative_path`, and the remaining typed conflict mappings where applicable. The latest full-suite run does not by itself imply that every checklist item has a dedicated test.

Item 20 is a Scanner integration invariant: incomplete file processing increments the ScanRun error count and does not create a successful per-file checkpoint. Under B7, a non-zero error count does not itself block Full Scan completion or reconciliation when enumeration coverage is complete, the stream terminates normally, every physical discovery observation was persisted, and Source access remains available. Partial/failed coverage or a rejected discovery observation must block successful finalization. This requires Scanner integration tests, not only registration Repository tests. Item 21 is addressed structurally by removing the independent `recordSeen()` write path; retain a repository/API-level regression check that no alternative per-file checkpoint writer is reintroduced.

These results verify the current Database registration implementation and existing suite only. They do **not** mean Scanner orchestration is implemented.

## 14. Atomic successful Full Scan finalization — 08.12.2026

A separate atomic boundary is required after enumeration and per-file registration have completed. A Full Scan must not first be marked `completed` and only later reconcile Source associations: a process interruption between those writes would leave a terminal ScanRun with stale `present` associations, and startup recovery would not revisit it.

The public `ScanRepository.finishSuccessfulFullScan(scanId, finishedAt)` operation now performs the following in one Database transaction:

1. Confirms the ScanRun exists, is a Full Scan, is still `running`, and the caller has confirmed complete enumeration coverage after a normal terminal Storage event.
2. Confirms its Source still exists, is not soft-deleted, and has `access_status = available`.
3. Marks the ScanRun `completed`.
4. Marks current Source/location associations `not_seen` when their normalized URI is absent from the ScanRun's current TEMP observation set.
5. Updates `last_successful_scan_at`, `last_full_scan_at`, `last_scan_id`, and clears `resume_checkpoint`, preserving `last_light_check_at`. Per-file processing errors do not block this reconciliation when enumeration coverage is complete.

The operation returns `false` without writes when the eligibility checks fail. Generic `finishScan(status: completed)` deliberately cannot complete a Full Scan; non-full scan completion and failed/cancelled terminal transitions remain on the existing method. The former standalone `SourceAudioFilesRepository.markNotSeenAfterSuccessfulFullScan()` write path was removed so callers cannot split these operations again.

Focused tests cover successful reconciliation, error-count and status rejection, generic completion rejection, and transaction rollback when association reconciliation fails. On 08.12.2026 the user confirmed `scan_repository_test.dart` passed (33 tests), `audio_file_registration_repository_test.dart` passed (23 tests), and the complete `flutter test` suite passed (694 tests). `flutter analyze` reported no errors or warnings and six existing `prefer_initializing_formals` infos.

## 15. Latest verification — 08.12.2026

After the Repository-level recovery test and the atomic Full Scan finalization changes were pulled, the user ran:

- `scan_repository_test.dart`: **33 passed**.
- `music_source_repository_test.dart`: **19 passed**.
- Full `flutter test`: **694 passed**.
- `flutter analyze`: no errors or warnings; the same six `prefer_initializing_formals` infos remain.

This confirms the current Database foundations at the test-suite level. It does not verify Scanner orchestration, startup invocation of `recoverInterruptedRuns()`, checkpoint/resume behavior in an actual scan, or the end-to-end B7 rule that incomplete processing increments `error_count` while complete enumeration may still finalize and reconcile safely.


## 16. Atomic Track creation and Audio File assignment — 12.12.2026

The registration request carries an optional Track assignment selected by Media Library's Identity Resolver. The trackId identifies the chosen Track; createTrack explicitly tells Local Database to insert that Track in the same transaction. The Database does not generate IDs or infer identity.

For the MVP resolver policy, a new Audio File receives a new Track; re-discovery retains an existing Audio File's Track ID; incomplete processing records the observation but does not create or assign a Track and clears its checkpoint. An attempt to replace an already assigned Track is a typed conflict, never an implicit merge.

The registerFile transaction creates the Track when requested, inserts or updates audio_files.track_id, persists Audio File metadata and Source association/checkpoint, and applies embedded Track title/year while preserving user-managed values. Any failure rolls these writes back together. No schema migration is required.

Artist and Album relationship extraction remains a separate follow-up because Scanner currently stores those strings only on Audio File metadata and there are no Track–Artist/Track–Album write contracts yet.


## 17. Переход на Schema v6: разделение физической регистрации и назначения Track

Этот документ описывает текущий v5 registration flow. Для Schema v6 он сохраняет историческую семантику v5, но не является целевым контрактом регистрации.

В v6 физическая регистрация AudioFile не принимает `trackId` и `createTrack`, не создаёт Track и не назначает segment. Она сохраняет AudioFile, Location (включая Storage-provided `displayName`), technical snapshot, embedded AudioFile metadata, Source association и physical checkpoint. Отдельная последующая операция Media Library/Identity Resolver создаёт или сопоставляет Track и применяет TrackAudioFileSegment/CUE layout.

Это разделение обязательно для случая, когда один AudioFile содержит несколько Track. Физическая регистрация не должна зависеть от результата CUE parsing или Track identity resolution. Physical registration checkpoint и CUE/layout checkpoint независимы.

До завершения Schema v5 → v6 миграции существующий v5 код остаётся рабочим и не переписывается частично. Реализация целевого контракта выполняется в составе полной v6 миграции.

При конфликте положений этого v5 ADR и `SCHEMA_V6_FINAL_DECISIONS.md` для целевой v6 модели приоритет имеет последний документ.
