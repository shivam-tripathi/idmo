import 'package:dio/dio.dart';
import '../../../../core/utils/logger.dart';

/// Voice configuration from backend
class VoiceConfig {
  final String sttProvider;
  final String ttsProvider;
  final bool streamingSttEnabled;
  final String? sttModel;
  final bool clientElevenlabsSdk;

  VoiceConfig({
    required this.sttProvider,
    required this.ttsProvider,
    required this.streamingSttEnabled,
    this.sttModel,
    this.clientElevenlabsSdk = false,
  });

  factory VoiceConfig.fromJson(Map<String, dynamic> json) {
    return VoiceConfig(
      sttProvider: json['stt_provider'] as String,
      ttsProvider: json['tts_provider'] as String,
      streamingSttEnabled: json['streaming_stt_enabled'] as bool,
      sttModel: json['stt_model'] as String?,
      clientElevenlabsSdk: (json['client_elevenlabs_sdk'] as bool?) ?? false,
    );
  }

  /// Check if streaming should be used
  bool get shouldUseStreaming =>
      streamingSttEnabled && sttProvider == 'elevenlabs';

  @override
  String toString() {
    return 'VoiceConfig(sttProvider: $sttProvider, ttsProvider: $ttsProvider, '
        'streamingSttEnabled: $streamingSttEnabled, sttModel: $sttModel, clientElevenlabsSdk: $clientElevenlabsSdk)';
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

  /// Get single-use streaming token for ElevenLabs WebSocket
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
}
