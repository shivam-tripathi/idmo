// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'conversation_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$ConversationState {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() creatingSession,
    required TResult Function(String sessionId, String childId) sessionReady,
    required TResult Function(String sessionId, String childId) loadingHistory,
    required TResult Function(String sessionId, String childId,
            List<Message> messages, String pendingMessage)
        sendingMessage,
    required TResult Function(String sessionId, String childId,
            List<Message> messages, String streamingText, double? energyLevel)
        streaming,
    required TResult Function(
            String sessionId,
            String childId,
            List<Message> messages,
            AgentResponse? lastResponse,
            String? sourceMessageId)
        messageSuccess,
    required TResult Function(
            String sessionId, String childId, List<Message> messages)
        historyLoaded,
    required TResult Function(String message, String? sessionId,
            String? childId, List<Message>? messages)
        error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? creatingSession,
    TResult? Function(String sessionId, String childId)? sessionReady,
    TResult? Function(String sessionId, String childId)? loadingHistory,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            String pendingMessage)?
        sendingMessage,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            String streamingText, double? energyLevel)?
        streaming,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            AgentResponse? lastResponse, String? sourceMessageId)?
        messageSuccess,
    TResult? Function(String sessionId, String childId, List<Message> messages)?
        historyLoaded,
    TResult? Function(String message, String? sessionId, String? childId,
            List<Message>? messages)?
        error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? creatingSession,
    TResult Function(String sessionId, String childId)? sessionReady,
    TResult Function(String sessionId, String childId)? loadingHistory,
    TResult Function(String sessionId, String childId, List<Message> messages,
            String pendingMessage)?
        sendingMessage,
    TResult Function(String sessionId, String childId, List<Message> messages,
            String streamingText, double? energyLevel)?
        streaming,
    TResult Function(String sessionId, String childId, List<Message> messages,
            AgentResponse? lastResponse, String? sourceMessageId)?
        messageSuccess,
    TResult Function(String sessionId, String childId, List<Message> messages)?
        historyLoaded,
    TResult Function(String message, String? sessionId, String? childId,
            List<Message>? messages)?
        error,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_CreatingSession value) creatingSession,
    required TResult Function(_SessionReady value) sessionReady,
    required TResult Function(_LoadingHistory value) loadingHistory,
    required TResult Function(_SendingMessage value) sendingMessage,
    required TResult Function(_Streaming value) streaming,
    required TResult Function(_MessageSuccess value) messageSuccess,
    required TResult Function(_HistoryLoaded value) historyLoaded,
    required TResult Function(_Error value) error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_CreatingSession value)? creatingSession,
    TResult? Function(_SessionReady value)? sessionReady,
    TResult? Function(_LoadingHistory value)? loadingHistory,
    TResult? Function(_SendingMessage value)? sendingMessage,
    TResult? Function(_Streaming value)? streaming,
    TResult? Function(_MessageSuccess value)? messageSuccess,
    TResult? Function(_HistoryLoaded value)? historyLoaded,
    TResult? Function(_Error value)? error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_CreatingSession value)? creatingSession,
    TResult Function(_SessionReady value)? sessionReady,
    TResult Function(_LoadingHistory value)? loadingHistory,
    TResult Function(_SendingMessage value)? sendingMessage,
    TResult Function(_Streaming value)? streaming,
    TResult Function(_MessageSuccess value)? messageSuccess,
    TResult Function(_HistoryLoaded value)? historyLoaded,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ConversationStateCopyWith<$Res> {
  factory $ConversationStateCopyWith(
          ConversationState value, $Res Function(ConversationState) then) =
      _$ConversationStateCopyWithImpl<$Res, ConversationState>;
}

/// @nodoc
class _$ConversationStateCopyWithImpl<$Res, $Val extends ConversationState>
    implements $ConversationStateCopyWith<$Res> {
  _$ConversationStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;
}

/// @nodoc
abstract class _$$InitialImplCopyWith<$Res> {
  factory _$$InitialImplCopyWith(
          _$InitialImpl value, $Res Function(_$InitialImpl) then) =
      __$$InitialImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$InitialImplCopyWithImpl<$Res>
    extends _$ConversationStateCopyWithImpl<$Res, _$InitialImpl>
    implements _$$InitialImplCopyWith<$Res> {
  __$$InitialImplCopyWithImpl(
      _$InitialImpl _value, $Res Function(_$InitialImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$InitialImpl implements _Initial {
  const _$InitialImpl();

  @override
  String toString() {
    return 'ConversationState.initial()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$InitialImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() creatingSession,
    required TResult Function(String sessionId, String childId) sessionReady,
    required TResult Function(String sessionId, String childId) loadingHistory,
    required TResult Function(String sessionId, String childId,
            List<Message> messages, String pendingMessage)
        sendingMessage,
    required TResult Function(String sessionId, String childId,
            List<Message> messages, String streamingText, double? energyLevel)
        streaming,
    required TResult Function(
            String sessionId,
            String childId,
            List<Message> messages,
            AgentResponse? lastResponse,
            String? sourceMessageId)
        messageSuccess,
    required TResult Function(
            String sessionId, String childId, List<Message> messages)
        historyLoaded,
    required TResult Function(String message, String? sessionId,
            String? childId, List<Message>? messages)
        error,
  }) {
    return initial();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? creatingSession,
    TResult? Function(String sessionId, String childId)? sessionReady,
    TResult? Function(String sessionId, String childId)? loadingHistory,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            String pendingMessage)?
        sendingMessage,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            String streamingText, double? energyLevel)?
        streaming,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            AgentResponse? lastResponse, String? sourceMessageId)?
        messageSuccess,
    TResult? Function(String sessionId, String childId, List<Message> messages)?
        historyLoaded,
    TResult? Function(String message, String? sessionId, String? childId,
            List<Message>? messages)?
        error,
  }) {
    return initial?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? creatingSession,
    TResult Function(String sessionId, String childId)? sessionReady,
    TResult Function(String sessionId, String childId)? loadingHistory,
    TResult Function(String sessionId, String childId, List<Message> messages,
            String pendingMessage)?
        sendingMessage,
    TResult Function(String sessionId, String childId, List<Message> messages,
            String streamingText, double? energyLevel)?
        streaming,
    TResult Function(String sessionId, String childId, List<Message> messages,
            AgentResponse? lastResponse, String? sourceMessageId)?
        messageSuccess,
    TResult Function(String sessionId, String childId, List<Message> messages)?
        historyLoaded,
    TResult Function(String message, String? sessionId, String? childId,
            List<Message>? messages)?
        error,
    required TResult orElse(),
  }) {
    if (initial != null) {
      return initial();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_CreatingSession value) creatingSession,
    required TResult Function(_SessionReady value) sessionReady,
    required TResult Function(_LoadingHistory value) loadingHistory,
    required TResult Function(_SendingMessage value) sendingMessage,
    required TResult Function(_Streaming value) streaming,
    required TResult Function(_MessageSuccess value) messageSuccess,
    required TResult Function(_HistoryLoaded value) historyLoaded,
    required TResult Function(_Error value) error,
  }) {
    return initial(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_CreatingSession value)? creatingSession,
    TResult? Function(_SessionReady value)? sessionReady,
    TResult? Function(_LoadingHistory value)? loadingHistory,
    TResult? Function(_SendingMessage value)? sendingMessage,
    TResult? Function(_Streaming value)? streaming,
    TResult? Function(_MessageSuccess value)? messageSuccess,
    TResult? Function(_HistoryLoaded value)? historyLoaded,
    TResult? Function(_Error value)? error,
  }) {
    return initial?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_CreatingSession value)? creatingSession,
    TResult Function(_SessionReady value)? sessionReady,
    TResult Function(_LoadingHistory value)? loadingHistory,
    TResult Function(_SendingMessage value)? sendingMessage,
    TResult Function(_Streaming value)? streaming,
    TResult Function(_MessageSuccess value)? messageSuccess,
    TResult Function(_HistoryLoaded value)? historyLoaded,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (initial != null) {
      return initial(this);
    }
    return orElse();
  }
}

abstract class _Initial implements ConversationState {
  const factory _Initial() = _$InitialImpl;
}

/// @nodoc
abstract class _$$CreatingSessionImplCopyWith<$Res> {
  factory _$$CreatingSessionImplCopyWith(_$CreatingSessionImpl value,
          $Res Function(_$CreatingSessionImpl) then) =
      __$$CreatingSessionImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$CreatingSessionImplCopyWithImpl<$Res>
    extends _$ConversationStateCopyWithImpl<$Res, _$CreatingSessionImpl>
    implements _$$CreatingSessionImplCopyWith<$Res> {
  __$$CreatingSessionImplCopyWithImpl(
      _$CreatingSessionImpl _value, $Res Function(_$CreatingSessionImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$CreatingSessionImpl implements _CreatingSession {
  const _$CreatingSessionImpl();

  @override
  String toString() {
    return 'ConversationState.creatingSession()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$CreatingSessionImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() creatingSession,
    required TResult Function(String sessionId, String childId) sessionReady,
    required TResult Function(String sessionId, String childId) loadingHistory,
    required TResult Function(String sessionId, String childId,
            List<Message> messages, String pendingMessage)
        sendingMessage,
    required TResult Function(String sessionId, String childId,
            List<Message> messages, String streamingText, double? energyLevel)
        streaming,
    required TResult Function(
            String sessionId,
            String childId,
            List<Message> messages,
            AgentResponse? lastResponse,
            String? sourceMessageId)
        messageSuccess,
    required TResult Function(
            String sessionId, String childId, List<Message> messages)
        historyLoaded,
    required TResult Function(String message, String? sessionId,
            String? childId, List<Message>? messages)
        error,
  }) {
    return creatingSession();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? creatingSession,
    TResult? Function(String sessionId, String childId)? sessionReady,
    TResult? Function(String sessionId, String childId)? loadingHistory,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            String pendingMessage)?
        sendingMessage,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            String streamingText, double? energyLevel)?
        streaming,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            AgentResponse? lastResponse, String? sourceMessageId)?
        messageSuccess,
    TResult? Function(String sessionId, String childId, List<Message> messages)?
        historyLoaded,
    TResult? Function(String message, String? sessionId, String? childId,
            List<Message>? messages)?
        error,
  }) {
    return creatingSession?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? creatingSession,
    TResult Function(String sessionId, String childId)? sessionReady,
    TResult Function(String sessionId, String childId)? loadingHistory,
    TResult Function(String sessionId, String childId, List<Message> messages,
            String pendingMessage)?
        sendingMessage,
    TResult Function(String sessionId, String childId, List<Message> messages,
            String streamingText, double? energyLevel)?
        streaming,
    TResult Function(String sessionId, String childId, List<Message> messages,
            AgentResponse? lastResponse, String? sourceMessageId)?
        messageSuccess,
    TResult Function(String sessionId, String childId, List<Message> messages)?
        historyLoaded,
    TResult Function(String message, String? sessionId, String? childId,
            List<Message>? messages)?
        error,
    required TResult orElse(),
  }) {
    if (creatingSession != null) {
      return creatingSession();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_CreatingSession value) creatingSession,
    required TResult Function(_SessionReady value) sessionReady,
    required TResult Function(_LoadingHistory value) loadingHistory,
    required TResult Function(_SendingMessage value) sendingMessage,
    required TResult Function(_Streaming value) streaming,
    required TResult Function(_MessageSuccess value) messageSuccess,
    required TResult Function(_HistoryLoaded value) historyLoaded,
    required TResult Function(_Error value) error,
  }) {
    return creatingSession(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_CreatingSession value)? creatingSession,
    TResult? Function(_SessionReady value)? sessionReady,
    TResult? Function(_LoadingHistory value)? loadingHistory,
    TResult? Function(_SendingMessage value)? sendingMessage,
    TResult? Function(_Streaming value)? streaming,
    TResult? Function(_MessageSuccess value)? messageSuccess,
    TResult? Function(_HistoryLoaded value)? historyLoaded,
    TResult? Function(_Error value)? error,
  }) {
    return creatingSession?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_CreatingSession value)? creatingSession,
    TResult Function(_SessionReady value)? sessionReady,
    TResult Function(_LoadingHistory value)? loadingHistory,
    TResult Function(_SendingMessage value)? sendingMessage,
    TResult Function(_Streaming value)? streaming,
    TResult Function(_MessageSuccess value)? messageSuccess,
    TResult Function(_HistoryLoaded value)? historyLoaded,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (creatingSession != null) {
      return creatingSession(this);
    }
    return orElse();
  }
}

abstract class _CreatingSession implements ConversationState {
  const factory _CreatingSession() = _$CreatingSessionImpl;
}

/// @nodoc
abstract class _$$SessionReadyImplCopyWith<$Res> {
  factory _$$SessionReadyImplCopyWith(
          _$SessionReadyImpl value, $Res Function(_$SessionReadyImpl) then) =
      __$$SessionReadyImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String sessionId, String childId});
}

/// @nodoc
class __$$SessionReadyImplCopyWithImpl<$Res>
    extends _$ConversationStateCopyWithImpl<$Res, _$SessionReadyImpl>
    implements _$$SessionReadyImplCopyWith<$Res> {
  __$$SessionReadyImplCopyWithImpl(
      _$SessionReadyImpl _value, $Res Function(_$SessionReadyImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = null,
    Object? childId = null,
  }) {
    return _then(_$SessionReadyImpl(
      sessionId: null == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as String,
      childId: null == childId
          ? _value.childId
          : childId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$SessionReadyImpl implements _SessionReady {
  const _$SessionReadyImpl({required this.sessionId, required this.childId});

  @override
  final String sessionId;
  @override
  final String childId;

  @override
  String toString() {
    return 'ConversationState.sessionReady(sessionId: $sessionId, childId: $childId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SessionReadyImpl &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            (identical(other.childId, childId) || other.childId == childId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, sessionId, childId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SessionReadyImplCopyWith<_$SessionReadyImpl> get copyWith =>
      __$$SessionReadyImplCopyWithImpl<_$SessionReadyImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() creatingSession,
    required TResult Function(String sessionId, String childId) sessionReady,
    required TResult Function(String sessionId, String childId) loadingHistory,
    required TResult Function(String sessionId, String childId,
            List<Message> messages, String pendingMessage)
        sendingMessage,
    required TResult Function(String sessionId, String childId,
            List<Message> messages, String streamingText, double? energyLevel)
        streaming,
    required TResult Function(
            String sessionId,
            String childId,
            List<Message> messages,
            AgentResponse? lastResponse,
            String? sourceMessageId)
        messageSuccess,
    required TResult Function(
            String sessionId, String childId, List<Message> messages)
        historyLoaded,
    required TResult Function(String message, String? sessionId,
            String? childId, List<Message>? messages)
        error,
  }) {
    return sessionReady(sessionId, childId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? creatingSession,
    TResult? Function(String sessionId, String childId)? sessionReady,
    TResult? Function(String sessionId, String childId)? loadingHistory,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            String pendingMessage)?
        sendingMessage,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            String streamingText, double? energyLevel)?
        streaming,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            AgentResponse? lastResponse, String? sourceMessageId)?
        messageSuccess,
    TResult? Function(String sessionId, String childId, List<Message> messages)?
        historyLoaded,
    TResult? Function(String message, String? sessionId, String? childId,
            List<Message>? messages)?
        error,
  }) {
    return sessionReady?.call(sessionId, childId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? creatingSession,
    TResult Function(String sessionId, String childId)? sessionReady,
    TResult Function(String sessionId, String childId)? loadingHistory,
    TResult Function(String sessionId, String childId, List<Message> messages,
            String pendingMessage)?
        sendingMessage,
    TResult Function(String sessionId, String childId, List<Message> messages,
            String streamingText, double? energyLevel)?
        streaming,
    TResult Function(String sessionId, String childId, List<Message> messages,
            AgentResponse? lastResponse, String? sourceMessageId)?
        messageSuccess,
    TResult Function(String sessionId, String childId, List<Message> messages)?
        historyLoaded,
    TResult Function(String message, String? sessionId, String? childId,
            List<Message>? messages)?
        error,
    required TResult orElse(),
  }) {
    if (sessionReady != null) {
      return sessionReady(sessionId, childId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_CreatingSession value) creatingSession,
    required TResult Function(_SessionReady value) sessionReady,
    required TResult Function(_LoadingHistory value) loadingHistory,
    required TResult Function(_SendingMessage value) sendingMessage,
    required TResult Function(_Streaming value) streaming,
    required TResult Function(_MessageSuccess value) messageSuccess,
    required TResult Function(_HistoryLoaded value) historyLoaded,
    required TResult Function(_Error value) error,
  }) {
    return sessionReady(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_CreatingSession value)? creatingSession,
    TResult? Function(_SessionReady value)? sessionReady,
    TResult? Function(_LoadingHistory value)? loadingHistory,
    TResult? Function(_SendingMessage value)? sendingMessage,
    TResult? Function(_Streaming value)? streaming,
    TResult? Function(_MessageSuccess value)? messageSuccess,
    TResult? Function(_HistoryLoaded value)? historyLoaded,
    TResult? Function(_Error value)? error,
  }) {
    return sessionReady?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_CreatingSession value)? creatingSession,
    TResult Function(_SessionReady value)? sessionReady,
    TResult Function(_LoadingHistory value)? loadingHistory,
    TResult Function(_SendingMessage value)? sendingMessage,
    TResult Function(_Streaming value)? streaming,
    TResult Function(_MessageSuccess value)? messageSuccess,
    TResult Function(_HistoryLoaded value)? historyLoaded,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (sessionReady != null) {
      return sessionReady(this);
    }
    return orElse();
  }
}

abstract class _SessionReady implements ConversationState {
  const factory _SessionReady(
      {required final String sessionId,
      required final String childId}) = _$SessionReadyImpl;

  String get sessionId;
  String get childId;
  @JsonKey(ignore: true)
  _$$SessionReadyImplCopyWith<_$SessionReadyImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$LoadingHistoryImplCopyWith<$Res> {
  factory _$$LoadingHistoryImplCopyWith(_$LoadingHistoryImpl value,
          $Res Function(_$LoadingHistoryImpl) then) =
      __$$LoadingHistoryImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String sessionId, String childId});
}

/// @nodoc
class __$$LoadingHistoryImplCopyWithImpl<$Res>
    extends _$ConversationStateCopyWithImpl<$Res, _$LoadingHistoryImpl>
    implements _$$LoadingHistoryImplCopyWith<$Res> {
  __$$LoadingHistoryImplCopyWithImpl(
      _$LoadingHistoryImpl _value, $Res Function(_$LoadingHistoryImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = null,
    Object? childId = null,
  }) {
    return _then(_$LoadingHistoryImpl(
      sessionId: null == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as String,
      childId: null == childId
          ? _value.childId
          : childId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$LoadingHistoryImpl implements _LoadingHistory {
  const _$LoadingHistoryImpl({required this.sessionId, required this.childId});

  @override
  final String sessionId;
  @override
  final String childId;

  @override
  String toString() {
    return 'ConversationState.loadingHistory(sessionId: $sessionId, childId: $childId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LoadingHistoryImpl &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            (identical(other.childId, childId) || other.childId == childId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, sessionId, childId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$LoadingHistoryImplCopyWith<_$LoadingHistoryImpl> get copyWith =>
      __$$LoadingHistoryImplCopyWithImpl<_$LoadingHistoryImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() creatingSession,
    required TResult Function(String sessionId, String childId) sessionReady,
    required TResult Function(String sessionId, String childId) loadingHistory,
    required TResult Function(String sessionId, String childId,
            List<Message> messages, String pendingMessage)
        sendingMessage,
    required TResult Function(String sessionId, String childId,
            List<Message> messages, String streamingText, double? energyLevel)
        streaming,
    required TResult Function(
            String sessionId,
            String childId,
            List<Message> messages,
            AgentResponse? lastResponse,
            String? sourceMessageId)
        messageSuccess,
    required TResult Function(
            String sessionId, String childId, List<Message> messages)
        historyLoaded,
    required TResult Function(String message, String? sessionId,
            String? childId, List<Message>? messages)
        error,
  }) {
    return loadingHistory(sessionId, childId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? creatingSession,
    TResult? Function(String sessionId, String childId)? sessionReady,
    TResult? Function(String sessionId, String childId)? loadingHistory,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            String pendingMessage)?
        sendingMessage,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            String streamingText, double? energyLevel)?
        streaming,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            AgentResponse? lastResponse, String? sourceMessageId)?
        messageSuccess,
    TResult? Function(String sessionId, String childId, List<Message> messages)?
        historyLoaded,
    TResult? Function(String message, String? sessionId, String? childId,
            List<Message>? messages)?
        error,
  }) {
    return loadingHistory?.call(sessionId, childId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? creatingSession,
    TResult Function(String sessionId, String childId)? sessionReady,
    TResult Function(String sessionId, String childId)? loadingHistory,
    TResult Function(String sessionId, String childId, List<Message> messages,
            String pendingMessage)?
        sendingMessage,
    TResult Function(String sessionId, String childId, List<Message> messages,
            String streamingText, double? energyLevel)?
        streaming,
    TResult Function(String sessionId, String childId, List<Message> messages,
            AgentResponse? lastResponse, String? sourceMessageId)?
        messageSuccess,
    TResult Function(String sessionId, String childId, List<Message> messages)?
        historyLoaded,
    TResult Function(String message, String? sessionId, String? childId,
            List<Message>? messages)?
        error,
    required TResult orElse(),
  }) {
    if (loadingHistory != null) {
      return loadingHistory(sessionId, childId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_CreatingSession value) creatingSession,
    required TResult Function(_SessionReady value) sessionReady,
    required TResult Function(_LoadingHistory value) loadingHistory,
    required TResult Function(_SendingMessage value) sendingMessage,
    required TResult Function(_Streaming value) streaming,
    required TResult Function(_MessageSuccess value) messageSuccess,
    required TResult Function(_HistoryLoaded value) historyLoaded,
    required TResult Function(_Error value) error,
  }) {
    return loadingHistory(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_CreatingSession value)? creatingSession,
    TResult? Function(_SessionReady value)? sessionReady,
    TResult? Function(_LoadingHistory value)? loadingHistory,
    TResult? Function(_SendingMessage value)? sendingMessage,
    TResult? Function(_Streaming value)? streaming,
    TResult? Function(_MessageSuccess value)? messageSuccess,
    TResult? Function(_HistoryLoaded value)? historyLoaded,
    TResult? Function(_Error value)? error,
  }) {
    return loadingHistory?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_CreatingSession value)? creatingSession,
    TResult Function(_SessionReady value)? sessionReady,
    TResult Function(_LoadingHistory value)? loadingHistory,
    TResult Function(_SendingMessage value)? sendingMessage,
    TResult Function(_Streaming value)? streaming,
    TResult Function(_MessageSuccess value)? messageSuccess,
    TResult Function(_HistoryLoaded value)? historyLoaded,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (loadingHistory != null) {
      return loadingHistory(this);
    }
    return orElse();
  }
}

abstract class _LoadingHistory implements ConversationState {
  const factory _LoadingHistory(
      {required final String sessionId,
      required final String childId}) = _$LoadingHistoryImpl;

  String get sessionId;
  String get childId;
  @JsonKey(ignore: true)
  _$$LoadingHistoryImplCopyWith<_$LoadingHistoryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$SendingMessageImplCopyWith<$Res> {
  factory _$$SendingMessageImplCopyWith(_$SendingMessageImpl value,
          $Res Function(_$SendingMessageImpl) then) =
      __$$SendingMessageImplCopyWithImpl<$Res>;
  @useResult
  $Res call(
      {String sessionId,
      String childId,
      List<Message> messages,
      String pendingMessage});
}

/// @nodoc
class __$$SendingMessageImplCopyWithImpl<$Res>
    extends _$ConversationStateCopyWithImpl<$Res, _$SendingMessageImpl>
    implements _$$SendingMessageImplCopyWith<$Res> {
  __$$SendingMessageImplCopyWithImpl(
      _$SendingMessageImpl _value, $Res Function(_$SendingMessageImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = null,
    Object? childId = null,
    Object? messages = null,
    Object? pendingMessage = null,
  }) {
    return _then(_$SendingMessageImpl(
      sessionId: null == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as String,
      childId: null == childId
          ? _value.childId
          : childId // ignore: cast_nullable_to_non_nullable
              as String,
      messages: null == messages
          ? _value._messages
          : messages // ignore: cast_nullable_to_non_nullable
              as List<Message>,
      pendingMessage: null == pendingMessage
          ? _value.pendingMessage
          : pendingMessage // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$SendingMessageImpl implements _SendingMessage {
  const _$SendingMessageImpl(
      {required this.sessionId,
      required this.childId,
      required final List<Message> messages,
      required this.pendingMessage})
      : _messages = messages;

  @override
  final String sessionId;
  @override
  final String childId;
  final List<Message> _messages;
  @override
  List<Message> get messages {
    if (_messages is EqualUnmodifiableListView) return _messages;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_messages);
  }

  @override
  final String pendingMessage;

  @override
  String toString() {
    return 'ConversationState.sendingMessage(sessionId: $sessionId, childId: $childId, messages: $messages, pendingMessage: $pendingMessage)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SendingMessageImpl &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            (identical(other.childId, childId) || other.childId == childId) &&
            const DeepCollectionEquality().equals(other._messages, _messages) &&
            (identical(other.pendingMessage, pendingMessage) ||
                other.pendingMessage == pendingMessage));
  }

  @override
  int get hashCode => Object.hash(runtimeType, sessionId, childId,
      const DeepCollectionEquality().hash(_messages), pendingMessage);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SendingMessageImplCopyWith<_$SendingMessageImpl> get copyWith =>
      __$$SendingMessageImplCopyWithImpl<_$SendingMessageImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() creatingSession,
    required TResult Function(String sessionId, String childId) sessionReady,
    required TResult Function(String sessionId, String childId) loadingHistory,
    required TResult Function(String sessionId, String childId,
            List<Message> messages, String pendingMessage)
        sendingMessage,
    required TResult Function(String sessionId, String childId,
            List<Message> messages, String streamingText, double? energyLevel)
        streaming,
    required TResult Function(
            String sessionId,
            String childId,
            List<Message> messages,
            AgentResponse? lastResponse,
            String? sourceMessageId)
        messageSuccess,
    required TResult Function(
            String sessionId, String childId, List<Message> messages)
        historyLoaded,
    required TResult Function(String message, String? sessionId,
            String? childId, List<Message>? messages)
        error,
  }) {
    return sendingMessage(sessionId, childId, messages, pendingMessage);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? creatingSession,
    TResult? Function(String sessionId, String childId)? sessionReady,
    TResult? Function(String sessionId, String childId)? loadingHistory,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            String pendingMessage)?
        sendingMessage,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            String streamingText, double? energyLevel)?
        streaming,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            AgentResponse? lastResponse, String? sourceMessageId)?
        messageSuccess,
    TResult? Function(String sessionId, String childId, List<Message> messages)?
        historyLoaded,
    TResult? Function(String message, String? sessionId, String? childId,
            List<Message>? messages)?
        error,
  }) {
    return sendingMessage?.call(sessionId, childId, messages, pendingMessage);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? creatingSession,
    TResult Function(String sessionId, String childId)? sessionReady,
    TResult Function(String sessionId, String childId)? loadingHistory,
    TResult Function(String sessionId, String childId, List<Message> messages,
            String pendingMessage)?
        sendingMessage,
    TResult Function(String sessionId, String childId, List<Message> messages,
            String streamingText, double? energyLevel)?
        streaming,
    TResult Function(String sessionId, String childId, List<Message> messages,
            AgentResponse? lastResponse, String? sourceMessageId)?
        messageSuccess,
    TResult Function(String sessionId, String childId, List<Message> messages)?
        historyLoaded,
    TResult Function(String message, String? sessionId, String? childId,
            List<Message>? messages)?
        error,
    required TResult orElse(),
  }) {
    if (sendingMessage != null) {
      return sendingMessage(sessionId, childId, messages, pendingMessage);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_CreatingSession value) creatingSession,
    required TResult Function(_SessionReady value) sessionReady,
    required TResult Function(_LoadingHistory value) loadingHistory,
    required TResult Function(_SendingMessage value) sendingMessage,
    required TResult Function(_Streaming value) streaming,
    required TResult Function(_MessageSuccess value) messageSuccess,
    required TResult Function(_HistoryLoaded value) historyLoaded,
    required TResult Function(_Error value) error,
  }) {
    return sendingMessage(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_CreatingSession value)? creatingSession,
    TResult? Function(_SessionReady value)? sessionReady,
    TResult? Function(_LoadingHistory value)? loadingHistory,
    TResult? Function(_SendingMessage value)? sendingMessage,
    TResult? Function(_Streaming value)? streaming,
    TResult? Function(_MessageSuccess value)? messageSuccess,
    TResult? Function(_HistoryLoaded value)? historyLoaded,
    TResult? Function(_Error value)? error,
  }) {
    return sendingMessage?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_CreatingSession value)? creatingSession,
    TResult Function(_SessionReady value)? sessionReady,
    TResult Function(_LoadingHistory value)? loadingHistory,
    TResult Function(_SendingMessage value)? sendingMessage,
    TResult Function(_Streaming value)? streaming,
    TResult Function(_MessageSuccess value)? messageSuccess,
    TResult Function(_HistoryLoaded value)? historyLoaded,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (sendingMessage != null) {
      return sendingMessage(this);
    }
    return orElse();
  }
}

abstract class _SendingMessage implements ConversationState {
  const factory _SendingMessage(
      {required final String sessionId,
      required final String childId,
      required final List<Message> messages,
      required final String pendingMessage}) = _$SendingMessageImpl;

  String get sessionId;
  String get childId;
  List<Message> get messages;
  String get pendingMessage;
  @JsonKey(ignore: true)
  _$$SendingMessageImplCopyWith<_$SendingMessageImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$StreamingImplCopyWith<$Res> {
  factory _$$StreamingImplCopyWith(
          _$StreamingImpl value, $Res Function(_$StreamingImpl) then) =
      __$$StreamingImplCopyWithImpl<$Res>;
  @useResult
  $Res call(
      {String sessionId,
      String childId,
      List<Message> messages,
      String streamingText,
      double? energyLevel});
}

/// @nodoc
class __$$StreamingImplCopyWithImpl<$Res>
    extends _$ConversationStateCopyWithImpl<$Res, _$StreamingImpl>
    implements _$$StreamingImplCopyWith<$Res> {
  __$$StreamingImplCopyWithImpl(
      _$StreamingImpl _value, $Res Function(_$StreamingImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = null,
    Object? childId = null,
    Object? messages = null,
    Object? streamingText = null,
    Object? energyLevel = freezed,
  }) {
    return _then(_$StreamingImpl(
      sessionId: null == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as String,
      childId: null == childId
          ? _value.childId
          : childId // ignore: cast_nullable_to_non_nullable
              as String,
      messages: null == messages
          ? _value._messages
          : messages // ignore: cast_nullable_to_non_nullable
              as List<Message>,
      streamingText: null == streamingText
          ? _value.streamingText
          : streamingText // ignore: cast_nullable_to_non_nullable
              as String,
      energyLevel: freezed == energyLevel
          ? _value.energyLevel
          : energyLevel // ignore: cast_nullable_to_non_nullable
              as double?,
    ));
  }
}

/// @nodoc

class _$StreamingImpl implements _Streaming {
  const _$StreamingImpl(
      {required this.sessionId,
      required this.childId,
      required final List<Message> messages,
      required this.streamingText,
      required this.energyLevel})
      : _messages = messages;

  @override
  final String sessionId;
  @override
  final String childId;
  final List<Message> _messages;
  @override
  List<Message> get messages {
    if (_messages is EqualUnmodifiableListView) return _messages;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_messages);
  }

  @override
  final String streamingText;
  @override
  final double? energyLevel;

  @override
  String toString() {
    return 'ConversationState.streaming(sessionId: $sessionId, childId: $childId, messages: $messages, streamingText: $streamingText, energyLevel: $energyLevel)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StreamingImpl &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            (identical(other.childId, childId) || other.childId == childId) &&
            const DeepCollectionEquality().equals(other._messages, _messages) &&
            (identical(other.streamingText, streamingText) ||
                other.streamingText == streamingText) &&
            (identical(other.energyLevel, energyLevel) ||
                other.energyLevel == energyLevel));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      sessionId,
      childId,
      const DeepCollectionEquality().hash(_messages),
      streamingText,
      energyLevel);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$StreamingImplCopyWith<_$StreamingImpl> get copyWith =>
      __$$StreamingImplCopyWithImpl<_$StreamingImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() creatingSession,
    required TResult Function(String sessionId, String childId) sessionReady,
    required TResult Function(String sessionId, String childId) loadingHistory,
    required TResult Function(String sessionId, String childId,
            List<Message> messages, String pendingMessage)
        sendingMessage,
    required TResult Function(String sessionId, String childId,
            List<Message> messages, String streamingText, double? energyLevel)
        streaming,
    required TResult Function(
            String sessionId,
            String childId,
            List<Message> messages,
            AgentResponse? lastResponse,
            String? sourceMessageId)
        messageSuccess,
    required TResult Function(
            String sessionId, String childId, List<Message> messages)
        historyLoaded,
    required TResult Function(String message, String? sessionId,
            String? childId, List<Message>? messages)
        error,
  }) {
    return streaming(sessionId, childId, messages, streamingText, energyLevel);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? creatingSession,
    TResult? Function(String sessionId, String childId)? sessionReady,
    TResult? Function(String sessionId, String childId)? loadingHistory,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            String pendingMessage)?
        sendingMessage,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            String streamingText, double? energyLevel)?
        streaming,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            AgentResponse? lastResponse, String? sourceMessageId)?
        messageSuccess,
    TResult? Function(String sessionId, String childId, List<Message> messages)?
        historyLoaded,
    TResult? Function(String message, String? sessionId, String? childId,
            List<Message>? messages)?
        error,
  }) {
    return streaming?.call(
        sessionId, childId, messages, streamingText, energyLevel);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? creatingSession,
    TResult Function(String sessionId, String childId)? sessionReady,
    TResult Function(String sessionId, String childId)? loadingHistory,
    TResult Function(String sessionId, String childId, List<Message> messages,
            String pendingMessage)?
        sendingMessage,
    TResult Function(String sessionId, String childId, List<Message> messages,
            String streamingText, double? energyLevel)?
        streaming,
    TResult Function(String sessionId, String childId, List<Message> messages,
            AgentResponse? lastResponse, String? sourceMessageId)?
        messageSuccess,
    TResult Function(String sessionId, String childId, List<Message> messages)?
        historyLoaded,
    TResult Function(String message, String? sessionId, String? childId,
            List<Message>? messages)?
        error,
    required TResult orElse(),
  }) {
    if (streaming != null) {
      return streaming(
          sessionId, childId, messages, streamingText, energyLevel);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_CreatingSession value) creatingSession,
    required TResult Function(_SessionReady value) sessionReady,
    required TResult Function(_LoadingHistory value) loadingHistory,
    required TResult Function(_SendingMessage value) sendingMessage,
    required TResult Function(_Streaming value) streaming,
    required TResult Function(_MessageSuccess value) messageSuccess,
    required TResult Function(_HistoryLoaded value) historyLoaded,
    required TResult Function(_Error value) error,
  }) {
    return streaming(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_CreatingSession value)? creatingSession,
    TResult? Function(_SessionReady value)? sessionReady,
    TResult? Function(_LoadingHistory value)? loadingHistory,
    TResult? Function(_SendingMessage value)? sendingMessage,
    TResult? Function(_Streaming value)? streaming,
    TResult? Function(_MessageSuccess value)? messageSuccess,
    TResult? Function(_HistoryLoaded value)? historyLoaded,
    TResult? Function(_Error value)? error,
  }) {
    return streaming?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_CreatingSession value)? creatingSession,
    TResult Function(_SessionReady value)? sessionReady,
    TResult Function(_LoadingHistory value)? loadingHistory,
    TResult Function(_SendingMessage value)? sendingMessage,
    TResult Function(_Streaming value)? streaming,
    TResult Function(_MessageSuccess value)? messageSuccess,
    TResult Function(_HistoryLoaded value)? historyLoaded,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (streaming != null) {
      return streaming(this);
    }
    return orElse();
  }
}

abstract class _Streaming implements ConversationState {
  const factory _Streaming(
      {required final String sessionId,
      required final String childId,
      required final List<Message> messages,
      required final String streamingText,
      required final double? energyLevel}) = _$StreamingImpl;

  String get sessionId;
  String get childId;
  List<Message> get messages;
  String get streamingText;
  double? get energyLevel;
  @JsonKey(ignore: true)
  _$$StreamingImplCopyWith<_$StreamingImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$MessageSuccessImplCopyWith<$Res> {
  factory _$$MessageSuccessImplCopyWith(_$MessageSuccessImpl value,
          $Res Function(_$MessageSuccessImpl) then) =
      __$$MessageSuccessImplCopyWithImpl<$Res>;
  @useResult
  $Res call(
      {String sessionId,
      String childId,
      List<Message> messages,
      AgentResponse? lastResponse,
      String? sourceMessageId});
}

/// @nodoc
class __$$MessageSuccessImplCopyWithImpl<$Res>
    extends _$ConversationStateCopyWithImpl<$Res, _$MessageSuccessImpl>
    implements _$$MessageSuccessImplCopyWith<$Res> {
  __$$MessageSuccessImplCopyWithImpl(
      _$MessageSuccessImpl _value, $Res Function(_$MessageSuccessImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = null,
    Object? childId = null,
    Object? messages = null,
    Object? lastResponse = freezed,
    Object? sourceMessageId = freezed,
  }) {
    return _then(_$MessageSuccessImpl(
      sessionId: null == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as String,
      childId: null == childId
          ? _value.childId
          : childId // ignore: cast_nullable_to_non_nullable
              as String,
      messages: null == messages
          ? _value._messages
          : messages // ignore: cast_nullable_to_non_nullable
              as List<Message>,
      lastResponse: freezed == lastResponse
          ? _value.lastResponse
          : lastResponse // ignore: cast_nullable_to_non_nullable
              as AgentResponse?,
      sourceMessageId: freezed == sourceMessageId
          ? _value.sourceMessageId
          : sourceMessageId // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$MessageSuccessImpl implements _MessageSuccess {
  const _$MessageSuccessImpl(
      {required this.sessionId,
      required this.childId,
      required final List<Message> messages,
      required this.lastResponse,
      this.sourceMessageId})
      : _messages = messages;

  @override
  final String sessionId;
  @override
  final String childId;
  final List<Message> _messages;
  @override
  List<Message> get messages {
    if (_messages is EqualUnmodifiableListView) return _messages;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_messages);
  }

  @override
  final AgentResponse? lastResponse;
  @override
  final String? sourceMessageId;

  @override
  String toString() {
    return 'ConversationState.messageSuccess(sessionId: $sessionId, childId: $childId, messages: $messages, lastResponse: $lastResponse, sourceMessageId: $sourceMessageId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MessageSuccessImpl &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            (identical(other.childId, childId) || other.childId == childId) &&
            const DeepCollectionEquality().equals(other._messages, _messages) &&
            (identical(other.lastResponse, lastResponse) ||
                other.lastResponse == lastResponse) &&
            (identical(other.sourceMessageId, sourceMessageId) ||
                other.sourceMessageId == sourceMessageId));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      sessionId,
      childId,
      const DeepCollectionEquality().hash(_messages),
      lastResponse,
      sourceMessageId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$MessageSuccessImplCopyWith<_$MessageSuccessImpl> get copyWith =>
      __$$MessageSuccessImplCopyWithImpl<_$MessageSuccessImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() creatingSession,
    required TResult Function(String sessionId, String childId) sessionReady,
    required TResult Function(String sessionId, String childId) loadingHistory,
    required TResult Function(String sessionId, String childId,
            List<Message> messages, String pendingMessage)
        sendingMessage,
    required TResult Function(String sessionId, String childId,
            List<Message> messages, String streamingText, double? energyLevel)
        streaming,
    required TResult Function(
            String sessionId,
            String childId,
            List<Message> messages,
            AgentResponse? lastResponse,
            String? sourceMessageId)
        messageSuccess,
    required TResult Function(
            String sessionId, String childId, List<Message> messages)
        historyLoaded,
    required TResult Function(String message, String? sessionId,
            String? childId, List<Message>? messages)
        error,
  }) {
    return messageSuccess(
        sessionId, childId, messages, lastResponse, sourceMessageId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? creatingSession,
    TResult? Function(String sessionId, String childId)? sessionReady,
    TResult? Function(String sessionId, String childId)? loadingHistory,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            String pendingMessage)?
        sendingMessage,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            String streamingText, double? energyLevel)?
        streaming,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            AgentResponse? lastResponse, String? sourceMessageId)?
        messageSuccess,
    TResult? Function(String sessionId, String childId, List<Message> messages)?
        historyLoaded,
    TResult? Function(String message, String? sessionId, String? childId,
            List<Message>? messages)?
        error,
  }) {
    return messageSuccess?.call(
        sessionId, childId, messages, lastResponse, sourceMessageId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? creatingSession,
    TResult Function(String sessionId, String childId)? sessionReady,
    TResult Function(String sessionId, String childId)? loadingHistory,
    TResult Function(String sessionId, String childId, List<Message> messages,
            String pendingMessage)?
        sendingMessage,
    TResult Function(String sessionId, String childId, List<Message> messages,
            String streamingText, double? energyLevel)?
        streaming,
    TResult Function(String sessionId, String childId, List<Message> messages,
            AgentResponse? lastResponse, String? sourceMessageId)?
        messageSuccess,
    TResult Function(String sessionId, String childId, List<Message> messages)?
        historyLoaded,
    TResult Function(String message, String? sessionId, String? childId,
            List<Message>? messages)?
        error,
    required TResult orElse(),
  }) {
    if (messageSuccess != null) {
      return messageSuccess(
          sessionId, childId, messages, lastResponse, sourceMessageId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_CreatingSession value) creatingSession,
    required TResult Function(_SessionReady value) sessionReady,
    required TResult Function(_LoadingHistory value) loadingHistory,
    required TResult Function(_SendingMessage value) sendingMessage,
    required TResult Function(_Streaming value) streaming,
    required TResult Function(_MessageSuccess value) messageSuccess,
    required TResult Function(_HistoryLoaded value) historyLoaded,
    required TResult Function(_Error value) error,
  }) {
    return messageSuccess(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_CreatingSession value)? creatingSession,
    TResult? Function(_SessionReady value)? sessionReady,
    TResult? Function(_LoadingHistory value)? loadingHistory,
    TResult? Function(_SendingMessage value)? sendingMessage,
    TResult? Function(_Streaming value)? streaming,
    TResult? Function(_MessageSuccess value)? messageSuccess,
    TResult? Function(_HistoryLoaded value)? historyLoaded,
    TResult? Function(_Error value)? error,
  }) {
    return messageSuccess?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_CreatingSession value)? creatingSession,
    TResult Function(_SessionReady value)? sessionReady,
    TResult Function(_LoadingHistory value)? loadingHistory,
    TResult Function(_SendingMessage value)? sendingMessage,
    TResult Function(_Streaming value)? streaming,
    TResult Function(_MessageSuccess value)? messageSuccess,
    TResult Function(_HistoryLoaded value)? historyLoaded,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (messageSuccess != null) {
      return messageSuccess(this);
    }
    return orElse();
  }
}

abstract class _MessageSuccess implements ConversationState {
  const factory _MessageSuccess(
      {required final String sessionId,
      required final String childId,
      required final List<Message> messages,
      required final AgentResponse? lastResponse,
      final String? sourceMessageId}) = _$MessageSuccessImpl;

  String get sessionId;
  String get childId;
  List<Message> get messages;
  AgentResponse? get lastResponse;
  String? get sourceMessageId;
  @JsonKey(ignore: true)
  _$$MessageSuccessImplCopyWith<_$MessageSuccessImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$HistoryLoadedImplCopyWith<$Res> {
  factory _$$HistoryLoadedImplCopyWith(
          _$HistoryLoadedImpl value, $Res Function(_$HistoryLoadedImpl) then) =
      __$$HistoryLoadedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String sessionId, String childId, List<Message> messages});
}

/// @nodoc
class __$$HistoryLoadedImplCopyWithImpl<$Res>
    extends _$ConversationStateCopyWithImpl<$Res, _$HistoryLoadedImpl>
    implements _$$HistoryLoadedImplCopyWith<$Res> {
  __$$HistoryLoadedImplCopyWithImpl(
      _$HistoryLoadedImpl _value, $Res Function(_$HistoryLoadedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = null,
    Object? childId = null,
    Object? messages = null,
  }) {
    return _then(_$HistoryLoadedImpl(
      sessionId: null == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as String,
      childId: null == childId
          ? _value.childId
          : childId // ignore: cast_nullable_to_non_nullable
              as String,
      messages: null == messages
          ? _value._messages
          : messages // ignore: cast_nullable_to_non_nullable
              as List<Message>,
    ));
  }
}

/// @nodoc

class _$HistoryLoadedImpl implements _HistoryLoaded {
  const _$HistoryLoadedImpl(
      {required this.sessionId,
      required this.childId,
      required final List<Message> messages})
      : _messages = messages;

  @override
  final String sessionId;
  @override
  final String childId;
  final List<Message> _messages;
  @override
  List<Message> get messages {
    if (_messages is EqualUnmodifiableListView) return _messages;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_messages);
  }

  @override
  String toString() {
    return 'ConversationState.historyLoaded(sessionId: $sessionId, childId: $childId, messages: $messages)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HistoryLoadedImpl &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            (identical(other.childId, childId) || other.childId == childId) &&
            const DeepCollectionEquality().equals(other._messages, _messages));
  }

  @override
  int get hashCode => Object.hash(runtimeType, sessionId, childId,
      const DeepCollectionEquality().hash(_messages));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$HistoryLoadedImplCopyWith<_$HistoryLoadedImpl> get copyWith =>
      __$$HistoryLoadedImplCopyWithImpl<_$HistoryLoadedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() creatingSession,
    required TResult Function(String sessionId, String childId) sessionReady,
    required TResult Function(String sessionId, String childId) loadingHistory,
    required TResult Function(String sessionId, String childId,
            List<Message> messages, String pendingMessage)
        sendingMessage,
    required TResult Function(String sessionId, String childId,
            List<Message> messages, String streamingText, double? energyLevel)
        streaming,
    required TResult Function(
            String sessionId,
            String childId,
            List<Message> messages,
            AgentResponse? lastResponse,
            String? sourceMessageId)
        messageSuccess,
    required TResult Function(
            String sessionId, String childId, List<Message> messages)
        historyLoaded,
    required TResult Function(String message, String? sessionId,
            String? childId, List<Message>? messages)
        error,
  }) {
    return historyLoaded(sessionId, childId, messages);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? creatingSession,
    TResult? Function(String sessionId, String childId)? sessionReady,
    TResult? Function(String sessionId, String childId)? loadingHistory,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            String pendingMessage)?
        sendingMessage,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            String streamingText, double? energyLevel)?
        streaming,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            AgentResponse? lastResponse, String? sourceMessageId)?
        messageSuccess,
    TResult? Function(String sessionId, String childId, List<Message> messages)?
        historyLoaded,
    TResult? Function(String message, String? sessionId, String? childId,
            List<Message>? messages)?
        error,
  }) {
    return historyLoaded?.call(sessionId, childId, messages);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? creatingSession,
    TResult Function(String sessionId, String childId)? sessionReady,
    TResult Function(String sessionId, String childId)? loadingHistory,
    TResult Function(String sessionId, String childId, List<Message> messages,
            String pendingMessage)?
        sendingMessage,
    TResult Function(String sessionId, String childId, List<Message> messages,
            String streamingText, double? energyLevel)?
        streaming,
    TResult Function(String sessionId, String childId, List<Message> messages,
            AgentResponse? lastResponse, String? sourceMessageId)?
        messageSuccess,
    TResult Function(String sessionId, String childId, List<Message> messages)?
        historyLoaded,
    TResult Function(String message, String? sessionId, String? childId,
            List<Message>? messages)?
        error,
    required TResult orElse(),
  }) {
    if (historyLoaded != null) {
      return historyLoaded(sessionId, childId, messages);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_CreatingSession value) creatingSession,
    required TResult Function(_SessionReady value) sessionReady,
    required TResult Function(_LoadingHistory value) loadingHistory,
    required TResult Function(_SendingMessage value) sendingMessage,
    required TResult Function(_Streaming value) streaming,
    required TResult Function(_MessageSuccess value) messageSuccess,
    required TResult Function(_HistoryLoaded value) historyLoaded,
    required TResult Function(_Error value) error,
  }) {
    return historyLoaded(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_CreatingSession value)? creatingSession,
    TResult? Function(_SessionReady value)? sessionReady,
    TResult? Function(_LoadingHistory value)? loadingHistory,
    TResult? Function(_SendingMessage value)? sendingMessage,
    TResult? Function(_Streaming value)? streaming,
    TResult? Function(_MessageSuccess value)? messageSuccess,
    TResult? Function(_HistoryLoaded value)? historyLoaded,
    TResult? Function(_Error value)? error,
  }) {
    return historyLoaded?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_CreatingSession value)? creatingSession,
    TResult Function(_SessionReady value)? sessionReady,
    TResult Function(_LoadingHistory value)? loadingHistory,
    TResult Function(_SendingMessage value)? sendingMessage,
    TResult Function(_Streaming value)? streaming,
    TResult Function(_MessageSuccess value)? messageSuccess,
    TResult Function(_HistoryLoaded value)? historyLoaded,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (historyLoaded != null) {
      return historyLoaded(this);
    }
    return orElse();
  }
}

abstract class _HistoryLoaded implements ConversationState {
  const factory _HistoryLoaded(
      {required final String sessionId,
      required final String childId,
      required final List<Message> messages}) = _$HistoryLoadedImpl;

  String get sessionId;
  String get childId;
  List<Message> get messages;
  @JsonKey(ignore: true)
  _$$HistoryLoadedImplCopyWith<_$HistoryLoadedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ErrorImplCopyWith<$Res> {
  factory _$$ErrorImplCopyWith(
          _$ErrorImpl value, $Res Function(_$ErrorImpl) then) =
      __$$ErrorImplCopyWithImpl<$Res>;
  @useResult
  $Res call(
      {String message,
      String? sessionId,
      String? childId,
      List<Message>? messages});
}

/// @nodoc
class __$$ErrorImplCopyWithImpl<$Res>
    extends _$ConversationStateCopyWithImpl<$Res, _$ErrorImpl>
    implements _$$ErrorImplCopyWith<$Res> {
  __$$ErrorImplCopyWithImpl(
      _$ErrorImpl _value, $Res Function(_$ErrorImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = null,
    Object? sessionId = freezed,
    Object? childId = freezed,
    Object? messages = freezed,
  }) {
    return _then(_$ErrorImpl(
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      sessionId: freezed == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as String?,
      childId: freezed == childId
          ? _value.childId
          : childId // ignore: cast_nullable_to_non_nullable
              as String?,
      messages: freezed == messages
          ? _value._messages
          : messages // ignore: cast_nullable_to_non_nullable
              as List<Message>?,
    ));
  }
}

/// @nodoc

class _$ErrorImpl implements _Error {
  const _$ErrorImpl(
      {required this.message,
      this.sessionId,
      this.childId,
      final List<Message>? messages})
      : _messages = messages;

  @override
  final String message;
  @override
  final String? sessionId;
  @override
  final String? childId;
  final List<Message>? _messages;
  @override
  List<Message>? get messages {
    final value = _messages;
    if (value == null) return null;
    if (_messages is EqualUnmodifiableListView) return _messages;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  String toString() {
    return 'ConversationState.error(message: $message, sessionId: $sessionId, childId: $childId, messages: $messages)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ErrorImpl &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            (identical(other.childId, childId) || other.childId == childId) &&
            const DeepCollectionEquality().equals(other._messages, _messages));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message, sessionId, childId,
      const DeepCollectionEquality().hash(_messages));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ErrorImplCopyWith<_$ErrorImpl> get copyWith =>
      __$$ErrorImplCopyWithImpl<_$ErrorImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() creatingSession,
    required TResult Function(String sessionId, String childId) sessionReady,
    required TResult Function(String sessionId, String childId) loadingHistory,
    required TResult Function(String sessionId, String childId,
            List<Message> messages, String pendingMessage)
        sendingMessage,
    required TResult Function(String sessionId, String childId,
            List<Message> messages, String streamingText, double? energyLevel)
        streaming,
    required TResult Function(
            String sessionId,
            String childId,
            List<Message> messages,
            AgentResponse? lastResponse,
            String? sourceMessageId)
        messageSuccess,
    required TResult Function(
            String sessionId, String childId, List<Message> messages)
        historyLoaded,
    required TResult Function(String message, String? sessionId,
            String? childId, List<Message>? messages)
        error,
  }) {
    return error(message, sessionId, childId, messages);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? creatingSession,
    TResult? Function(String sessionId, String childId)? sessionReady,
    TResult? Function(String sessionId, String childId)? loadingHistory,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            String pendingMessage)?
        sendingMessage,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            String streamingText, double? energyLevel)?
        streaming,
    TResult? Function(String sessionId, String childId, List<Message> messages,
            AgentResponse? lastResponse, String? sourceMessageId)?
        messageSuccess,
    TResult? Function(String sessionId, String childId, List<Message> messages)?
        historyLoaded,
    TResult? Function(String message, String? sessionId, String? childId,
            List<Message>? messages)?
        error,
  }) {
    return error?.call(message, sessionId, childId, messages);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? creatingSession,
    TResult Function(String sessionId, String childId)? sessionReady,
    TResult Function(String sessionId, String childId)? loadingHistory,
    TResult Function(String sessionId, String childId, List<Message> messages,
            String pendingMessage)?
        sendingMessage,
    TResult Function(String sessionId, String childId, List<Message> messages,
            String streamingText, double? energyLevel)?
        streaming,
    TResult Function(String sessionId, String childId, List<Message> messages,
            AgentResponse? lastResponse, String? sourceMessageId)?
        messageSuccess,
    TResult Function(String sessionId, String childId, List<Message> messages)?
        historyLoaded,
    TResult Function(String message, String? sessionId, String? childId,
            List<Message>? messages)?
        error,
    required TResult orElse(),
  }) {
    if (error != null) {
      return error(message, sessionId, childId, messages);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_CreatingSession value) creatingSession,
    required TResult Function(_SessionReady value) sessionReady,
    required TResult Function(_LoadingHistory value) loadingHistory,
    required TResult Function(_SendingMessage value) sendingMessage,
    required TResult Function(_Streaming value) streaming,
    required TResult Function(_MessageSuccess value) messageSuccess,
    required TResult Function(_HistoryLoaded value) historyLoaded,
    required TResult Function(_Error value) error,
  }) {
    return error(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_CreatingSession value)? creatingSession,
    TResult? Function(_SessionReady value)? sessionReady,
    TResult? Function(_LoadingHistory value)? loadingHistory,
    TResult? Function(_SendingMessage value)? sendingMessage,
    TResult? Function(_Streaming value)? streaming,
    TResult? Function(_MessageSuccess value)? messageSuccess,
    TResult? Function(_HistoryLoaded value)? historyLoaded,
    TResult? Function(_Error value)? error,
  }) {
    return error?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_CreatingSession value)? creatingSession,
    TResult Function(_SessionReady value)? sessionReady,
    TResult Function(_LoadingHistory value)? loadingHistory,
    TResult Function(_SendingMessage value)? sendingMessage,
    TResult Function(_Streaming value)? streaming,
    TResult Function(_MessageSuccess value)? messageSuccess,
    TResult Function(_HistoryLoaded value)? historyLoaded,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (error != null) {
      return error(this);
    }
    return orElse();
  }
}

abstract class _Error implements ConversationState {
  const factory _Error(
      {required final String message,
      final String? sessionId,
      final String? childId,
      final List<Message>? messages}) = _$ErrorImpl;

  String get message;
  String? get sessionId;
  String? get childId;
  List<Message>? get messages;
  @JsonKey(ignore: true)
  _$$ErrorImplCopyWith<_$ErrorImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
