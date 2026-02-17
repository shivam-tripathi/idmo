// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'conversation_message_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

ConversationMessageModel _$ConversationMessageModelFromJson(
    Map<String, dynamic> json) {
  return _ConversationMessageModel.fromJson(json);
}

/// @nodoc
mixin _$ConversationMessageModel {
  @JsonKey(name: 'message_id')
  String get messageId => throw _privateConstructorUsedError;
  String get role => throw _privateConstructorUsedError;
  String get content => throw _privateConstructorUsedError;
  DateTime? get timestamp => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $ConversationMessageModelCopyWith<ConversationMessageModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ConversationMessageModelCopyWith<$Res> {
  factory $ConversationMessageModelCopyWith(ConversationMessageModel value,
          $Res Function(ConversationMessageModel) then) =
      _$ConversationMessageModelCopyWithImpl<$Res, ConversationMessageModel>;
  @useResult
  $Res call(
      {@JsonKey(name: 'message_id') String messageId,
      String role,
      String content,
      DateTime? timestamp});
}

/// @nodoc
class _$ConversationMessageModelCopyWithImpl<$Res,
        $Val extends ConversationMessageModel>
    implements $ConversationMessageModelCopyWith<$Res> {
  _$ConversationMessageModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? messageId = null,
    Object? role = null,
    Object? content = null,
    Object? timestamp = freezed,
  }) {
    return _then(_value.copyWith(
      messageId: null == messageId
          ? _value.messageId
          : messageId // ignore: cast_nullable_to_non_nullable
              as String,
      role: null == role
          ? _value.role
          : role // ignore: cast_nullable_to_non_nullable
              as String,
      content: null == content
          ? _value.content
          : content // ignore: cast_nullable_to_non_nullable
              as String,
      timestamp: freezed == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ConversationMessageModelImplCopyWith<$Res>
    implements $ConversationMessageModelCopyWith<$Res> {
  factory _$$ConversationMessageModelImplCopyWith(
          _$ConversationMessageModelImpl value,
          $Res Function(_$ConversationMessageModelImpl) then) =
      __$$ConversationMessageModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'message_id') String messageId,
      String role,
      String content,
      DateTime? timestamp});
}

/// @nodoc
class __$$ConversationMessageModelImplCopyWithImpl<$Res>
    extends _$ConversationMessageModelCopyWithImpl<$Res,
        _$ConversationMessageModelImpl>
    implements _$$ConversationMessageModelImplCopyWith<$Res> {
  __$$ConversationMessageModelImplCopyWithImpl(
      _$ConversationMessageModelImpl _value,
      $Res Function(_$ConversationMessageModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? messageId = null,
    Object? role = null,
    Object? content = null,
    Object? timestamp = freezed,
  }) {
    return _then(_$ConversationMessageModelImpl(
      messageId: null == messageId
          ? _value.messageId
          : messageId // ignore: cast_nullable_to_non_nullable
              as String,
      role: null == role
          ? _value.role
          : role // ignore: cast_nullable_to_non_nullable
              as String,
      content: null == content
          ? _value.content
          : content // ignore: cast_nullable_to_non_nullable
              as String,
      timestamp: freezed == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ConversationMessageModelImpl extends _ConversationMessageModel {
  const _$ConversationMessageModelImpl(
      {@JsonKey(name: 'message_id') required this.messageId,
      required this.role,
      required this.content,
      this.timestamp})
      : super._();

  factory _$ConversationMessageModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ConversationMessageModelImplFromJson(json);

  @override
  @JsonKey(name: 'message_id')
  final String messageId;
  @override
  final String role;
  @override
  final String content;
  @override
  final DateTime? timestamp;

  @override
  String toString() {
    return 'ConversationMessageModel(messageId: $messageId, role: $role, content: $content, timestamp: $timestamp)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ConversationMessageModelImpl &&
            (identical(other.messageId, messageId) ||
                other.messageId == messageId) &&
            (identical(other.role, role) || other.role == role) &&
            (identical(other.content, content) || other.content == content) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode =>
      Object.hash(runtimeType, messageId, role, content, timestamp);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ConversationMessageModelImplCopyWith<_$ConversationMessageModelImpl>
      get copyWith => __$$ConversationMessageModelImplCopyWithImpl<
          _$ConversationMessageModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ConversationMessageModelImplToJson(
      this,
    );
  }
}

abstract class _ConversationMessageModel extends ConversationMessageModel {
  const factory _ConversationMessageModel(
      {@JsonKey(name: 'message_id') required final String messageId,
      required final String role,
      required final String content,
      final DateTime? timestamp}) = _$ConversationMessageModelImpl;
  const _ConversationMessageModel._() : super._();

  factory _ConversationMessageModel.fromJson(Map<String, dynamic> json) =
      _$ConversationMessageModelImpl.fromJson;

  @override
  @JsonKey(name: 'message_id')
  String get messageId;
  @override
  String get role;
  @override
  String get content;
  @override
  DateTime? get timestamp;
  @override
  @JsonKey(ignore: true)
  _$$ConversationMessageModelImplCopyWith<_$ConversationMessageModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}
