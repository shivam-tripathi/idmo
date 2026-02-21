import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../api/api_client.dart';
import '../utils/logger.dart';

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
}

class TTSServiceImpl implements TTSService {
  final ApiClient apiClient;

  String _audioFormat = 'wav';
  int _sampleRate = 24000;

  TTSServiceImpl({required this.apiClient});

  @override
  String get audioFormat => _audioFormat;

  @override
  int get sampleRate => _sampleRate;

  @override
  Future<TtsResult> synthesize(String text, {String? voice}) async {
    // Validate text length on client side to avoid unnecessary API calls
    if (text.isEmpty) {
      throw Exception('Text cannot be empty');
    }

    if (text.length > 5000) {
      throw Exception('Text too long (max 5000 characters)');
    }

    try {
      AppLogger.d('Synthesizing TTS for ${text.length} chars');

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

        AppLogger.i('TTS synthesis successful: ${audioBytes.length} bytes');

        return TtsResult(
          audioBytes: audioBytes,
          alignment: alignment,
          audioFormat: _audioFormat,
          sampleRate: _sampleRate,
        );
      } else {
        throw Exception('TTS synthesis failed: ${response.statusCode}');
      }
    } on Exception catch (e) {
      AppLogger.e('TTS synthesis error', e);
      rethrow;
    } catch (e) {
      AppLogger.e('Unexpected TTS synthesis error', e);
      throw Exception('TTS synthesis failed: $e');
    }
  }
}
