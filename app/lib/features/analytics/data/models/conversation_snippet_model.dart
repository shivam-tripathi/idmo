import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/conversation_snippet.dart';

part 'conversation_snippet_model.freezed.dart';
part 'conversation_snippet_model.g.dart';

@freezed
class ConversationTurnModel with _$ConversationTurnModel {
  const factory ConversationTurnModel({
    required String role,
    required String content,
    required String timestamp,
  }) = _ConversationTurnModel;

  factory ConversationTurnModel.fromJson(Map<String, dynamic> json) =>
      _$ConversationTurnModelFromJson(json);

  const ConversationTurnModel._();

  ConversationTurn toDomain() => ConversationTurn(
        role: role,
        content: content,
        timestamp: DateTime.parse(timestamp),
      );
}

@freezed
class ConversationSnippetModel with _$ConversationSnippetModel {
  const factory ConversationSnippetModel({
    @JsonKey(name: 'session_id') required String sessionId,
    required List<ConversationTurnModel> turns,
    required String context,
  }) = _ConversationSnippetModel;

  factory ConversationSnippetModel.fromJson(Map<String, dynamic> json) =>
      _$ConversationSnippetModelFromJson(json);

  const ConversationSnippetModel._();

  ConversationSnippet toDomain() => ConversationSnippet(
        sessionId: sessionId,
        turns: turns.map((t) => t.toDomain()).toList(),
        context: context,
      );
}
