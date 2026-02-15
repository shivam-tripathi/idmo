// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'conversation_snippet_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

ConversationTurnModel _$ConversationTurnModelFromJson(
    Map<String, dynamic> json) {
  return _ConversationTurnModel.fromJson(json);
}

/// @nodoc
mixin _$ConversationTurnModel {
  String get role => throw _privateConstructorUsedError;
  String get content => throw _privateConstructorUsedError;
  String get timestamp => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $ConversationTurnModelCopyWith<ConversationTurnModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ConversationTurnModelCopyWith<$Res> {
  factory $ConversationTurnModelCopyWith(ConversationTurnModel value,
          $Res Function(ConversationTurnModel) then) =
      _$ConversationTurnModelCopyWithImpl<$Res, ConversationTurnModel>;
  @useResult
  $Res call({String role, String content, String timestamp});
}

/// @nodoc
class _$ConversationTurnModelCopyWithImpl<$Res,
        $Val extends ConversationTurnModel>
    implements $ConversationTurnModelCopyWith<$Res> {
  _$ConversationTurnModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? role = null,
    Object? content = null,
    Object? timestamp = null,
  }) {
    return _then(_value.copyWith(
      role: null == role
          ? _value.role
          : role // ignore: cast_nullable_to_non_nullable
              as String,
      content: null == content
          ? _value.content
          : content // ignore: cast_nullable_to_non_nullable
              as String,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ConversationTurnModelImplCopyWith<$Res>
    implements $ConversationTurnModelCopyWith<$Res> {
  factory _$$ConversationTurnModelImplCopyWith(
          _$ConversationTurnModelImpl value,
          $Res Function(_$ConversationTurnModelImpl) then) =
      __$$ConversationTurnModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String role, String content, String timestamp});
}

/// @nodoc
class __$$ConversationTurnModelImplCopyWithImpl<$Res>
    extends _$ConversationTurnModelCopyWithImpl<$Res,
        _$ConversationTurnModelImpl>
    implements _$$ConversationTurnModelImplCopyWith<$Res> {
  __$$ConversationTurnModelImplCopyWithImpl(_$ConversationTurnModelImpl _value,
      $Res Function(_$ConversationTurnModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? role = null,
    Object? content = null,
    Object? timestamp = null,
  }) {
    return _then(_$ConversationTurnModelImpl(
      role: null == role
          ? _value.role
          : role // ignore: cast_nullable_to_non_nullable
              as String,
      content: null == content
          ? _value.content
          : content // ignore: cast_nullable_to_non_nullable
              as String,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ConversationTurnModelImpl extends _ConversationTurnModel {
  const _$ConversationTurnModelImpl(
      {required this.role, required this.content, required this.timestamp})
      : super._();

  factory _$ConversationTurnModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ConversationTurnModelImplFromJson(json);

  @override
  final String role;
  @override
  final String content;
  @override
  final String timestamp;

  @override
  String toString() {
    return 'ConversationTurnModel(role: $role, content: $content, timestamp: $timestamp)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ConversationTurnModelImpl &&
            (identical(other.role, role) || other.role == role) &&
            (identical(other.content, content) || other.content == content) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, role, content, timestamp);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ConversationTurnModelImplCopyWith<_$ConversationTurnModelImpl>
      get copyWith => __$$ConversationTurnModelImplCopyWithImpl<
          _$ConversationTurnModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ConversationTurnModelImplToJson(
      this,
    );
  }
}

abstract class _ConversationTurnModel extends ConversationTurnModel {
  const factory _ConversationTurnModel(
      {required final String role,
      required final String content,
      required final String timestamp}) = _$ConversationTurnModelImpl;
  const _ConversationTurnModel._() : super._();

  factory _ConversationTurnModel.fromJson(Map<String, dynamic> json) =
      _$ConversationTurnModelImpl.fromJson;

  @override
  String get role;
  @override
  String get content;
  @override
  String get timestamp;
  @override
  @JsonKey(ignore: true)
  _$$ConversationTurnModelImplCopyWith<_$ConversationTurnModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}

ConversationSnippetModel _$ConversationSnippetModelFromJson(
    Map<String, dynamic> json) {
  return _ConversationSnippetModel.fromJson(json);
}

/// @nodoc
mixin _$ConversationSnippetModel {
  @JsonKey(name: 'session_id')
  String get sessionId => throw _privateConstructorUsedError;
  List<ConversationTurnModel> get turns => throw _privateConstructorUsedError;
  String get context => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $ConversationSnippetModelCopyWith<ConversationSnippetModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ConversationSnippetModelCopyWith<$Res> {
  factory $ConversationSnippetModelCopyWith(ConversationSnippetModel value,
          $Res Function(ConversationSnippetModel) then) =
      _$ConversationSnippetModelCopyWithImpl<$Res, ConversationSnippetModel>;
  @useResult
  $Res call(
      {@JsonKey(name: 'session_id') String sessionId,
      List<ConversationTurnModel> turns,
      String context});
}

/// @nodoc
class _$ConversationSnippetModelCopyWithImpl<$Res,
        $Val extends ConversationSnippetModel>
    implements $ConversationSnippetModelCopyWith<$Res> {
  _$ConversationSnippetModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = null,
    Object? turns = null,
    Object? context = null,
  }) {
    return _then(_value.copyWith(
      sessionId: null == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as String,
      turns: null == turns
          ? _value.turns
          : turns // ignore: cast_nullable_to_non_nullable
              as List<ConversationTurnModel>,
      context: null == context
          ? _value.context
          : context // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ConversationSnippetModelImplCopyWith<$Res>
    implements $ConversationSnippetModelCopyWith<$Res> {
  factory _$$ConversationSnippetModelImplCopyWith(
          _$ConversationSnippetModelImpl value,
          $Res Function(_$ConversationSnippetModelImpl) then) =
      __$$ConversationSnippetModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'session_id') String sessionId,
      List<ConversationTurnModel> turns,
      String context});
}

/// @nodoc
class __$$ConversationSnippetModelImplCopyWithImpl<$Res>
    extends _$ConversationSnippetModelCopyWithImpl<$Res,
        _$ConversationSnippetModelImpl>
    implements _$$ConversationSnippetModelImplCopyWith<$Res> {
  __$$ConversationSnippetModelImplCopyWithImpl(
      _$ConversationSnippetModelImpl _value,
      $Res Function(_$ConversationSnippetModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = null,
    Object? turns = null,
    Object? context = null,
  }) {
    return _then(_$ConversationSnippetModelImpl(
      sessionId: null == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as String,
      turns: null == turns
          ? _value._turns
          : turns // ignore: cast_nullable_to_non_nullable
              as List<ConversationTurnModel>,
      context: null == context
          ? _value.context
          : context // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ConversationSnippetModelImpl extends _ConversationSnippetModel {
  const _$ConversationSnippetModelImpl(
      {@JsonKey(name: 'session_id') required this.sessionId,
      required final List<ConversationTurnModel> turns,
      required this.context})
      : _turns = turns,
        super._();

  factory _$ConversationSnippetModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ConversationSnippetModelImplFromJson(json);

  @override
  @JsonKey(name: 'session_id')
  final String sessionId;
  final List<ConversationTurnModel> _turns;
  @override
  List<ConversationTurnModel> get turns {
    if (_turns is EqualUnmodifiableListView) return _turns;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_turns);
  }

  @override
  final String context;

  @override
  String toString() {
    return 'ConversationSnippetModel(sessionId: $sessionId, turns: $turns, context: $context)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ConversationSnippetModelImpl &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            const DeepCollectionEquality().equals(other._turns, _turns) &&
            (identical(other.context, context) || other.context == context));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, sessionId,
      const DeepCollectionEquality().hash(_turns), context);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ConversationSnippetModelImplCopyWith<_$ConversationSnippetModelImpl>
      get copyWith => __$$ConversationSnippetModelImplCopyWithImpl<
          _$ConversationSnippetModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ConversationSnippetModelImplToJson(
      this,
    );
  }
}

abstract class _ConversationSnippetModel extends ConversationSnippetModel {
  const factory _ConversationSnippetModel(
      {@JsonKey(name: 'session_id') required final String sessionId,
      required final List<ConversationTurnModel> turns,
      required final String context}) = _$ConversationSnippetModelImpl;
  const _ConversationSnippetModel._() : super._();

  factory _ConversationSnippetModel.fromJson(Map<String, dynamic> json) =
      _$ConversationSnippetModelImpl.fromJson;

  @override
  @JsonKey(name: 'session_id')
  String get sessionId;
  @override
  List<ConversationTurnModel> get turns;
  @override
  String get context;
  @override
  @JsonKey(ignore: true)
  _$$ConversationSnippetModelImplCopyWith<_$ConversationSnippetModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}
