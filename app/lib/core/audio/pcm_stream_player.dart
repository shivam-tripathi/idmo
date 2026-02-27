import 'dart:async';
import 'dart:typed_data';
import 'package:flutter_pcm_sound/flutter_pcm_sound.dart';
import '../utils/logger.dart';

/// Low-latency PCM audio player that feeds raw 16-bit samples directly to the
/// platform audio API, bypassing HTTP proxies and file I/O.
class PcmStreamPlayer {
  final int sampleRate;
  bool _initialized = false;
  bool _playing = false;
  bool _disposed = false;

  /// Queued PCM chunks waiting to be fed to the platform.
  final List<Uint8List> _pendingChunks = [];
  int _totalFedBytes = 0;
  int _totalFedFrames = 0;
  int _chunksFed = 0;
  bool _streamClosed = false;
  Completer<void>? _doneCompleter;

  /// Broadcasts the estimated playback position.
  final StreamController<Duration> _positionController =
      StreamController<Duration>.broadcast();

  /// Stream of the current playback position, updated each time the platform
  /// requests more audio data (i.e. on every feed callback).
  Stream<Duration> get positionStream => _positionController.stream;

  PcmStreamPlayer({required this.sampleRate});

  /// Initialize the platform audio output.
  Future<void> init() async {
    if (_initialized) return;
    AppLogger.i(
      'PcmStreamPlayer: init (sampleRate=$sampleRate, mono 16-bit)',
    );
    await FlutterPcmSound.setup(
      sampleRate: sampleRate,
      channelCount: 1,
    );
    // Low threshold for minimum latency — request more data as soon as
    // the platform buffer drops below ~100ms worth of audio.
    await FlutterPcmSound.setFeedThreshold(sampleRate ~/ 10);
    FlutterPcmSound.setFeedCallback(_onFeed);
    _initialized = true;
  }

  /// Add a raw PCM chunk (16-bit little-endian mono) for playback.
  void addChunk(Uint8List pcmBytes) {
    if (_disposed) return;
    AppLogger.d(
      'PcmStreamPlayer: addChunk ${pcmBytes.length} bytes '
      '(pending=${_pendingChunks.length})',
    );
    _pendingChunks.add(pcmBytes);
    // If we're already playing, try to drain immediately.
    if (_playing) {
      _drainPending();
    }
  }

  /// Start playback. Call after init() and after adding the first chunk.
  Future<void> play() async {
    if (_disposed || _playing) return;
    _playing = true;
    _doneCompleter = Completer<void>();
    AppLogger.i('PcmStreamPlayer: play() — draining ${_pendingChunks.length} pending chunks');
    _drainPending();
    // Kick the platform in case feed callback hasn't fired yet.
    FlutterPcmSound.start();
  }

  /// Signal that no more chunks will be added.
  void closeStream() {
    AppLogger.i(
      'PcmStreamPlayer: closeStream — '
      'fed $_chunksFed chunks, $_totalFedFrames frames, '
      '$_totalFedBytes bytes',
    );
    _streamClosed = true;
  }

  /// Future that completes when all audio has been fed and played.
  Future<void> get done => _doneCompleter?.future ?? Future.value();

  void _onFeed(int remainingFrames) {
    if (_disposed) return;
    AppLogger.d(
      'PcmStreamPlayer: _onFeed(remainingFrames=$remainingFrames, '
      'pending=${_pendingChunks.length}, closed=$_streamClosed)',
    );

    // Estimate the current playback position from frames already consumed by
    // the platform minus those still buffered.
    final playedFrames = (_totalFedFrames - remainingFrames).clamp(0, _totalFedFrames);
    final positionUs = (playedFrames * 1000000) ~/ sampleRate;
    if (!_positionController.isClosed) {
      _positionController.add(Duration(microseconds: positionUs));
    }

    _drainPending();

    if (_streamClosed && _pendingChunks.isEmpty) {
      AppLogger.i(
        'PcmStreamPlayer: All audio fed. '
        'Total: $_chunksFed chunks, $_totalFedFrames frames, '
        '$_totalFedBytes bytes',
      );
      if (_doneCompleter != null && !_doneCompleter!.isCompleted) {
        _doneCompleter!.complete();
      }
    }
  }

  void _drainPending() {
    while (_pendingChunks.isNotEmpty) {
      final chunk = _pendingChunks.removeAt(0);
      _feedRawBytes(chunk);
    }
  }

  void _feedRawBytes(Uint8List pcmBytes) {
    // Convert raw bytes to PcmArrayInt16.
    // pcmBytes is 16-bit LE mono, so 2 bytes per sample.
    final sampleCount = pcmBytes.length ~/ 2;
    final byteData = ByteData.sublistView(pcmBytes);
    final samples = List<int>.generate(
      sampleCount,
      (i) => byteData.getInt16(i * 2, Endian.little),
    );
    _chunksFed++;
    _totalFedBytes += pcmBytes.length;
    _totalFedFrames += sampleCount;
    AppLogger.d(
      'PcmStreamPlayer: Fed chunk #$_chunksFed — '
      '$sampleCount samples (${pcmBytes.length} bytes)',
    );
    FlutterPcmSound.feed(PcmArrayInt16.fromList(samples));
  }

  /// Release platform resources.
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _playing = false;
    AppLogger.i('PcmStreamPlayer: dispose');
    FlutterPcmSound.setFeedCallback(null);
    await FlutterPcmSound.release();
    await _positionController.close();
    // Complete the done future silently during disposal - don't throw errors
    if (_doneCompleter != null && !_doneCompleter!.isCompleted) {
      _doneCompleter!.complete();
    }
  }

  /// Pause the current playback.
  void setVolume(double volume) {
    // flutter_pcm_sound doesn't have volume control;
    // this is a no-op stub for API compatibility.
  }
}
