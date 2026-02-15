// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'agent_correction_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

AgentCorrectionModel _$AgentCorrectionModelFromJson(Map<String, dynamic> json) {
  return _AgentCorrectionModel.fromJson(json);
}

/// @nodoc
mixin _$AgentCorrectionModel {
  String get approach => throw _privateConstructorUsedError;
  String get explanation => throw _privateConstructorUsedError;
  double? get effectiveness => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $AgentCorrectionModelCopyWith<AgentCorrectionModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AgentCorrectionModelCopyWith<$Res> {
  factory $AgentCorrectionModelCopyWith(AgentCorrectionModel value,
          $Res Function(AgentCorrectionModel) then) =
      _$AgentCorrectionModelCopyWithImpl<$Res, AgentCorrectionModel>;
  @useResult
  $Res call({String approach, String explanation, double? effectiveness});
}

/// @nodoc
class _$AgentCorrectionModelCopyWithImpl<$Res,
        $Val extends AgentCorrectionModel>
    implements $AgentCorrectionModelCopyWith<$Res> {
  _$AgentCorrectionModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? approach = null,
    Object? explanation = null,
    Object? effectiveness = freezed,
  }) {
    return _then(_value.copyWith(
      approach: null == approach
          ? _value.approach
          : approach // ignore: cast_nullable_to_non_nullable
              as String,
      explanation: null == explanation
          ? _value.explanation
          : explanation // ignore: cast_nullable_to_non_nullable
              as String,
      effectiveness: freezed == effectiveness
          ? _value.effectiveness
          : effectiveness // ignore: cast_nullable_to_non_nullable
              as double?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$AgentCorrectionModelImplCopyWith<$Res>
    implements $AgentCorrectionModelCopyWith<$Res> {
  factory _$$AgentCorrectionModelImplCopyWith(_$AgentCorrectionModelImpl value,
          $Res Function(_$AgentCorrectionModelImpl) then) =
      __$$AgentCorrectionModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String approach, String explanation, double? effectiveness});
}

/// @nodoc
class __$$AgentCorrectionModelImplCopyWithImpl<$Res>
    extends _$AgentCorrectionModelCopyWithImpl<$Res, _$AgentCorrectionModelImpl>
    implements _$$AgentCorrectionModelImplCopyWith<$Res> {
  __$$AgentCorrectionModelImplCopyWithImpl(_$AgentCorrectionModelImpl _value,
      $Res Function(_$AgentCorrectionModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? approach = null,
    Object? explanation = null,
    Object? effectiveness = freezed,
  }) {
    return _then(_$AgentCorrectionModelImpl(
      approach: null == approach
          ? _value.approach
          : approach // ignore: cast_nullable_to_non_nullable
              as String,
      explanation: null == explanation
          ? _value.explanation
          : explanation // ignore: cast_nullable_to_non_nullable
              as String,
      effectiveness: freezed == effectiveness
          ? _value.effectiveness
          : effectiveness // ignore: cast_nullable_to_non_nullable
              as double?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$AgentCorrectionModelImpl extends _AgentCorrectionModel {
  const _$AgentCorrectionModelImpl(
      {required this.approach, required this.explanation, this.effectiveness})
      : super._();

  factory _$AgentCorrectionModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$AgentCorrectionModelImplFromJson(json);

  @override
  final String approach;
  @override
  final String explanation;
  @override
  final double? effectiveness;

  @override
  String toString() {
    return 'AgentCorrectionModel(approach: $approach, explanation: $explanation, effectiveness: $effectiveness)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AgentCorrectionModelImpl &&
            (identical(other.approach, approach) ||
                other.approach == approach) &&
            (identical(other.explanation, explanation) ||
                other.explanation == explanation) &&
            (identical(other.effectiveness, effectiveness) ||
                other.effectiveness == effectiveness));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode =>
      Object.hash(runtimeType, approach, explanation, effectiveness);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$AgentCorrectionModelImplCopyWith<_$AgentCorrectionModelImpl>
      get copyWith =>
          __$$AgentCorrectionModelImplCopyWithImpl<_$AgentCorrectionModelImpl>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$AgentCorrectionModelImplToJson(
      this,
    );
  }
}

abstract class _AgentCorrectionModel extends AgentCorrectionModel {
  const factory _AgentCorrectionModel(
      {required final String approach,
      required final String explanation,
      final double? effectiveness}) = _$AgentCorrectionModelImpl;
  const _AgentCorrectionModel._() : super._();

  factory _AgentCorrectionModel.fromJson(Map<String, dynamic> json) =
      _$AgentCorrectionModelImpl.fromJson;

  @override
  String get approach;
  @override
  String get explanation;
  @override
  double? get effectiveness;
  @override
  @JsonKey(ignore: true)
  _$$AgentCorrectionModelImplCopyWith<_$AgentCorrectionModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}
