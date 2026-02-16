// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'analytics_daily_stats_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

AnalyticsDailyStatsModel _$AnalyticsDailyStatsModelFromJson(
    Map<String, dynamic> json) {
  return _AnalyticsDailyStatsModel.fromJson(json);
}

/// @nodoc
mixin _$AnalyticsDailyStatsModel {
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
  $AnalyticsDailyStatsModelCopyWith<AnalyticsDailyStatsModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AnalyticsDailyStatsModelCopyWith<$Res> {
  factory $AnalyticsDailyStatsModelCopyWith(AnalyticsDailyStatsModel value,
          $Res Function(AnalyticsDailyStatsModel) then) =
      _$AnalyticsDailyStatsModelCopyWithImpl<$Res, AnalyticsDailyStatsModel>;
  @useResult
  $Res call(
      {@JsonKey(name: 'session_count') int sessionCount,
      @JsonKey(name: 'total_minutes') double totalMinutes,
      @JsonKey(name: 'skills_practiced') int skillsPracticed,
      @JsonKey(name: 'objectives_mastered') int objectivesMastered,
      @JsonKey(name: 'avg_energy_level') double avgEnergyLevel});
}

/// @nodoc
class _$AnalyticsDailyStatsModelCopyWithImpl<$Res,
        $Val extends AnalyticsDailyStatsModel>
    implements $AnalyticsDailyStatsModelCopyWith<$Res> {
  _$AnalyticsDailyStatsModelCopyWithImpl(this._value, this._then);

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
abstract class _$$AnalyticsDailyStatsModelImplCopyWith<$Res>
    implements $AnalyticsDailyStatsModelCopyWith<$Res> {
  factory _$$AnalyticsDailyStatsModelImplCopyWith(
          _$AnalyticsDailyStatsModelImpl value,
          $Res Function(_$AnalyticsDailyStatsModelImpl) then) =
      __$$AnalyticsDailyStatsModelImplCopyWithImpl<$Res>;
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
class __$$AnalyticsDailyStatsModelImplCopyWithImpl<$Res>
    extends _$AnalyticsDailyStatsModelCopyWithImpl<$Res,
        _$AnalyticsDailyStatsModelImpl>
    implements _$$AnalyticsDailyStatsModelImplCopyWith<$Res> {
  __$$AnalyticsDailyStatsModelImplCopyWithImpl(
      _$AnalyticsDailyStatsModelImpl _value,
      $Res Function(_$AnalyticsDailyStatsModelImpl) _then)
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
    return _then(_$AnalyticsDailyStatsModelImpl(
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
class _$AnalyticsDailyStatsModelImpl extends _AnalyticsDailyStatsModel {
  const _$AnalyticsDailyStatsModelImpl(
      {@JsonKey(name: 'session_count') this.sessionCount = 0,
      @JsonKey(name: 'total_minutes') this.totalMinutes = 0.0,
      @JsonKey(name: 'skills_practiced') this.skillsPracticed = 0,
      @JsonKey(name: 'objectives_mastered') this.objectivesMastered = 0,
      @JsonKey(name: 'avg_energy_level') this.avgEnergyLevel = 0.0})
      : super._();

  factory _$AnalyticsDailyStatsModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$AnalyticsDailyStatsModelImplFromJson(json);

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
    return 'AnalyticsDailyStatsModel(sessionCount: $sessionCount, totalMinutes: $totalMinutes, skillsPracticed: $skillsPracticed, objectivesMastered: $objectivesMastered, avgEnergyLevel: $avgEnergyLevel)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AnalyticsDailyStatsModelImpl &&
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
  _$$AnalyticsDailyStatsModelImplCopyWith<_$AnalyticsDailyStatsModelImpl>
      get copyWith => __$$AnalyticsDailyStatsModelImplCopyWithImpl<
          _$AnalyticsDailyStatsModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$AnalyticsDailyStatsModelImplToJson(
      this,
    );
  }
}

abstract class _AnalyticsDailyStatsModel extends AnalyticsDailyStatsModel {
  const factory _AnalyticsDailyStatsModel(
          {@JsonKey(name: 'session_count') final int sessionCount,
          @JsonKey(name: 'total_minutes') final double totalMinutes,
          @JsonKey(name: 'skills_practiced') final int skillsPracticed,
          @JsonKey(name: 'objectives_mastered') final int objectivesMastered,
          @JsonKey(name: 'avg_energy_level') final double avgEnergyLevel}) =
      _$AnalyticsDailyStatsModelImpl;
  const _AnalyticsDailyStatsModel._() : super._();

  factory _AnalyticsDailyStatsModel.fromJson(Map<String, dynamic> json) =
      _$AnalyticsDailyStatsModelImpl.fromJson;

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
  _$$AnalyticsDailyStatsModelImplCopyWith<_$AnalyticsDailyStatsModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}
