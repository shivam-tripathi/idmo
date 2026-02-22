import 'dart:async';
import 'dart:typed_data';
import 'package:just_audio/just_audio.dart';

class LiveProgressiveAudioSource extends StreamAudioSource {
  final String _contentType;
  final StreamController<Uint8List> _liveController =
      StreamController<Uint8List>.broadcast();
  final List<Uint8List> _bufferedChunks = [];
  bool _closed = false;

  LiveProgressiveAudioSource({required String contentType})
      : _contentType = contentType;

  void addChunk(Uint8List chunk) {
    if (_closed || chunk.isEmpty) return;
    final buffered = Uint8List.fromList(chunk);
    _bufferedChunks.add(buffered);
    _liveController.add(buffered);
  }

  Future<void> closeStream() async {
    if (_closed) return;
    _closed = true;
    await _liveController.close();
  }

  @override
  Future<StreamAudioResponse> request([int? start, int? end]) async {
    if ((start ?? 0) > 0) {
      throw Exception('ProgressiveAudioSource does not support range requests');
    }
    return StreamAudioResponse(
      sourceLength: null,
      contentLength: null,
      offset: start ?? 0,
      stream: _replayableStream(),
      contentType: _contentType,
    );
  }

  Stream<Uint8List> _replayableStream() async* {
    var index = 0;
    final notifyController = StreamController<void>.broadcast();
    final subscription = _liveController.stream.listen(
      (_) {
        if (!notifyController.isClosed) {
          notifyController.add(null);
        }
      },
      onDone: () {
        if (!notifyController.isClosed) {
          notifyController.close();
        }
      },
    );

    try {
      while (true) {
        while (index < _bufferedChunks.length) {
          yield _bufferedChunks[index];
          index += 1;
        }
        if (_closed) break;

        try {
          await notifyController.stream.first;
        } catch (_) {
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
