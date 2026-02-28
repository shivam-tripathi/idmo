import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../api/api_client.dart';
import '../audio/streaming_tts_service.dart';
import '../utils/logger.dart';
import '../../features/conversation/data/repositories/voice_config_repository.dart';

class TtsResult {
  final Uint8List audioBytes;
  final Map<String, dynamic>? alignment;
  final String audioFormat;
  final int sampleRate;

  const TtsResult({
    required this.audioBytes,
    required this.alignment,
    required this.audioFormat,
    required this.sampleRate,
  });
}

class TtsStreamEvent {
  final Uint8List? audioChunk;
  final Map<String, dynamic>? alignment;
  final bool isFinal;
  final String audioFormat;
  final int sampleRate;

  const TtsStreamEvent({
    required this.audioChunk,
    required this.alignment,
    required this.isFinal,
    required this.audioFormat,
    required this.sampleRate,
  });
}

/// Service for text-to-speech synthesis
abstract class TTSService {
  /// Synthesize text to speech audio
  ///
  /// Returns audio bytes as Uint8List
  /// Throws exception if synthesis fails or text exceeds max length
  Future<TtsResult> synthesize(String text, {String? voice});

  /// Get audio format (wav, mp3, etc.)
  String get audioFormat;

  /// Get sample rate of synthesized audio
  int get sampleRate;

  /// Notify the service about streaming TTS availability from voice config.
  /// Call this after fetching voice config to enable/disable streaming path.
  void updateStreamingAvailability(bool available);

  /// Synthesize and emit audio progressively when streaming is available.
  Stream<TtsStreamEvent> synthesizeStream(String text,
      {String? voice, String? characterId});
}

class TTSServiceImpl implements TTSService {
  final ApiClient apiClient;
  final VoiceConfigRepository voiceConfigRepository;

  String _audioFormat = 'wav';
  int _sampleRate = 24000;
  bool _streamingAvailable = false;
  StreamingTTSService? _streamingService;

  TTSServiceImpl({
    required this.apiClient,
    required this.voiceConfigRepository,
  });

  @override
  String get audioFormat => _audioFormat;

  @override
  int get sampleRate => _sampleRate;

  @override
  void updateStreamingAvailability(bool available) {
    _streamingAvailable = available;
    AppLogger.i('TTS: Streaming availability updated: $available');
  }

  @override
  Future<TtsResult> synthesize(String text,
      {String? voice, String? characterId}) async {
    // Validate text length on client side to avoid unnecessary API calls
    if (text.isEmpty) {
      throw Exception('Text cannot be empty');
    }

    if (text.length > 5000) {
      throw Exception('Text too long (max 5000 characters)');
    }

    // Try streaming first if available
    if (_streamingAvailable) {
      try {
        return await _synthesizeViaWebSocket(text, characterId: characterId);
      } catch (e) {
        if (characterId != null && _isVoiceNotFoundError(e)) {
          AppLogger.w(
            'Streaming TTS voice for characterId=$characterId not available; '
            'retrying with default backend voice',
          );
          try {
            return await _synthesizeViaWebSocket(text, characterId: null);
          } catch (retryError) {
            AppLogger.w(
              'Streaming TTS retry with default voice failed, falling back to HTTP: '
              '$retryError',
            );
          }
        }
        AppLogger.w('Streaming TTS failed, falling back to HTTP: $e');
      }
    }

    // Fallback: existing HTTP batch synthesis
    return _synthesizeViaHttp(text, voice: voice);
  }

  @override
  Stream<TtsStreamEvent> synthesizeStream(String text,
      {String? voice, String? characterId}) async* {
    if (_streamingAvailable) {
      try {
        yield* _synthesizeStreamViaWebSocket(text, characterId: characterId);
        return;
      } catch (e) {
        if (characterId != null && _isVoiceNotFoundError(e)) {
          AppLogger.w(
            'Streaming TTS voice for characterId=$characterId not available; '
            'retrying stream with default backend voice',
          );
          try {
            yield* _synthesizeStreamViaWebSocket(text, characterId: null);
            return;
          } catch (retryError) {
            AppLogger.w(
              'Streaming TTS retry stream with default voice failed, '
              'falling back to HTTP: $retryError',
            );
          }
        }
        AppLogger.w('Streaming TTS stream failed, falling back to HTTP: $e');
      }
    }

    final result = await _synthesizeViaHttp(text, voice: voice);
    yield TtsStreamEvent(
      audioChunk: result.audioBytes,
      alignment: result.alignment,
      isFinal: true,
      audioFormat: result.audioFormat,
      sampleRate: result.sampleRate,
    );
  }

  bool _isVoiceNotFoundError(Object error) {
    final text = error.toString();
    return text.contains('voice_id_does_not_exist');
  }

  /// Synthesize via ElevenLabs WebSocket (streaming path)
  Future<TtsResult> _synthesizeViaWebSocket(String text,
      {String? characterId}) async {
    AppLogger.d('TTS: Synthesizing via WebSocket for ${text.length} chars');

    // Get a fresh single-use token from the backend
    final token = await voiceConfigRepository.getStreamingTTSToken(
        characterId: characterId);

    // Create a fresh streaming service for this synthesis
    _streamingService?.dispose();
    _streamingService = StreamingTTSService();

    try {
      final event = await _streamingService!.synthesize(token, text);

      _audioFormat = event.audioFormat;
      _sampleRate = event.sampleRate;

      AppLogger.i(
        'TTS: WebSocket synthesis successful: ${event.audioBytes.length} bytes',
      );

      return TtsResult(
        audioBytes: event.audioBytes,
        alignment: event.alignment,
        audioFormat: _audioFormat,
        sampleRate: _sampleRate,
      );
    } finally {
      _streamingService?.dispose();
      _streamingService = null;
    }
  }

  Stream<TtsStreamEvent> _synthesizeStreamViaWebSocket(String text,
      {String? characterId}) {
    late final StreamController<TtsStreamEvent> controller;
    bool sentFinal = false;
    bool sentAudioChunk = false;

    Future<void> runSynthesis() async {
      try {
        final token = await voiceConfigRepository.getStreamingTTSToken(
            characterId: characterId);

        _streamingService?.dispose();
        _streamingService = StreamingTTSService();

        final finalEvent = await _streamingService!.synthesize(
          token,
          text,
          onChunk: (chunkEvent) {
            final hasChunk = chunkEvent.audioChunk?.isNotEmpty ?? false;
            if (hasChunk) {
              sentAudioChunk = true;
            }
            final skipFinalWithoutAudio =
                chunkEvent.isFinal && !hasChunk && !sentAudioChunk;
            if (!skipFinalWithoutAudio) {
              if (chunkEvent.isFinal) sentFinal = true;
              controller.add(TtsStreamEvent(
                audioChunk: chunkEvent.audioChunk,
                alignment: chunkEvent.alignment,
                isFinal: chunkEvent.isFinal,
                audioFormat: chunkEvent.audioFormat,
                sampleRate: chunkEvent.sampleRate,
              ));
            }
          },
        );

        _audioFormat = finalEvent.audioFormat;
        _sampleRate = finalEvent.sampleRate;

        if (!sentFinal) {
          if (!controller.isClosed) {
            controller.add(TtsStreamEvent(
              audioChunk: sentAudioChunk ? null : finalEvent.audioBytes,
              alignment: finalEvent.alignment,
              isFinal: true,
              audioFormat: finalEvent.audioFormat,
              sampleRate: finalEvent.sampleRate,
            ));
          }
        }
      } catch (e, st) {
        if (!controller.isClosed) {
          controller.addError(e, st);
        }
      } finally {
        if (!controller.isClosed) {
          await controller.close();
        }
        _streamingService?.dispose();
        _streamingService = null;
      }
    }

    controller = StreamController<TtsStreamEvent>(
      onListen: () {
        unawaited(runSynthesis());
      },
      onPause: () {
        _streamingService?.pause();
      },
      onResume: () {
        _streamingService?.resume();
      },
      onCancel: () {
        _streamingService?.cancel();
      },
    );

    return controller.stream;
  }

  /// Synthesize via HTTP POST to backend (batch path)
  Future<TtsResult> _synthesizeViaHttp(String text, {String? voice}) async {
    try {
      AppLogger.d('TTS: Synthesizing via HTTP for ${text.length} chars');

      final formData = FormData.fromMap({
        'text': text,
        if (voice != null) 'voice': voice,
      });

      final response = await apiClient.post(
        '/api/v1/voice/tts/synthesize',
        data: formData,
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;

        // Extract audio base64
        final audioBase64 = data['audio_base64'] as String?;
        if (audioBase64 == null || audioBase64.isEmpty) {
          throw Exception('No audio data received from server');
        }

        // Update format and sample rate from response
        _audioFormat = data['audio_format'] as String? ?? 'wav';
        _sampleRate = data['sample_rate'] as int? ?? 24000;
        final alignment = data['alignment'] as Map<String, dynamic>?;

        // Decode base64 to bytes
        final audioBytes = base64Decode(audioBase64);

        AppLogger.i(
            'TTS: HTTP synthesis successful: ${audioBytes.length} bytes');

        return TtsResult(
          audioBytes: audioBytes,
          alignment: alignment,
          audioFormat: _audioFormat,
          sampleRate: _sampleRate,
        );
      } else {
        throw Exception('TTS synthesis failed: ${response.statusCode}');
      }
    } on DioException catch (e) {
      final detail = e.response?.data;
      final detailText = detail?.toString() ?? e.message ?? '';
      final shouldRetryWithoutVoice =
          voice != null && detailText.contains('voice_id_does_not_exist');

      if (shouldRetryWithoutVoice) {
        AppLogger.w(
          'TTS: Voice $voice not found for current ElevenLabs account; '
          'retrying HTTP synthesis with default backend voice',
        );
        return _synthesizeViaHttp(text, voice: null);
      }

      AppLogger.e('TTS HTTP synthesis error', e);
      rethrow;
    } on Exception catch (e) {
      AppLogger.e('TTS HTTP synthesis error', e);
      rethrow;
    } catch (e) {
      AppLogger.e('Unexpected TTS HTTP synthesis error', e);
      throw Exception('TTS synthesis failed: $e');
    }
  }
}
