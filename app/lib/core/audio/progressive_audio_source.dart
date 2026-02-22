import 'dart:async';
import 'dart:typed_data';
import 'package:just_audio/just_audio.dart';

class LiveProgressiveAudioSource extends StreamAudioSource {
  final String _contentType;
  final StreamController<List<int>> _controller = StreamController<List<int>>();
  bool _closed = false;

  LiveProgressiveAudioSource({required String contentType})
      : _contentType = contentType;

  void addChunk(Uint8List chunk) {
    if (_closed || chunk.isEmpty) return;
    _controller.add(chunk);
  }

  Future<void> closeStream() async {
    if (_closed) return;
    _closed = true;
    await _controller.close();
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
      stream: _controller.stream.map((chunk) => Uint8List.fromList(chunk)),
      contentType: _contentType,
    );
  }
}
