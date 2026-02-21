// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'conversation_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$ConversationEvent {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(
            String childId, String? characterId, String? trackId)
        createSession,
    required TResult Function(
            String message, String? characterId, String? messageId)
        sendMessage,
    required TResult Function(int? limit) loadHistory,
    required TResult Function(
            String sessionId, String childId, String? characterId)
        resumeSession,
    required TResult Function() deleteSession,
    required TResult Function() retry,
    required TResult Function() clearError,
    required TResult Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)
        voiceResponseReceived,
    required TResult Function(String sourceMessageId, WordAlignment alignment)
        applyAlignment,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String childId, String? characterId, String? trackId)?
        createSession,
    TResult? Function(String message, String? characterId, String? messageId)?
        sendMessage,
    TResult? Function(int? limit)? loadHistory,
    TResult? Function(String sessionId, String childId, String? characterId)?
        resumeSession,
    TResult? Function()? deleteSession,
    TResult? Function()? retry,
    TResult? Function()? clearError,
    TResult? Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)?
        voiceResponseReceived,
    TResult? Function(String sourceMessageId, WordAlignment alignment)?
        applyAlignment,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String childId, String? characterId, String? trackId)?
        createSession,
    TResult Function(String message, String? characterId, String? messageId)?
        sendMessage,
    TResult Function(int? limit)? loadHistory,
    TResult Function(String sessionId, String childId, String? characterId)?
        resumeSession,
    TResult Function()? deleteSession,
    TResult Function()? retry,
    TResult Function()? clearError,
    TResult Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)?
        voiceResponseReceived,
    TResult Function(String sourceMessageId, WordAlignment alignment)?
        applyAlignment,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(CreateSessionEvent value) createSession,
    required TResult Function(SendMessageEvent value) sendMessage,
    required TResult Function(LoadHistoryEvent value) loadHistory,
    required TResult Function(ResumeSessionEvent value) resumeSession,
    required TResult Function(DeleteSessionEvent value) deleteSession,
    required TResult Function(RetryEvent value) retry,
    required TResult Function(ClearErrorEvent value) clearError,
    required TResult Function(VoiceResponseReceivedEvent value)
        voiceResponseReceived,
    required TResult Function(ApplyAlignmentEvent value) applyAlignment,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(CreateSessionEvent value)? createSession,
    TResult? Function(SendMessageEvent value)? sendMessage,
    TResult? Function(LoadHistoryEvent value)? loadHistory,
    TResult? Function(ResumeSessionEvent value)? resumeSession,
    TResult? Function(DeleteSessionEvent value)? deleteSession,
    TResult? Function(RetryEvent value)? retry,
    TResult? Function(ClearErrorEvent value)? clearError,
    TResult? Function(VoiceResponseReceivedEvent value)? voiceResponseReceived,
    TResult? Function(ApplyAlignmentEvent value)? applyAlignment,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(CreateSessionEvent value)? createSession,
    TResult Function(SendMessageEvent value)? sendMessage,
    TResult Function(LoadHistoryEvent value)? loadHistory,
    TResult Function(ResumeSessionEvent value)? resumeSession,
    TResult Function(DeleteSessionEvent value)? deleteSession,
    TResult Function(RetryEvent value)? retry,
    TResult Function(ClearErrorEvent value)? clearError,
    TResult Function(VoiceResponseReceivedEvent value)? voiceResponseReceived,
    TResult Function(ApplyAlignmentEvent value)? applyAlignment,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ConversationEventCopyWith<$Res> {
  factory $ConversationEventCopyWith(
          ConversationEvent value, $Res Function(ConversationEvent) then) =
      _$ConversationEventCopyWithImpl<$Res, ConversationEvent>;
}

/// @nodoc
class _$ConversationEventCopyWithImpl<$Res, $Val extends ConversationEvent>
    implements $ConversationEventCopyWith<$Res> {
  _$ConversationEventCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;
}

/// @nodoc
abstract class _$$CreateSessionEventImplCopyWith<$Res> {
  factory _$$CreateSessionEventImplCopyWith(_$CreateSessionEventImpl value,
          $Res Function(_$CreateSessionEventImpl) then) =
      __$$CreateSessionEventImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String childId, String? characterId, String? trackId});
}

/// @nodoc
class __$$CreateSessionEventImplCopyWithImpl<$Res>
    extends _$ConversationEventCopyWithImpl<$Res, _$CreateSessionEventImpl>
    implements _$$CreateSessionEventImplCopyWith<$Res> {
  __$$CreateSessionEventImplCopyWithImpl(_$CreateSessionEventImpl _value,
      $Res Function(_$CreateSessionEventImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? childId = null,
    Object? characterId = freezed,
    Object? trackId = freezed,
  }) {
    return _then(_$CreateSessionEventImpl(
      childId: null == childId
          ? _value.childId
          : childId // ignore: cast_nullable_to_non_nullable
              as String,
      characterId: freezed == characterId
          ? _value.characterId
          : characterId // ignore: cast_nullable_to_non_nullable
              as String?,
      trackId: freezed == trackId
          ? _value.trackId
          : trackId // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$CreateSessionEventImpl implements CreateSessionEvent {
  const _$CreateSessionEventImpl(
      {required this.childId, this.characterId, this.trackId});

  @override
  final String childId;
  @override
  final String? characterId;
  @override
  final String? trackId;

  @override
  String toString() {
    return 'ConversationEvent.createSession(childId: $childId, characterId: $characterId, trackId: $trackId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CreateSessionEventImpl &&
            (identical(other.childId, childId) || other.childId == childId) &&
            (identical(other.characterId, characterId) ||
                other.characterId == characterId) &&
            (identical(other.trackId, trackId) || other.trackId == trackId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, childId, characterId, trackId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$CreateSessionEventImplCopyWith<_$CreateSessionEventImpl> get copyWith =>
      __$$CreateSessionEventImplCopyWithImpl<_$CreateSessionEventImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(
            String childId, String? characterId, String? trackId)
        createSession,
    required TResult Function(
            String message, String? characterId, String? messageId)
        sendMessage,
    required TResult Function(int? limit) loadHistory,
    required TResult Function(
            String sessionId, String childId, String? characterId)
        resumeSession,
    required TResult Function() deleteSession,
    required TResult Function() retry,
    required TResult Function() clearError,
    required TResult Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)
        voiceResponseReceived,
    required TResult Function(String sourceMessageId, WordAlignment alignment)
        applyAlignment,
  }) {
    return createSession(childId, characterId, trackId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String childId, String? characterId, String? trackId)?
        createSession,
    TResult? Function(String message, String? characterId, String? messageId)?
        sendMessage,
    TResult? Function(int? limit)? loadHistory,
    TResult? Function(String sessionId, String childId, String? characterId)?
        resumeSession,
    TResult? Function()? deleteSession,
    TResult? Function()? retry,
    TResult? Function()? clearError,
    TResult? Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)?
        voiceResponseReceived,
    TResult? Function(String sourceMessageId, WordAlignment alignment)?
        applyAlignment,
  }) {
    return createSession?.call(childId, characterId, trackId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String childId, String? characterId, String? trackId)?
        createSession,
    TResult Function(String message, String? characterId, String? messageId)?
        sendMessage,
    TResult Function(int? limit)? loadHistory,
    TResult Function(String sessionId, String childId, String? characterId)?
        resumeSession,
    TResult Function()? deleteSession,
    TResult Function()? retry,
    TResult Function()? clearError,
    TResult Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)?
        voiceResponseReceived,
    TResult Function(String sourceMessageId, WordAlignment alignment)?
        applyAlignment,
    required TResult orElse(),
  }) {
    if (createSession != null) {
      return createSession(childId, characterId, trackId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(CreateSessionEvent value) createSession,
    required TResult Function(SendMessageEvent value) sendMessage,
    required TResult Function(LoadHistoryEvent value) loadHistory,
    required TResult Function(ResumeSessionEvent value) resumeSession,
    required TResult Function(DeleteSessionEvent value) deleteSession,
    required TResult Function(RetryEvent value) retry,
    required TResult Function(ClearErrorEvent value) clearError,
    required TResult Function(VoiceResponseReceivedEvent value)
        voiceResponseReceived,
    required TResult Function(ApplyAlignmentEvent value) applyAlignment,
  }) {
    return createSession(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(CreateSessionEvent value)? createSession,
    TResult? Function(SendMessageEvent value)? sendMessage,
    TResult? Function(LoadHistoryEvent value)? loadHistory,
    TResult? Function(ResumeSessionEvent value)? resumeSession,
    TResult? Function(DeleteSessionEvent value)? deleteSession,
    TResult? Function(RetryEvent value)? retry,
    TResult? Function(ClearErrorEvent value)? clearError,
    TResult? Function(VoiceResponseReceivedEvent value)? voiceResponseReceived,
    TResult? Function(ApplyAlignmentEvent value)? applyAlignment,
  }) {
    return createSession?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(CreateSessionEvent value)? createSession,
    TResult Function(SendMessageEvent value)? sendMessage,
    TResult Function(LoadHistoryEvent value)? loadHistory,
    TResult Function(ResumeSessionEvent value)? resumeSession,
    TResult Function(DeleteSessionEvent value)? deleteSession,
    TResult Function(RetryEvent value)? retry,
    TResult Function(ClearErrorEvent value)? clearError,
    TResult Function(VoiceResponseReceivedEvent value)? voiceResponseReceived,
    TResult Function(ApplyAlignmentEvent value)? applyAlignment,
    required TResult orElse(),
  }) {
    if (createSession != null) {
      return createSession(this);
    }
    return orElse();
  }
}

abstract class CreateSessionEvent implements ConversationEvent {
  const factory CreateSessionEvent(
      {required final String childId,
      final String? characterId,
      final String? trackId}) = _$CreateSessionEventImpl;

  String get childId;
  String? get characterId;
  String? get trackId;
  @JsonKey(ignore: true)
  _$$CreateSessionEventImplCopyWith<_$CreateSessionEventImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$SendMessageEventImplCopyWith<$Res> {
  factory _$$SendMessageEventImplCopyWith(_$SendMessageEventImpl value,
          $Res Function(_$SendMessageEventImpl) then) =
      __$$SendMessageEventImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String message, String? characterId, String? messageId});
}

/// @nodoc
class __$$SendMessageEventImplCopyWithImpl<$Res>
    extends _$ConversationEventCopyWithImpl<$Res, _$SendMessageEventImpl>
    implements _$$SendMessageEventImplCopyWith<$Res> {
  __$$SendMessageEventImplCopyWithImpl(_$SendMessageEventImpl _value,
      $Res Function(_$SendMessageEventImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = null,
    Object? characterId = freezed,
    Object? messageId = freezed,
  }) {
    return _then(_$SendMessageEventImpl(
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      characterId: freezed == characterId
          ? _value.characterId
          : characterId // ignore: cast_nullable_to_non_nullable
              as String?,
      messageId: freezed == messageId
          ? _value.messageId
          : messageId // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$SendMessageEventImpl implements SendMessageEvent {
  const _$SendMessageEventImpl(
      {required this.message, this.characterId, this.messageId});

  @override
  final String message;
  @override
  final String? characterId;
  @override
  final String? messageId;

  @override
  String toString() {
    return 'ConversationEvent.sendMessage(message: $message, characterId: $characterId, messageId: $messageId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SendMessageEventImpl &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.characterId, characterId) ||
                other.characterId == characterId) &&
            (identical(other.messageId, messageId) ||
                other.messageId == messageId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message, characterId, messageId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SendMessageEventImplCopyWith<_$SendMessageEventImpl> get copyWith =>
      __$$SendMessageEventImplCopyWithImpl<_$SendMessageEventImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(
            String childId, String? characterId, String? trackId)
        createSession,
    required TResult Function(
            String message, String? characterId, String? messageId)
        sendMessage,
    required TResult Function(int? limit) loadHistory,
    required TResult Function(
            String sessionId, String childId, String? characterId)
        resumeSession,
    required TResult Function() deleteSession,
    required TResult Function() retry,
    required TResult Function() clearError,
    required TResult Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)
        voiceResponseReceived,
    required TResult Function(String sourceMessageId, WordAlignment alignment)
        applyAlignment,
  }) {
    return sendMessage(message, characterId, messageId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String childId, String? characterId, String? trackId)?
        createSession,
    TResult? Function(String message, String? characterId, String? messageId)?
        sendMessage,
    TResult? Function(int? limit)? loadHistory,
    TResult? Function(String sessionId, String childId, String? characterId)?
        resumeSession,
    TResult? Function()? deleteSession,
    TResult? Function()? retry,
    TResult? Function()? clearError,
    TResult? Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)?
        voiceResponseReceived,
    TResult? Function(String sourceMessageId, WordAlignment alignment)?
        applyAlignment,
  }) {
    return sendMessage?.call(message, characterId, messageId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String childId, String? characterId, String? trackId)?
        createSession,
    TResult Function(String message, String? characterId, String? messageId)?
        sendMessage,
    TResult Function(int? limit)? loadHistory,
    TResult Function(String sessionId, String childId, String? characterId)?
        resumeSession,
    TResult Function()? deleteSession,
    TResult Function()? retry,
    TResult Function()? clearError,
    TResult Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)?
        voiceResponseReceived,
    TResult Function(String sourceMessageId, WordAlignment alignment)?
        applyAlignment,
    required TResult orElse(),
  }) {
    if (sendMessage != null) {
      return sendMessage(message, characterId, messageId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(CreateSessionEvent value) createSession,
    required TResult Function(SendMessageEvent value) sendMessage,
    required TResult Function(LoadHistoryEvent value) loadHistory,
    required TResult Function(ResumeSessionEvent value) resumeSession,
    required TResult Function(DeleteSessionEvent value) deleteSession,
    required TResult Function(RetryEvent value) retry,
    required TResult Function(ClearErrorEvent value) clearError,
    required TResult Function(VoiceResponseReceivedEvent value)
        voiceResponseReceived,
    required TResult Function(ApplyAlignmentEvent value) applyAlignment,
  }) {
    return sendMessage(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(CreateSessionEvent value)? createSession,
    TResult? Function(SendMessageEvent value)? sendMessage,
    TResult? Function(LoadHistoryEvent value)? loadHistory,
    TResult? Function(ResumeSessionEvent value)? resumeSession,
    TResult? Function(DeleteSessionEvent value)? deleteSession,
    TResult? Function(RetryEvent value)? retry,
    TResult? Function(ClearErrorEvent value)? clearError,
    TResult? Function(VoiceResponseReceivedEvent value)? voiceResponseReceived,
    TResult? Function(ApplyAlignmentEvent value)? applyAlignment,
  }) {
    return sendMessage?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(CreateSessionEvent value)? createSession,
    TResult Function(SendMessageEvent value)? sendMessage,
    TResult Function(LoadHistoryEvent value)? loadHistory,
    TResult Function(ResumeSessionEvent value)? resumeSession,
    TResult Function(DeleteSessionEvent value)? deleteSession,
    TResult Function(RetryEvent value)? retry,
    TResult Function(ClearErrorEvent value)? clearError,
    TResult Function(VoiceResponseReceivedEvent value)? voiceResponseReceived,
    TResult Function(ApplyAlignmentEvent value)? applyAlignment,
    required TResult orElse(),
  }) {
    if (sendMessage != null) {
      return sendMessage(this);
    }
    return orElse();
  }
}

abstract class SendMessageEvent implements ConversationEvent {
  const factory SendMessageEvent(
      {required final String message,
      final String? characterId,
      final String? messageId}) = _$SendMessageEventImpl;

  String get message;
  String? get characterId;
  String? get messageId;
  @JsonKey(ignore: true)
  _$$SendMessageEventImplCopyWith<_$SendMessageEventImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$LoadHistoryEventImplCopyWith<$Res> {
  factory _$$LoadHistoryEventImplCopyWith(_$LoadHistoryEventImpl value,
          $Res Function(_$LoadHistoryEventImpl) then) =
      __$$LoadHistoryEventImplCopyWithImpl<$Res>;
  @useResult
  $Res call({int? limit});
}

/// @nodoc
class __$$LoadHistoryEventImplCopyWithImpl<$Res>
    extends _$ConversationEventCopyWithImpl<$Res, _$LoadHistoryEventImpl>
    implements _$$LoadHistoryEventImplCopyWith<$Res> {
  __$$LoadHistoryEventImplCopyWithImpl(_$LoadHistoryEventImpl _value,
      $Res Function(_$LoadHistoryEventImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? limit = freezed,
  }) {
    return _then(_$LoadHistoryEventImpl(
      limit: freezed == limit
          ? _value.limit
          : limit // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// @nodoc

class _$LoadHistoryEventImpl implements LoadHistoryEvent {
  const _$LoadHistoryEventImpl({this.limit});

  @override
  final int? limit;

  @override
  String toString() {
    return 'ConversationEvent.loadHistory(limit: $limit)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LoadHistoryEventImpl &&
            (identical(other.limit, limit) || other.limit == limit));
  }

  @override
  int get hashCode => Object.hash(runtimeType, limit);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$LoadHistoryEventImplCopyWith<_$LoadHistoryEventImpl> get copyWith =>
      __$$LoadHistoryEventImplCopyWithImpl<_$LoadHistoryEventImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(
            String childId, String? characterId, String? trackId)
        createSession,
    required TResult Function(
            String message, String? characterId, String? messageId)
        sendMessage,
    required TResult Function(int? limit) loadHistory,
    required TResult Function(
            String sessionId, String childId, String? characterId)
        resumeSession,
    required TResult Function() deleteSession,
    required TResult Function() retry,
    required TResult Function() clearError,
    required TResult Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)
        voiceResponseReceived,
    required TResult Function(String sourceMessageId, WordAlignment alignment)
        applyAlignment,
  }) {
    return loadHistory(limit);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String childId, String? characterId, String? trackId)?
        createSession,
    TResult? Function(String message, String? characterId, String? messageId)?
        sendMessage,
    TResult? Function(int? limit)? loadHistory,
    TResult? Function(String sessionId, String childId, String? characterId)?
        resumeSession,
    TResult? Function()? deleteSession,
    TResult? Function()? retry,
    TResult? Function()? clearError,
    TResult? Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)?
        voiceResponseReceived,
    TResult? Function(String sourceMessageId, WordAlignment alignment)?
        applyAlignment,
  }) {
    return loadHistory?.call(limit);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String childId, String? characterId, String? trackId)?
        createSession,
    TResult Function(String message, String? characterId, String? messageId)?
        sendMessage,
    TResult Function(int? limit)? loadHistory,
    TResult Function(String sessionId, String childId, String? characterId)?
        resumeSession,
    TResult Function()? deleteSession,
    TResult Function()? retry,
    TResult Function()? clearError,
    TResult Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)?
        voiceResponseReceived,
    TResult Function(String sourceMessageId, WordAlignment alignment)?
        applyAlignment,
    required TResult orElse(),
  }) {
    if (loadHistory != null) {
      return loadHistory(limit);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(CreateSessionEvent value) createSession,
    required TResult Function(SendMessageEvent value) sendMessage,
    required TResult Function(LoadHistoryEvent value) loadHistory,
    required TResult Function(ResumeSessionEvent value) resumeSession,
    required TResult Function(DeleteSessionEvent value) deleteSession,
    required TResult Function(RetryEvent value) retry,
    required TResult Function(ClearErrorEvent value) clearError,
    required TResult Function(VoiceResponseReceivedEvent value)
        voiceResponseReceived,
    required TResult Function(ApplyAlignmentEvent value) applyAlignment,
  }) {
    return loadHistory(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(CreateSessionEvent value)? createSession,
    TResult? Function(SendMessageEvent value)? sendMessage,
    TResult? Function(LoadHistoryEvent value)? loadHistory,
    TResult? Function(ResumeSessionEvent value)? resumeSession,
    TResult? Function(DeleteSessionEvent value)? deleteSession,
    TResult? Function(RetryEvent value)? retry,
    TResult? Function(ClearErrorEvent value)? clearError,
    TResult? Function(VoiceResponseReceivedEvent value)? voiceResponseReceived,
    TResult? Function(ApplyAlignmentEvent value)? applyAlignment,
  }) {
    return loadHistory?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(CreateSessionEvent value)? createSession,
    TResult Function(SendMessageEvent value)? sendMessage,
    TResult Function(LoadHistoryEvent value)? loadHistory,
    TResult Function(ResumeSessionEvent value)? resumeSession,
    TResult Function(DeleteSessionEvent value)? deleteSession,
    TResult Function(RetryEvent value)? retry,
    TResult Function(ClearErrorEvent value)? clearError,
    TResult Function(VoiceResponseReceivedEvent value)? voiceResponseReceived,
    TResult Function(ApplyAlignmentEvent value)? applyAlignment,
    required TResult orElse(),
  }) {
    if (loadHistory != null) {
      return loadHistory(this);
    }
    return orElse();
  }
}

abstract class LoadHistoryEvent implements ConversationEvent {
  const factory LoadHistoryEvent({final int? limit}) = _$LoadHistoryEventImpl;

  int? get limit;
  @JsonKey(ignore: true)
  _$$LoadHistoryEventImplCopyWith<_$LoadHistoryEventImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ResumeSessionEventImplCopyWith<$Res> {
  factory _$$ResumeSessionEventImplCopyWith(_$ResumeSessionEventImpl value,
          $Res Function(_$ResumeSessionEventImpl) then) =
      __$$ResumeSessionEventImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String sessionId, String childId, String? characterId});
}

/// @nodoc
class __$$ResumeSessionEventImplCopyWithImpl<$Res>
    extends _$ConversationEventCopyWithImpl<$Res, _$ResumeSessionEventImpl>
    implements _$$ResumeSessionEventImplCopyWith<$Res> {
  __$$ResumeSessionEventImplCopyWithImpl(_$ResumeSessionEventImpl _value,
      $Res Function(_$ResumeSessionEventImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = null,
    Object? childId = null,
    Object? characterId = freezed,
  }) {
    return _then(_$ResumeSessionEventImpl(
      sessionId: null == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as String,
      childId: null == childId
          ? _value.childId
          : childId // ignore: cast_nullable_to_non_nullable
              as String,
      characterId: freezed == characterId
          ? _value.characterId
          : characterId // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$ResumeSessionEventImpl implements ResumeSessionEvent {
  const _$ResumeSessionEventImpl(
      {required this.sessionId, required this.childId, this.characterId});

  @override
  final String sessionId;
  @override
  final String childId;
  @override
  final String? characterId;

  @override
  String toString() {
    return 'ConversationEvent.resumeSession(sessionId: $sessionId, childId: $childId, characterId: $characterId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ResumeSessionEventImpl &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            (identical(other.childId, childId) || other.childId == childId) &&
            (identical(other.characterId, characterId) ||
                other.characterId == characterId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, sessionId, childId, characterId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ResumeSessionEventImplCopyWith<_$ResumeSessionEventImpl> get copyWith =>
      __$$ResumeSessionEventImplCopyWithImpl<_$ResumeSessionEventImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(
            String childId, String? characterId, String? trackId)
        createSession,
    required TResult Function(
            String message, String? characterId, String? messageId)
        sendMessage,
    required TResult Function(int? limit) loadHistory,
    required TResult Function(
            String sessionId, String childId, String? characterId)
        resumeSession,
    required TResult Function() deleteSession,
    required TResult Function() retry,
    required TResult Function() clearError,
    required TResult Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)
        voiceResponseReceived,
    required TResult Function(String sourceMessageId, WordAlignment alignment)
        applyAlignment,
  }) {
    return resumeSession(sessionId, childId, characterId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String childId, String? characterId, String? trackId)?
        createSession,
    TResult? Function(String message, String? characterId, String? messageId)?
        sendMessage,
    TResult? Function(int? limit)? loadHistory,
    TResult? Function(String sessionId, String childId, String? characterId)?
        resumeSession,
    TResult? Function()? deleteSession,
    TResult? Function()? retry,
    TResult? Function()? clearError,
    TResult? Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)?
        voiceResponseReceived,
    TResult? Function(String sourceMessageId, WordAlignment alignment)?
        applyAlignment,
  }) {
    return resumeSession?.call(sessionId, childId, characterId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String childId, String? characterId, String? trackId)?
        createSession,
    TResult Function(String message, String? characterId, String? messageId)?
        sendMessage,
    TResult Function(int? limit)? loadHistory,
    TResult Function(String sessionId, String childId, String? characterId)?
        resumeSession,
    TResult Function()? deleteSession,
    TResult Function()? retry,
    TResult Function()? clearError,
    TResult Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)?
        voiceResponseReceived,
    TResult Function(String sourceMessageId, WordAlignment alignment)?
        applyAlignment,
    required TResult orElse(),
  }) {
    if (resumeSession != null) {
      return resumeSession(sessionId, childId, characterId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(CreateSessionEvent value) createSession,
    required TResult Function(SendMessageEvent value) sendMessage,
    required TResult Function(LoadHistoryEvent value) loadHistory,
    required TResult Function(ResumeSessionEvent value) resumeSession,
    required TResult Function(DeleteSessionEvent value) deleteSession,
    required TResult Function(RetryEvent value) retry,
    required TResult Function(ClearErrorEvent value) clearError,
    required TResult Function(VoiceResponseReceivedEvent value)
        voiceResponseReceived,
    required TResult Function(ApplyAlignmentEvent value) applyAlignment,
  }) {
    return resumeSession(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(CreateSessionEvent value)? createSession,
    TResult? Function(SendMessageEvent value)? sendMessage,
    TResult? Function(LoadHistoryEvent value)? loadHistory,
    TResult? Function(ResumeSessionEvent value)? resumeSession,
    TResult? Function(DeleteSessionEvent value)? deleteSession,
    TResult? Function(RetryEvent value)? retry,
    TResult? Function(ClearErrorEvent value)? clearError,
    TResult? Function(VoiceResponseReceivedEvent value)? voiceResponseReceived,
    TResult? Function(ApplyAlignmentEvent value)? applyAlignment,
  }) {
    return resumeSession?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(CreateSessionEvent value)? createSession,
    TResult Function(SendMessageEvent value)? sendMessage,
    TResult Function(LoadHistoryEvent value)? loadHistory,
    TResult Function(ResumeSessionEvent value)? resumeSession,
    TResult Function(DeleteSessionEvent value)? deleteSession,
    TResult Function(RetryEvent value)? retry,
    TResult Function(ClearErrorEvent value)? clearError,
    TResult Function(VoiceResponseReceivedEvent value)? voiceResponseReceived,
    TResult Function(ApplyAlignmentEvent value)? applyAlignment,
    required TResult orElse(),
  }) {
    if (resumeSession != null) {
      return resumeSession(this);
    }
    return orElse();
  }
}

abstract class ResumeSessionEvent implements ConversationEvent {
  const factory ResumeSessionEvent(
      {required final String sessionId,
      required final String childId,
      final String? characterId}) = _$ResumeSessionEventImpl;

  String get sessionId;
  String get childId;
  String? get characterId;
  @JsonKey(ignore: true)
  _$$ResumeSessionEventImplCopyWith<_$ResumeSessionEventImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$DeleteSessionEventImplCopyWith<$Res> {
  factory _$$DeleteSessionEventImplCopyWith(_$DeleteSessionEventImpl value,
          $Res Function(_$DeleteSessionEventImpl) then) =
      __$$DeleteSessionEventImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$DeleteSessionEventImplCopyWithImpl<$Res>
    extends _$ConversationEventCopyWithImpl<$Res, _$DeleteSessionEventImpl>
    implements _$$DeleteSessionEventImplCopyWith<$Res> {
  __$$DeleteSessionEventImplCopyWithImpl(_$DeleteSessionEventImpl _value,
      $Res Function(_$DeleteSessionEventImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$DeleteSessionEventImpl implements DeleteSessionEvent {
  const _$DeleteSessionEventImpl();

  @override
  String toString() {
    return 'ConversationEvent.deleteSession()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$DeleteSessionEventImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(
            String childId, String? characterId, String? trackId)
        createSession,
    required TResult Function(
            String message, String? characterId, String? messageId)
        sendMessage,
    required TResult Function(int? limit) loadHistory,
    required TResult Function(
            String sessionId, String childId, String? characterId)
        resumeSession,
    required TResult Function() deleteSession,
    required TResult Function() retry,
    required TResult Function() clearError,
    required TResult Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)
        voiceResponseReceived,
    required TResult Function(String sourceMessageId, WordAlignment alignment)
        applyAlignment,
  }) {
    return deleteSession();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String childId, String? characterId, String? trackId)?
        createSession,
    TResult? Function(String message, String? characterId, String? messageId)?
        sendMessage,
    TResult? Function(int? limit)? loadHistory,
    TResult? Function(String sessionId, String childId, String? characterId)?
        resumeSession,
    TResult? Function()? deleteSession,
    TResult? Function()? retry,
    TResult? Function()? clearError,
    TResult? Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)?
        voiceResponseReceived,
    TResult? Function(String sourceMessageId, WordAlignment alignment)?
        applyAlignment,
  }) {
    return deleteSession?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String childId, String? characterId, String? trackId)?
        createSession,
    TResult Function(String message, String? characterId, String? messageId)?
        sendMessage,
    TResult Function(int? limit)? loadHistory,
    TResult Function(String sessionId, String childId, String? characterId)?
        resumeSession,
    TResult Function()? deleteSession,
    TResult Function()? retry,
    TResult Function()? clearError,
    TResult Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)?
        voiceResponseReceived,
    TResult Function(String sourceMessageId, WordAlignment alignment)?
        applyAlignment,
    required TResult orElse(),
  }) {
    if (deleteSession != null) {
      return deleteSession();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(CreateSessionEvent value) createSession,
    required TResult Function(SendMessageEvent value) sendMessage,
    required TResult Function(LoadHistoryEvent value) loadHistory,
    required TResult Function(ResumeSessionEvent value) resumeSession,
    required TResult Function(DeleteSessionEvent value) deleteSession,
    required TResult Function(RetryEvent value) retry,
    required TResult Function(ClearErrorEvent value) clearError,
    required TResult Function(VoiceResponseReceivedEvent value)
        voiceResponseReceived,
    required TResult Function(ApplyAlignmentEvent value) applyAlignment,
  }) {
    return deleteSession(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(CreateSessionEvent value)? createSession,
    TResult? Function(SendMessageEvent value)? sendMessage,
    TResult? Function(LoadHistoryEvent value)? loadHistory,
    TResult? Function(ResumeSessionEvent value)? resumeSession,
    TResult? Function(DeleteSessionEvent value)? deleteSession,
    TResult? Function(RetryEvent value)? retry,
    TResult? Function(ClearErrorEvent value)? clearError,
    TResult? Function(VoiceResponseReceivedEvent value)? voiceResponseReceived,
    TResult? Function(ApplyAlignmentEvent value)? applyAlignment,
  }) {
    return deleteSession?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(CreateSessionEvent value)? createSession,
    TResult Function(SendMessageEvent value)? sendMessage,
    TResult Function(LoadHistoryEvent value)? loadHistory,
    TResult Function(ResumeSessionEvent value)? resumeSession,
    TResult Function(DeleteSessionEvent value)? deleteSession,
    TResult Function(RetryEvent value)? retry,
    TResult Function(ClearErrorEvent value)? clearError,
    TResult Function(VoiceResponseReceivedEvent value)? voiceResponseReceived,
    TResult Function(ApplyAlignmentEvent value)? applyAlignment,
    required TResult orElse(),
  }) {
    if (deleteSession != null) {
      return deleteSession(this);
    }
    return orElse();
  }
}

abstract class DeleteSessionEvent implements ConversationEvent {
  const factory DeleteSessionEvent() = _$DeleteSessionEventImpl;
}

/// @nodoc
abstract class _$$RetryEventImplCopyWith<$Res> {
  factory _$$RetryEventImplCopyWith(
          _$RetryEventImpl value, $Res Function(_$RetryEventImpl) then) =
      __$$RetryEventImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$RetryEventImplCopyWithImpl<$Res>
    extends _$ConversationEventCopyWithImpl<$Res, _$RetryEventImpl>
    implements _$$RetryEventImplCopyWith<$Res> {
  __$$RetryEventImplCopyWithImpl(
      _$RetryEventImpl _value, $Res Function(_$RetryEventImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$RetryEventImpl implements RetryEvent {
  const _$RetryEventImpl();

  @override
  String toString() {
    return 'ConversationEvent.retry()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$RetryEventImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(
            String childId, String? characterId, String? trackId)
        createSession,
    required TResult Function(
            String message, String? characterId, String? messageId)
        sendMessage,
    required TResult Function(int? limit) loadHistory,
    required TResult Function(
            String sessionId, String childId, String? characterId)
        resumeSession,
    required TResult Function() deleteSession,
    required TResult Function() retry,
    required TResult Function() clearError,
    required TResult Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)
        voiceResponseReceived,
    required TResult Function(String sourceMessageId, WordAlignment alignment)
        applyAlignment,
  }) {
    return retry();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String childId, String? characterId, String? trackId)?
        createSession,
    TResult? Function(String message, String? characterId, String? messageId)?
        sendMessage,
    TResult? Function(int? limit)? loadHistory,
    TResult? Function(String sessionId, String childId, String? characterId)?
        resumeSession,
    TResult? Function()? deleteSession,
    TResult? Function()? retry,
    TResult? Function()? clearError,
    TResult? Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)?
        voiceResponseReceived,
    TResult? Function(String sourceMessageId, WordAlignment alignment)?
        applyAlignment,
  }) {
    return retry?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String childId, String? characterId, String? trackId)?
        createSession,
    TResult Function(String message, String? characterId, String? messageId)?
        sendMessage,
    TResult Function(int? limit)? loadHistory,
    TResult Function(String sessionId, String childId, String? characterId)?
        resumeSession,
    TResult Function()? deleteSession,
    TResult Function()? retry,
    TResult Function()? clearError,
    TResult Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)?
        voiceResponseReceived,
    TResult Function(String sourceMessageId, WordAlignment alignment)?
        applyAlignment,
    required TResult orElse(),
  }) {
    if (retry != null) {
      return retry();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(CreateSessionEvent value) createSession,
    required TResult Function(SendMessageEvent value) sendMessage,
    required TResult Function(LoadHistoryEvent value) loadHistory,
    required TResult Function(ResumeSessionEvent value) resumeSession,
    required TResult Function(DeleteSessionEvent value) deleteSession,
    required TResult Function(RetryEvent value) retry,
    required TResult Function(ClearErrorEvent value) clearError,
    required TResult Function(VoiceResponseReceivedEvent value)
        voiceResponseReceived,
    required TResult Function(ApplyAlignmentEvent value) applyAlignment,
  }) {
    return retry(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(CreateSessionEvent value)? createSession,
    TResult? Function(SendMessageEvent value)? sendMessage,
    TResult? Function(LoadHistoryEvent value)? loadHistory,
    TResult? Function(ResumeSessionEvent value)? resumeSession,
    TResult? Function(DeleteSessionEvent value)? deleteSession,
    TResult? Function(RetryEvent value)? retry,
    TResult? Function(ClearErrorEvent value)? clearError,
    TResult? Function(VoiceResponseReceivedEvent value)? voiceResponseReceived,
    TResult? Function(ApplyAlignmentEvent value)? applyAlignment,
  }) {
    return retry?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(CreateSessionEvent value)? createSession,
    TResult Function(SendMessageEvent value)? sendMessage,
    TResult Function(LoadHistoryEvent value)? loadHistory,
    TResult Function(ResumeSessionEvent value)? resumeSession,
    TResult Function(DeleteSessionEvent value)? deleteSession,
    TResult Function(RetryEvent value)? retry,
    TResult Function(ClearErrorEvent value)? clearError,
    TResult Function(VoiceResponseReceivedEvent value)? voiceResponseReceived,
    TResult Function(ApplyAlignmentEvent value)? applyAlignment,
    required TResult orElse(),
  }) {
    if (retry != null) {
      return retry(this);
    }
    return orElse();
  }
}

abstract class RetryEvent implements ConversationEvent {
  const factory RetryEvent() = _$RetryEventImpl;
}

/// @nodoc
abstract class _$$ClearErrorEventImplCopyWith<$Res> {
  factory _$$ClearErrorEventImplCopyWith(_$ClearErrorEventImpl value,
          $Res Function(_$ClearErrorEventImpl) then) =
      __$$ClearErrorEventImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$ClearErrorEventImplCopyWithImpl<$Res>
    extends _$ConversationEventCopyWithImpl<$Res, _$ClearErrorEventImpl>
    implements _$$ClearErrorEventImplCopyWith<$Res> {
  __$$ClearErrorEventImplCopyWithImpl(
      _$ClearErrorEventImpl _value, $Res Function(_$ClearErrorEventImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$ClearErrorEventImpl implements ClearErrorEvent {
  const _$ClearErrorEventImpl();

  @override
  String toString() {
    return 'ConversationEvent.clearError()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$ClearErrorEventImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(
            String childId, String? characterId, String? trackId)
        createSession,
    required TResult Function(
            String message, String? characterId, String? messageId)
        sendMessage,
    required TResult Function(int? limit) loadHistory,
    required TResult Function(
            String sessionId, String childId, String? characterId)
        resumeSession,
    required TResult Function() deleteSession,
    required TResult Function() retry,
    required TResult Function() clearError,
    required TResult Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)
        voiceResponseReceived,
    required TResult Function(String sourceMessageId, WordAlignment alignment)
        applyAlignment,
  }) {
    return clearError();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String childId, String? characterId, String? trackId)?
        createSession,
    TResult? Function(String message, String? characterId, String? messageId)?
        sendMessage,
    TResult? Function(int? limit)? loadHistory,
    TResult? Function(String sessionId, String childId, String? characterId)?
        resumeSession,
    TResult? Function()? deleteSession,
    TResult? Function()? retry,
    TResult? Function()? clearError,
    TResult? Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)?
        voiceResponseReceived,
    TResult? Function(String sourceMessageId, WordAlignment alignment)?
        applyAlignment,
  }) {
    return clearError?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String childId, String? characterId, String? trackId)?
        createSession,
    TResult Function(String message, String? characterId, String? messageId)?
        sendMessage,
    TResult Function(int? limit)? loadHistory,
    TResult Function(String sessionId, String childId, String? characterId)?
        resumeSession,
    TResult Function()? deleteSession,
    TResult Function()? retry,
    TResult Function()? clearError,
    TResult Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)?
        voiceResponseReceived,
    TResult Function(String sourceMessageId, WordAlignment alignment)?
        applyAlignment,
    required TResult orElse(),
  }) {
    if (clearError != null) {
      return clearError();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(CreateSessionEvent value) createSession,
    required TResult Function(SendMessageEvent value) sendMessage,
    required TResult Function(LoadHistoryEvent value) loadHistory,
    required TResult Function(ResumeSessionEvent value) resumeSession,
    required TResult Function(DeleteSessionEvent value) deleteSession,
    required TResult Function(RetryEvent value) retry,
    required TResult Function(ClearErrorEvent value) clearError,
    required TResult Function(VoiceResponseReceivedEvent value)
        voiceResponseReceived,
    required TResult Function(ApplyAlignmentEvent value) applyAlignment,
  }) {
    return clearError(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(CreateSessionEvent value)? createSession,
    TResult? Function(SendMessageEvent value)? sendMessage,
    TResult? Function(LoadHistoryEvent value)? loadHistory,
    TResult? Function(ResumeSessionEvent value)? resumeSession,
    TResult? Function(DeleteSessionEvent value)? deleteSession,
    TResult? Function(RetryEvent value)? retry,
    TResult? Function(ClearErrorEvent value)? clearError,
    TResult? Function(VoiceResponseReceivedEvent value)? voiceResponseReceived,
    TResult? Function(ApplyAlignmentEvent value)? applyAlignment,
  }) {
    return clearError?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(CreateSessionEvent value)? createSession,
    TResult Function(SendMessageEvent value)? sendMessage,
    TResult Function(LoadHistoryEvent value)? loadHistory,
    TResult Function(ResumeSessionEvent value)? resumeSession,
    TResult Function(DeleteSessionEvent value)? deleteSession,
    TResult Function(RetryEvent value)? retry,
    TResult Function(ClearErrorEvent value)? clearError,
    TResult Function(VoiceResponseReceivedEvent value)? voiceResponseReceived,
    TResult Function(ApplyAlignmentEvent value)? applyAlignment,
    required TResult orElse(),
  }) {
    if (clearError != null) {
      return clearError(this);
    }
    return orElse();
  }
}

abstract class ClearErrorEvent implements ConversationEvent {
  const factory ClearErrorEvent() = _$ClearErrorEventImpl;
}

/// @nodoc
abstract class _$$VoiceResponseReceivedEventImplCopyWith<$Res> {
  factory _$$VoiceResponseReceivedEventImplCopyWith(
          _$VoiceResponseReceivedEventImpl value,
          $Res Function(_$VoiceResponseReceivedEventImpl) then) =
      __$$VoiceResponseReceivedEventImplCopyWithImpl<$Res>;
  @useResult
  $Res call(
      {String transcript,
      String responseText,
      String? mode,
      int? energyLevel,
      bool? shouldAssess,
      List<String>? activeSkills,
      Map<String, dynamic>? skillAttempted,
      Map<String, dynamic>? safetyFlags,
      WordAlignment? alignment});
}

/// @nodoc
class __$$VoiceResponseReceivedEventImplCopyWithImpl<$Res>
    extends _$ConversationEventCopyWithImpl<$Res,
        _$VoiceResponseReceivedEventImpl>
    implements _$$VoiceResponseReceivedEventImplCopyWith<$Res> {
  __$$VoiceResponseReceivedEventImplCopyWithImpl(
      _$VoiceResponseReceivedEventImpl _value,
      $Res Function(_$VoiceResponseReceivedEventImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? transcript = null,
    Object? responseText = null,
    Object? mode = freezed,
    Object? energyLevel = freezed,
    Object? shouldAssess = freezed,
    Object? activeSkills = freezed,
    Object? skillAttempted = freezed,
    Object? safetyFlags = freezed,
    Object? alignment = freezed,
  }) {
    return _then(_$VoiceResponseReceivedEventImpl(
      transcript: null == transcript
          ? _value.transcript
          : transcript // ignore: cast_nullable_to_non_nullable
              as String,
      responseText: null == responseText
          ? _value.responseText
          : responseText // ignore: cast_nullable_to_non_nullable
              as String,
      mode: freezed == mode
          ? _value.mode
          : mode // ignore: cast_nullable_to_non_nullable
              as String?,
      energyLevel: freezed == energyLevel
          ? _value.energyLevel
          : energyLevel // ignore: cast_nullable_to_non_nullable
              as int?,
      shouldAssess: freezed == shouldAssess
          ? _value.shouldAssess
          : shouldAssess // ignore: cast_nullable_to_non_nullable
              as bool?,
      activeSkills: freezed == activeSkills
          ? _value._activeSkills
          : activeSkills // ignore: cast_nullable_to_non_nullable
              as List<String>?,
      skillAttempted: freezed == skillAttempted
          ? _value._skillAttempted
          : skillAttempted // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
      safetyFlags: freezed == safetyFlags
          ? _value._safetyFlags
          : safetyFlags // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
      alignment: freezed == alignment
          ? _value.alignment
          : alignment // ignore: cast_nullable_to_non_nullable
              as WordAlignment?,
    ));
  }
}

/// @nodoc

class _$VoiceResponseReceivedEventImpl implements VoiceResponseReceivedEvent {
  const _$VoiceResponseReceivedEventImpl(
      {required this.transcript,
      required this.responseText,
      this.mode,
      this.energyLevel,
      this.shouldAssess,
      final List<String>? activeSkills,
      final Map<String, dynamic>? skillAttempted,
      final Map<String, dynamic>? safetyFlags,
      this.alignment})
      : _activeSkills = activeSkills,
        _skillAttempted = skillAttempted,
        _safetyFlags = safetyFlags;

  @override
  final String transcript;
  @override
  final String responseText;
// Agent state fields (Bug #2 & #3 fix)
  @override
  final String? mode;
  @override
  final int? energyLevel;
  @override
  final bool? shouldAssess;
  final List<String>? _activeSkills;
  @override
  List<String>? get activeSkills {
    final value = _activeSkills;
    if (value == null) return null;
    if (_activeSkills is EqualUnmodifiableListView) return _activeSkills;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  final Map<String, dynamic>? _skillAttempted;
  @override
  Map<String, dynamic>? get skillAttempted {
    final value = _skillAttempted;
    if (value == null) return null;
    if (_skillAttempted is EqualUnmodifiableMapView) return _skillAttempted;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  final Map<String, dynamic>? _safetyFlags;
  @override
  Map<String, dynamic>? get safetyFlags {
    final value = _safetyFlags;
    if (value == null) return null;
    if (_safetyFlags is EqualUnmodifiableMapView) return _safetyFlags;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  @override
  final WordAlignment? alignment;

  @override
  String toString() {
    return 'ConversationEvent.voiceResponseReceived(transcript: $transcript, responseText: $responseText, mode: $mode, energyLevel: $energyLevel, shouldAssess: $shouldAssess, activeSkills: $activeSkills, skillAttempted: $skillAttempted, safetyFlags: $safetyFlags, alignment: $alignment)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$VoiceResponseReceivedEventImpl &&
            (identical(other.transcript, transcript) ||
                other.transcript == transcript) &&
            (identical(other.responseText, responseText) ||
                other.responseText == responseText) &&
            (identical(other.mode, mode) || other.mode == mode) &&
            (identical(other.energyLevel, energyLevel) ||
                other.energyLevel == energyLevel) &&
            (identical(other.shouldAssess, shouldAssess) ||
                other.shouldAssess == shouldAssess) &&
            const DeepCollectionEquality()
                .equals(other._activeSkills, _activeSkills) &&
            const DeepCollectionEquality()
                .equals(other._skillAttempted, _skillAttempted) &&
            const DeepCollectionEquality()
                .equals(other._safetyFlags, _safetyFlags) &&
            (identical(other.alignment, alignment) ||
                other.alignment == alignment));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      transcript,
      responseText,
      mode,
      energyLevel,
      shouldAssess,
      const DeepCollectionEquality().hash(_activeSkills),
      const DeepCollectionEquality().hash(_skillAttempted),
      const DeepCollectionEquality().hash(_safetyFlags),
      alignment);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$VoiceResponseReceivedEventImplCopyWith<_$VoiceResponseReceivedEventImpl>
      get copyWith => __$$VoiceResponseReceivedEventImplCopyWithImpl<
          _$VoiceResponseReceivedEventImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(
            String childId, String? characterId, String? trackId)
        createSession,
    required TResult Function(
            String message, String? characterId, String? messageId)
        sendMessage,
    required TResult Function(int? limit) loadHistory,
    required TResult Function(
            String sessionId, String childId, String? characterId)
        resumeSession,
    required TResult Function() deleteSession,
    required TResult Function() retry,
    required TResult Function() clearError,
    required TResult Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)
        voiceResponseReceived,
    required TResult Function(String sourceMessageId, WordAlignment alignment)
        applyAlignment,
  }) {
    return voiceResponseReceived(transcript, responseText, mode, energyLevel,
        shouldAssess, activeSkills, skillAttempted, safetyFlags, alignment);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String childId, String? characterId, String? trackId)?
        createSession,
    TResult? Function(String message, String? characterId, String? messageId)?
        sendMessage,
    TResult? Function(int? limit)? loadHistory,
    TResult? Function(String sessionId, String childId, String? characterId)?
        resumeSession,
    TResult? Function()? deleteSession,
    TResult? Function()? retry,
    TResult? Function()? clearError,
    TResult? Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)?
        voiceResponseReceived,
    TResult? Function(String sourceMessageId, WordAlignment alignment)?
        applyAlignment,
  }) {
    return voiceResponseReceived?.call(
        transcript,
        responseText,
        mode,
        energyLevel,
        shouldAssess,
        activeSkills,
        skillAttempted,
        safetyFlags,
        alignment);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String childId, String? characterId, String? trackId)?
        createSession,
    TResult Function(String message, String? characterId, String? messageId)?
        sendMessage,
    TResult Function(int? limit)? loadHistory,
    TResult Function(String sessionId, String childId, String? characterId)?
        resumeSession,
    TResult Function()? deleteSession,
    TResult Function()? retry,
    TResult Function()? clearError,
    TResult Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)?
        voiceResponseReceived,
    TResult Function(String sourceMessageId, WordAlignment alignment)?
        applyAlignment,
    required TResult orElse(),
  }) {
    if (voiceResponseReceived != null) {
      return voiceResponseReceived(transcript, responseText, mode, energyLevel,
          shouldAssess, activeSkills, skillAttempted, safetyFlags, alignment);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(CreateSessionEvent value) createSession,
    required TResult Function(SendMessageEvent value) sendMessage,
    required TResult Function(LoadHistoryEvent value) loadHistory,
    required TResult Function(ResumeSessionEvent value) resumeSession,
    required TResult Function(DeleteSessionEvent value) deleteSession,
    required TResult Function(RetryEvent value) retry,
    required TResult Function(ClearErrorEvent value) clearError,
    required TResult Function(VoiceResponseReceivedEvent value)
        voiceResponseReceived,
    required TResult Function(ApplyAlignmentEvent value) applyAlignment,
  }) {
    return voiceResponseReceived(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(CreateSessionEvent value)? createSession,
    TResult? Function(SendMessageEvent value)? sendMessage,
    TResult? Function(LoadHistoryEvent value)? loadHistory,
    TResult? Function(ResumeSessionEvent value)? resumeSession,
    TResult? Function(DeleteSessionEvent value)? deleteSession,
    TResult? Function(RetryEvent value)? retry,
    TResult? Function(ClearErrorEvent value)? clearError,
    TResult? Function(VoiceResponseReceivedEvent value)? voiceResponseReceived,
    TResult? Function(ApplyAlignmentEvent value)? applyAlignment,
  }) {
    return voiceResponseReceived?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(CreateSessionEvent value)? createSession,
    TResult Function(SendMessageEvent value)? sendMessage,
    TResult Function(LoadHistoryEvent value)? loadHistory,
    TResult Function(ResumeSessionEvent value)? resumeSession,
    TResult Function(DeleteSessionEvent value)? deleteSession,
    TResult Function(RetryEvent value)? retry,
    TResult Function(ClearErrorEvent value)? clearError,
    TResult Function(VoiceResponseReceivedEvent value)? voiceResponseReceived,
    TResult Function(ApplyAlignmentEvent value)? applyAlignment,
    required TResult orElse(),
  }) {
    if (voiceResponseReceived != null) {
      return voiceResponseReceived(this);
    }
    return orElse();
  }
}

abstract class VoiceResponseReceivedEvent implements ConversationEvent {
  const factory VoiceResponseReceivedEvent(
      {required final String transcript,
      required final String responseText,
      final String? mode,
      final int? energyLevel,
      final bool? shouldAssess,
      final List<String>? activeSkills,
      final Map<String, dynamic>? skillAttempted,
      final Map<String, dynamic>? safetyFlags,
      final WordAlignment? alignment}) = _$VoiceResponseReceivedEventImpl;

  String get transcript;
  String get responseText; // Agent state fields (Bug #2 & #3 fix)
  String? get mode;
  int? get energyLevel;
  bool? get shouldAssess;
  List<String>? get activeSkills;
  Map<String, dynamic>? get skillAttempted;
  Map<String, dynamic>? get safetyFlags;
  WordAlignment? get alignment;
  @JsonKey(ignore: true)
  _$$VoiceResponseReceivedEventImplCopyWith<_$VoiceResponseReceivedEventImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ApplyAlignmentEventImplCopyWith<$Res> {
  factory _$$ApplyAlignmentEventImplCopyWith(_$ApplyAlignmentEventImpl value,
          $Res Function(_$ApplyAlignmentEventImpl) then) =
      __$$ApplyAlignmentEventImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String sourceMessageId, WordAlignment alignment});
}

/// @nodoc
class __$$ApplyAlignmentEventImplCopyWithImpl<$Res>
    extends _$ConversationEventCopyWithImpl<$Res, _$ApplyAlignmentEventImpl>
    implements _$$ApplyAlignmentEventImplCopyWith<$Res> {
  __$$ApplyAlignmentEventImplCopyWithImpl(_$ApplyAlignmentEventImpl _value,
      $Res Function(_$ApplyAlignmentEventImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sourceMessageId = null,
    Object? alignment = null,
  }) {
    return _then(_$ApplyAlignmentEventImpl(
      sourceMessageId: null == sourceMessageId
          ? _value.sourceMessageId
          : sourceMessageId // ignore: cast_nullable_to_non_nullable
              as String,
      alignment: null == alignment
          ? _value.alignment
          : alignment // ignore: cast_nullable_to_non_nullable
              as WordAlignment,
    ));
  }
}

/// @nodoc

class _$ApplyAlignmentEventImpl implements ApplyAlignmentEvent {
  const _$ApplyAlignmentEventImpl(
      {required this.sourceMessageId, required this.alignment});

  @override
  final String sourceMessageId;
  @override
  final WordAlignment alignment;

  @override
  String toString() {
    return 'ConversationEvent.applyAlignment(sourceMessageId: $sourceMessageId, alignment: $alignment)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ApplyAlignmentEventImpl &&
            (identical(other.sourceMessageId, sourceMessageId) ||
                other.sourceMessageId == sourceMessageId) &&
            (identical(other.alignment, alignment) ||
                other.alignment == alignment));
  }

  @override
  int get hashCode => Object.hash(runtimeType, sourceMessageId, alignment);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ApplyAlignmentEventImplCopyWith<_$ApplyAlignmentEventImpl> get copyWith =>
      __$$ApplyAlignmentEventImplCopyWithImpl<_$ApplyAlignmentEventImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(
            String childId, String? characterId, String? trackId)
        createSession,
    required TResult Function(
            String message, String? characterId, String? messageId)
        sendMessage,
    required TResult Function(int? limit) loadHistory,
    required TResult Function(
            String sessionId, String childId, String? characterId)
        resumeSession,
    required TResult Function() deleteSession,
    required TResult Function() retry,
    required TResult Function() clearError,
    required TResult Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)
        voiceResponseReceived,
    required TResult Function(String sourceMessageId, WordAlignment alignment)
        applyAlignment,
  }) {
    return applyAlignment(sourceMessageId, alignment);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String childId, String? characterId, String? trackId)?
        createSession,
    TResult? Function(String message, String? characterId, String? messageId)?
        sendMessage,
    TResult? Function(int? limit)? loadHistory,
    TResult? Function(String sessionId, String childId, String? characterId)?
        resumeSession,
    TResult? Function()? deleteSession,
    TResult? Function()? retry,
    TResult? Function()? clearError,
    TResult? Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)?
        voiceResponseReceived,
    TResult? Function(String sourceMessageId, WordAlignment alignment)?
        applyAlignment,
  }) {
    return applyAlignment?.call(sourceMessageId, alignment);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String childId, String? characterId, String? trackId)?
        createSession,
    TResult Function(String message, String? characterId, String? messageId)?
        sendMessage,
    TResult Function(int? limit)? loadHistory,
    TResult Function(String sessionId, String childId, String? characterId)?
        resumeSession,
    TResult Function()? deleteSession,
    TResult Function()? retry,
    TResult Function()? clearError,
    TResult Function(
            String transcript,
            String responseText,
            String? mode,
            int? energyLevel,
            bool? shouldAssess,
            List<String>? activeSkills,
            Map<String, dynamic>? skillAttempted,
            Map<String, dynamic>? safetyFlags,
            WordAlignment? alignment)?
        voiceResponseReceived,
    TResult Function(String sourceMessageId, WordAlignment alignment)?
        applyAlignment,
    required TResult orElse(),
  }) {
    if (applyAlignment != null) {
      return applyAlignment(sourceMessageId, alignment);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(CreateSessionEvent value) createSession,
    required TResult Function(SendMessageEvent value) sendMessage,
    required TResult Function(LoadHistoryEvent value) loadHistory,
    required TResult Function(ResumeSessionEvent value) resumeSession,
    required TResult Function(DeleteSessionEvent value) deleteSession,
    required TResult Function(RetryEvent value) retry,
    required TResult Function(ClearErrorEvent value) clearError,
    required TResult Function(VoiceResponseReceivedEvent value)
        voiceResponseReceived,
    required TResult Function(ApplyAlignmentEvent value) applyAlignment,
  }) {
    return applyAlignment(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(CreateSessionEvent value)? createSession,
    TResult? Function(SendMessageEvent value)? sendMessage,
    TResult? Function(LoadHistoryEvent value)? loadHistory,
    TResult? Function(ResumeSessionEvent value)? resumeSession,
    TResult? Function(DeleteSessionEvent value)? deleteSession,
    TResult? Function(RetryEvent value)? retry,
    TResult? Function(ClearErrorEvent value)? clearError,
    TResult? Function(VoiceResponseReceivedEvent value)? voiceResponseReceived,
    TResult? Function(ApplyAlignmentEvent value)? applyAlignment,
  }) {
    return applyAlignment?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(CreateSessionEvent value)? createSession,
    TResult Function(SendMessageEvent value)? sendMessage,
    TResult Function(LoadHistoryEvent value)? loadHistory,
    TResult Function(ResumeSessionEvent value)? resumeSession,
    TResult Function(DeleteSessionEvent value)? deleteSession,
    TResult Function(RetryEvent value)? retry,
    TResult Function(ClearErrorEvent value)? clearError,
    TResult Function(VoiceResponseReceivedEvent value)? voiceResponseReceived,
    TResult Function(ApplyAlignmentEvent value)? applyAlignment,
    required TResult orElse(),
  }) {
    if (applyAlignment != null) {
      return applyAlignment(this);
    }
    return orElse();
  }
}

abstract class ApplyAlignmentEvent implements ConversationEvent {
  const factory ApplyAlignmentEvent(
      {required final String sourceMessageId,
      required final WordAlignment alignment}) = _$ApplyAlignmentEventImpl;

  String get sourceMessageId;
  WordAlignment get alignment;
  @JsonKey(ignore: true)
  _$$ApplyAlignmentEventImplCopyWith<_$ApplyAlignmentEventImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
