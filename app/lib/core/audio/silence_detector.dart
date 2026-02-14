import 'package:app/core/utils/logger.dart';

/// dBFS-based voice activity detector for use with the `record` package's
/// amplitude stream.  Tracks whether meaningful speech was detected and
/// whether recording should auto-stop after a sustained silence.
class SilenceDetector {
  /// dBFS level above which a sample counts as speech.  Set to -40 to
  /// accommodate quiet/soft child speech and conservative mic gains.
  /// Typical speech is -30 to -10 dBFS; ambient noise is -50 to -40.
  static const double speechThresholdDb = -40.0;

  /// Milliseconds of continuous silence after speech before auto-stopping.
  /// Set to 3500 ms to tolerate mid-sentence pauses common in children.
  static const int autoStopSilenceMs = 3500;

  /// Minimum cumulative speech duration (ms) required to consider the
  /// recording valid (filters out taps / bumps).
  static const int minSpeechDurationMs = 300;

  /// Minimum total recording elapsed time (ms) before auto-stop is allowed.
  /// Prevents cutting off users who are still forming their first sentence.
  static const int minRecordingBeforeAutoStopMs = 4000;

  // ── internal state ──────────────────────────────────────────────────

  bool _speechDetected = false;
  int _cumulativeSpeechMs = 0;
  int _silenceSinceMs = 0;
  int _totalElapsedMs = 0;

  /// Approximate interval between amplitude samples (set by caller).
  int _sampleIntervalMs = 200;

  // ── public API ──────────────────────────────────────────────────────

  /// Call this with each amplitude sample from
  /// `recorder.onAmplitudeChanged(interval)`.
  ///
  /// [dBFS] is the current amplitude in dBFS (negative values, where 0 is
  /// maximum loudness).
  /// [sampleIntervalMs] should match the Duration passed to
  /// `onAmplitudeChanged`.
  void update(double dBFS, {int sampleIntervalMs = 200}) {
    _sampleIntervalMs = sampleIntervalMs;
    _totalElapsedMs += _sampleIntervalMs;

    if (dBFS > speechThresholdDb) {
      // Speech detected in this sample.
      _cumulativeSpeechMs += _sampleIntervalMs;
      _silenceSinceMs = 0;

      if (_cumulativeSpeechMs >= minSpeechDurationMs && !_speechDetected) {
        _speechDetected = true;
        AppLogger.d(
          'SilenceDetector: Speech confirmed '
          '(${_cumulativeSpeechMs}ms cumulative)',
        );
      }
    } else {
      // Silence in this sample.
      if (_speechDetected) {
        _silenceSinceMs += _sampleIntervalMs;
      }
    }
  }

  /// Whether enough cumulative speech was detected to consider the
  /// recording worth sending.
  bool get speechDetected => _speechDetected;

  /// Whether the recording should be automatically stopped.
  /// Requires: speech was detected, silence has persisted for
  /// [autoStopSilenceMs], and the recording is at least
  /// [minRecordingBeforeAutoStopMs] old.
  bool get shouldAutoStop =>
      _speechDetected &&
      _silenceSinceMs >= autoStopSilenceMs &&
      _totalElapsedMs >= minRecordingBeforeAutoStopMs;

  /// Reset all state for a new recording session.
  void reset() {
    _speechDetected = false;
    _cumulativeSpeechMs = 0;
    _silenceSinceMs = 0;
    _totalElapsedMs = 0;
  }
}
