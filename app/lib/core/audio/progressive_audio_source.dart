import 'dart:async';
import 'dart:typed_data';
import 'package:just_audio/just_audio.dart';
import '../utils/logger.dart';

class LiveProgressiveAudioSource extends StreamAudioSource {
  final String _contentType;
  final StreamController<Uint8List> _liveController =
      StreamController<Uint8List>.broadcast();
  final List<Uint8List> _bufferedChunks = [];
  bool _closed = false;
  int _totalBytes = 0;

  LiveProgressiveAudioSource({required String contentType})
      : _contentType = contentType {
    AppLogger.d('LiveAudioSource: Created (contentType=$contentType)');
  }

  void addChunk(Uint8List chunk) {
    if (_closed || chunk.isEmpty) {
      AppLogger.w(
        'LiveAudioSource: addChunk skipped — '
        'closed=$_closed, chunkSize=${chunk.length}',
      );
      return;
    }
    final buffered = Uint8List.fromList(chunk);
    _totalBytes += buffered.length;
    _bufferedChunks.add(buffered);
    AppLogger.d(
      'LiveAudioSource: addChunk #${_bufferedChunks.length} '
      '(${buffered.length} bytes, total=$_totalBytes)',
    );
    _liveController.add(buffered);
  }

  Future<void> closeStream() async {
    if (_closed) return;
    _closed = true;
    AppLogger.i(
      'LiveAudioSource: Closing stream — '
      '${_bufferedChunks.length} chunks, $_totalBytes total bytes',
    );
    await _liveController.close();
  }

  @override
  Future<StreamAudioResponse> request([int? start, int? end]) {
    AppLogger.i(
      'LiveAudioSource: request(start=$start, end=$end) — '
      'contentType=$_contentType, '
      'bufferedChunks=${_bufferedChunks.length}, '
      'totalBytes=$_totalBytes, '
      'closed=$_closed',
    );
    if ((start ?? 0) > 0) {
      AppLogger.e('LiveAudioSource: Range request rejected (start=$start)');
      throw Exception('ProgressiveAudioSource does not support range requests');
    }
    final response = StreamAudioResponse(
      sourceLength: null,
      contentLength: null,
      offset: null,
      stream: _replayableStream(),
      contentType: _contentType,
    );
    AppLogger.i(
      'LiveAudioSource: Returning StreamAudioResponse — '
      'sourceLength=null, contentLength=null, offset=null',
    );
    return Future.value(response);
  }

  Stream<Uint8List> _replayableStream() async* {
    var index = 0;
    AppLogger.d('LiveAudioSource: _replayableStream started');
    final notifyController = StreamController<void>.broadcast();
    final subscription = _liveController.stream.listen(
      (_) {
        if (!notifyController.isClosed) {
          notifyController.add(null);
        }
      },
      onDone: () {
        AppLogger.d('LiveAudioSource: _liveController onDone fired');
        if (!notifyController.isClosed) {
          notifyController.close();
        }
      },
    );

    try {
      while (true) {
        while (index < _bufferedChunks.length) {
          final chunk = _bufferedChunks[index];
          AppLogger.d(
            'LiveAudioSource: Yielding chunk #${index + 1} '
            '(${chunk.length} bytes)',
          );
          yield chunk;
          index += 1;
        }
        if (_closed) {
          AppLogger.d(
            'LiveAudioSource: Stream closed after yielding $index chunks',
          );
          break;
        }

        try {
          await notifyController.stream.first;
        } catch (_) {
          AppLogger.d(
            'LiveAudioSource: notifyController stream ended, '
            'yielded $index chunks',
          );
          break;
        }
      }
    } finally {
      await subscription.cancel();
      if (!notifyController.isClosed) {
        await notifyController.close();
      }
    }
  }
}
