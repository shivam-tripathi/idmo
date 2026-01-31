import 'dart:async';
import 'dart:convert';
import '../../../../core/api/api_client.dart';
import '../../../../core/api/api_constants.dart';
import '../../../../core/api/websocket_client.dart';
import '../../../../core/error/exceptions.dart';
import '../models/message_model.dart';
import '../models/agent_response_model.dart';

abstract class ConversationRemoteDataSource {
  /// Create a new conversation session
  Future<String> createSession(String childId);

  /// Send message via REST API (non-streaming)
  Future<AgentResponseModel> sendMessageRest({
    required String sessionId,
    required String childId,
    required String message,
  });

  /// Send message via WebSocket (streaming)
  Stream<AgentResponseModel> sendMessageStream({
    required String sessionId,
    required String childId,
    required String message,
  });

  /// Get conversation history
  Future<List<MessageModel>> getHistory({
    required String sessionId,
    int? limit,
  });

  /// Delete session
  Future<void> deleteSession(String sessionId, String childId);
}

class ConversationRemoteDataSourceImpl implements ConversationRemoteDataSource {
  final ApiClient apiClient;
  final WebSocketClient webSocketClient;

  ConversationRemoteDataSourceImpl({
    required this.apiClient,
    required this.webSocketClient,
  });

  @override
  Future<String> createSession(String childId) async {
    try {
      final response = await apiClient.post(
        ApiConstants.conversationSession,
        queryParameters: {'child_id': childId},
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        return data['session_id'] as String;
      } else {
        throw ServerException('Failed to create session: ${response.statusCode}');
      }
    } catch (e) {
      throw ServerException('Failed to create session: $e');
    }
  }

  @override
  Future<AgentResponseModel> sendMessageRest({
    required String sessionId,
    required String childId,
    required String message,
  }) async {
    try {
      final response = await apiClient.post(
        ApiConstants.conversationMessage,
        data: {
          'session_id': sessionId,
          'child_id': childId,
          'message': message,
        },
      );

      if (response.statusCode == 200) {
        return AgentResponseModel.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw ServerException('Failed to send message: ${response.statusCode}');
      }
    } catch (e) {
      throw ServerException('Failed to send message: $e');
    }
  }

  @override
  Stream<AgentResponseModel> sendMessageStream({
    required String sessionId,
    required String childId,
    required String message,
  }) async* {
    try {
      // Connect to WebSocket if not connected
      if (!webSocketClient.isConnected) {
        await webSocketClient.connect(sessionId, childId);
        await Future.delayed(const Duration(milliseconds: 500)); // Give time to connect
      }

      // Send message
      webSocketClient.sendMessage(message);

      // Listen to responses
      final stream = webSocketClient.stream;
      if (stream == null) {
        throw ServerException('WebSocket stream is null');
      }

      await for (final data in stream) {
        final type = data['type'] as String?;

        if (type == 'content_delta') {
          // Streaming chunk - yield partial response with accumulated text
          final accumulated = data['accumulated'] as String? ?? '';
          // Try to extract response_text from the accumulated JSON if possible
          String displayText = '';
          try {
            // Look for the response_text value in the accumulated JSON
            final match = RegExp(r'"response_text"\s*:\s*"([^"]*)"').firstMatch(accumulated);
            if (match != null) {
              displayText = match.group(1) ?? '';
              // Unescape common JSON escapes
              displayText = displayText
                  .replaceAll(r'\"', '"')
                  .replaceAll(r'\n', '\n')
                  .replaceAll(r'\\', r'\');
            }
          } catch (_) {
            // Ignore parse errors, just show what we have
          }
          if (displayText.isNotEmpty) {
            yield AgentResponseModel(
              responseText: displayText,
              energyLevel: 5,
              shouldAssess: false,
              safetyFlags: SafetyFlagsModel.empty(),
              mode: 'free_conversation',
              confidence: 0.5,
              activeSkills: const [],
            );
          }
        } else if (type == 'complete') {
          // Complete response
          final responseData = data['response'] as Map<String, dynamic>;
          yield AgentResponseModel.fromJson(responseData);
          break; // Done with this message
        } else if (type == 'error') {
          final errorMessage = data['message'] as String? ?? 'Unknown error';
          throw ServerException('WebSocket error: $errorMessage');
        } else if (type == 'safety_block') {
          final errorMessage = data['message'] as String? ?? 'Message blocked for safety';
          throw ServerException('Safety block: $errorMessage');
        }
      }
    } catch (e) {
      throw ServerException('Failed to stream message: $e');
    }
  }

  @override
  Future<List<MessageModel>> getHistory({
    required String sessionId,
    int? limit,
  }) async {
    try {
      final response = await apiClient.get(
        '${ApiConstants.conversationHistory}/$sessionId',
        queryParameters: limit != null ? {'limit': limit} : null,
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final messages = data['messages'] as List;
        return messages
            .map((m) => MessageModel.fromJson(m as Map<String, dynamic>))
            .toList();
      } else {
        throw ServerException('Failed to get history: ${response.statusCode}');
      }
    } catch (e) {
      throw ServerException('Failed to get history: $e');
    }
  }

  @override
  Future<void> deleteSession(String sessionId, String childId) async {
    try {
      final response = await apiClient.delete(
        '${ApiConstants.conversationSession}/$sessionId',
        queryParameters: {'child_id': childId},
      );

      if (response.statusCode != 200) {
        throw ServerException('Failed to delete session: ${response.statusCode}');
      }
    } catch (e) {
      throw ServerException('Failed to delete session: $e');
    }
  }
}
