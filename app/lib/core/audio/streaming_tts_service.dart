import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../features/conversation/data/repositories/voice_config_repository.dart';
import '../utils/logger.dart';

/// Connection state for streaming TTS
enum TTSConnectionState {
  disconnected,
  connecting,
  connected,
  failed,
}

/// Audio event emitted when TTS synthesis completes
class TTSAudioEvent {
  /// Complete synthesized audio bytes
  final Uint8List audioBytes;

  /// Word-level alignment data compatible with ReadAlongText
  final Map<String, dynamic>? alignment;

  /// Sample rate of the audio
  final int sampleRate;
  final String audioFormat;

  const TTSAudioEvent({
    required this.audioBytes,
    this.alignment,
    required this.sampleRate,
    required this.audioFormat,
  });
}

class TTSChunkEvent {
  final Uint8List? audioChunk;
  final Map<String, dynamic>? alignment;
  final bool isFinal;
  final int sampleRate;
  final String audioFormat;

  const TTSChunkEvent({
    required this.audioChunk,
    required this.alignment,
    required this.isFinal,
    required this.sampleRate,
    required this.audioFormat,
  });
}

/// ElevenLabs streaming TTS service via WebSocket
///
/// Connects directly to ElevenLabs WebSocket API using single-use tokens.
/// Collects all audio chunks then assembles into WAV for playback.
/// Converts character-level alignment to word-level alignment.
class StreamingTTSService {
  static const Duration _synthesisTimeout = Duration(seconds: 30);

  WebSocketChannel? _channel;
  StreamSubscription? _subscription;

  final _audioController = StreamController<TTSAudioEvent>.broadcast();
  final _connectionStateController =
      StreamController<TTSConnectionState>.broadcast();

  TTSConnectionState _connectionState = TTSConnectionState.disconnected;
  final List<List<int>> _audioChunks = [];
  int _sampleRate = 24000;
  String _outputFormat = 'pcm_24000';
  void Function(TTSChunkEvent event)? _onChunk;

  // Character-level alignment collected across chunks with absolute timing.
  // ElevenLabs returns per-chunk relative times, so we track a cumulative
  // offset to convert them to absolute positions across the full audio.
  final List<String> _alignmentChars = [];
  final List<double> _alignmentCharStartTimesMs = [];
  final List<double> _alignmentCharEndTimesMs = [];
  double _chunkTimeOffsetMs = 0;
  bool _loggedAlignmentSkip = false;

  Completer<TTSAudioEvent>? _completionCompleter;

  /// Stream of completed audio events
  Stream<TTSAudioEvent> get audioStream => _audioController.stream;

  /// Stream of connection state changes
  Stream<TTSConnectionState> get connectionStateStream =>
      _connectionStateController.stream;

  /// Current connection state
  TTSConnectionState get connectionState => _connectionState;

  /// Whether currently connected
  bool get isConnected => _connectionState == TTSConnectionState.connected;

  /// Completion future for the active synthesis session (if any).
  /// Useful for callers that drive the session manually via startSession/feedText.
  Future<TTSAudioEvent>? get completionFuture => _completionCompleter?.future;

  /// Connect to ElevenLabs TTS WebSocket and synthesize text.
  ///
  /// Returns a Future that completes with the audio event when synthesis is done.
  /// Times out after 30 seconds if no final response is received.
  Future<TTSAudioEvent> synthesize(
    StreamingTTSToken token,
    String text, {
    void Function(TTSChunkEvent event)? onChunk,
  }) async {
    await startSession(token, onChunk: onChunk);
    feedText(text);
    finishInput();

    // Wait for complete audio or error, with timeout
    try {
      return await _completionCompleter!.future.timeout(
        _synthesisTimeout,
        onTimeout: () {
          AppLogger.e(
              'StreamingTTS: Synthesis timed out after ${_synthesisTimeout.inSeconds}s');
          _disconnect();
          throw TimeoutException(
            'StreamingTTS synthesis timed out',
            _synthesisTimeout,
          );
        },
      );
    } catch (e) {
      _setConnectionState(TTSConnectionState.failed);
      _disconnect();
      rethrow;
    }
  }

  /// Open a TTS WebSocket session. Must be called before [feedText].
  Future<void> startSession(
    StreamingTTSToken token, {
    void Function(TTSChunkEvent event)? onChunk,
  }) async {
    _reset();
    _completionCompleter = Completer<TTSAudioEvent>();
    _onChunk = onChunk;
    _outputFormat = token.outputFormat;
    _sampleRate = _parseSampleRate(token.outputFormat);
    await _connect(token);
  }

  /// Send a phrase of text for synthesis. Can be called multiple times
  /// after [startSession] and before [finishInput].
  void feedText(String phrase) {
    _sendText(phrase);
  }

  /// Signal that no more text will be sent. The WebSocket will flush
  /// remaining audio and emit the final chunk.
  void finishInput() {
    _finish();
  }

  /// Connect to ElevenLabs TTS WebSocket
  Future<void> _connect(StreamingTTSToken token) async {
    _setConnectionState(TTSConnectionState.connecting);
    AppLogger.i('StreamingTTS: Connecting to ElevenLabs WebSocket...');

    final rawVoiceId = token.voiceId;
    final trimmedVoiceId = rawVoiceId.trim();
    final hasWhitespace = rawVoiceId != trimmedVoiceId;
    final hasUppercase = rawVoiceId != rawVoiceId.toLowerCase();
    AppLogger.i(
      'StreamingTTS: voiceId diagnostics '
      '(raw=$rawVoiceId, len=${rawVoiceId.length}, '
      'trimmed=$trimmedVoiceId, hasWhitespace=$hasWhitespace, '
      'hasUppercase=$hasUppercase)',
    );
    if (hasWhitespace) {
      AppLogger.w(
        'StreamingTTS: voiceId contains leading/trailing whitespace. '
        'Using raw value as-is for URI path.',
      );
    }

    final uri = Uri.parse(
      'wss://api.elevenlabs.io/v1/text-to-speech/'
      '${token.voiceId}/stream-input'
      '?model_id=${token.modelId}'
      '&output_format=${token.outputFormat}'
      '&single_use_token=${token.token}',
    );

    AppLogger.i(
      'StreamingTTS: WS URI=$uri, '
      'voiceId=${token.voiceId}, '
      'modelId=${token.modelId}, '
      'outputFormat=${token.outputFormat}, '
      'tokenPrefix=${token.token.substring(0, 10)}...',
    );

    _channel = WebSocketChannel.connect(uri);

    // Wait for ready
    await _channel!.ready;

    // Send initialization message with voice settings
    final initPayload = {
      'text': ' ',
      'voice_settings': token.voiceSettings,
      'generation_config': {
        'chunk_length_schedule': [120, 160, 250, 290],
      },
    };
    AppLogger.i('StreamingTTS: Init payload=${jsonEncode(initPayload)}');
    _channel!.sink.add(jsonEncode(initPayload));

    _setConnectionState(TTSConnectionState.connected);
    AppLogger.i('StreamingTTS: Connected successfully');

    // Listen for audio chunks
    _subscription = _channel!.stream.listen(
      _handleMessage,
      onError: (error) {
        AppLogger.e('StreamingTTS: WebSocket error', error);
        _setConnectionState(TTSConnectionState.failed);
        if (_completionCompleter != null &&
            !_completionCompleter!.isCompleted) {
          _completionCompleter!.completeError(
            Exception('StreamingTTS WebSocket error: $error'),
          );
        }
      },
      onDone: () {
        AppLogger.i('StreamingTTS: WebSocket connection closed');
        _setConnectionState(TTSConnectionState.disconnected);
        // If we haven't received isFinal, emit what we have
        if (_completionCompleter != null &&
            !_completionCompleter!.isCompleted) {
          if (_audioChunks.isNotEmpty) {
            _emitComplete();
          } else {
            _completionCompleter!.completeError(
              Exception('StreamingTTS: Connection closed without audio'),
            );
          }
        }
      },
    );
  }

  /// Send text for synthesis
  void _sendText(String text) {
    if (_channel == null) return;
    AppLogger.d('StreamingTTS: Sending text (${text.length} chars)');
    _channel!.sink.add(jsonEncode({'text': text}));
  }

  /// Signal end of text input
  void _finish() {
    if (_channel == null) return;
    AppLogger.d('StreamingTTS: Sending finish signal');
    _channel!.sink.add(jsonEncode({'text': ''}));
  }

  /// Handle incoming WebSocket messages
  void _handleMessage(dynamic message) {
    try {
      final data = jsonDecode(message as String) as Map<String, dynamic>;

      // Log all top-level keys so we can see the full response shape
      AppLogger.d(
        'StreamingTTS: WS message keys=${data.keys.toList()}, '
        'isFinal=${data['isFinal']}, '
        'hasAudio=${data['audio'] != null}, '
        'hasAlignment=${data['normalizedAlignment'] != null || data['alignment'] != null}, '
        'error=${data['error']}',
      );

      if (data['audio'] != null) {
        final audioBase64 = data['audio'] as String;
        AppLogger.d(
          'StreamingTTS: audio base64 length=${audioBase64.length}, '
          'empty=${audioBase64.isEmpty}',
        );
        if (audioBase64.isNotEmpty) {
          final audioBytes = base64Decode(audioBase64);
          _audioChunks.add(audioBytes);
          AppLogger.i(
            'StreamingTTS: Chunk #${_audioChunks.length}: '
            '${audioBytes.length} bytes, '
            'format=$_outputFormat, '
            'emittedFormat=${_audioFormatName()}, '
            'sampleRate=$_sampleRate, '
            'progressiveEmit=${_shouldEmitProgressiveAudioChunk()}, '
            'onChunkWired=${_onChunk != null}',
          );
          if (_shouldEmitProgressiveAudioChunk()) {
            _onChunk?.call(TTSChunkEvent(
              audioChunk: audioBytes,
              alignment: null,
              isFinal: false,
              sampleRate: _sampleRate,
              audioFormat: _audioFormatName(),
            ));
          }
        }

        // Collect character-level alignment if present.
        // Use normalizedAlignment for best results, fall back to alignment.
        final alignmentData = data['normalizedAlignment'] ?? data['alignment'];
        if (alignmentData == null && _shouldEmitAlignment()) {
          AppLogger.d('StreamingTTS: Alignment data missing in chunk');
        } else if (_shouldEmitAlignment()) {
          _collectAlignment(alignmentData as Map<String, dynamic>);
          _onChunk?.call(TTSChunkEvent(
            audioChunk: null,
            alignment: _buildWordAlignment(),
            isFinal: false,
            sampleRate: _sampleRate,
            audioFormat: _audioFormatName(),
          ));
        } else if (!_loggedAlignmentSkip) {
          _loggedAlignmentSkip = true;
          AppLogger.i(
            'StreamingTTS: Skipping read-along alignment for $_outputFormat to avoid timing drift',
          );
        }

        if (data['isFinal'] == true) {
          AppLogger.i('StreamingTTS: Received final chunk');
          _onChunk?.call(TTSChunkEvent(
            audioChunk: null,
            alignment: _shouldEmitAlignment() ? _buildWordAlignment() : null,
            isFinal: true,
            sampleRate: _sampleRate,
            audioFormat: _audioFormatName(),
          ));
          _emitComplete();
          _disconnect();
        }
      } else if (data['error'] != null) {
        final error = data['error'] as String;
        AppLogger.e('StreamingTTS: Error from server: $error');
        if (_completionCompleter != null &&
            !_completionCompleter!.isCompleted) {
          _completionCompleter!
              .completeError(Exception('ElevenLabs TTS error: $error'));
        }
        _disconnect();
      }
    } catch (e) {
      AppLogger.e('StreamingTTS: Error handling message', e);
      if (_completionCompleter != null && !_completionCompleter!.isCompleted) {
        _completionCompleter!.completeError(e);
      }
    }
  }

  /// Collect character-level alignment data from a chunk.
  ///
  /// ElevenLabs returns per-chunk fields:
  ///   chars: ["H","e","l","l","o"]
  ///   charStartTimesMs: [0, 50, 100, ...]  (relative to this chunk)
  ///   charDurationsMs:  [50, 50, 60, ...]
  ///
  /// We convert to absolute start/end times across all chunks by tracking
  /// a cumulative time offset.
  void _collectAlignment(Map<String, dynamic> alignment) {
    try {
      final chars = (alignment['chars'] as List?)?.cast<String>() ?? [];
      final charStartTimesMs =
          (alignment['charStartTimesMs'] as List?)?.cast<num>() ?? [];
      final charDurationsMs =
          (alignment['charDurationsMs'] as List?)?.cast<num>() ?? [];

      if (chars.isEmpty ||
          charStartTimesMs.isEmpty ||
          charDurationsMs.isEmpty) {
        return;
      }
      if (_alignmentChars.isNotEmpty &&
          charStartTimesMs.first.toDouble().abs() > 5.0) {
        AppLogger.w(
          'StreamingTTS: Non-zero chunk alignment start '
          '(${charStartTimesMs.first}ms) may cause offset drift',
        );
      }

      for (int i = 0; i < chars.length; i++) {
        final startMs = (i < charStartTimesMs.length)
            ? charStartTimesMs[i].toDouble()
            : 0.0;
        final durationMs =
            (i < charDurationsMs.length) ? charDurationsMs[i].toDouble() : 0.0;

        _alignmentChars.add(chars[i]);
        _alignmentCharStartTimesMs.add(_chunkTimeOffsetMs + startMs);
        _alignmentCharEndTimesMs.add(_chunkTimeOffsetMs + startMs + durationMs);
      }

      // Advance offset: the next chunk's t=0 starts after this chunk ends.
      // Use the last character's absolute end time as the new offset.
      if (_alignmentCharEndTimesMs.isNotEmpty) {
        _chunkTimeOffsetMs = _alignmentCharEndTimesMs.last;
      }
    } catch (e) {
      AppLogger.w('StreamingTTS: Error collecting alignment: $e');
    }
  }

  /// Build word-level alignment from collected character-level data
  Map<String, dynamic>? _buildWordAlignment() {
    if (_alignmentChars.isEmpty) return null;

    try {
      final words = <String>[];
      final wordStartTimesMs = <double>[];
      final wordEndTimesMs = <double>[];

      final buffer = StringBuffer();
      int wordStartIdx = 0;

      for (int i = 0; i < _alignmentChars.length; i++) {
        final char = _alignmentChars[i];

        if (char == ' ' || char == '\n' || char == '\t') {
          // End of word
          if (buffer.isNotEmpty) {
            words.add(buffer.toString());
            wordStartTimesMs.add(_alignmentCharStartTimesMs[wordStartIdx]);
            wordEndTimesMs.add(_alignmentCharEndTimesMs[i - 1]);
            buffer.clear();
          }
          wordStartIdx = i + 1;
        } else {
          if (buffer.isEmpty) {
            wordStartIdx = i;
          }
          buffer.write(char);
        }
      }

      // Flush last word
      if (buffer.isNotEmpty) {
        words.add(buffer.toString());
        wordStartTimesMs.add(_alignmentCharStartTimesMs[wordStartIdx]);
        wordEndTimesMs
            .add(_alignmentCharEndTimesMs[_alignmentChars.length - 1]);
      }

      if (words.isEmpty) return null;

      return {
        'words': words,
        'start_times_ms': wordStartTimesMs,
        'end_times_ms': wordEndTimesMs,
      };
    } catch (e) {
      AppLogger.w('StreamingTTS: Error building word alignment: $e');
      return null;
    }
  }

  /// Emit the complete audio result
  void _emitComplete() {
    if (_completionCompleter == null || _completionCompleter!.isCompleted) {
      return;
    }

    final allBytes = _audioChunks.expand((c) => c).toList();
    AppLogger.i(
      'StreamingTTS: Assembling ${_audioChunks.length} chunks, '
      '${allBytes.length} total audio bytes',
    );

    final outputBytes = _outputFormat.startsWith('pcm_')
        ? _wrapPcmAsWav(Uint8List.fromList(allBytes), _sampleRate)
        : Uint8List.fromList(allBytes);

    // Build word-level alignment
    final alignment = _shouldEmitAlignment() ? _buildWordAlignment() : null;

    final event = TTSAudioEvent(
      audioBytes: outputBytes,
      alignment: alignment,
      sampleRate: _sampleRate,
      audioFormat: _audioFormatName(),
    );

    _audioController.add(event);
    _completionCompleter!.complete(event);
  }

  /// Wrap raw PCM bytes as a WAV file (16-bit mono)
  Uint8List _wrapPcmAsWav(Uint8List pcmData, int sampleRate) {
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
    buffer.setUint32(16, 16, Endian.little); // Subchunk1Size (PCM)
    buffer.setUint16(20, 1, Endian.little); // AudioFormat (PCM = 1)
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

    // Copy PCM data
    final wavBytes = buffer.buffer.asUint8List();
    wavBytes.setRange(44, 44 + dataSize, pcmData);

    return wavBytes;
  }

  /// Parse sample rate from ElevenLabs output format string
  int _parseSampleRate(String outputFormat) {
    // Formats: pcm_24000, mp3_44100_128
    final parts = outputFormat.split('_');
    if (parts.length >= 2) {
      final rate = int.tryParse(parts[1]);
      if (rate != null) return rate;
    }
    return 24000; // Default
  }

  String _audioFormatName() {
    if (_outputFormat.startsWith('pcm_')) return 'wav';
    if (_outputFormat.startsWith('mp3_')) return 'mp3';
    return _outputFormat.split('_').first;
  }

  bool _shouldEmitAlignment() {
    return _outputFormat.startsWith('pcm_');
  }

  bool _shouldEmitProgressiveAudioChunk() {
    return true;
  }

  void _setConnectionState(TTSConnectionState state) {
    _connectionState = state;
    _connectionStateController.add(state);
  }

  void _reset() {
    _audioChunks.clear();
    _alignmentChars.clear();
    _alignmentCharStartTimesMs.clear();
    _alignmentCharEndTimesMs.clear();
    _chunkTimeOffsetMs = 0;
    _loggedAlignmentSkip = false;
    _completionCompleter = null;
    _onChunk = null;
  }

  void _disconnect() {
    final subscription = _subscription;
    _subscription = null;
    if (subscription != null) {
      unawaited(
        subscription.cancel().catchError((error, stackTrace) {
          AppLogger.w('StreamingTTS: Subscription cancel warning: $error');
        }),
      );
    }

    final channel = _channel;
    _channel = null;
    if (channel != null) {
      try {
        unawaited(
          channel.sink.close().catchError((error, stackTrace) {
            AppLogger.w('StreamingTTS: Socket close warning: $error');
          }),
        );
      } catch (error) {
        AppLogger.w('StreamingTTS: Socket close threw synchronously: $error');
      }
    }
  }

  void pause() {
    _subscription?.pause();
  }

  void resume() {
    _subscription?.resume();
  }

  /// Clean up resources
  void dispose() {
    AppLogger.i('StreamingTTS: Disposing service');
    // Silent cancellation during disposal - don't throw errors
    _silentCancel();
    _audioController.close();
    _connectionStateController.close();
  }

  void cancel() {
    if (_completionCompleter != null && !_completionCompleter!.isCompleted) {
      _completionCompleter!
          .completeError(StateError('Streaming TTS synthesis cancelled'));
    }
    _disconnect();
  }

  /// Cancel without throwing errors - used during disposal
  void _silentCancel() {
    if (_completionCompleter != null && !_completionCompleter!.isCompleted) {
      // Don't complete with error during disposal - just cancel silently
      _completionCompleter!.complete(TTSAudioEvent(
        audioBytes: Uint8List(0),
        alignment: null,
        sampleRate: _sampleRate,
        audioFormat: _audioFormatName(),
      ));
    }
    _disconnect();
  }
}
