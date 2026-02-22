import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import '../services/tts_service.dart';
import '../utils/logger.dart';
import 'pcm_stream_player.dart';

class ProgressiveTtsPlaybackResult {
  final Uint8List audioBytes;
  final String audioFormat;
  final int sampleRate;

  /// The PCM player used for streaming playback, if any. Callers can use
  /// [pcmPlayer.positionStream] for read-along highlighting. The player is
  /// still alive when this result is returned — the caller is responsible for
  /// disposing it after playback completes.
  final PcmStreamPlayer? pcmPlayer;

  const ProgressiveTtsPlaybackResult({
    required this.audioBytes,
    required this.audioFormat,
    required this.sampleRate,
    this.pcmPlayer,
  });
}

class ProgressiveTtsPlayback {
  static Future<ProgressiveTtsPlaybackResult> play({
    required TTSService ttsService,
    required AudioPlayer audioPlayer,
    required String text,
    required bool muted,
    void Function(Map<String, dynamic> alignment)? onAlignment,
    void Function(PcmStreamPlayer player)? onPcmPlayerReady,
  }) async {
    final bytesBuilder = BytesBuilder(copy: false);
    String lastAudioFormat = 'wav';
    int lastSampleRate = 24000;
    PcmStreamPlayer? pcmPlayer;
    bool playbackStarted = false;
    int chunkCount = 0;
    int totalBytes = 0;

    AppLogger.i('ProgressivePlayback: Starting synthesis, muted=$muted');

    try {
      await for (final event in ttsService.synthesizeStream(text)) {
        lastAudioFormat = event.audioFormat;
        lastSampleRate = event.sampleRate;

        if (event.alignment != null && onAlignment != null) {
          onAlignment(event.alignment!);
        }

        final chunk = event.audioChunk;
        if (chunk != null && chunk.isNotEmpty) {
          chunkCount++;
          totalBytes += chunk.length;
          bytesBuilder.add(chunk);

          // HTTP batch fallback: single complete WAV/MP3 file in one shot.
          // Play via just_audio file path — the bytes include headers.
          if (event.isFinal && !playbackStarted) {
            final audioBytes = bytesBuilder.toBytes();
            AppLogger.i(
              'ProgressivePlayback: Single-shot file playback — '
              '${audioBytes.length} bytes, format=$lastAudioFormat',
            );
            await _playFromBytes(
              audioPlayer, audioBytes, lastAudioFormat, muted,
            );
            playbackStarted = true;
            continue;
          }

          // Progressive streaming: raw PCM chunks from WebSocket.
          // Feed directly to PcmStreamPlayer (no WAV header in chunks).
          if (event.audioFormat == 'wav') {
            if (pcmPlayer == null) {
              pcmPlayer = PcmStreamPlayer(sampleRate: lastSampleRate);
              await pcmPlayer.init();
              AppLogger.i(
                'ProgressivePlayback: PcmStreamPlayer initialized '
                '(sampleRate=$lastSampleRate)',
              );
              onPcmPlayerReady?.call(pcmPlayer);
            }

            if (!muted) {
              pcmPlayer.addChunk(Uint8List.fromList(chunk));
            }

            if (!playbackStarted && !muted) {
              AppLogger.i(
                'ProgressivePlayback: Starting PCM playback on chunk #$chunkCount '
                '($totalBytes bytes so far)',
              );
              await pcmPlayer.play();
              playbackStarted = true;
            }
          } else {
            // Non-PCM progressive (shouldn't happen currently, but safe).
            if (event.isFinal) {
              final audioBytes = bytesBuilder.toBytes();
              AppLogger.i(
                'ProgressivePlayback: File-based playback — '
                '${audioBytes.length} bytes, format=$lastAudioFormat',
              );
              await _playFromBytes(
                audioPlayer, audioBytes, lastAudioFormat, muted,
              );
              playbackStarted = true;
            }
          }
        }

        // Close PCM stream on isFinal (which may arrive as a separate
        // event with no audio chunk).
        if (event.isFinal && pcmPlayer != null) {
          AppLogger.i(
            'ProgressivePlayback: PCM stream complete — '
            '$chunkCount chunks, $totalBytes bytes',
          );
          pcmPlayer.closeStream();
        }
      }
    } catch (e) {
      AppLogger.e('ProgressiveTtsPlayback: playback stream failed', e);
      await pcmPlayer?.dispose();
      rethrow;
    }

    // Wait for PCM playback to finish draining before returning.
    // NOTE: We do NOT dispose pcmPlayer here — the caller needs its
    // positionStream for read-along highlighting and is responsible for
    // disposing it after playback is complete.
    if (pcmPlayer != null && !muted) {
      AppLogger.i('ProgressivePlayback: Waiting for PCM drain...');
      try {
        await pcmPlayer.done.timeout(const Duration(seconds: 30));
      } catch (e) {
        AppLogger.w('ProgressivePlayback: PCM drain wait failed: $e');
      }
      AppLogger.i('ProgressivePlayback: PCM drain complete (caller owns disposal)');
    }

    return ProgressiveTtsPlaybackResult(
      audioBytes: bytesBuilder.takeBytes(),
      audioFormat: lastAudioFormat,
      sampleRate: lastSampleRate,
      pcmPlayer: pcmPlayer,
    );
  }

  /// Play complete audio bytes via a temp file (reliable across all platforms).
  static Future<void> _playFromBytes(
    AudioPlayer audioPlayer,
    Uint8List audioBytes,
    String audioFormat,
    bool muted,
  ) async {
    final tempDir = await getTemporaryDirectory();
    final extension = audioFormat == 'mp3' ? 'mp3' : 'wav';
    final tempPath = '${tempDir.path}/_tts_playback.$extension';
    final tempFile = File(tempPath);
    await tempFile.writeAsBytes(audioBytes, flush: true);
    await audioPlayer.setFilePath(tempPath);
    if (!muted) {
      unawaited(audioPlayer.play());
    }
  }
}
