// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'level_change_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

LevelChangeModel _$LevelChangeModelFromJson(Map<String, dynamic> json) {
  return _LevelChangeModel.fromJson(json);
}

/// @nodoc
mixin _$LevelChangeModel {
  String get date => throw _privateConstructorUsedError;
  @JsonKey(name: 'from_level')
  int get fromLevel => throw _privateConstructorUsedError;
  @JsonKey(name: 'to_level')
  int get toLevel => throw _privateConstructorUsedError;
  AssessmentSummaryModel get assessment => throw _privateConstructorUsedError;
  String get trigger => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $LevelChangeModelCopyWith<LevelChangeModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $LevelChangeModelCopyWith<$Res> {
  factory $LevelChangeModelCopyWith(
          LevelChangeModel value, $Res Function(LevelChangeModel) then) =
      _$LevelChangeModelCopyWithImpl<$Res, LevelChangeModel>;
  @useResult
  $Res call(
      {String date,
      @JsonKey(name: 'from_level') int fromLevel,
      @JsonKey(name: 'to_level') int toLevel,
      AssessmentSummaryModel assessment,
      String trigger});

  $AssessmentSummaryModelCopyWith<$Res> get assessment;
}

/// @nodoc
class _$LevelChangeModelCopyWithImpl<$Res, $Val extends LevelChangeModel>
    implements $LevelChangeModelCopyWith<$Res> {
  _$LevelChangeModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? date = null,
    Object? fromLevel = null,
    Object? toLevel = null,
    Object? assessment = null,
    Object? trigger = null,
  }) {
    return _then(_value.copyWith(
      date: null == date
          ? _value.date
          : date // ignore: cast_nullable_to_non_nullable
              as String,
      fromLevel: null == fromLevel
          ? _value.fromLevel
          : fromLevel // ignore: cast_nullable_to_non_nullable
              as int,
      toLevel: null == toLevel
          ? _value.toLevel
          : toLevel // ignore: cast_nullable_to_non_nullable
              as int,
      assessment: null == assessment
          ? _value.assessment
          : assessment // ignore: cast_nullable_to_non_nullable
              as AssessmentSummaryModel,
      trigger: null == trigger
          ? _value.trigger
          : trigger // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }

  @override
  @pragma('vm:prefer-inline')
  $AssessmentSummaryModelCopyWith<$Res> get assessment {
    return $AssessmentSummaryModelCopyWith<$Res>(_value.assessment, (value) {
      return _then(_value.copyWith(assessment: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$LevelChangeModelImplCopyWith<$Res>
    implements $LevelChangeModelCopyWith<$Res> {
  factory _$$LevelChangeModelImplCopyWith(_$LevelChangeModelImpl value,
          $Res Function(_$LevelChangeModelImpl) then) =
      __$$LevelChangeModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String date,
      @JsonKey(name: 'from_level') int fromLevel,
      @JsonKey(name: 'to_level') int toLevel,
      AssessmentSummaryModel assessment,
      String trigger});

  @override
  $AssessmentSummaryModelCopyWith<$Res> get assessment;
}

/// @nodoc
class __$$LevelChangeModelImplCopyWithImpl<$Res>
    extends _$LevelChangeModelCopyWithImpl<$Res, _$LevelChangeModelImpl>
    implements _$$LevelChangeModelImplCopyWith<$Res> {
  __$$LevelChangeModelImplCopyWithImpl(_$LevelChangeModelImpl _value,
      $Res Function(_$LevelChangeModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? date = null,
    Object? fromLevel = null,
    Object? toLevel = null,
    Object? assessment = null,
    Object? trigger = null,
  }) {
    return _then(_$LevelChangeModelImpl(
      date: null == date
          ? _value.date
          : date // ignore: cast_nullable_to_non_nullable
              as String,
      fromLevel: null == fromLevel
          ? _value.fromLevel
          : fromLevel // ignore: cast_nullable_to_non_nullable
              as int,
      toLevel: null == toLevel
          ? _value.toLevel
          : toLevel // ignore: cast_nullable_to_non_nullable
              as int,
      assessment: null == assessment
          ? _value.assessment
          : assessment // ignore: cast_nullable_to_non_nullable
              as AssessmentSummaryModel,
      trigger: null == trigger
          ? _value.trigger
          : trigger // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$LevelChangeModelImpl extends _LevelChangeModel {
  const _$LevelChangeModelImpl(
      {required this.date,
      @JsonKey(name: 'from_level') required this.fromLevel,
      @JsonKey(name: 'to_level') required this.toLevel,
      required this.assessment,
      required this.trigger})
      : super._();

  factory _$LevelChangeModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$LevelChangeModelImplFromJson(json);

  @override
  final String date;
  @override
  @JsonKey(name: 'from_level')
  final int fromLevel;
  @override
  @JsonKey(name: 'to_level')
  final int toLevel;
  @override
  final AssessmentSummaryModel assessment;
  @override
  final String trigger;

  @override
  String toString() {
    return 'LevelChangeModel(date: $date, fromLevel: $fromLevel, toLevel: $toLevel, assessment: $assessment, trigger: $trigger)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LevelChangeModelImpl &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.fromLevel, fromLevel) ||
                other.fromLevel == fromLevel) &&
            (identical(other.toLevel, toLevel) || other.toLevel == toLevel) &&
            (identical(other.assessment, assessment) ||
                other.assessment == assessment) &&
            (identical(other.trigger, trigger) || other.trigger == trigger));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode =>
      Object.hash(runtimeType, date, fromLevel, toLevel, assessment, trigger);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$LevelChangeModelImplCopyWith<_$LevelChangeModelImpl> get copyWith =>
      __$$LevelChangeModelImplCopyWithImpl<_$LevelChangeModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$LevelChangeModelImplToJson(
      this,
    );
  }
}

abstract class _LevelChangeModel extends LevelChangeModel {
  const factory _LevelChangeModel(
      {required final String date,
      @JsonKey(name: 'from_level') required final int fromLevel,
      @JsonKey(name: 'to_level') required final int toLevel,
      required final AssessmentSummaryModel assessment,
      required final String trigger}) = _$LevelChangeModelImpl;
  const _LevelChangeModel._() : super._();

  factory _LevelChangeModel.fromJson(Map<String, dynamic> json) =
      _$LevelChangeModelImpl.fromJson;

  @override
  String get date;
  @override
  @JsonKey(name: 'from_level')
  int get fromLevel;
  @override
  @JsonKey(name: 'to_level')
  int get toLevel;
  @override
  AssessmentSummaryModel get assessment;
  @override
  String get trigger;
  @override
  @JsonKey(ignore: true)
  _$$LevelChangeModelImplCopyWith<_$LevelChangeModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
