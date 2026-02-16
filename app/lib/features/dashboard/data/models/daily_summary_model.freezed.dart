// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'daily_summary_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

DailySummaryModel _$DailySummaryModelFromJson(Map<String, dynamic> json) {
  return _DailySummaryModel.fromJson(json);
}

/// @nodoc
mixin _$DailySummaryModel {
  DateTime get date => throw _privateConstructorUsedError;
  @JsonKey(name: 'child_id')
  String get childId => throw _privateConstructorUsedError;
  List<SessionSummaryModel> get sessions => throw _privateConstructorUsedError;
  List<HighlightModel> get highlights => throw _privateConstructorUsedError;
  DashboardDailyStatsModel get stats => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $DailySummaryModelCopyWith<DailySummaryModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DailySummaryModelCopyWith<$Res> {
  factory $DailySummaryModelCopyWith(
          DailySummaryModel value, $Res Function(DailySummaryModel) then) =
      _$DailySummaryModelCopyWithImpl<$Res, DailySummaryModel>;
  @useResult
  $Res call(
      {DateTime date,
      @JsonKey(name: 'child_id') String childId,
      List<SessionSummaryModel> sessions,
      List<HighlightModel> highlights,
      DashboardDailyStatsModel stats});

  $DashboardDailyStatsModelCopyWith<$Res> get stats;
}

/// @nodoc
class _$DailySummaryModelCopyWithImpl<$Res, $Val extends DailySummaryModel>
    implements $DailySummaryModelCopyWith<$Res> {
  _$DailySummaryModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? date = null,
    Object? childId = null,
    Object? sessions = null,
    Object? highlights = null,
    Object? stats = null,
  }) {
    return _then(_value.copyWith(
      date: null == date
          ? _value.date
          : date // ignore: cast_nullable_to_non_nullable
              as DateTime,
      childId: null == childId
          ? _value.childId
          : childId // ignore: cast_nullable_to_non_nullable
              as String,
      sessions: null == sessions
          ? _value.sessions
          : sessions // ignore: cast_nullable_to_non_nullable
              as List<SessionSummaryModel>,
      highlights: null == highlights
          ? _value.highlights
          : highlights // ignore: cast_nullable_to_non_nullable
              as List<HighlightModel>,
      stats: null == stats
          ? _value.stats
          : stats // ignore: cast_nullable_to_non_nullable
              as DashboardDailyStatsModel,
    ) as $Val);
  }

  @override
  @pragma('vm:prefer-inline')
  $DashboardDailyStatsModelCopyWith<$Res> get stats {
    return $DashboardDailyStatsModelCopyWith<$Res>(_value.stats, (value) {
      return _then(_value.copyWith(stats: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$DailySummaryModelImplCopyWith<$Res>
    implements $DailySummaryModelCopyWith<$Res> {
  factory _$$DailySummaryModelImplCopyWith(_$DailySummaryModelImpl value,
          $Res Function(_$DailySummaryModelImpl) then) =
      __$$DailySummaryModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {DateTime date,
      @JsonKey(name: 'child_id') String childId,
      List<SessionSummaryModel> sessions,
      List<HighlightModel> highlights,
      DashboardDailyStatsModel stats});

  @override
  $DashboardDailyStatsModelCopyWith<$Res> get stats;
}

/// @nodoc
class __$$DailySummaryModelImplCopyWithImpl<$Res>
    extends _$DailySummaryModelCopyWithImpl<$Res, _$DailySummaryModelImpl>
    implements _$$DailySummaryModelImplCopyWith<$Res> {
  __$$DailySummaryModelImplCopyWithImpl(_$DailySummaryModelImpl _value,
      $Res Function(_$DailySummaryModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? date = null,
    Object? childId = null,
    Object? sessions = null,
    Object? highlights = null,
    Object? stats = null,
  }) {
    return _then(_$DailySummaryModelImpl(
      date: null == date
          ? _value.date
          : date // ignore: cast_nullable_to_non_nullable
              as DateTime,
      childId: null == childId
          ? _value.childId
          : childId // ignore: cast_nullable_to_non_nullable
              as String,
      sessions: null == sessions
          ? _value._sessions
          : sessions // ignore: cast_nullable_to_non_nullable
              as List<SessionSummaryModel>,
      highlights: null == highlights
          ? _value._highlights
          : highlights // ignore: cast_nullable_to_non_nullable
              as List<HighlightModel>,
      stats: null == stats
          ? _value.stats
          : stats // ignore: cast_nullable_to_non_nullable
              as DashboardDailyStatsModel,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$DailySummaryModelImpl extends _DailySummaryModel {
  const _$DailySummaryModelImpl(
      {required this.date,
      @JsonKey(name: 'child_id') required this.childId,
      final List<SessionSummaryModel> sessions = const [],
      final List<HighlightModel> highlights = const [],
      required this.stats})
      : _sessions = sessions,
        _highlights = highlights,
        super._();

  factory _$DailySummaryModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$DailySummaryModelImplFromJson(json);

  @override
  final DateTime date;
  @override
  @JsonKey(name: 'child_id')
  final String childId;
  final List<SessionSummaryModel> _sessions;
  @override
  @JsonKey()
  List<SessionSummaryModel> get sessions {
    if (_sessions is EqualUnmodifiableListView) return _sessions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_sessions);
  }

  final List<HighlightModel> _highlights;
  @override
  @JsonKey()
  List<HighlightModel> get highlights {
    if (_highlights is EqualUnmodifiableListView) return _highlights;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_highlights);
  }

  @override
  final DashboardDailyStatsModel stats;

  @override
  String toString() {
    return 'DailySummaryModel(date: $date, childId: $childId, sessions: $sessions, highlights: $highlights, stats: $stats)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DailySummaryModelImpl &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.childId, childId) || other.childId == childId) &&
            const DeepCollectionEquality().equals(other._sessions, _sessions) &&
            const DeepCollectionEquality()
                .equals(other._highlights, _highlights) &&
            (identical(other.stats, stats) || other.stats == stats));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      date,
      childId,
      const DeepCollectionEquality().hash(_sessions),
      const DeepCollectionEquality().hash(_highlights),
      stats);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$DailySummaryModelImplCopyWith<_$DailySummaryModelImpl> get copyWith =>
      __$$DailySummaryModelImplCopyWithImpl<_$DailySummaryModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DailySummaryModelImplToJson(
      this,
    );
  }
}

abstract class _DailySummaryModel extends DailySummaryModel {
  const factory _DailySummaryModel(
      {required final DateTime date,
      @JsonKey(name: 'child_id') required final String childId,
      final List<SessionSummaryModel> sessions,
      final List<HighlightModel> highlights,
      required final DashboardDailyStatsModel stats}) = _$DailySummaryModelImpl;
  const _DailySummaryModel._() : super._();

  factory _DailySummaryModel.fromJson(Map<String, dynamic> json) =
      _$DailySummaryModelImpl.fromJson;

  @override
  DateTime get date;
  @override
  @JsonKey(name: 'child_id')
  String get childId;
  @override
  List<SessionSummaryModel> get sessions;
  @override
  List<HighlightModel> get highlights;
  @override
  DashboardDailyStatsModel get stats;
  @override
  @JsonKey(ignore: true)
  _$$DailySummaryModelImplCopyWith<_$DailySummaryModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
