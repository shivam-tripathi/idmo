import 'dart:convert';
import 'dart:typed_data';
import '../api/api_client.dart';
import '../utils/logger.dart';

/// Service for text-to-speech synthesis
abstract class TTSService {
  /// Synthesize text to speech audio
  ///
  /// Returns audio bytes as Uint8List
  /// Throws exception if synthesis fails or text exceeds max length
  Future<Uint8List> synthesize(String text, {String? voice});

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
  Future<Uint8List> synthesize(String text, {String? voice}) async {
    // Validate text length on client side to avoid unnecessary API calls
    if (text.isEmpty) {
      throw Exception('Text cannot be empty');
    }

    if (text.length > 5000) {
      throw Exception('Text too long (max 5000 characters)');
    }

    try {
      AppLogger.d('Synthesizing TTS for ${text.length} chars');

      final response = await apiClient.post(
        '/api/v1/voice/tts/synthesize',
        data: {
          'text': text,
          if (voice != null) 'voice': voice,
        },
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

        // Decode base64 to bytes
        final audioBytes = base64Decode(audioBase64);

        AppLogger.i('TTS synthesis successful: ${audioBytes.length} bytes');

        return audioBytes;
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
