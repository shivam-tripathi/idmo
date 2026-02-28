import 'package:dio/dio.dart';
import '../../../../core/utils/logger.dart';

/// Voice configuration from backend
class VoiceConfig {
  final String sttProvider;
  final String ttsProvider;
  final bool streamingSttEnabled;
  final bool streamingTtsEnabled;
  final String? sttModel;
  final bool clientElevenlabsSdk;
  final String voiceProcessingMode;
  final bool llmAudioPassthroughEnabled;

  VoiceConfig({
    required this.sttProvider,
    required this.ttsProvider,
    required this.streamingSttEnabled,
    this.streamingTtsEnabled = false,
    this.sttModel,
    this.clientElevenlabsSdk = false,
    this.voiceProcessingMode = 'transcript_first',
    this.llmAudioPassthroughEnabled = false,
  });

  factory VoiceConfig.fromJson(Map<String, dynamic> json) {
    return VoiceConfig(
      sttProvider: json['stt_provider'] as String,
      ttsProvider: json['tts_provider'] as String,
      streamingSttEnabled: json['streaming_stt_enabled'] as bool,
      streamingTtsEnabled: (json['streaming_tts_enabled'] as bool?) ?? false,
      sttModel: json['stt_model'] as String?,
      clientElevenlabsSdk: (json['client_elevenlabs_sdk'] as bool?) ?? false,
      voiceProcessingMode:
          (json['voice_processing_mode'] as String?) ?? 'transcript_first',
      llmAudioPassthroughEnabled:
          (json['llm_audio_passthrough_enabled'] as bool?) ?? false,
    );
  }

  /// Check if streaming STT should be used
  bool get shouldUseStreaming =>
      streamingSttEnabled && sttProvider == 'elevenlabs';

  /// Check if streaming TTS should be used
  bool get shouldUseStreamingTts =>
      streamingTtsEnabled && ttsProvider == 'elevenlabs';

  /// Check if voice audio should be forwarded to backend/provider directly.
  bool get shouldUseAudioPassthrough =>
      llmAudioPassthroughEnabled ||
      voiceProcessingMode == 'llm_audio_passthrough';

  @override
  String toString() {
    return 'VoiceConfig(sttProvider: $sttProvider, ttsProvider: $ttsProvider, '
        'streamingSttEnabled: $streamingSttEnabled, streamingTtsEnabled: $streamingTtsEnabled, '
        'sttModel: $sttModel, clientElevenlabsSdk: $clientElevenlabsSdk, '
        'voiceProcessingMode: $voiceProcessingMode, '
        'llmAudioPassthroughEnabled: $llmAudioPassthroughEnabled)';
  }
}

/// Streaming STT token response
class StreamingToken {
  final String token;
  final int expiresIn;
  final String model;

  StreamingToken({
    required this.token,
    required this.expiresIn,
    required this.model,
  });

  factory StreamingToken.fromJson(Map<String, dynamic> json) {
    return StreamingToken(
      token: json['token'] as String,
      expiresIn: json['expires_in'] as int,
      model: json['model'] as String,
    );
  }

  @override
  String toString() {
    return 'StreamingToken(token: ${token.substring(0, 10)}..., '
        'expiresIn: $expiresIn, model: $model)';
  }
}

/// Streaming TTS token response with all TTS config from backend
class StreamingTTSToken {
  final String token;
  final int expiresIn;
  final String voiceId;
  final String modelId;
  final String outputFormat;
  final bool alignmentSupported;
  final Map<String, dynamic> voiceSettings;

  StreamingTTSToken({
    required this.token,
    required this.expiresIn,
    required this.voiceId,
    required this.modelId,
    required this.outputFormat,
    required this.alignmentSupported,
    required this.voiceSettings,
  });

  factory StreamingTTSToken.fromJson(Map<String, dynamic> json) {
    return StreamingTTSToken(
      token: json['token'] as String,
      expiresIn: json['expires_in'] as int,
      voiceId: json['voice_id'] as String,
      modelId: json['model_id'] as String,
      outputFormat: json['output_format'] as String,
      alignmentSupported: (json['alignment_supported'] as bool?) ??
          (json['output_format'] as String).startsWith('pcm_'),
      voiceSettings: Map<String, dynamic>.from(json['voice_settings'] as Map),
    );
  }

  @override
  String toString() {
    return 'StreamingTTSToken(token: ${token.substring(0, 10)}..., '
        'expiresIn: $expiresIn, voiceId: $voiceId, modelId: $modelId, '
        'outputFormat: $outputFormat, alignmentSupported: $alignmentSupported)';
  }
}

/// Repository for voice configuration and streaming tokens
class VoiceConfigRepository {
  final Dio dio;

  VoiceConfigRepository({required this.dio});

  /// Get voice configuration from backend
  ///
  /// Returns configuration including whether streaming STT is enabled
  Future<VoiceConfig> getVoiceConfig() async {
    try {
      AppLogger.i('VoiceConfig: Fetching config from backend');

      final response = await dio.get('/api/v1/voice/config');

      if (response.statusCode == 200) {
        final config = VoiceConfig.fromJson(response.data);
        AppLogger.i('VoiceConfig: Retrieved config: $config');
        return config;
      } else {
        throw Exception('Failed to load voice config: ${response.statusCode}');
      }
    } on DioException catch (e) {
      AppLogger.e('VoiceConfig: Dio error fetching config', e);
      throw Exception('Network error fetching voice config: ${e.message}');
    } catch (e) {
      AppLogger.e('VoiceConfig: Error fetching config', e);
      throw Exception('Error fetching voice config: $e');
    }
  }

  /// Get single-use streaming token for ElevenLabs STT WebSocket
  ///
  /// Token expires after 15 minutes
  Future<StreamingToken> getStreamingToken() async {
    try {
      AppLogger.i('VoiceConfig: Fetching streaming STT token');

      final response = await dio.get('/api/v1/voice/streaming-stt-token');

      if (response.statusCode == 200) {
        final token = StreamingToken.fromJson(response.data);
        AppLogger.i('VoiceConfig: Retrieved streaming token: $token');
        return token;
      } else {
        throw Exception(
            'Failed to get streaming token: ${response.statusCode}');
      }
    } on DioException catch (e) {
      AppLogger.e('VoiceConfig: Dio error fetching token', e);
      throw Exception('Network error fetching streaming token: ${e.message}');
    } catch (e) {
      AppLogger.e('VoiceConfig: Error fetching token', e);
      throw Exception('Error fetching streaming token: $e');
    }
  }

  /// Get single-use streaming token for ElevenLabs TTS WebSocket
  ///
  /// Returns token + all TTS config (voice, model, format, settings).
  /// Token expires after 15 minutes but is single-use.
  Future<StreamingTTSToken> getStreamingTTSToken({String? characterId}) async {
    try {
      AppLogger.i(
        'VoiceConfig: Fetching streaming TTS token '
        '(characterId=$characterId)',
      );

      final queryParams = {
        if (characterId != null) 'character_id': characterId,
      };

      final response = await dio.get(
        '/api/v1/voice/streaming-tts-token',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final rawVoiceId = response.data['voice_id'] as String?;
        final trimmedRawVoiceId = rawVoiceId?.trim();
        AppLogger.i(
          'VoiceConfig: Raw streaming TTS token voice_id '
          '(raw=$rawVoiceId, len=${rawVoiceId?.length}, '
          'trimmed=$trimmedRawVoiceId, '
          'hasWhitespace=${rawVoiceId != null && rawVoiceId != trimmedRawVoiceId})',
        );

        final token = StreamingTTSToken.fromJson(response.data);
        AppLogger.i(
          'VoiceConfig: Retrieved streaming TTS token: $token '
          '(characterId=$characterId, tokenVoiceId=${token.voiceId}, '
          'tokenVoiceIdLen=${token.voiceId.length})',
        );
        if (!token.alignmentSupported) {
          AppLogger.i(
            'VoiceConfig: Read-along alignment disabled for output format ${token.outputFormat}',
          );
        }
        return token;
      } else {
        throw Exception(
            'Failed to get streaming TTS token: ${response.statusCode}');
      }
    } on DioException catch (e) {
      AppLogger.e('VoiceConfig: Dio error fetching TTS token', e);
      throw Exception(
          'Network error fetching streaming TTS token: ${e.message}');
    } catch (e) {
      AppLogger.e('VoiceConfig: Error fetching TTS token', e);
      throw Exception('Error fetching streaming TTS token: $e');
    }
  }
}
