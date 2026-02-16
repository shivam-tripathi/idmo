// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reports_daily_stats_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

ReportsDailyStatsModel _$ReportsDailyStatsModelFromJson(
    Map<String, dynamic> json) {
  return _ReportsDailyStatsModel.fromJson(json);
}

/// @nodoc
mixin _$ReportsDailyStatsModel {
  @JsonKey(name: 'session_count')
  int get sessionCount => throw _privateConstructorUsedError;
  @JsonKey(name: 'total_minutes')
  double get totalMinutes => throw _privateConstructorUsedError;
  @JsonKey(name: 'skills_practiced')
  int get skillsPracticed => throw _privateConstructorUsedError;
  @JsonKey(name: 'objectives_mastered')
  int get objectivesMastered => throw _privateConstructorUsedError;
  @JsonKey(name: 'avg_energy_level')
  double get avgEnergyLevel => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $ReportsDailyStatsModelCopyWith<ReportsDailyStatsModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ReportsDailyStatsModelCopyWith<$Res> {
  factory $ReportsDailyStatsModelCopyWith(ReportsDailyStatsModel value,
          $Res Function(ReportsDailyStatsModel) then) =
      _$ReportsDailyStatsModelCopyWithImpl<$Res, ReportsDailyStatsModel>;
  @useResult
  $Res call(
      {@JsonKey(name: 'session_count') int sessionCount,
      @JsonKey(name: 'total_minutes') double totalMinutes,
      @JsonKey(name: 'skills_practiced') int skillsPracticed,
      @JsonKey(name: 'objectives_mastered') int objectivesMastered,
      @JsonKey(name: 'avg_energy_level') double avgEnergyLevel});
}

/// @nodoc
class _$ReportsDailyStatsModelCopyWithImpl<$Res,
        $Val extends ReportsDailyStatsModel>
    implements $ReportsDailyStatsModelCopyWith<$Res> {
  _$ReportsDailyStatsModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionCount = null,
    Object? totalMinutes = null,
    Object? skillsPracticed = null,
    Object? objectivesMastered = null,
    Object? avgEnergyLevel = null,
  }) {
    return _then(_value.copyWith(
      sessionCount: null == sessionCount
          ? _value.sessionCount
          : sessionCount // ignore: cast_nullable_to_non_nullable
              as int,
      totalMinutes: null == totalMinutes
          ? _value.totalMinutes
          : totalMinutes // ignore: cast_nullable_to_non_nullable
              as double,
      skillsPracticed: null == skillsPracticed
          ? _value.skillsPracticed
          : skillsPracticed // ignore: cast_nullable_to_non_nullable
              as int,
      objectivesMastered: null == objectivesMastered
          ? _value.objectivesMastered
          : objectivesMastered // ignore: cast_nullable_to_non_nullable
              as int,
      avgEnergyLevel: null == avgEnergyLevel
          ? _value.avgEnergyLevel
          : avgEnergyLevel // ignore: cast_nullable_to_non_nullable
              as double,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ReportsDailyStatsModelImplCopyWith<$Res>
    implements $ReportsDailyStatsModelCopyWith<$Res> {
  factory _$$ReportsDailyStatsModelImplCopyWith(
          _$ReportsDailyStatsModelImpl value,
          $Res Function(_$ReportsDailyStatsModelImpl) then) =
      __$$ReportsDailyStatsModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'session_count') int sessionCount,
      @JsonKey(name: 'total_minutes') double totalMinutes,
      @JsonKey(name: 'skills_practiced') int skillsPracticed,
      @JsonKey(name: 'objectives_mastered') int objectivesMastered,
      @JsonKey(name: 'avg_energy_level') double avgEnergyLevel});
}

/// @nodoc
class __$$ReportsDailyStatsModelImplCopyWithImpl<$Res>
    extends _$ReportsDailyStatsModelCopyWithImpl<$Res,
        _$ReportsDailyStatsModelImpl>
    implements _$$ReportsDailyStatsModelImplCopyWith<$Res> {
  __$$ReportsDailyStatsModelImplCopyWithImpl(
      _$ReportsDailyStatsModelImpl _value,
      $Res Function(_$ReportsDailyStatsModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionCount = null,
    Object? totalMinutes = null,
    Object? skillsPracticed = null,
    Object? objectivesMastered = null,
    Object? avgEnergyLevel = null,
  }) {
    return _then(_$ReportsDailyStatsModelImpl(
      sessionCount: null == sessionCount
          ? _value.sessionCount
          : sessionCount // ignore: cast_nullable_to_non_nullable
              as int,
      totalMinutes: null == totalMinutes
          ? _value.totalMinutes
          : totalMinutes // ignore: cast_nullable_to_non_nullable
              as double,
      skillsPracticed: null == skillsPracticed
          ? _value.skillsPracticed
          : skillsPracticed // ignore: cast_nullable_to_non_nullable
              as int,
      objectivesMastered: null == objectivesMastered
          ? _value.objectivesMastered
          : objectivesMastered // ignore: cast_nullable_to_non_nullable
              as int,
      avgEnergyLevel: null == avgEnergyLevel
          ? _value.avgEnergyLevel
          : avgEnergyLevel // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ReportsDailyStatsModelImpl extends _ReportsDailyStatsModel {
  const _$ReportsDailyStatsModelImpl(
      {@JsonKey(name: 'session_count') this.sessionCount = 0,
      @JsonKey(name: 'total_minutes') this.totalMinutes = 0.0,
      @JsonKey(name: 'skills_practiced') this.skillsPracticed = 0,
      @JsonKey(name: 'objectives_mastered') this.objectivesMastered = 0,
      @JsonKey(name: 'avg_energy_level') this.avgEnergyLevel = 0.0})
      : super._();

  factory _$ReportsDailyStatsModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ReportsDailyStatsModelImplFromJson(json);

  @override
  @JsonKey(name: 'session_count')
  final int sessionCount;
  @override
  @JsonKey(name: 'total_minutes')
  final double totalMinutes;
  @override
  @JsonKey(name: 'skills_practiced')
  final int skillsPracticed;
  @override
  @JsonKey(name: 'objectives_mastered')
  final int objectivesMastered;
  @override
  @JsonKey(name: 'avg_energy_level')
  final double avgEnergyLevel;

  @override
  String toString() {
    return 'ReportsDailyStatsModel(sessionCount: $sessionCount, totalMinutes: $totalMinutes, skillsPracticed: $skillsPracticed, objectivesMastered: $objectivesMastered, avgEnergyLevel: $avgEnergyLevel)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReportsDailyStatsModelImpl &&
            (identical(other.sessionCount, sessionCount) ||
                other.sessionCount == sessionCount) &&
            (identical(other.totalMinutes, totalMinutes) ||
                other.totalMinutes == totalMinutes) &&
            (identical(other.skillsPracticed, skillsPracticed) ||
                other.skillsPracticed == skillsPracticed) &&
            (identical(other.objectivesMastered, objectivesMastered) ||
                other.objectivesMastered == objectivesMastered) &&
            (identical(other.avgEnergyLevel, avgEnergyLevel) ||
                other.avgEnergyLevel == avgEnergyLevel));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, sessionCount, totalMinutes,
      skillsPracticed, objectivesMastered, avgEnergyLevel);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ReportsDailyStatsModelImplCopyWith<_$ReportsDailyStatsModelImpl>
      get copyWith => __$$ReportsDailyStatsModelImplCopyWithImpl<
          _$ReportsDailyStatsModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ReportsDailyStatsModelImplToJson(
      this,
    );
  }
}

abstract class _ReportsDailyStatsModel extends ReportsDailyStatsModel {
  const factory _ReportsDailyStatsModel(
          {@JsonKey(name: 'session_count') final int sessionCount,
          @JsonKey(name: 'total_minutes') final double totalMinutes,
          @JsonKey(name: 'skills_practiced') final int skillsPracticed,
          @JsonKey(name: 'objectives_mastered') final int objectivesMastered,
          @JsonKey(name: 'avg_energy_level') final double avgEnergyLevel}) =
      _$ReportsDailyStatsModelImpl;
  const _ReportsDailyStatsModel._() : super._();

  factory _ReportsDailyStatsModel.fromJson(Map<String, dynamic> json) =
      _$ReportsDailyStatsModelImpl.fromJson;

  @override
  @JsonKey(name: 'session_count')
  int get sessionCount;
  @override
  @JsonKey(name: 'total_minutes')
  double get totalMinutes;
  @override
  @JsonKey(name: 'skills_practiced')
  int get skillsPracticed;
  @override
  @JsonKey(name: 'objectives_mastered')
  int get objectivesMastered;
  @override
  @JsonKey(name: 'avg_energy_level')
  double get avgEnergyLevel;
  @override
  @JsonKey(ignore: true)
  _$$ReportsDailyStatsModelImplCopyWith<_$ReportsDailyStatsModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}
