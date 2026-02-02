import 'package:app/core/utils/logger.dart';

/// Simple silence detector using amplitude-based voice activity detection
/// Detects when audio level drops below threshold for consecutive frames
class SilenceDetector {
  final int silenceDurationMs;
  final double silenceThreshold;
  final int sampleRate;

  DateTime? _lastAudioTime;
  bool _isSilent = true;

  SilenceDetector({
    this.silenceDurationMs = 1500,
    this.silenceThreshold = 0.01,
    this.sampleRate = 16000,
  });

  /// Check if audio buffer contains sound
  /// Returns true if silence is detected
  bool detectSilence(List<int> audioBuffer) {
    if (audioBuffer.isEmpty) return true;

    // Calculate RMS (Root Mean Square) amplitude
    double sum = 0;
    for (final sample in audioBuffer) {
      final normalized = sample / 32768.0;
      sum += normalized * normalized;
    }

    final rms = (sum / audioBuffer.length).toDouble();
    final amplitude = rms.abs();

    // Check if above threshold
    final hasSound = amplitude > silenceThreshold;

    if (hasSound) {
      _lastAudioTime = DateTime.now();
      _isSilent = false;
    } else {
      if (_lastAudioTime != null) {
        final silenceDuration = DateTime.now().difference(_lastAudioTime!);
        if (silenceDuration.inMilliseconds >= silenceDurationMs) {
          _isSilent = true;
          AppLogger.d('SilenceDetector: Silence detected (${silenceDuration.inMilliseconds}ms)');
        }
      }
    }

    return _isSilent;
  }

  /// Reset detector state
  void reset() {
    _lastAudioTime = null;
    _isSilent = true;
  }

  /// Get current state
  bool get isSilent => _isSilent;
}
