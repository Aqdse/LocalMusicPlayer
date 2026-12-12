# App Core Scanner Integration

**Status:** Implemented on `fix/scan-progress-running-only`  
**Scope:** AppDependencies composition, startup recovery, Windows processor wiring and safe shutdown.

## Composition

- `AppDependencies` constructs `DefaultMediaLibraryScanner` only when both a Storage implementation and an `AudioFileProcessor` are supplied.
- Repository contracts are passed to Scanner; DAOs and Drift types remain inside App Core / Database.
- The conservative `DefaultTrackIdentityResolver` preserves an existing Track assignment and allocates one UUID v4 Track ID for an unassigned Audio File.
- Windows supplies `WindowsAudioFileProcessor`, backed by the existing technical inspector and embedded metadata reader. Android intentionally has no Scanner processor until an SAF-compatible adapter exists.

## Startup

Call and await `AppDependencies.initialize()` before exposing scan or resume actions. Initialization invokes `ScanRepository.recoverInterruptedRuns()` once and only then marks Scanner ready. The synchronous constructor does not start unawaited database work.

## Shutdown

The App Core Scanner lifecycle guard rejects new operations after shutdown begins, tracks active sessions and pending resumes, requests cooperative cancellation, waits for each result (which is completed after its persistence boundary), and only then allows `AppDatabase.close()`.

Playback disposal remains independent from Scanner and Database.

## Verification

The AppDependencies tests verify awaited/idempotent startup recovery, platform-adapter gating and idempotent disposal. Full Flutter tests, analyzer and Windows build results are recorded after local validation.
