// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'key_moment_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

KeyMomentModel _$KeyMomentModelFromJson(Map<String, dynamic> json) {
  return _KeyMomentModel.fromJson(json);
}

/// @nodoc
mixin _$KeyMomentModel {
  DateTime get timestamp => throw _privateConstructorUsedError;
  String get type => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  String get evidence => throw _privateConstructorUsedError;
  String? get context => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $KeyMomentModelCopyWith<KeyMomentModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $KeyMomentModelCopyWith<$Res> {
  factory $KeyMomentModelCopyWith(
          KeyMomentModel value, $Res Function(KeyMomentModel) then) =
      _$KeyMomentModelCopyWithImpl<$Res, KeyMomentModel>;
  @useResult
  $Res call(
      {DateTime timestamp,
      String type,
      String description,
      String evidence,
      String? context});
}

/// @nodoc
class _$KeyMomentModelCopyWithImpl<$Res, $Val extends KeyMomentModel>
    implements $KeyMomentModelCopyWith<$Res> {
  _$KeyMomentModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? timestamp = null,
    Object? type = null,
    Object? description = null,
    Object? evidence = null,
    Object? context = freezed,
  }) {
    return _then(_value.copyWith(
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      evidence: null == evidence
          ? _value.evidence
          : evidence // ignore: cast_nullable_to_non_nullable
              as String,
      context: freezed == context
          ? _value.context
          : context // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$KeyMomentModelImplCopyWith<$Res>
    implements $KeyMomentModelCopyWith<$Res> {
  factory _$$KeyMomentModelImplCopyWith(_$KeyMomentModelImpl value,
          $Res Function(_$KeyMomentModelImpl) then) =
      __$$KeyMomentModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {DateTime timestamp,
      String type,
      String description,
      String evidence,
      String? context});
}

/// @nodoc
class __$$KeyMomentModelImplCopyWithImpl<$Res>
    extends _$KeyMomentModelCopyWithImpl<$Res, _$KeyMomentModelImpl>
    implements _$$KeyMomentModelImplCopyWith<$Res> {
  __$$KeyMomentModelImplCopyWithImpl(
      _$KeyMomentModelImpl _value, $Res Function(_$KeyMomentModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? timestamp = null,
    Object? type = null,
    Object? description = null,
    Object? evidence = null,
    Object? context = freezed,
  }) {
    return _then(_$KeyMomentModelImpl(
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      evidence: null == evidence
          ? _value.evidence
          : evidence // ignore: cast_nullable_to_non_nullable
              as String,
      context: freezed == context
          ? _value.context
          : context // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$KeyMomentModelImpl extends _KeyMomentModel {
  const _$KeyMomentModelImpl(
      {required this.timestamp,
      required this.type,
      required this.description,
      required this.evidence,
      this.context})
      : super._();

  factory _$KeyMomentModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$KeyMomentModelImplFromJson(json);

  @override
  final DateTime timestamp;
  @override
  final String type;
  @override
  final String description;
  @override
  final String evidence;
  @override
  final String? context;

  @override
  String toString() {
    return 'KeyMomentModel(timestamp: $timestamp, type: $type, description: $description, evidence: $evidence, context: $context)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$KeyMomentModelImpl &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.evidence, evidence) ||
                other.evidence == evidence) &&
            (identical(other.context, context) || other.context == context));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode =>
      Object.hash(runtimeType, timestamp, type, description, evidence, context);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$KeyMomentModelImplCopyWith<_$KeyMomentModelImpl> get copyWith =>
      __$$KeyMomentModelImplCopyWithImpl<_$KeyMomentModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$KeyMomentModelImplToJson(
      this,
    );
  }
}

abstract class _KeyMomentModel extends KeyMomentModel {
  const factory _KeyMomentModel(
      {required final DateTime timestamp,
      required final String type,
      required final String description,
      required final String evidence,
      final String? context}) = _$KeyMomentModelImpl;
  const _KeyMomentModel._() : super._();

  factory _KeyMomentModel.fromJson(Map<String, dynamic> json) =
      _$KeyMomentModelImpl.fromJson;

  @override
  DateTime get timestamp;
  @override
  String get type;
  @override
  String get description;
  @override
  String get evidence;
  @override
  String? get context;
  @override
  @JsonKey(ignore: true)
  _$$KeyMomentModelImplCopyWith<_$KeyMomentModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
