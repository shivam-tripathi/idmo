import 'dart:async';
import '../../../../core/api/api_client.dart';
import '../../../../core/api/api_constants.dart';
import '../../../../core/api/websocket_client.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/logger.dart';
import '../../../auth/data/datasources/auth_local_data_source.dart';
import '../models/message_model.dart';
import '../models/agent_response_model.dart';
import '../models/voice_turn_response_model.dart';

abstract class ConversationRemoteDataSource {
  /// Create a new conversation session
  Future<String> createSession(
      String childId, String? characterId, String? trackId);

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
    required String messageId,
    String? characterId,
  });

  /// Send voice message (transcribe + respond)
  Future<VoiceTurnResponseModel> sendVoiceTurn({
    required String sessionId,
    required String childId,
    String? filePath,
    String? transcript,
  });

  /// Get conversation history
  Future<List<MessageModel>> getHistory({
    required String sessionId,
    required String childId,
    int? limit,
  });

  /// Delete session
  Future<void> deleteSession(String sessionId, String childId);

  /// Transcribe audio to text (STT-only, no conversation response)
  Future<String> transcribeAudio({
    required String childId,
    required String filePath,
  });
}

class ConversationRemoteDataSourceImpl implements ConversationRemoteDataSource {
  final ApiClient apiClient;
  final WebSocketClient webSocketClient;
  final AuthLocalDataSource authLocalDataSource;

  ConversationRemoteDataSourceImpl({
    required this.apiClient,
    required this.webSocketClient,
    required this.authLocalDataSource,
  });

  Future<String> _getAccessTokenOrThrow() async {
    final tokenModel = await authLocalDataSource.getLastAuthToken();
    final token = tokenModel?.accessToken;
    if (token == null || token.isEmpty) {
      throw ServerException('Missing auth token for WebSocket connection');
    }
    return token;
  }

  @override
  Future<String> createSession(
    String childId,
    String? characterId,
    String? trackId,
  ) async {
    try {
      final queryParams = {'child_id': childId};
      if (characterId != null) {
        queryParams['character_id'] = characterId;
      }
      if (trackId != null) {
        queryParams['track_id'] = trackId;
      }

      final response = await apiClient.post(
        ApiConstants.conversationSession,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        return data['session_id'] as String;
      } else {
        throw ServerException(
            'Failed to create session: ${response.statusCode}');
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
        return AgentResponseModel.fromJson(
            response.data as Map<String, dynamic>);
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
    required String messageId,
    String? characterId,
  }) async* {
    try {
      final authToken = await _getAccessTokenOrThrow();
      // Always reconnect for the provided session/child to avoid stale sockets.
      await webSocketClient.connect(
        sessionId,
        childId,
        characterId: characterId,
        authToken: authToken,
      );
      await Future.delayed(
          const Duration(milliseconds: 500)); // Give time to connect

      // Create a buffered controller and subscribe BEFORE sending
      final controller = StreamController<Map<String, dynamic>>();
      bool streamTerminal = false;
      StreamSubscription<Map<String, dynamic>>? subscription;

      StreamSubscription<Map<String, dynamic>> _attachSubscription() {
        final wsStream = webSocketClient.stream;
        if (wsStream == null) {
          throw ServerException('Failed to subscribe to WebSocket stream');
        }
        return wsStream.listen(
          (data) {
            AppLogger.d(
                '[DataSource] Forwarding ${data['type']} to controller');
            if (!controller.isClosed) {
              controller.add(data);
            }
          },
          onError: (error) {
            if (!controller.isClosed) {
              controller.addError(error);
            }
          },
          onDone: () {
            if (!streamTerminal) {
              AppLogger.w(
                '[DataSource] WebSocket stream closed before terminal message; awaiting reconnect/terminal',
              );
              return;
            }
            if (!controller.isClosed) {
              AppLogger.d(
                  '[DataSource] WebSocket stream done, closing controller');
              controller.close();
            }
          },
        );
      }

      subscription = _attachSubscription();

      // NOW send message - subscription is active
      final sendTime = DateTime.now();
      AppLogger.i('[DataSource] Sending message, subscription ready');
      try {
        webSocketClient.sendMessage(message, messageId: messageId);
      } catch (e) {
        AppLogger.w('[DataSource] Send failed, retrying connect: $e');
        await subscription.cancel();
        await webSocketClient.connect(
          sessionId,
          childId,
          characterId: characterId,
          authToken: authToken,
        );
        await Future.delayed(const Duration(milliseconds: 300));
        subscription = _attachSubscription();
        webSocketClient.sendMessage(message, messageId: messageId);
      }

      var lastDisplayText = '';
      DateTime? firstChunkTime;
      var chunkCount = 0;

      // Listen to our buffered stream
      await for (final data in controller.stream) {
        final type = data['type'] as String?;
        final incomingMessageId = data['message_id'] as String?;
        if (incomingMessageId != null && incomingMessageId != messageId) {
          continue;
        }

        if (firstChunkTime == null) {
          firstChunkTime = DateTime.now();
          final ttfcMs = firstChunkTime.difference(sendTime).inMilliseconds;
          AppLogger.i('⚡ Time to First Chunk (Flutter): ${ttfcMs}ms');
        }
        chunkCount++;

        if (type == 'content_delta') {
          AppLogger.d('[DataSource] Received content_delta chunk #$chunkCount');
        } else {
          AppLogger.d('[DataSource] Received chunk type: $type (#$chunkCount)');
        }

        if (type == 'content_delta') {
          // Streaming chunk - yield partial response with accumulated text
          final accumulated = data['accumulated'] as String? ?? '';
          // Extract response_text from partial JSON using escape-aware parser
          final displayText = _extractResponseText(accumulated);

          if (displayText.isNotEmpty) {
            lastDisplayText = displayText;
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
          streamTerminal = true;
          // Complete response
          final completeTime = DateTime.now();
          final totalMs = completeTime.difference(sendTime).inMilliseconds;
          final responseData = data['response'] as Map<String, dynamic>;
          final model = AgentResponseModel.fromJson(responseData);
          AppLogger.i('✅ Stream Complete (Flutter) | '
              'total=${totalMs}ms, chunks=$chunkCount, '
              'text_len=${model.responseText.length} chars');
          // Mark complete responses as high confidence so the bloc finalizes immediately.
          final finalModel = model.confidence >= 0.9
              ? model
              : AgentResponseModel(
                  responseText: model.responseText,
                  skillAttempted: model.skillAttempted,
                  energyLevel: model.energyLevel,
                  shouldAssess: model.shouldAssess,
                  safetyFlags: model.safetyFlags,
                  moduleId: model.moduleId,
                  mode: model.mode,
                  confidence: 1.0,
                  activeSkills: model.activeSkills,
                );
          yield finalModel;
          break; // Done with this message
        } else if (type == 'parse_error') {
          streamTerminal = true;
          final errorMessage =
              data['message'] as String? ?? 'Failed to parse structured output';
          final rawResponse = data['raw_response'] as String? ?? '';
          final parsedText =
              rawResponse.isNotEmpty ? _extractResponseText(rawResponse) : '';
          final fallbackText =
              parsedText.isNotEmpty ? parsedText : lastDisplayText;

          if (fallbackText.isNotEmpty) {
            AppLogger.w(
              '[DataSource] parse_error for message_id=$messageId, '
              'using fallback response_text (${fallbackText.length} chars)',
            );
            yield AgentResponseModel(
              responseText: fallbackText,
              energyLevel: 5,
              shouldAssess: false,
              safetyFlags: SafetyFlagsModel.empty(),
              mode: 'free_conversation',
              confidence: 1.0,
              activeSkills: const [],
            );
            break;
          }

          AppLogger.e('[DataSource] Got parse_error: $errorMessage');
          await subscription.cancel();
          throw ServerException('WebSocket parse_error: $errorMessage');
        } else if (type == 'error') {
          streamTerminal = true;
          final errorMessage = data['message'] as String? ?? 'Unknown error';
          AppLogger.e('[DataSource] Got error: $errorMessage');
          await subscription.cancel();
          throw ServerException('WebSocket error: $errorMessage');
        } else if (type == 'safety_block') {
          streamTerminal = true;
          final errorMessage =
              data['message'] as String? ?? 'Message blocked for safety';
          AppLogger.w('[DataSource] Safety block: $errorMessage');
          await subscription.cancel();
          throw ServerException('Safety block: $errorMessage');
        }
      }

      // Clean up subscription
      AppLogger.i('[DataSource] Stream complete, cleaning up');
      await subscription.cancel();
      if (!controller.isClosed) {
        await controller.close();
      }
      AppLogger.i('[DataSource] Cleanup done');
    } catch (e) {
      AppLogger.e('[DataSource] Stream error: $e');
      throw ServerException('Failed to stream message: $e');
    }
  }

  /// Extract response_text value from a partial JSON string using an
  /// escape-aware character walk. Handles \" \\ \n \t inside the value.
  /// Returns empty string if the key hasn't appeared yet.
  static String _extractResponseText(String partial) {
    const key = '"response_text"';
    final keyIdx = partial.indexOf(key);
    if (keyIdx < 0) return '';

    // Find the colon after the key
    final afterKey = partial.indexOf(':', keyIdx + key.length);
    if (afterKey < 0) return '';

    // Find the opening quote of the value
    final openQuote = partial.indexOf('"', afterKey + 1);
    if (openQuote < 0) return '';

    // Walk characters, handling escapes
    final buf = StringBuffer();
    var i = openQuote + 1;
    while (i < partial.length) {
      final c = partial[i];
      if (c == '\\') {
        // Incomplete escape at chunk boundary: keep stable prefix and wait.
        if (i + 1 >= partial.length) break;
        final next = partial[i + 1];
        switch (next) {
          case '"':
            buf.write('"');
            i += 2;
            break;
          case '\\':
            buf.write('\\');
            i += 2;
            break;
          case 'n':
            buf.write('\n');
            i += 2;
            break;
          case 't':
            buf.write('\t');
            i += 2;
            break;
          case 'r':
            buf.write('\r');
            i += 2;
            break;
          case 'b':
            buf.write('\b');
            i += 2;
            break;
          case 'f':
            buf.write('\f');
            i += 2;
            break;
          case '/':
            buf.write('/');
            i += 2;
            break;
          case 'u':
            // \uXXXX sequence
            if (i + 5 >= partial.length) {
              return buf.toString();
            }
            final hex = partial.substring(i + 2, i + 6);
            final codePoint = int.tryParse(hex, radix: 16);
            if (codePoint == null) {
              return buf.toString();
            }
            buf.write(String.fromCharCode(codePoint));
            i += 6;
            break;
          default:
            // Unknown escape in partial stream: stop to keep output stable.
            return buf.toString();
        }
        continue;
      }
      if (c == '"') {
        // Closing quote — value is complete
        break;
      }
      buf.write(c);
      i++;
    }
    return buf.toString();
  }

  @override
  Future<VoiceTurnResponseModel> sendVoiceTurn({
    required String sessionId,
    required String childId,
    String? filePath,
    String? transcript,
  }) async {
    try {
      late final response;

      if (transcript != null) {
        // Streaming mode: send transcript as standard POST
        response = await apiClient.post(
          ApiConstants.voiceTurn,
          data: {
            'session_id': sessionId,
            'child_id': childId,
            'transcript': transcript,
          },
        );
      } else if (filePath != null) {
        // Batch mode: send audio file as multipart
        response = await apiClient.postMultipart(
          ApiConstants.voiceTurn,
          fields: {
            'session_id': sessionId,
            'child_id': childId,
          },
          fileField: 'audio',
          filePath: filePath,
        );
      } else {
        throw ServerException('Either filePath or transcript must be provided');
      }

      if (response.statusCode == 200) {
        return VoiceTurnResponseModel.fromJson(
            response.data as Map<String, dynamic>);
      } else {
        throw ServerException(
            'Failed to send voice message: ${response.statusCode}');
      }
    } catch (e) {
      throw ServerException('Failed to send voice message: $e');
    }
  }

  @override
  Future<List<MessageModel>> getHistory({
    required String sessionId,
    required String childId,
    int? limit,
  }) async {
    try {
      final response = await apiClient.get(
        '${ApiConstants.conversationHistory}/$sessionId',
        queryParameters: {
          'child_id': childId,
          if (limit != null) 'limit': limit,
        },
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
        throw ServerException(
            'Failed to delete session: ${response.statusCode}');
      }
    } catch (e) {
      throw ServerException('Failed to delete session: $e');
    }
  }

  @override
  Future<String> transcribeAudio({
    required String childId,
    required String filePath,
  }) async {
    try {
      final response = await apiClient.postMultipart(
        '/api/v1/voice/stt/transcribe',
        fields: {
          'child_id': childId,
        },
        fileField: 'audio',
        filePath: filePath,
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final transcript = data['transcript'] as String?;
        if (transcript == null || transcript.isEmpty) {
          throw ServerException('No transcript received from server');
        }
        return transcript;
      } else {
        throw ServerException(
            'Failed to transcribe audio: ${response.statusCode}');
      }
    } catch (e) {
      throw ServerException('Failed to transcribe audio: $e');
    }
  }
}
