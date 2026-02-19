import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../utils/logger.dart';

/// ElevenLabs streaming STT service
///
/// Connects to ElevenLabs WebSocket API for real-time speech-to-text.
/// Requires a single-use token from backend.
class StreamingSTTService {
  WebSocketChannel? _channel;
  final _transcriptController = StreamController<TranscriptEvent>.broadcast();
  bool _isConnected = false;

  /// Stream of transcript events (partial and committed)
  Stream<TranscriptEvent> get transcriptStream => _transcriptController.stream;

  /// Check if currently connected
  bool get isConnected => _isConnected;

  /// Initialize WebSocket connection with token from backend
  Future<void> connect(String token, {String modelId = 'scribe_v2_realtime'}) async {
    try {
      AppLogger.i('StreamingSTT: Connecting to ElevenLabs WebSocket...');

      // Connect to ElevenLabs WebSocket
      _channel = WebSocketChannel.connect(
        Uri.parse('wss://api.elevenlabs.io/v1/speech-to-text/stream'),
      );

      // Send initial configuration
      _channel!.sink.add(jsonEncode({
        'token': token,
        'model_id': modelId,
        'include_timestamps': false,
      }));

      _isConnected = true;
      AppLogger.i('StreamingSTT: Connected successfully');

      // Listen for messages from ElevenLabs
      _channel!.stream.listen(
        (message) => _handleMessage(message),
        onError: (error) {
          AppLogger.e('StreamingSTT: WebSocket error', error);
          _isConnected = false;
          _transcriptController.addError(error);
        },
        onDone: () {
          AppLogger.i('StreamingSTT: WebSocket connection closed');
          _isConnected = false;
        },
      );
    } catch (e) {
      _isConnected = false;
      AppLogger.e('StreamingSTT: Failed to connect', e);
      throw Exception('Failed to connect to streaming STT: $e');
    }
  }

  /// Stream audio chunk to ElevenLabs
  ///
  /// Audio should be PCM_16000 format (16-bit, 16kHz, mono)
  /// Chunks should be ~4-8KB for optimal latency
  void sendAudioChunk(Uint8List audioData) {
    if (!_isConnected || _channel == null) {
      AppLogger.w('StreamingSTT: Cannot send audio - not connected');
      return;
    }

    try {
      final base64Audio = base64Encode(audioData);
      _channel!.sink.add(jsonEncode({
        'audio_base64': base64Audio,
      }));
    } catch (e) {
      AppLogger.e('StreamingSTT: Error sending audio chunk', e);
    }
  }

  /// Signal end of audio stream
  ///
  /// Call this when recording is complete to get final transcript
  void commit() {
    if (!_isConnected || _channel == null) {
      AppLogger.w('StreamingSTT: Cannot commit - not connected');
      return;
    }

    try {
      AppLogger.i('StreamingSTT: Committing audio stream');
      _channel!.sink.add(jsonEncode({
        'commit': true,
      }));
    } catch (e) {
      AppLogger.e('StreamingSTT: Error committing', e);
    }
  }

  /// Close connection and cleanup
  void dispose() {
    AppLogger.i('StreamingSTT: Disposing service');
    _isConnected = false;
    _channel?.sink.close();
    _transcriptController.close();
  }

  /// Handle incoming WebSocket messages
  void _handleMessage(dynamic message) {
    try {
      final data = jsonDecode(message as String) as Map<String, dynamic>;
      final type = data['type'] as String?;

      AppLogger.d('StreamingSTT: Received message type: $type');

      switch (type) {
        case 'SESSION_STARTED':
          AppLogger.i('StreamingSTT: Session started');
          break;

        case 'PARTIAL_TRANSCRIPT':
          final text = data['text'] as String? ?? '';
          AppLogger.d('StreamingSTT: Partial transcript: $text');
          _transcriptController.add(TranscriptEvent(
            text: text,
            isPartial: true,
            isFinal: false,
          ));
          break;

        case 'COMMITTED_TRANSCRIPT':
          final text = data['text'] as String? ?? '';
          AppLogger.i('StreamingSTT: Committed transcript: $text');
          _transcriptController.add(TranscriptEvent(
            text: text,
            isPartial: false,
            isFinal: true,
          ));
          break;

        case 'COMMITTED_TRANSCRIPT_WITH_TIMESTAMPS':
          final text = data['text'] as String? ?? '';
          AppLogger.i('StreamingSTT: Committed transcript with timestamps: $text');
          _transcriptController.add(TranscriptEvent(
            text: text,
            isPartial: false,
            isFinal: true,
          ));
          break;

        case 'ERROR':
          final errorMessage = data['message'] as String? ?? 'Unknown error';
          AppLogger.e('StreamingSTT: Error from server: $errorMessage');
          _transcriptController.addError(
            Exception('ElevenLabs error: $errorMessage'),
          );
          break;

        default:
          AppLogger.d('StreamingSTT: Unknown message type: $type');
      }
    } catch (e) {
      AppLogger.e('StreamingSTT: Error handling message', e);
      _transcriptController.addError(e);
    }
  }
}

/// Transcript event from streaming STT
class TranscriptEvent {
  /// The transcribed text
  final String text;

  /// True if this is a partial transcript (live, may change)
  final bool isPartial;

  /// True if this is the final committed transcript
  final bool isFinal;

  TranscriptEvent({
    required this.text,
    required this.isPartial,
    required this.isFinal,
  });

  @override
  String toString() {
    return 'TranscriptEvent(text: $text, isPartial: $isPartial, isFinal: $isFinal)';
  }
}
