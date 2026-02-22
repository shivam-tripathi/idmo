import 'dart:async';
import 'dart:typed_data';
import 'package:just_audio/just_audio.dart';
import '../services/tts_service.dart';
import '../utils/logger.dart';
import 'progressive_audio_source.dart';

class ProgressiveTtsPlaybackResult {
  final Uint8List audioBytes;
  final String audioFormat;
  final int sampleRate;

  const ProgressiveTtsPlaybackResult({
    required this.audioBytes,
    required this.audioFormat,
    required this.sampleRate,
  });
}

class ProgressiveTtsPlayback {
  static Future<ProgressiveTtsPlaybackResult> play({
    required TTSService ttsService,
    required AudioPlayer audioPlayer,
    required String text,
    required bool muted,
    void Function(Map<String, dynamic> alignment)? onAlignment,
  }) async {
    LiveProgressiveAudioSource? audioSource;
    final bytesBuilder = BytesBuilder(copy: false);
    String lastAudioFormat = 'wav';
    int lastSampleRate = 24000;
    bool playbackInitialized = false;

    try {
      await for (final event in ttsService.synthesizeStream(text)) {
        lastAudioFormat = event.audioFormat;
        lastSampleRate = event.sampleRate;

        if (event.alignment != null && onAlignment != null) {
          onAlignment(event.alignment!);
        }

        final chunk = event.audioChunk;
        if (chunk != null && chunk.isNotEmpty) {
          bytesBuilder.add(chunk);
          audioSource ??= LiveProgressiveAudioSource(
            contentType: event.audioFormat == 'mp3' ? 'audio/mpeg' : 'audio/wav',
          );

          if (!playbackInitialized) {
            await audioPlayer.setAudioSource(audioSource);
            playbackInitialized = true;
            if (!muted) {
              unawaited(audioPlayer.play());
            }
          }
          audioSource.addChunk(chunk);
        }

        if (event.isFinal) {
          await audioSource?.closeStream();
        }
      }
    } catch (e) {
      AppLogger.e('ProgressiveTtsPlayback: playback stream failed', e);
      await audioSource?.closeStream();
      rethrow;
    }

    return ProgressiveTtsPlaybackResult(
      audioBytes: bytesBuilder.takeBytes(),
      audioFormat: lastAudioFormat,
      sampleRate: lastSampleRate,
    );
  }
}
