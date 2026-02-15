// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'radar_data_point_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

RadarDataPointModel _$RadarDataPointModelFromJson(Map<String, dynamic> json) {
  return _RadarDataPointModel.fromJson(json);
}

/// @nodoc
mixin _$RadarDataPointModel {
  @JsonKey(name: 'skill_id')
  String get skillId => throw _privateConstructorUsedError;
  @JsonKey(name: 'skill_name')
  String get skillName => throw _privateConstructorUsedError;
  double get value => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $RadarDataPointModelCopyWith<RadarDataPointModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RadarDataPointModelCopyWith<$Res> {
  factory $RadarDataPointModelCopyWith(
          RadarDataPointModel value, $Res Function(RadarDataPointModel) then) =
      _$RadarDataPointModelCopyWithImpl<$Res, RadarDataPointModel>;
  @useResult
  $Res call(
      {@JsonKey(name: 'skill_id') String skillId,
      @JsonKey(name: 'skill_name') String skillName,
      double value});
}

/// @nodoc
class _$RadarDataPointModelCopyWithImpl<$Res, $Val extends RadarDataPointModel>
    implements $RadarDataPointModelCopyWith<$Res> {
  _$RadarDataPointModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? skillId = null,
    Object? skillName = null,
    Object? value = null,
  }) {
    return _then(_value.copyWith(
      skillId: null == skillId
          ? _value.skillId
          : skillId // ignore: cast_nullable_to_non_nullable
              as String,
      skillName: null == skillName
          ? _value.skillName
          : skillName // ignore: cast_nullable_to_non_nullable
              as String,
      value: null == value
          ? _value.value
          : value // ignore: cast_nullable_to_non_nullable
              as double,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$RadarDataPointModelImplCopyWith<$Res>
    implements $RadarDataPointModelCopyWith<$Res> {
  factory _$$RadarDataPointModelImplCopyWith(_$RadarDataPointModelImpl value,
          $Res Function(_$RadarDataPointModelImpl) then) =
      __$$RadarDataPointModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'skill_id') String skillId,
      @JsonKey(name: 'skill_name') String skillName,
      double value});
}

/// @nodoc
class __$$RadarDataPointModelImplCopyWithImpl<$Res>
    extends _$RadarDataPointModelCopyWithImpl<$Res, _$RadarDataPointModelImpl>
    implements _$$RadarDataPointModelImplCopyWith<$Res> {
  __$$RadarDataPointModelImplCopyWithImpl(_$RadarDataPointModelImpl _value,
      $Res Function(_$RadarDataPointModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? skillId = null,
    Object? skillName = null,
    Object? value = null,
  }) {
    return _then(_$RadarDataPointModelImpl(
      skillId: null == skillId
          ? _value.skillId
          : skillId // ignore: cast_nullable_to_non_nullable
              as String,
      skillName: null == skillName
          ? _value.skillName
          : skillName // ignore: cast_nullable_to_non_nullable
              as String,
      value: null == value
          ? _value.value
          : value // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$RadarDataPointModelImpl extends _RadarDataPointModel {
  const _$RadarDataPointModelImpl(
      {@JsonKey(name: 'skill_id') required this.skillId,
      @JsonKey(name: 'skill_name') required this.skillName,
      required this.value})
      : super._();

  factory _$RadarDataPointModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$RadarDataPointModelImplFromJson(json);

  @override
  @JsonKey(name: 'skill_id')
  final String skillId;
  @override
  @JsonKey(name: 'skill_name')
  final String skillName;
  @override
  final double value;

  @override
  String toString() {
    return 'RadarDataPointModel(skillId: $skillId, skillName: $skillName, value: $value)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RadarDataPointModelImpl &&
            (identical(other.skillId, skillId) || other.skillId == skillId) &&
            (identical(other.skillName, skillName) ||
                other.skillName == skillName) &&
            (identical(other.value, value) || other.value == value));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, skillId, skillName, value);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$RadarDataPointModelImplCopyWith<_$RadarDataPointModelImpl> get copyWith =>
      __$$RadarDataPointModelImplCopyWithImpl<_$RadarDataPointModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$RadarDataPointModelImplToJson(
      this,
    );
  }
}

abstract class _RadarDataPointModel extends RadarDataPointModel {
  const factory _RadarDataPointModel(
      {@JsonKey(name: 'skill_id') required final String skillId,
      @JsonKey(name: 'skill_name') required final String skillName,
      required final double value}) = _$RadarDataPointModelImpl;
  const _RadarDataPointModel._() : super._();

  factory _RadarDataPointModel.fromJson(Map<String, dynamic> json) =
      _$RadarDataPointModelImpl.fromJson;

  @override
  @JsonKey(name: 'skill_id')
  String get skillId;
  @override
  @JsonKey(name: 'skill_name')
  String get skillName;
  @override
  double get value;
  @override
  @JsonKey(ignore: true)
  _$$RadarDataPointModelImplCopyWith<_$RadarDataPointModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
