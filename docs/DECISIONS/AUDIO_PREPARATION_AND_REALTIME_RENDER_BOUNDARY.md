# Audio Preparation and Real-time Render Boundary

- **Project:** Local Music Player (LMP)
- **Status:** architecture requirements recorded; implementation and performance parameters remain pending.
- **Scope:** separation of audio preparation, bounded PCM buffering, real-time rendering, underrun handling, and invalidation of stale work.

## 1. Purpose

This document records LMP's own architectural requirements for keeping time-consuming audio preparation outside the real-time output path. It is a design constraint for future implementation, not a description of a third-party product and not a claim that the audio engine or ML pipeline has already been implemented.

## 2. Logical pipeline

~~~text
Audio source
  -> file reader / decoder
  -> preparation worker
       - decode and convert samples
       - optional DSP
       - optional future ML processing
  -> bounded PCM buffer
  -> real-time render callback
  -> platform audio output
~~~

The preparation worker is the producer. The render callback is the consumer. The PCM buffer is the ownership and scheduling boundary between them.

## 3. Real-time callback requirements

The callback must:
- consume only already-prepared audio data;
- avoid file I/O, decoding, memory allocation, model inference, and other unbounded work;
- never wait for the preparation worker or for ML/DSP completion;
- avoid blocking locks and waits;
- complete within its audio deadline;
- use a deterministic underrun policy when insufficient frames are available.

The callback must not call into UI, database, Media Library, or other non-real-time application services.

## 4. Preparation worker requirements

The worker may perform file reads, decoding, sample conversion, DSP, and optional future ML processing. Its workload must be bounded and cancellable. It should prepare only enough audio to maintain a configured target level rather than filling all available memory without limit.

A worker result must carry a playback generation/epoch. Seek, track or source replacement, stop/restart, and processing-configuration changes invalidate earlier generations. Results from stale generations must be discarded and must never enter the active PCM queue.

## 5. PCM buffer requirements

The buffer is bounded and preallocated where practical. Capacity, target prefill, low-watermark, and high-watermark are separate values.

Configuration and diagnostics should express:
- capacity in PCM frames;
- target and current fill in frames;
- corresponding duration in milliseconds at the active sample rate;
- channel count and sample format;
- underrun count and missing-frame count.

Memory budgeting must account for frame capacity, sample format, channel count, and the number of concurrently prepared streams. Any multi-channel or future stem pipeline must preserve sample alignment across channels representing the same time range.

No numeric capacity or threshold is fixed by this document. Values must be selected through LMP prototypes and measurements, not copied from an unrelated implementation.

## 6. Underrun and optional-processing failure

Underrun handling is an explicit render policy. The callback must not wait for missing data. The chosen policy (for example, outputting silence for unavailable frames, if appropriate for the engine) must be deterministic, observable, and tested.

Failure or disablement of optional DSP/ML must not make ordinary playback unavailable. Any fallback to an unprocessed signal must be designed explicitly, including timeline alignment and transition behavior; it must not be assumed to happen automatically.

## 7. Lifecycle and synchronization

- Seek and playback-source changes invalidate queued work from previous generations.
- Stop and disposal must prevent workers from writing into released buffers.
- Buffer ownership and producer/consumer synchronization must be designed for the selected native audio runtime.
- The real-time callback must not perform operations whose completion time depends on another thread.
- Resource limits must prevent unbounded memory growth and uncontrolled background preparation.

## 8. Verification requirements

Before enabling advanced processing in normal playback, test:
- callback deadline stability under CPU load;
- producer starvation and repeated underruns;
- worker cancellation during seek and track replacement;
- stale-result rejection;
- buffer memory limits across supported channel counts and sample rates;
- ordinary playback when optional processing is unavailable or fails.

Runtime performance parameters remain unselected until the LMP audio path is prototyped and measured.

## 9. Decision boundary

These requirements preserve Playback Core independence from Media Library, database, UI, and optional analysis/ML modules. They do not mandate a specific audio engine, threading library, buffer implementation, model, or DSP framework. Those choices remain subject to separate LMP design decisions and measured prototypes.
