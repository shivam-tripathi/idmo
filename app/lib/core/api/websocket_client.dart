import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../utils/logger.dart';
import 'api_constants.dart';

/// WebSocket client for real-time streaming
class WebSocketClient {
  WebSocketChannel? _channel;
  StreamController<Map<String, dynamic>>? _controller;
  bool _isConnected = false;
  int _deltaCount = 0;
  String? _currentSessionId;
  String? _currentChildId;
  String? _currentCharacterId;
  String? _currentAuthToken;

  bool get isConnected => _isConnected;
  bool get isReady =>
      _isConnected &&
      _channel != null &&
      _controller != null &&
      !_controller!.isClosed;

  /// Connect to WebSocket
  Future<void> connect(
    String sessionId,
    String childId, {
    String? characterId,
    String? authToken,
    bool forceReconnect = false,
  }) async {
    if (_isConnected &&
        !forceReconnect &&
        _currentSessionId == sessionId &&
        _currentChildId == childId &&
        _currentCharacterId == characterId &&
        _currentAuthToken == authToken) {
      AppLogger.d('[WebSocket] Already connected');
      return;
    }

    try {
      if (_isConnected) {
        await disconnect();
      }

      _currentSessionId = sessionId;
      _currentChildId = childId;
      _currentCharacterId = characterId;
      _currentAuthToken = authToken;

      var wsUrl = ApiConstants.wsBaseUrl +
          ApiConstants.conversationWebSocket(sessionId, childId);
      
      if (characterId != null) {
        wsUrl += '&character_id=$characterId';
      }

      if (authToken != null && authToken.isNotEmpty) {
        final encodedToken = Uri.encodeQueryComponent(authToken);
        wsUrl += '&token=$encodedToken';
      }
      
      final wsUri = Uri.parse(wsUrl);
      final safeUri = wsUri.replace(
        queryParameters: {
          ...wsUri.queryParameters,
          if (wsUri.queryParameters.containsKey('token'))
            'token': '***REDACTED***',
        },
      );
      AppLogger.i('[WebSocket] Connecting to: $safeUri');

      
      _channel = WebSocketChannel.connect(Uri.parse(wsUrl));
      _controller = StreamController<Map<String, dynamic>>.broadcast();
      _isConnected = true;

      // Listen to WebSocket stream
      _channel!.stream.listen(
        (message) {
          try {
            final data = jsonDecode(message as String) as Map<String, dynamic>;
            
            // Only log important message types to keep console readable
            final type = data['type'];
            if (type == 'content_delta') {
              _deltaCount++;
              if (_deltaCount % 20 == 1) {
                AppLogger.d('[WebSocket] Received $_deltaCount deltas...');
              }
            } else {
              if (_deltaCount > 0) {
                AppLogger.d('[WebSocket] Received $_deltaCount total deltas');
                _deltaCount = 0;
              }
              AppLogger.d('[WebSocket] Received: $type');
            }
            
            _controller?.add(data);
          } catch (e) {
            AppLogger.e('[WebSocket] Error parsing message', e);
          }
        },
        onError: (error) {
          AppLogger.e('[WebSocket] Error', error);
          _isConnected = false;
          _controller?.addError(error);
        },
        onDone: () {
          AppLogger.i('[WebSocket] Connection closed');
          _isConnected = false;
          _controller?.close();
        },
      );

      AppLogger.i('[WebSocket] Connected successfully');
    } catch (e) {
      AppLogger.e('[WebSocket] Connection failed', e);
      _isConnected = false;
      rethrow;
    }
  }

  /// Send message through WebSocket
  void sendMessage(String content, {String? messageId}) {
    if (!_isConnected || _channel == null) {
      throw Exception('WebSocket not connected');
    }

    final message = jsonEncode({
      'type': 'message',
      'content': content,
      if (messageId != null) 'message_id': messageId,
    });

    AppLogger.d('[WebSocket] Sending message');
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

    AppLogger.i('[WebSocket] Disconnecting...');
    
    await _channel?.sink.close();
    await _controller?.close();
    
    _channel = null;
    _controller = null;
    _isConnected = false;
    _currentSessionId = null;
    _currentChildId = null;
    _currentCharacterId = null;
    _currentAuthToken = null;

    AppLogger.i('[WebSocket] Disconnected');
  }

  /// Auto-reconnect logic (optional)
  Future<void> reconnect(
    String sessionId,
    String childId, {
    String? characterId,
    String? authToken,
  }) async {
    await disconnect();
    await Future.delayed(const Duration(seconds: 2));
    await connect(
      sessionId,
      childId,
      characterId: characterId,
      authToken: authToken ?? _currentAuthToken,
      forceReconnect: true,
    );
  }
}
