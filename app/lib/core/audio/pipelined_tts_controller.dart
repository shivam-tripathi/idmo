import 'dart:async';
import 'dart:typed_data';
import '../../features/conversation/data/repositories/voice_config_repository.dart';
import '../utils/logger.dart';
import 'pcm_stream_player.dart';
import 'streaming_tts_service.dart';

/// Coordinates streaming LLM text into an already-open ElevenLabs TTS
/// WebSocket on phrase boundaries, enabling first-audio in ~1-2s instead
/// of waiting for the full LLM response.
class PipelinedTtsController {
  final VoiceConfigRepository _voiceConfigRepo;
  final String? _characterId;
  final bool muted;
  final void Function(Map<String, dynamic>? alignment)? onAlignment;
  final void Function(PcmStreamPlayer player)? onPcmPlayerReady;

  StreamingTTSService? _ttsService;
  PcmStreamPlayer? _pcmPlayer;
  bool _sessionStarted = false;
  bool _finished = false;
  bool _failed = false;
  int _sentLength = 0;
  String _sentText = '';
  String _latestAccumulatedText = '';

  /// Completes when the TTS WebSocket session is ready for input.
  Completer<void>? _sessionReadyCompleter;

  /// Collected raw PCM/audio bytes from all chunks for persistence.
  final BytesBuilder _audioBytes = BytesBuilder(copy: false);
  int _sampleRate = 24000;
  String _outputFormat = 'pcm_24000';

  /// Whether the pipelined session failed to start. If true, the caller
  /// should fall back to batch TTS on messageSuccess.
  bool get failed => _failed;

  static final RegExp _sentenceBoundary = RegExp(r'[.!?]\s');

  PipelinedTtsController({
    required VoiceConfigRepository voiceConfigRepo,
    String? characterId,
    this.muted = false,
    this.onAlignment,
    this.onPcmPlayerReady,
  })  : _voiceConfigRepo = voiceConfigRepo,
        _characterId = characterId;

  /// Called on each streaming state update with the full accumulated text.
  void onTextUpdate(String accumulatedText) {
    if (_failed || _finished) return;

    _latestAccumulatedText = accumulatedText;

    // Lazily start the TTS session on first non-empty update
    if (!_sessionStarted) {
      _sessionStarted = true;
      _sessionReadyCompleter = Completer<void>();
      _startSession().then((_) {
        // Session ready — drain any buffered text
        if (!_failed && !_finished) {
          _sendPhrases(_latestAccumulatedText);
        }
      });
      return; // Don't try to send yet — session not ready
    }

    // Only send if session is already ready
    if (_sessionReadyCompleter?.isCompleted ?? false) {
      _sendPhrases(accumulatedText);
    }
    // Otherwise, text is buffered in _latestAccumulatedText and will be
    // drained when _startSession completes.
  }

  /// Called when LLM response is complete. Flushes remaining text and
  /// closes the TTS input stream. Returns collected audio bytes (WAV)
  /// for persistence, or null if no audio was collected.
  Future<PipelinedTtsResult?> onComplete(String finalText) async {
    if (_failed || _finished) return null;
    _finished = true;

    // Wait for session to be ready before flushing
    if (_sessionReadyCompleter != null &&
        !_sessionReadyCompleter!.isCompleted) {
      try {
        await _sessionReadyCompleter!.future.timeout(
          const Duration(seconds: 10),
        );
      } catch (e) {
        AppLogger.w('PipelinedTts: Session never became ready: $e');
        return null;
      }
    }

    if (_failed) return null;

    if (_sentText.isNotEmpty && !finalText.startsWith(_sentText)) {
      _markFailed(
        'Final text diverged from pipelined prefix '
        '(sent=$_sentLength, final=${finalText.length})',
      );
      return null;
    }

    // Flush any remaining unsent text
    if (_sentLength < finalText.length) {
      final remaining = finalText.substring(_sentLength);
      if (remaining.isNotEmpty) {
        _ttsService?.feedText(remaining);
        _sentText += remaining;
        _sentLength = _sentText.length;
        AppLogger.d(
            'PipelinedTts: Flushed remaining ${remaining.length} chars');
      }
    }

    _ttsService?.finishInput();
    _pcmPlayer?.closeStream();
    AppLogger.i('PipelinedTts: Finished input, total sent=$_sentLength chars');

    // Wait for PCM playback to drain
    if (_pcmPlayer != null && !muted) {
      AppLogger.i('PipelinedTts: Waiting for PCM drain...');
      try {
        await _pcmPlayer!.done.timeout(const Duration(seconds: 30));
        AppLogger.i('PipelinedTts: PCM playback completed');
      } catch (e) {
        // This is expected if the page is disposed while playback is ongoing
        AppLogger.w(
            'PipelinedTts: PCM drain interrupted (likely disposed): $e');
        // Continue anyway to persist whatever audio was collected
      }
    }

    // Build result with collected audio
    final rawBytes = _audioBytes.takeBytes();
    if (rawBytes.isEmpty) {
      AppLogger.w('PipelinedTts: No audio bytes collected');
      return null;
    }

    // Wrap raw PCM in WAV header for persistence
    final wavBytes = _outputFormat.startsWith('pcm_')
        ? _wrapPcmAsWav(Uint8List.fromList(rawBytes), _sampleRate)
        : Uint8List.fromList(rawBytes);

    AppLogger.i('PipelinedTts: Completed with ${wavBytes.length} bytes');
    return PipelinedTtsResult(
      audioBytes: wavBytes,
      audioFormat: _outputFormat.startsWith('pcm_') ? 'wav' : 'mp3',
      sampleRate: _sampleRate,
    );
  }

  /// Dispose all resources. Safe to call multiple times.
  Future<void> dispose() async {
    _finished = true;
    // Don't call cancel() - dispose() handles cleanup without throwing errors
    _ttsService?.dispose();
    _ttsService = null;
    await _pcmPlayer?.dispose();
    _pcmPlayer = null;
    // Complete the session completer if still pending to unblock any waiters
    if (_sessionReadyCompleter != null &&
        !_sessionReadyCompleter!.isCompleted) {
      _sessionReadyCompleter!.complete();
    }
  }

  // -- Private --

  Future<void> _startSession() async {
    try {
      final token = await _voiceConfigRepo.getStreamingTTSToken(
        characterId: _characterId,
      );
      _ttsService = StreamingTTSService();
      _outputFormat = token.outputFormat;
      _sampleRate = _parseSampleRate(token.outputFormat);

      // Pipelined playback only supports PCM (PcmStreamPlayer).
      // For MP3 or other formats, fall back to batch TTS.
      if (!_outputFormat.startsWith('pcm_')) {
        AppLogger.i(
          'PipelinedTts: Output format $_outputFormat is not PCM, '
          'falling back to batch TTS',
        );
        _ttsService?.dispose();
        _ttsService = null;
        _failed = true;
        if (_sessionReadyCompleter != null &&
            !_sessionReadyCompleter!.isCompleted) {
          _sessionReadyCompleter!.completeError(
            StateError('Non-PCM format not supported for pipelined playback'),
          );
        }
        return;
      }

      await _ttsService!.startSession(
        token,
        onChunk: _onChunk,
      );

      // Consume asynchronous completion errors so they don't become unhandled
      // zone exceptions in pipelined mode (we don't await completion directly).
      final completionFuture = _ttsService!.completionFuture;
      if (completionFuture != null) {
        unawaited(
          completionFuture.catchError((error, stackTrace) {
            _markFailed('Streaming session failed: $error');
            return TTSAudioEvent(
              audioBytes: Uint8List(0),
              alignment: null,
              sampleRate: 24000,
              audioFormat: 'wav',
            );
          }),
        );
      }

      if (!muted) {
        _pcmPlayer = PcmStreamPlayer(sampleRate: _sampleRate);
        await _pcmPlayer!.init();
        await _pcmPlayer!.play();
        onPcmPlayerReady?.call(_pcmPlayer!);
      }

      AppLogger.i('PipelinedTts: Session started, format=$_outputFormat');
      _sessionReadyCompleter?.complete();
    } catch (e) {
      AppLogger.e('PipelinedTts: Failed to start session', e);
      _failed = true;
      _ttsService?.dispose();
      _ttsService = null;
      if (_sessionReadyCompleter != null &&
          !_sessionReadyCompleter!.isCompleted) {
        _sessionReadyCompleter!.completeError(e);
      }
    }
  }

  void _onChunk(TTSChunkEvent event) {
    // Collect audio bytes for persistence
    if (event.audioChunk != null && event.audioChunk!.isNotEmpty) {
      _audioBytes.add(event.audioChunk!);
      _pcmPlayer?.addChunk(event.audioChunk!);
    }

    // Forward alignment
    if (event.alignment != null) {
      onAlignment?.call(event.alignment);
    }
  }

  void _sendPhrases(String accumulatedText) {
    if (_ttsService == null || _failed) return;
    if (_sentLength > accumulatedText.length ||
        (_sentText.isNotEmpty && !accumulatedText.startsWith(_sentText))) {
      _markFailed(
        'Streaming text diverged from sent prefix '
        '(sent=$_sentLength, accumulated=${accumulatedText.length})',
      );
      return;
    }

    var unsent = accumulatedText.substring(_sentLength);
    while (unsent.isNotEmpty) {
      // 1. Try sentence boundary
      final match = _sentenceBoundary.firstMatch(unsent);
      if (match != null) {
        final phrase = unsent.substring(0, match.end);
        _ttsService!.feedText(phrase);
        _sentText += phrase;
        _sentLength = _sentText.length;
        AppLogger.d('PipelinedTts: Sent phrase (${phrase.length} chars)');
        unsent = accumulatedText.substring(_sentLength);
        continue;
      }

      // 2. If unsent > 80 chars, break at last space before 80
      if (unsent.length > 80) {
        final lastSpace = unsent.lastIndexOf(' ', 80);
        if (lastSpace > 0) {
          final phrase = unsent.substring(0, lastSpace + 1);
          _ttsService!.feedText(phrase);
          _sentText += phrase;
          _sentLength = _sentText.length;
          AppLogger.d(
              'PipelinedTts: Sent long phrase (${phrase.length} chars)');
          unsent = accumulatedText.substring(_sentLength);
          continue;
        }
      }

      // 3. Wait for more text
      break;
    }
  }

  void _markFailed(String reason) {
    if (_failed) return;
    _failed = true;
    AppLogger.w('PipelinedTts: $reason; cancelling pipelined session');
    _ttsService?.cancel();
    _pcmPlayer?.closeStream();
  }

  int _parseSampleRate(String outputFormat) {
    final parts = outputFormat.split('_');
    if (parts.length >= 2) {
      final rate = int.tryParse(parts[1]);
      if (rate != null) return rate;
    }
    return 24000;
  }

  /// Wrap raw PCM bytes as a WAV file (16-bit mono).
  static Uint8List _wrapPcmAsWav(Uint8List pcmData, int sampleRate) {
    const int numChannels = 1;
    const int bitsPerSample = 16;
    final int byteRate = sampleRate * numChannels * (bitsPerSample ~/ 8);
    const int blockAlign = numChannels * (bitsPerSample ~/ 8);
    final int dataSize = pcmData.length;
    final int fileSize = 36 + dataSize;

    final buffer = ByteData(44 + dataSize);

    // RIFF header
    buffer.setUint8(0, 0x52); // R
    buffer.setUint8(1, 0x49); // I
    buffer.setUint8(2, 0x46); // F
    buffer.setUint8(3, 0x46); // F
    buffer.setUint32(4, fileSize, Endian.little);
    buffer.setUint8(8, 0x57); // W
    buffer.setUint8(9, 0x41); // A
    buffer.setUint8(10, 0x56); // V
    buffer.setUint8(11, 0x45); // E

    // fmt chunk
    buffer.setUint8(12, 0x66); // f
    buffer.setUint8(13, 0x6D); // m
    buffer.setUint8(14, 0x74); // t
    buffer.setUint8(15, 0x20); // (space)
    buffer.setUint32(16, 16, Endian.little);
    buffer.setUint16(20, 1, Endian.little);
    buffer.setUint16(22, numChannels, Endian.little);
    buffer.setUint32(24, sampleRate, Endian.little);
    buffer.setUint32(28, byteRate, Endian.little);
    buffer.setUint16(32, blockAlign, Endian.little);
    buffer.setUint16(34, bitsPerSample, Endian.little);

    // data chunk
    buffer.setUint8(36, 0x64); // d
    buffer.setUint8(37, 0x61); // a
    buffer.setUint8(38, 0x74); // t
    buffer.setUint8(39, 0x61); // a
    buffer.setUint32(40, dataSize, Endian.little);

    final wavBytes = buffer.buffer.asUint8List();
    wavBytes.setRange(44, 44 + dataSize, pcmData);

    return wavBytes;
  }
}

/// Result returned by [PipelinedTtsController.onComplete] for audio persistence.
class PipelinedTtsResult {
  final Uint8List audioBytes;
  final String audioFormat;
  final int sampleRate;

  const PipelinedTtsResult({
    required this.audioBytes,
    required this.audioFormat,
    required this.sampleRate,
  });
}
