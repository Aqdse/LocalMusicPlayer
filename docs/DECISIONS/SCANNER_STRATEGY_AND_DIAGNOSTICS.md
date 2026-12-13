# Scanner Strategy, Developer Validation and Diagnostics

**Status:** Product/architecture decision — approved 13.12.2026  
**Branch:** `fix/scan-progress-running-only`  
**Scope:** Full, Light and Incremental scan strategies; developer validation; eventual automatic strategy selection; diagnostic logging.

## 1. Product decision

Full, Light and Incremental are application capabilities, not permanent user-facing choices.

During development and verification, all three modes remain manually selectable in the current developer/test UI. This is intentional: the developer must be able to invoke each strategy independently, reproduce its behaviour, validate edge cases and compare resource usage.

Do not remove, delete or rewrite a scan strategy merely because its manual UI control is later hidden. The implementations remain part of the application.

## 2. Staged delivery

### Stage A — complete and verify each strategy

- Keep Full, Light and Incremental available through the developer/test interface.
- Define the exact contract and expected side effects of each strategy.
- Complete each implementation and its automated tests.
- Exercise success, partial coverage, access loss, processing errors, cancellation, pause/resume and recovery cases as applicable.
- Record enough diagnostics to explain what the Scanner did and why.
- Do not consider a strategy complete merely because its button starts a ScanRun.

### Stage B — implement and verify automatic policy

After the individual strategies are correct, implement a backend Scanner Policy that chooses among the existing strategies without asking the ordinary user.

The policy must use explicit, testable inputs such as Source state, prior successful scan state, known changes, incomplete/failed prior runs, and the need for periodic full reconciliation. It must record the selected strategy and a stable reason code in diagnostics.

The exact decision rules must be specified and tested before automatic selection becomes the default. Do not invent policy behaviour from the mode names alone.

Resource scheduling is a separate concern from strategy selection. The policy decides **what work is required**; a scheduler/resource policy decides **how intensively and when to perform it**, including bounded concurrency and avoiding unnecessary contention with foreground playback. A Full scan can still be incremental in its execution pacing; these concepts must not be conflated.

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

Use the existing Scanner diagnostic logging facility and its established log destination rather than creating a parallel logging subsystem. The current Windows implementation writes scan diagnostics under the user's Desktop in `LocalMusicPlayer/ScanLogs`; its current per-file records and summary are an initial diagnostic facility, not yet the complete policy/resource telemetry described here.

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
