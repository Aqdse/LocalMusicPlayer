# Performance Baseline and Optimization Review

**Status:** Approved engineering review backlog — 14.12.2026  
**Scope:** Mandatory review checklist for performance-sensitive implementation and future architecture audits.  
**Applies to:** Windows and Android; especially Scanner, Media Library, Playback, startup, database access and background work.

> This document records approved recommendations and candidates that must be measured or explicitly evaluated. It is not a claim that every item is already implemented, and it does not authorize speculative optimization. Every applicable item must be reviewed before the relevant subsystem is considered complete.

## 1. How to use this document

- Treat the checklist as a required review gate when designing, implementing or auditing the affected subsystem.
- For each item, record one outcome: **implement**, **verify existing implementation**, **benchmark first**, **not applicable** (with a reason), or **defer** (with a reason and revisit point).
- Do not silently drop an item because it is not part of the immediate task.
- Do not add complexity solely because an optimization is listed here. Measure first where this document says to measure.
- Preserve the core product invariant: optional analysis, scanning, artwork, ML, DJ and other background work must not make basic playback unreliable or block normal UI interaction.
- Numeric targets mentioned in discussions are hypotheses until a repeatable benchmark and explicit product decision approve them.

## 2. Required performance baseline

Before broad performance tuning, establish a repeatable baseline on representative Windows and Android devices.

### 2.1 Benchmark scenarios

- Cold and warm application startup.
- Time to first usable UI frame; startup must not wait for a full library scan, CUE processing, artwork loading or optional analysis.
- Library initial load and subsequent page loads.
- Scrolling and searching with a large library (include a 20,000-Track dataset as a candidate stress scenario).
- Full, Light and Incremental scans against controlled datasets: all-known/unchanged, new files, changed files, missing files, partial access and mixed formats.
- Playback command-to-audible-output latency (Play-to-sound), including cold and warm file access.
- CPU, memory, disk I/O, battery/energy where measurable, and playback underruns/stutters during foreground scanning or analysis.
- Artwork/thumbnail loading, cache hit/miss behaviour and memory retention.

### 2.2 Measurement rules

- Record device/OS, build mode, dataset size and composition, storage medium, power state, cache state, and test procedure.
- Measure Debug and Release separately; use Release/profile-capable builds for performance conclusions.
- Capture phase-level timings and counters, not only total duration.
- Compare before/after under the same conditions and repeat noisy measurements.
- Set acceptance thresholds only after baseline data and product priorities are reviewed.
- Treat proposed figures such as startup under 2 seconds on Windows / 3 seconds on Android, Play-to-sound under 200 ms, and smooth scrolling at 20,000 Tracks as **candidate targets only**, not current requirements or verified results.

## 3. Scanner and background-work recommendations

### 3.1 Strategy semantics and work avoided

- Keep Full, Light and Incremental behaviour distinct and testable; their agreed contracts are recorded in [SCANNER_STRATEGY_AND_DIAGNOSTICS.md](SCANNER_STRATEGY_AND_DIAGNOSTICS.md).
- Measure enumeration cost separately from file opening, metadata parsing, registration and reconciliation.
- Remember that Light and Incremental still require Storage enumeration in the initial cross-platform implementation. They reduce downstream work; they do not automatically eliminate directory traversal.
- Evaluate platform change journals only as platform-specific optimizations with safe fallback:
  - Windows NTFS USN Change Journal: evaluate availability, permissions, journal reset/overflow, volume identity and recovery. Fall back to a normal enumeration whenever journal coverage is not trustworthy.
  - Android MediaStore generation/version: evaluate only for content visible through MediaStore. It is not a universal replacement for traversal of arbitrary SAF document trees.
- Keep size + modified-time comparison explicitly heuristic. It can miss same-size content replacement when timestamps are preserved. Retain periodic Full scans as the definitive reconciliation path.
- Do not infer file identity or confirmed moves from path, filename, size or modification time alone.

### 3.2 Resource scheduling and playback protection

- Keep strategy selection ("what work is required") separate from resource scheduling ("when and how intensively it runs").
- Profile sequential processing before introducing more concurrency. Start from bounded, conservative work and increase only when measurements show a benefit without playback/UI regressions.
- Protect foreground playback as the highest-priority workload. Verify scan/analysis behaviour under active playback, seek, track changes and constrained devices.
- Bound worker concurrency, open file handles, queued work and retained in-memory objects.
- Ensure cancellation/pause stops new work, waits for safe completion of active atomic registration, and closes handles/subscriptions.
- Evaluate CPU, memory, thermal state, battery and power-saving state where platform APIs provide reliable signals; do not assume identical resource models on Windows and Android.
- Do not continuously saturate all CPU cores merely to maximize scan throughput.

### 3.3 Database writes and reads

- Preserve per-file atomic registration: Audio File, Location, metadata, Source association and successful processing checkpoint must not become partially committed.
- Do not introduce large multi-file write batches (for example, 200–500 files) unless a design proves that per-file atomicity, failure isolation, pause/resume and checkpoint correctness remain intact, and benchmarks demonstrate a material gain.
- Inspect query plans and indexes for actual hot queries. Add or change indexes only with evidence and migration/test coverage.
- Consider keyset pagination only if measurements show deep OFFSET pagination is a real bottleneck and stable ordering/tie-break semantics are defined.
- Consider FTS5 only if search profiling demonstrates that current search is insufficient; define synchronization, tokenization and migration costs before adoption.
- Consider read isolates or SQLite PRAGMA tuning only after profiling identifies database contention or configuration as a bottleneck. Do not apply generic tuning without workload evidence.
- Avoid loading the entire library or large metadata/artwork collections into memory when paging or bounded caches can serve the UI.

## 4. Startup, UI and artwork

- First usable frame and normal UI interaction must not wait for a complete scan, optional CUE work, artwork downloads/decoding or background analysis.
- Startup recovery is a correctness prerequisite for offering ScanRun resume actions. It may be scheduled after the first frame, but resume must remain unavailable until recovery has completed.
- Measure library loading and scrolling before changing pagination, state management or caching.
- Use bounded artwork/thumbnail caches with explicit memory limits, eviction and lifecycle rules. Measure decode cost, cache hit rate and retained memory.
- Keep background artwork work cancellable and low priority while playback/UI is active.
- Playback preload is a separate Playback concern: evaluate a small bounded look-ahead (initial candidate: one or two upcoming items), cancel stale work on queue/seek changes, and measure memory and transition benefit. Do not let preload become an unbounded queue or a dependency of starting current playback.

## 5. CPU-heavy parsing and isolates

- Profile metadata parsing, artwork decoding and other CPU-heavy work before moving it to isolates or native workers.
- Use isolates only when the measured CPU/UI impact justifies message-transfer, memory and lifecycle overhead.
- Keep real-time audio output isolated from file I/O, decoding, ML inference and blocking synchronization. Heavy preparation remains outside the audio callback.
- Do not add a new language/runtime or native bridge solely as a speculative optimization; use profiling and a focused prototype to justify it.

## 6. Platform and build considerations

- Windows code signing and SmartScreen behaviour should be evaluated as trust/distribution concerns. Do not promise a cold-start performance improvement from signing without measurements.
- Evaluate Android Baseline Profiles when Android startup/JVM/plugin initialization profiling identifies a meaningful opportunity. Dart AOT compilation already changes the optimization profile; do not assume Baseline Profiles optimize Dart code itself.
- Build flags such as icon tree-shaking and ABI splitting primarily affect package/binary size and distribution, not necessarily runtime execution speed. Track them as size/deployment optimizations, not proven performance fixes.
- Obfuscation is not a runtime performance optimization; use it for the appropriate release/security goals only.
- Measure Windows and Android independently. Do not transfer a result or threshold from one platform to the other without evidence.

## 7. Mandatory review checklist

For every relevant performance-sensitive milestone, complete this checklist or record why an item is not applicable.

- [ ] Baseline and reproducible benchmark scenarios are defined for the affected subsystem.
- [ ] Debug-only observations are not presented as Release performance conclusions.
- [ ] Startup and first usable frame remain independent of full scanning and optional background work.
- [ ] Playback remains responsive and reliable under concurrent scanning/analysis.
- [ ] CPU, memory, disk I/O, open handles and queued work are bounded and measured.
- [ ] Scanner enumeration time is distinguished from file processing and database time.
- [ ] Platform journal shortcuts have correctness fallbacks and are not assumed universal.
- [ ] Database atomicity and checkpoint correctness are preserved if write batching is proposed.
- [ ] Query plans and index changes are supported by measurements.
- [ ] Pagination/search technology changes are justified by measured bottlenecks.
- [ ] Artwork and preload caches have explicit bounds, eviction and cancellation.
- [ ] Isolates/native code are introduced only after profiling supports them.
- [ ] Platform-specific build/distribution optimizations are not misrepresented as runtime speedups.
- [ ] Before/after results, environment and decision are recorded in the project validation history or relevant subsystem document.

## 8. Related architecture and decision documents

- [ARCHITECTURE-1.md](../../ARCHITECTURE-1.md) — primary architecture; must link back to this review checklist.
- [SCANNER_STRATEGY_AND_DIAGNOSTICS.md](SCANNER_STRATEGY_AND_DIAGNOSTICS.md) — approved Full, Light and Incremental contracts, diagnostics and later policy stages.
- [MEDIA_LIBRARY_SCANNER_ORCHESTRATION.md](MEDIA_LIBRARY_SCANNER_ORCHESTRATION.md) — scanner lifecycle, checkpoints, coverage and persistence invariants.
- [AUDIO_PREPARATION_AND_REALTIME_RENDER_BOUNDARY.md](AUDIO_PREPARATION_AND_REALTIME_RENDER_BOUNDARY.md) — real-time audio boundary and bounded PCM preparation.
- [PROJECT_STATE.md](../../PROJECT_STATE.md) — current implementation and validation status.

This document is a standing review obligation. Future architecture audits must open it and explicitly account for its applicable checklist items; a reference to it is not satisfied by merely mentioning its filename.
