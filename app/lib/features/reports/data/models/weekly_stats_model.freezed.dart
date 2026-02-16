// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'weekly_stats_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

WeeklyStatsModel _$WeeklyStatsModelFromJson(Map<String, dynamic> json) {
  return _WeeklyStatsModel.fromJson(json);
}

/// @nodoc
mixin _$WeeklyStatsModel {
  @JsonKey(name: 'total_sessions')
  int get totalSessions => throw _privateConstructorUsedError;
  @JsonKey(name: 'total_minutes')
  double get totalMinutes => throw _privateConstructorUsedError;
  @JsonKey(name: 'skills_practiced')
  int get skillsPracticed => throw _privateConstructorUsedError;
  @JsonKey(name: 'objectives_completed')
  int get objectivesCompleted => throw _privateConstructorUsedError;
  @JsonKey(name: 'avg_energy_level')
  double get avgEnergyLevel => throw _privateConstructorUsedError;
  @JsonKey(name: 'daily_breakdown')
  List<ReportsDailyStatsModel> get dailyBreakdown =>
      throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $WeeklyStatsModelCopyWith<WeeklyStatsModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $WeeklyStatsModelCopyWith<$Res> {
  factory $WeeklyStatsModelCopyWith(
          WeeklyStatsModel value, $Res Function(WeeklyStatsModel) then) =
      _$WeeklyStatsModelCopyWithImpl<$Res, WeeklyStatsModel>;
  @useResult
  $Res call(
      {@JsonKey(name: 'total_sessions') int totalSessions,
      @JsonKey(name: 'total_minutes') double totalMinutes,
      @JsonKey(name: 'skills_practiced') int skillsPracticed,
      @JsonKey(name: 'objectives_completed') int objectivesCompleted,
      @JsonKey(name: 'avg_energy_level') double avgEnergyLevel,
      @JsonKey(name: 'daily_breakdown')
      List<ReportsDailyStatsModel> dailyBreakdown});
}

/// @nodoc
class _$WeeklyStatsModelCopyWithImpl<$Res, $Val extends WeeklyStatsModel>
    implements $WeeklyStatsModelCopyWith<$Res> {
  _$WeeklyStatsModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalSessions = null,
    Object? totalMinutes = null,
    Object? skillsPracticed = null,
    Object? objectivesCompleted = null,
    Object? avgEnergyLevel = null,
    Object? dailyBreakdown = null,
  }) {
    return _then(_value.copyWith(
      totalSessions: null == totalSessions
          ? _value.totalSessions
          : totalSessions // ignore: cast_nullable_to_non_nullable
              as int,
      totalMinutes: null == totalMinutes
          ? _value.totalMinutes
          : totalMinutes // ignore: cast_nullable_to_non_nullable
              as double,
      skillsPracticed: null == skillsPracticed
          ? _value.skillsPracticed
          : skillsPracticed // ignore: cast_nullable_to_non_nullable
              as int,
      objectivesCompleted: null == objectivesCompleted
          ? _value.objectivesCompleted
          : objectivesCompleted // ignore: cast_nullable_to_non_nullable
              as int,
      avgEnergyLevel: null == avgEnergyLevel
          ? _value.avgEnergyLevel
          : avgEnergyLevel // ignore: cast_nullable_to_non_nullable
              as double,
      dailyBreakdown: null == dailyBreakdown
          ? _value.dailyBreakdown
          : dailyBreakdown // ignore: cast_nullable_to_non_nullable
              as List<ReportsDailyStatsModel>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$WeeklyStatsModelImplCopyWith<$Res>
    implements $WeeklyStatsModelCopyWith<$Res> {
  factory _$$WeeklyStatsModelImplCopyWith(_$WeeklyStatsModelImpl value,
          $Res Function(_$WeeklyStatsModelImpl) then) =
      __$$WeeklyStatsModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'total_sessions') int totalSessions,
      @JsonKey(name: 'total_minutes') double totalMinutes,
      @JsonKey(name: 'skills_practiced') int skillsPracticed,
      @JsonKey(name: 'objectives_completed') int objectivesCompleted,
      @JsonKey(name: 'avg_energy_level') double avgEnergyLevel,
      @JsonKey(name: 'daily_breakdown')
      List<ReportsDailyStatsModel> dailyBreakdown});
}

/// @nodoc
class __$$WeeklyStatsModelImplCopyWithImpl<$Res>
    extends _$WeeklyStatsModelCopyWithImpl<$Res, _$WeeklyStatsModelImpl>
    implements _$$WeeklyStatsModelImplCopyWith<$Res> {
  __$$WeeklyStatsModelImplCopyWithImpl(_$WeeklyStatsModelImpl _value,
      $Res Function(_$WeeklyStatsModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalSessions = null,
    Object? totalMinutes = null,
    Object? skillsPracticed = null,
    Object? objectivesCompleted = null,
    Object? avgEnergyLevel = null,
    Object? dailyBreakdown = null,
  }) {
    return _then(_$WeeklyStatsModelImpl(
      totalSessions: null == totalSessions
          ? _value.totalSessions
          : totalSessions // ignore: cast_nullable_to_non_nullable
              as int,
      totalMinutes: null == totalMinutes
          ? _value.totalMinutes
          : totalMinutes // ignore: cast_nullable_to_non_nullable
              as double,
      skillsPracticed: null == skillsPracticed
          ? _value.skillsPracticed
          : skillsPracticed // ignore: cast_nullable_to_non_nullable
              as int,
      objectivesCompleted: null == objectivesCompleted
          ? _value.objectivesCompleted
          : objectivesCompleted // ignore: cast_nullable_to_non_nullable
              as int,
      avgEnergyLevel: null == avgEnergyLevel
          ? _value.avgEnergyLevel
          : avgEnergyLevel // ignore: cast_nullable_to_non_nullable
              as double,
      dailyBreakdown: null == dailyBreakdown
          ? _value._dailyBreakdown
          : dailyBreakdown // ignore: cast_nullable_to_non_nullable
              as List<ReportsDailyStatsModel>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$WeeklyStatsModelImpl extends _WeeklyStatsModel {
  const _$WeeklyStatsModelImpl(
      {@JsonKey(name: 'total_sessions') this.totalSessions = 0,
      @JsonKey(name: 'total_minutes') this.totalMinutes = 0.0,
      @JsonKey(name: 'skills_practiced') this.skillsPracticed = 0,
      @JsonKey(name: 'objectives_completed') this.objectivesCompleted = 0,
      @JsonKey(name: 'avg_energy_level') this.avgEnergyLevel = 0.0,
      @JsonKey(name: 'daily_breakdown')
      final List<ReportsDailyStatsModel> dailyBreakdown = const []})
      : _dailyBreakdown = dailyBreakdown,
        super._();

  factory _$WeeklyStatsModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$WeeklyStatsModelImplFromJson(json);

  @override
  @JsonKey(name: 'total_sessions')
  final int totalSessions;
  @override
  @JsonKey(name: 'total_minutes')
  final double totalMinutes;
  @override
  @JsonKey(name: 'skills_practiced')
  final int skillsPracticed;
  @override
  @JsonKey(name: 'objectives_completed')
  final int objectivesCompleted;
  @override
  @JsonKey(name: 'avg_energy_level')
  final double avgEnergyLevel;
  final List<ReportsDailyStatsModel> _dailyBreakdown;
  @override
  @JsonKey(name: 'daily_breakdown')
  List<ReportsDailyStatsModel> get dailyBreakdown {
    if (_dailyBreakdown is EqualUnmodifiableListView) return _dailyBreakdown;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_dailyBreakdown);
  }

  @override
  String toString() {
    return 'WeeklyStatsModel(totalSessions: $totalSessions, totalMinutes: $totalMinutes, skillsPracticed: $skillsPracticed, objectivesCompleted: $objectivesCompleted, avgEnergyLevel: $avgEnergyLevel, dailyBreakdown: $dailyBreakdown)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$WeeklyStatsModelImpl &&
            (identical(other.totalSessions, totalSessions) ||
                other.totalSessions == totalSessions) &&
            (identical(other.totalMinutes, totalMinutes) ||
                other.totalMinutes == totalMinutes) &&
            (identical(other.skillsPracticed, skillsPracticed) ||
                other.skillsPracticed == skillsPracticed) &&
            (identical(other.objectivesCompleted, objectivesCompleted) ||
                other.objectivesCompleted == objectivesCompleted) &&
            (identical(other.avgEnergyLevel, avgEnergyLevel) ||
                other.avgEnergyLevel == avgEnergyLevel) &&
            const DeepCollectionEquality()
                .equals(other._dailyBreakdown, _dailyBreakdown));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      totalSessions,
      totalMinutes,
      skillsPracticed,
      objectivesCompleted,
      avgEnergyLevel,
      const DeepCollectionEquality().hash(_dailyBreakdown));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$WeeklyStatsModelImplCopyWith<_$WeeklyStatsModelImpl> get copyWith =>
      __$$WeeklyStatsModelImplCopyWithImpl<_$WeeklyStatsModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$WeeklyStatsModelImplToJson(
      this,
    );
  }
}

abstract class _WeeklyStatsModel extends WeeklyStatsModel {
  const factory _WeeklyStatsModel(
          {@JsonKey(name: 'total_sessions') final int totalSessions,
          @JsonKey(name: 'total_minutes') final double totalMinutes,
          @JsonKey(name: 'skills_practiced') final int skillsPracticed,
          @JsonKey(name: 'objectives_completed') final int objectivesCompleted,
          @JsonKey(name: 'avg_energy_level') final double avgEnergyLevel,
          @JsonKey(name: 'daily_breakdown')
          final List<ReportsDailyStatsModel> dailyBreakdown}) =
      _$WeeklyStatsModelImpl;
  const _WeeklyStatsModel._() : super._();

  factory _WeeklyStatsModel.fromJson(Map<String, dynamic> json) =
      _$WeeklyStatsModelImpl.fromJson;

  @override
  @JsonKey(name: 'total_sessions')
  int get totalSessions;
  @override
  @JsonKey(name: 'total_minutes')
  double get totalMinutes;
  @override
  @JsonKey(name: 'skills_practiced')
  int get skillsPracticed;
  @override
  @JsonKey(name: 'objectives_completed')
  int get objectivesCompleted;
  @override
  @JsonKey(name: 'avg_energy_level')
  double get avgEnergyLevel;
  @override
  @JsonKey(name: 'daily_breakdown')
  List<ReportsDailyStatsModel> get dailyBreakdown;
  @override
  @JsonKey(ignore: true)
  _$$WeeklyStatsModelImplCopyWith<_$WeeklyStatsModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
