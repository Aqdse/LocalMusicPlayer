# Implementation Ideas for LocalMusicPlayer

**Scope:** Source Management, Scanner, Media Library, Playback Core and future audio extensions.  
**Status:** Product and architecture guidance. This document describes intended behavior and implementation directions; it is not a declaration that every item is already implemented.

## 1. Product and engineering priorities

- Ordinary local playback is the primary function of the application. Library scanning, metadata processing, audio analysis, machine learning and DJ features must not become prerequisites for starting or continuing normal playback.
- The application works with files and folders explicitly selected by the user. Source access and platform permissions must be handled through the Storage abstraction.
- Keep the application local-first. Optional capabilities should be independently switchable and should fail without taking down unrelated functionality.
- Prefer predictable resource usage, bounded work, clear cancellation and measurable performance over background activity that runs without a user-visible purpose.
- Treat architecture documents as the target design and project-state records/tests as evidence of what is actually implemented.

## 2. Module boundaries

- **App Core** composes modules, owns their lifecycle and coordinates application-level workflows. It should not absorb domain algorithms from the modules it connects.
- **Source Management** owns the user's selected music sources and their access state.
- **Storage** performs platform-specific file selection, access checks, enumeration, reading and file operations. Higher layers should not assume that every resource is a normal filesystem path.
- **Scanner** coordinates enumeration, file processing, identity resolution and persistence through public contracts.
- **Media Library** makes music-domain decisions: how physical files relate to logical tracks, how changes are represented and which available file should be used.
- **Local Database** stores structured state and enforces data integrity. It should not independently decide musical identity.
- **Playback Core** owns playback state and queue behavior and communicates with an audio backend through a defined contract.
- Future analysis, ML and DJ components should integrate through explicit contracts rather than becoming hidden dependencies of ordinary playback.

Public module contracts should expose domain-level models, identifiers, outcomes and errors. Persistence-framework types and platform-specific implementation details should remain behind their owning modules.

## 3. Source Management

- Support both folder sources and single-file sources.
- Keep a source when the user temporarily disables it. Enabled/disabled state controls whether it participates in scanning; it is not equivalent to deleting the source.
- Store the original resource locator, its normalized form, display information and platform-specific access data as separate concerns.
- Treat access as a state that can change over time. Provide a deliberate re-selection or access-restoration flow when platform permissions or resource locations become unavailable.
- When a user re-selects a resource, distinguish a confirmed continuation of the previous source from a different resource. Do not silently replace one source with another when identity is uncertain.
- A temporarily unavailable source or an interrupted scan must not be interpreted as proof that its files were deleted.

## 4. Scanner strategies and lifecycle

Full, Light and Incremental are distinct backend capabilities and should have explicit behavioral contracts.

- **Full scan** performs complete enumeration of the selected source. Reconciliation of files not observed during the scan is allowed only after complete coverage and a successful terminal enumeration result.
- **Light scan** should have a separately defined, intentionally limited workload. Its exact coverage and update guarantees must be explicit; it must not be treated as a synonym for Incremental.
- **Incremental scan** should use persisted information from earlier completed scans to identify the work required between separate runs. A resume checkpoint for the same interrupted run is useful, but is not by itself a complete cross-run incremental strategy.
- Keep all three modes selectable in developer/test tooling while their behavior is being implemented and verified. Do not remove those controls before the strategies and their tests are complete.
- After verification, a deterministic Scanner Policy may choose a strategy automatically from explicit source and scan-state information. The ordinary user interface can then expose a simple scan action while retaining the backend capabilities.
- Keep strategy selection separate from resource scheduling. The first decides what work is needed; the second decides when and how intensively to perform it.

A scan should have an explicit lifecycle and stable identity. Support observable progress, structured issues, cooperative pause/cancel, safe resume behavior and well-defined terminal outcomes. Do not begin another file operation after a stop request has reached its safe boundary.

For reconciliation, distinguish complete enumeration coverage from per-file processing success. An isolated unreadable or unsupported file may be recorded as an issue; an enumeration failure or incomplete subtree means the scan cannot claim complete coverage.

Checkpointing should avoid repeating work already durably completed when resuming the same run, while changed or uncommitted files are processed again. Checkpoint rules must be documented and tested against file changes and interruption boundaries.

## 5. Scanner diagnostics

Diagnostics should make a scan understandable without changing its correctness.

Useful records include:
- scan and source identifiers, selected mode and the reason for the selection;
- lifecycle transitions, pause/resume/cancel requests and terminal result;
- enumeration coverage and metadata errors;
- discovered, accepted, skipped, changed and processed files;
- identity and registration outcomes;
- reconciliation decisions and summary counters;
- policy and resource-scheduling decisions when those components exist.

Use structured, bounded records with enough context to investigate failures. Development/test builds may retain detailed diagnostics; release behavior should be configurable and conservative.

**Logging is best-effort.** Failure to create, append, flush or finalize a diagnostic log must never turn a successful scan into a failed scan, suppress persistence, or otherwise change the scan result. Logging errors may be reported through a separate fallback channel.

## 6. Media Library identity and data preservation

Keep three concepts separate:

- **Track** — a logical music recording in the library.
- **Audio File** — one physical audio-file copy.
- **Location** — the current resource location of that physical file.

A path or URI is not a stable musical identity. A physical duplicate should remain a separate Audio File unless the user or a sufficiently reliable, explicitly defined workflow resolves it. Similar metadata or a fingerprint may provide evidence, but uncertain matches must not cause automatic merging.

When a Track merge is explicitly confirmed:
- select an existing canonical Track;
- redirect references from the merged Track to the canonical Track;
- preserve user tags and other user-maintained data;
- preserve playlist entries, their ordering and intentional duplicates;
- do not delete physical audio files as a side effect of merging logical records.

The Media Library owns identity and matching decisions. The database owns transactional persistence and integrity constraints. Ambiguous cases should remain visible for resolution rather than being silently guessed.

## 7. Playback and audio processing

- Playback Core must remain independent of Media Library internals, database implementation and UI details.
- Before playback, the application-level coordinator can select an eligible Audio File for a Track and ask Storage to validate access. If the preferred file is unavailable, a controlled fallback may try another eligible file without silently rewriting the user's preference.
- Playback must not wait for a library scan, metadata extraction, analysis or model initialization.
- Keep the normal single-track playback path as simple as possible. Advanced mixing and processing should be opt-in extensions, not mandatory overhead.
- Treat audio processing that has real-time deadlines differently from background work. The real-time audio path must not wait for UI code, database operations, file enumeration or unbounded background tasks.
- Pass large audio data through suitable streams, file handles or managed buffers where possible. Avoid unnecessary copies and make resource ownership and release rules explicit.
- Use operation/session generations or equivalent cancellation guards so late events from an obsolete playback operation cannot overwrite the state of a newer one.
- When a timeout does not actually cancel an underlying native operation, isolate or replace the affected backend safely instead of assuming the operation has stopped.

For future gapless, crossfade and DJ transitions, a useful boundary is for a transition planner to produce a validated render description that Playback Core can accept, reject or interrupt. Playback Core remains the coordinator; the audio backend performs time-critical decoding, synchronization and rendering. A failed optional transition should fall back to ordinary playback whenever safe.

## 8. Resource management and platform support

- Keep resource scheduling independent from the semantic choice of scan strategy.
- Consider foreground playback and UI responsiveness before assigning background CPU, memory, I/O or accelerator resources.
- Bound concurrency, queues, temporary storage and retained diagnostic data. Make cancellation and cleanup behavior explicit.
- Keep shared domain logic and contracts platform-neutral. Put Windows filesystem operations and Android document-provider access behind their respective adapters.
- Do not leak Windows paths into shared Scanner logic or assume that an Android document URI can be opened as a regular path.
- Add native code only behind a narrow, testable boundary when platform APIs or measured performance require it.

## 9. Background analysis and task scheduling

If audio analysis or model-based features are introduced, keep their responsibilities explicit and separate:

- An **Analysis Scheduler** decides when queued work may run. It owns priorities, bounded concurrency, pause/resume/cancel, timeouts, resource limits and recovery of unfinished tasks.
- An **Analysis component** owns the actual signal-processing algorithm. Scheduling code must not become a place where audio-analysis algorithms are implemented.
- A **Model Runtime** is responsible for loading and executing models. It should not own application-wide task priorities or device policy.
- A **Compute Device Manager** reports available compute capabilities and mediates CPU/GPU/NPU selection. It should not decide which user task is most important.
- Background tasks should have explicit inputs, outputs, progress, failure states and resource ownership. Unfinished work should be recoverable where that is useful and safe.
- Foreground playback takes priority over optional background work. Resource policies should be observable and testable, not hidden in individual features.

These components are future extensions. Their boundaries may be prepared in the architecture, but they must not be required by the ordinary playback path.

## 10. Future DJ and multi-source rendering

A future transition feature should describe *what* should be rendered without owning the real-time audio engine.

- A transition planner produces a validated render description: participating sources, timing, offsets and supported automation.
- Playback Core validates and coordinates acceptance, interruption and lifecycle of that description.
- Audio Backend performs decoding, synchronization, mixing and device output under real-time constraints.
- The planner must not call the backend directly or manipulate real-time audio buffers.
- Gapless playback and ordinary playback should remain usable when advanced transition planning fails or is disabled.

The same boundary can support later crossfades and multi-source rendering without making advanced DJ logic a dependency of basic playback.

## 11. Reset and preservation of user data

Operations that rebuild or clear a library index should distinguish generated index data from information deliberately maintained by the user.

Before implementing a reset operation, define an explicit preservation matrix. At minimum, decide separately what happens to logical tracks, physical-file observations, source definitions, playlists and their ordered entries, tags, user metadata, preferences and application settings. A reset must not accidentally erase user-maintained organization merely because it rebuilds derived library records. The operation should be transactional where the persistence model permits it and covered by tests that verify both removed and preserved data.

## 12. Testing and delivery

Test module contracts independently with fakes or stubs, then add integration tests for the real composition and persistence boundaries.

For Scanner, cover at least:
- all three strategies and their distinct coverage guarantees;
- empty sources, unsupported files, unreadable files and metadata failures;
- incomplete enumeration and the prohibition on unsafe reconciliation;
- pause, resume, cancel, restart recovery and concurrent requests;
- changed files, duplicate observations and registration conflicts;
- diagnostic storage failures, proving that logging cannot change scan outcomes.

For the application workflow, verify the complete path using a dedicated test folder rather than a user's real music library:

1. Select and enable a Source.
2. Enumerate and process its files.
3. Register Audio Files and their Track associations.
4. Display the resulting entries in the Library.
5. Restart the application and verify persisted state.
6. Select a Track and play an available Audio File.
7. Verify fallback behavior and normal playback when optional processing is unavailable.

Record the exact environment, commands, results and limitations of each validation run. A passing unit-test suite, a successful build and a successful end-to-end runtime test are different kinds of evidence and should be reported separately.

## 13. Implementation sequence

1. Audit and stabilize the current Source Management and Scanner integration.
2. Define and implement independent Full, Light and Incremental behavior.
3. Make diagnostics reliably best-effort and complete the relevant failure tests.
4. Complete Drift-backed integration checks and verify registration/reconciliation invariants.
5. Run the isolated Windows end-to-end Source → Scanner → Library → Playback scenario.
6. Implement and validate automatic Scanner Policy and resource scheduling as separate components.
7. Continue Track lifecycle, merge and display-title work against the approved database and Media Library contracts.
8. Add advanced audio analysis and DJ capabilities only after the ordinary playback path remains stable and independently testable.

The current implementation status, known limitations and validation history remain recorded in `PROJECT_STATE.md`. This document describes implementation direction and must not be used as evidence that an item is already complete.
