import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'api_constants.dart';

/// WebSocket client for real-time streaming
class WebSocketClient {
  WebSocketChannel? _channel;
  StreamController<Map<String, dynamic>>? _controller;
  bool _isConnected = false;

  bool get isConnected => _isConnected;

  /// Connect to WebSocket
  Future<void> connect(String sessionId, String childId) async {
    if (_isConnected) {
      print('[WebSocket] Already connected');
      return;
    }

    try {
      final wsUrl = ApiConstants.wsBaseUrl +
          ApiConstants.conversationWebSocket(sessionId, childId);
      
      print('[WebSocket] Connecting to: $wsUrl');
      
      _channel = WebSocketChannel.connect(Uri.parse(wsUrl));
      _controller = StreamController<Map<String, dynamic>>.broadcast();
      _isConnected = true;

      // Listen to WebSocket stream
      _channel!.stream.listen(
        (message) {
          print('[WebSocket] Received: $message');
          try {
            final data = jsonDecode(message as String) as Map<String, dynamic>;
            _controller?.add(data);
          } catch (e) {
            print('[WebSocket] Error parsing message: $e');
          }
        },
        onError: (error) {
          print('[WebSocket] Error: $error');
          _isConnected = false;
          _controller?.addError(error);
        },
        onDone: () {
          print('[WebSocket] Connection closed');
          _isConnected = false;
          _controller?.close();
        },
      );

      print('[WebSocket] Connected successfully');
    } catch (e) {
      print('[WebSocket] Connection failed: $e');
      _isConnected = false;
      rethrow;
    }
  }

  /// Send message through WebSocket
  void sendMessage(String content) {
    if (!_isConnected || _channel == null) {
      throw Exception('WebSocket not connected');
    }

    final message = jsonEncode({
      'type': 'message',
      'content': content,
    });

    print('[WebSocket] Sending: $message');
    _channel!.sink.add(message);
  }

  /// Send ping to keep connection alive
  void sendPing() {
    if (!_isConnected || _channel == null) {
      return;
    }

    final ping = jsonEncode({'type': 'ping'});
    _channel!.sink.add(ping);
  }

  /// Get stream of messages
  Stream<Map<String, dynamic>>? get stream => _controller?.stream;

  /// Disconnect from WebSocket
  Future<void> disconnect() async {
    if (!_isConnected) {
      return;
    }

    print('[WebSocket] Disconnecting...');
    
    await _channel?.sink.close();
    await _controller?.close();
    
    _channel = null;
    _controller = null;
    _isConnected = false;

    print('[WebSocket] Disconnected');
  }

  /// Auto-reconnect logic (optional)
  Future<void> reconnect(String sessionId, String childId) async {
    await disconnect();
    await Future.delayed(const Duration(seconds: 2));
    await connect(sessionId, childId);
  }
}
