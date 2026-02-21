import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../utils/logger.dart';

/// Connection state for streaming STT
enum ConnectionState {
  disconnected,
  connecting,
  connected,
  reconnecting,
  failed,
}

/// ElevenLabs streaming STT service with auto-reconnection
///
/// Connects to ElevenLabs WebSocket API for real-time speech-to-text.
/// Supports token refresh and automatic reconnection with exponential backoff.
class StreamingSTTService {
  WebSocketChannel? _channel;
  final bool _useNativeElevenLabsSdk;

  StreamingSTTService({bool useNativeElevenLabsSdk = false})
      : _useNativeElevenLabsSdk = useNativeElevenLabsSdk;
  final _transcriptController = StreamController<TranscriptEvent>.broadcast();
  final _connectionStateController =
      StreamController<ConnectionState>.broadcast();

  ConnectionState _connectionState = ConnectionState.disconnected;
  DateTime? _tokenExpiry;
  String? _currentToken;
  String _modelId = 'scribe_v2_realtime'; // Fix #5: Store model ID for reconnection
  Function? _onTokenRefreshNeeded; // Fix #5: Store callback for token refresh chain
  int _reconnectAttempts = 0;
  Timer? _reconnectTimer;
  Timer? _tokenRefreshTimer;

  static const int _maxReconnectAttempts = 3;
  static const int _baseReconnectDelayMs = 1000; // 1 second
  static const int _maxReconnectDelayMs = 30000; // 30 seconds
  static const int _tokenRefreshBufferSeconds = 60; // Refresh 1 min before expiry

  /// Stream of transcript events (partial and committed)
  Stream<TranscriptEvent> get transcriptStream => _transcriptController.stream;

  /// Stream of connection state changes
  Stream<ConnectionState> get connectionStateStream =>
      _connectionStateController.stream;

  /// Check if currently connected
  bool get isConnected => _connectionState == ConnectionState.connected;

  /// Get current connection state
  ConnectionState get connectionState => _connectionState;

  /// Initialize WebSocket connection with token from backend
  Future<void> connect(
    String token, {
    String modelId = 'scribe_v2_realtime',
    int expiresIn = 900, // 15 minutes default
    Function? onTokenRefreshNeeded,
  }) async {
    try {
      if (_useNativeElevenLabsSdk) {
        AppLogger.w(
          'StreamingSTT: client_elevenlabs_sdk is enabled, but native SDK path is not integrated yet; using WebSocket fallback',
        );
      }
      _setConnectionState(ConnectionState.connecting);
      AppLogger.i('StreamingSTT: Connecting to ElevenLabs WebSocket...');

      _currentToken = token;
      _tokenExpiry = DateTime.now().add(Duration(seconds: expiresIn));
      _modelId = modelId; // Fix #5: Store for reconnection
      _onTokenRefreshNeeded = onTokenRefreshNeeded; // Fix #5: Store callback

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

      _setConnectionState(ConnectionState.connected);
      _reconnectAttempts = 0; // Reset on successful connection
      AppLogger.i('StreamingSTT: Connected successfully');

      // Schedule token refresh
      _scheduleTokenRefresh(onTokenRefreshNeeded);

      // Listen for messages from ElevenLabs
      _channel!.stream.listen(
        (message) => _handleMessage(message),
        onError: (error) {
          AppLogger.e('StreamingSTT: WebSocket error', error);
          _setConnectionState(ConnectionState.disconnected);
          _transcriptController.addError(error);

          // Attempt reconnection
          if (_reconnectAttempts < _maxReconnectAttempts) {
            _attemptReconnect(token, modelId, expiresIn, onTokenRefreshNeeded);
          } else {
            _setConnectionState(ConnectionState.failed);
          }
        },
        onDone: () {
          AppLogger.i('StreamingSTT: WebSocket connection closed');
          _setConnectionState(ConnectionState.disconnected);

          // Attempt reconnection if not intentional disconnect
          if (_connectionState != ConnectionState.failed &&
              _reconnectAttempts < _maxReconnectAttempts) {
            _attemptReconnect(token, modelId, expiresIn, onTokenRefreshNeeded);
          }
        },
      );
    } catch (e) {
      _setConnectionState(ConnectionState.failed);
      AppLogger.e('StreamingSTT: Failed to connect', e);
      throw Exception('Failed to connect to streaming STT: $e');
    }
  }

  /// Set connection state and notify listeners
  void _setConnectionState(ConnectionState state) {
    _connectionState = state;
    _connectionStateController.add(state);
  }

  /// Schedule token refresh before expiry
  void _scheduleTokenRefresh(Function? onTokenRefreshNeeded) {
    _tokenRefreshTimer?.cancel();

    if (_tokenExpiry == null || onTokenRefreshNeeded == null) return;

    final refreshTime = _tokenExpiry!.subtract(
      const Duration(seconds: _tokenRefreshBufferSeconds),
    );
    final delay = refreshTime.difference(DateTime.now());

    if (delay.isNegative) {
      AppLogger.w('StreamingSTT: Token already near expiry');
      return;
    }

    AppLogger.i(
      'StreamingSTT: Scheduling token refresh in ${delay.inSeconds} seconds',
    );

    _tokenRefreshTimer = Timer(delay, () async {
      AppLogger.i('StreamingSTT: Token refresh needed');
      try {
        await onTokenRefreshNeeded();
      } catch (e) {
        AppLogger.e('StreamingSTT: Token refresh failed', e);
      }
    });
  }

  /// Attempt to reconnect with exponential backoff
  void _attemptReconnect(
    String token,
    String modelId,
    int expiresIn,
    Function? onTokenRefreshNeeded,
  ) {
    _reconnectAttempts++;
    _setConnectionState(ConnectionState.reconnecting);

    // Calculate backoff delay with exponential increase
    final delayMs = (_baseReconnectDelayMs * (1 << (_reconnectAttempts - 1)))
        .clamp(0, _maxReconnectDelayMs);

    AppLogger.i(
      'StreamingSTT: Reconnection attempt $_reconnectAttempts/$_maxReconnectAttempts '
      'in ${delayMs}ms',
    );

    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(Duration(milliseconds: delayMs), () async {
      try {
        await connect(
          token,
          modelId: modelId,
          expiresIn: expiresIn,
          onTokenRefreshNeeded: onTokenRefreshNeeded,
        );
      } catch (e) {
        AppLogger.e('StreamingSTT: Reconnection attempt failed', e);
        if (_reconnectAttempts >= _maxReconnectAttempts) {
          _setConnectionState(ConnectionState.failed);
        }
      }
    });
  }

  /// Refresh token and reconnect
  Future<void> refreshToken(String newToken, {int expiresIn = 900}) async {
    AppLogger.i('StreamingSTT: Refreshing token');
    _currentToken = newToken;
    _tokenExpiry = DateTime.now().add(Duration(seconds: expiresIn));

    // Close existing connection
    _channel?.sink.close();

    // Fix #5: Reconnect with new token and preserved callback
    await connect(
      newToken,
      modelId: _modelId,
      expiresIn: expiresIn,
      onTokenRefreshNeeded: _onTokenRefreshNeeded,
    );
  }

  /// Stream audio chunk to ElevenLabs
  ///
  /// Audio should be PCM_16000 format (16-bit, 16kHz, mono)
  /// Chunks should be ~4-8KB for optimal latency
  void sendAudioChunk(Uint8List audioData) {
    if (_connectionState != ConnectionState.connected || _channel == null) {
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

  /// Parse WAV header to find the data chunk offset
  ///
  /// Returns the byte offset where PCM data starts, or 44 as fallback
  /// Bug #2 fix: Only read header region (64KB max) instead of entire file
  Future<int> _findWavDataOffset(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        AppLogger.w('StreamingSTT: File not found for header parsing');
        return 44; // Fallback
      }

      // Only read first 128KB - WAV headers are typically < 1KB
      // Even with extensive metadata, rarely exceeds 20KB
      // 128KB provides extra safety margin while avoiding multi-MB loads
      const maxHeaderSize = 128 * 1024; // 128KB
      final fileLength = await file.length();
      final bytesToRead = fileLength < maxHeaderSize ? fileLength : maxHeaderSize;

      final randomAccessFile = await file.open(mode: FileMode.read);
      final bytes = await randomAccessFile.read(bytesToRead);
      await randomAccessFile.close();

      if (bytes.length < 44) {
        AppLogger.w('StreamingSTT: File too small to be valid WAV');
        return 44;
      }

      // Check RIFF header
      final riff = String.fromCharCodes(bytes.sublist(0, 4));
      final wave = String.fromCharCodes(bytes.sublist(8, 12));
      if (riff != 'RIFF' || wave != 'WAVE') {
        AppLogger.w('StreamingSTT: Not a valid WAV file, using default offset');
        return 44;
      }

      // Search for "data" chunk by reading chunk headers
      int offset = 12; // After RIFF header
      while (offset + 8 <= bytes.length) {
        final chunkId = String.fromCharCodes(bytes.sublist(offset, offset + 4));
        final chunkSize = _readInt32LE(bytes, offset + 4);

        if (chunkId == 'data') {
          // Found data chunk, return offset after chunk header
          final dataOffset = offset + 8;
          AppLogger.i('StreamingSTT: Found data chunk at offset $dataOffset');
          return dataOffset;
        }

        // Skip to next chunk (RIFF chunks are padded to even byte boundaries)
        offset += 8 + chunkSize + (chunkSize.isOdd ? 1 : 0);
      }

      AppLogger.w('StreamingSTT: Data chunk not found, using default offset');
      return 44;
    } catch (e) {
      AppLogger.e('StreamingSTT: Error parsing WAV header', e);
      return 44; // Safe fallback
    }
  }

  /// Read 32-bit little-endian integer from byte array
  int _readInt32LE(List<int> bytes, int offset) {
    return bytes[offset] |
        (bytes[offset + 1] << 8) |
        (bytes[offset + 2] << 16) |
        (bytes[offset + 3] << 24);
  }

  /// Start streaming audio from a file source
  ///
  /// Reads file periodically and sends new chunks to ElevenLabs
  /// Returns a Timer that can be cancelled
  Timer? startFileStreaming({
    required String filePath,
    Duration chunkInterval = const Duration(milliseconds: 500),
    int chunkSize = 8192, // 8KB chunks
  }) {
    AppLogger.i('StreamingSTT: Starting file streaming from $filePath');

    int? lastReadPosition; // Will be set after parsing header
    bool headerParsed = false;

    final streamTimer = Timer.periodic(chunkInterval, (timer) async {
      try {
        final file = File(filePath);
        if (!await file.exists()) {
          AppLogger.w('StreamingSTT: File not found, stopping stream');
          timer.cancel();
          return;
        }

        // Parse WAV header on first run to find data offset
        if (!headerParsed) {
          final fileLength = await file.length();
          if (fileLength < 44) {
            // File still being written, wait for next interval
            return;
          }
          lastReadPosition = await _findWavDataOffset(filePath);
          headerParsed = true;
          AppLogger.i('StreamingSTT: Starting from offset $lastReadPosition');
        }

        final fileLength = await file.length();
        if (lastReadPosition! >= fileLength) {
          // No new data yet
          return;
        }

        // Read new data since last position
        final randomAccessFile = await file.open(mode: FileMode.read);
        await randomAccessFile.setPosition(lastReadPosition!);

        final remainingBytes = fileLength - lastReadPosition!;
        final bytesToRead = remainingBytes > chunkSize ? chunkSize : remainingBytes;

        final chunk = await randomAccessFile.read(bytesToRead);
        await randomAccessFile.close();

        if (chunk.isNotEmpty) {
          sendAudioChunk(Uint8List.fromList(chunk));
          lastReadPosition = lastReadPosition! + chunk.length;
          AppLogger.d(
            'StreamingSTT: Sent chunk of ${chunk.length} bytes, '
            'position: $lastReadPosition/$fileLength',
          );
        }
      } catch (e) {
        AppLogger.e('StreamingSTT: Error streaming file chunk', e);
      }
    });

    return streamTimer;
  }

  /// Signal end of audio stream
  ///
  /// Call this when recording is complete to get final transcript
  void commit() {
    if (!isConnected || _channel == null) {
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
    _setConnectionState(ConnectionState.disconnected);
    _reconnectTimer?.cancel();
    _tokenRefreshTimer?.cancel();
    _channel?.sink.close();
    _transcriptController.close();
    _connectionStateController.close();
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
