// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'weekly_report_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

WeeklyReportModel _$WeeklyReportModelFromJson(Map<String, dynamic> json) {
  return _WeeklyReportModel.fromJson(json);
}

/// @nodoc
mixin _$WeeklyReportModel {
  @JsonKey(name: 'report_id')
  String get reportId => throw _privateConstructorUsedError;
  @JsonKey(name: 'child_id')
  String get childId => throw _privateConstructorUsedError;
  String get week => throw _privateConstructorUsedError;
  @JsonKey(name: 'week_start')
  DateTime get weekStart => throw _privateConstructorUsedError;
  @JsonKey(name: 'week_end')
  DateTime get weekEnd => throw _privateConstructorUsedError;
  List<WinModel> get wins => throw _privateConstructorUsedError;
  @JsonKey(name: 'activity_summary')
  WeeklyStatsModel get activitySummary => throw _privateConstructorUsedError;
  @JsonKey(name: 'whats_next')
  List<UpcomingItemModel> get whatsNext => throw _privateConstructorUsedError;
  @JsonKey(name: 'needs_attention')
  List<AttentionItemModel> get needsAttention =>
      throw _privateConstructorUsedError;
  @JsonKey(name: 'detailed_breakdown')
  DetailedBreakdownModel get detailedBreakdown =>
      throw _privateConstructorUsedError;
  @JsonKey(name: 'export_url')
  String? get exportUrl => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $WeeklyReportModelCopyWith<WeeklyReportModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $WeeklyReportModelCopyWith<$Res> {
  factory $WeeklyReportModelCopyWith(
          WeeklyReportModel value, $Res Function(WeeklyReportModel) then) =
      _$WeeklyReportModelCopyWithImpl<$Res, WeeklyReportModel>;
  @useResult
  $Res call(
      {@JsonKey(name: 'report_id') String reportId,
      @JsonKey(name: 'child_id') String childId,
      String week,
      @JsonKey(name: 'week_start') DateTime weekStart,
      @JsonKey(name: 'week_end') DateTime weekEnd,
      List<WinModel> wins,
      @JsonKey(name: 'activity_summary') WeeklyStatsModel activitySummary,
      @JsonKey(name: 'whats_next') List<UpcomingItemModel> whatsNext,
      @JsonKey(name: 'needs_attention') List<AttentionItemModel> needsAttention,
      @JsonKey(name: 'detailed_breakdown')
      DetailedBreakdownModel detailedBreakdown,
      @JsonKey(name: 'export_url') String? exportUrl});

  $WeeklyStatsModelCopyWith<$Res> get activitySummary;
  $DetailedBreakdownModelCopyWith<$Res> get detailedBreakdown;
}

/// @nodoc
class _$WeeklyReportModelCopyWithImpl<$Res, $Val extends WeeklyReportModel>
    implements $WeeklyReportModelCopyWith<$Res> {
  _$WeeklyReportModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? reportId = null,
    Object? childId = null,
    Object? week = null,
    Object? weekStart = null,
    Object? weekEnd = null,
    Object? wins = null,
    Object? activitySummary = null,
    Object? whatsNext = null,
    Object? needsAttention = null,
    Object? detailedBreakdown = null,
    Object? exportUrl = freezed,
  }) {
    return _then(_value.copyWith(
      reportId: null == reportId
          ? _value.reportId
          : reportId // ignore: cast_nullable_to_non_nullable
              as String,
      childId: null == childId
          ? _value.childId
          : childId // ignore: cast_nullable_to_non_nullable
              as String,
      week: null == week
          ? _value.week
          : week // ignore: cast_nullable_to_non_nullable
              as String,
      weekStart: null == weekStart
          ? _value.weekStart
          : weekStart // ignore: cast_nullable_to_non_nullable
              as DateTime,
      weekEnd: null == weekEnd
          ? _value.weekEnd
          : weekEnd // ignore: cast_nullable_to_non_nullable
              as DateTime,
      wins: null == wins
          ? _value.wins
          : wins // ignore: cast_nullable_to_non_nullable
              as List<WinModel>,
      activitySummary: null == activitySummary
          ? _value.activitySummary
          : activitySummary // ignore: cast_nullable_to_non_nullable
              as WeeklyStatsModel,
      whatsNext: null == whatsNext
          ? _value.whatsNext
          : whatsNext // ignore: cast_nullable_to_non_nullable
              as List<UpcomingItemModel>,
      needsAttention: null == needsAttention
          ? _value.needsAttention
          : needsAttention // ignore: cast_nullable_to_non_nullable
              as List<AttentionItemModel>,
      detailedBreakdown: null == detailedBreakdown
          ? _value.detailedBreakdown
          : detailedBreakdown // ignore: cast_nullable_to_non_nullable
              as DetailedBreakdownModel,
      exportUrl: freezed == exportUrl
          ? _value.exportUrl
          : exportUrl // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }

  @override
  @pragma('vm:prefer-inline')
  $WeeklyStatsModelCopyWith<$Res> get activitySummary {
    return $WeeklyStatsModelCopyWith<$Res>(_value.activitySummary, (value) {
      return _then(_value.copyWith(activitySummary: value) as $Val);
    });
  }

  @override
  @pragma('vm:prefer-inline')
  $DetailedBreakdownModelCopyWith<$Res> get detailedBreakdown {
    return $DetailedBreakdownModelCopyWith<$Res>(_value.detailedBreakdown,
        (value) {
      return _then(_value.copyWith(detailedBreakdown: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$WeeklyReportModelImplCopyWith<$Res>
    implements $WeeklyReportModelCopyWith<$Res> {
  factory _$$WeeklyReportModelImplCopyWith(_$WeeklyReportModelImpl value,
          $Res Function(_$WeeklyReportModelImpl) then) =
      __$$WeeklyReportModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'report_id') String reportId,
      @JsonKey(name: 'child_id') String childId,
      String week,
      @JsonKey(name: 'week_start') DateTime weekStart,
      @JsonKey(name: 'week_end') DateTime weekEnd,
      List<WinModel> wins,
      @JsonKey(name: 'activity_summary') WeeklyStatsModel activitySummary,
      @JsonKey(name: 'whats_next') List<UpcomingItemModel> whatsNext,
      @JsonKey(name: 'needs_attention') List<AttentionItemModel> needsAttention,
      @JsonKey(name: 'detailed_breakdown')
      DetailedBreakdownModel detailedBreakdown,
      @JsonKey(name: 'export_url') String? exportUrl});

  @override
  $WeeklyStatsModelCopyWith<$Res> get activitySummary;
  @override
  $DetailedBreakdownModelCopyWith<$Res> get detailedBreakdown;
}

/// @nodoc
class __$$WeeklyReportModelImplCopyWithImpl<$Res>
    extends _$WeeklyReportModelCopyWithImpl<$Res, _$WeeklyReportModelImpl>
    implements _$$WeeklyReportModelImplCopyWith<$Res> {
  __$$WeeklyReportModelImplCopyWithImpl(_$WeeklyReportModelImpl _value,
      $Res Function(_$WeeklyReportModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? reportId = null,
    Object? childId = null,
    Object? week = null,
    Object? weekStart = null,
    Object? weekEnd = null,
    Object? wins = null,
    Object? activitySummary = null,
    Object? whatsNext = null,
    Object? needsAttention = null,
    Object? detailedBreakdown = null,
    Object? exportUrl = freezed,
  }) {
    return _then(_$WeeklyReportModelImpl(
      reportId: null == reportId
          ? _value.reportId
          : reportId // ignore: cast_nullable_to_non_nullable
              as String,
      childId: null == childId
          ? _value.childId
          : childId // ignore: cast_nullable_to_non_nullable
              as String,
      week: null == week
          ? _value.week
          : week // ignore: cast_nullable_to_non_nullable
              as String,
      weekStart: null == weekStart
          ? _value.weekStart
          : weekStart // ignore: cast_nullable_to_non_nullable
              as DateTime,
      weekEnd: null == weekEnd
          ? _value.weekEnd
          : weekEnd // ignore: cast_nullable_to_non_nullable
              as DateTime,
      wins: null == wins
          ? _value._wins
          : wins // ignore: cast_nullable_to_non_nullable
              as List<WinModel>,
      activitySummary: null == activitySummary
          ? _value.activitySummary
          : activitySummary // ignore: cast_nullable_to_non_nullable
              as WeeklyStatsModel,
      whatsNext: null == whatsNext
          ? _value._whatsNext
          : whatsNext // ignore: cast_nullable_to_non_nullable
              as List<UpcomingItemModel>,
      needsAttention: null == needsAttention
          ? _value._needsAttention
          : needsAttention // ignore: cast_nullable_to_non_nullable
              as List<AttentionItemModel>,
      detailedBreakdown: null == detailedBreakdown
          ? _value.detailedBreakdown
          : detailedBreakdown // ignore: cast_nullable_to_non_nullable
              as DetailedBreakdownModel,
      exportUrl: freezed == exportUrl
          ? _value.exportUrl
          : exportUrl // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$WeeklyReportModelImpl extends _WeeklyReportModel {
  const _$WeeklyReportModelImpl(
      {@JsonKey(name: 'report_id') required this.reportId,
      @JsonKey(name: 'child_id') required this.childId,
      required this.week,
      @JsonKey(name: 'week_start') required this.weekStart,
      @JsonKey(name: 'week_end') required this.weekEnd,
      final List<WinModel> wins = const [],
      @JsonKey(name: 'activity_summary') required this.activitySummary,
      @JsonKey(name: 'whats_next')
      final List<UpcomingItemModel> whatsNext = const [],
      @JsonKey(name: 'needs_attention')
      final List<AttentionItemModel> needsAttention = const [],
      @JsonKey(name: 'detailed_breakdown') required this.detailedBreakdown,
      @JsonKey(name: 'export_url') this.exportUrl})
      : _wins = wins,
        _whatsNext = whatsNext,
        _needsAttention = needsAttention,
        super._();

  factory _$WeeklyReportModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$WeeklyReportModelImplFromJson(json);

  @override
  @JsonKey(name: 'report_id')
  final String reportId;
  @override
  @JsonKey(name: 'child_id')
  final String childId;
  @override
  final String week;
  @override
  @JsonKey(name: 'week_start')
  final DateTime weekStart;
  @override
  @JsonKey(name: 'week_end')
  final DateTime weekEnd;
  final List<WinModel> _wins;
  @override
  @JsonKey()
  List<WinModel> get wins {
    if (_wins is EqualUnmodifiableListView) return _wins;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_wins);
  }

  @override
  @JsonKey(name: 'activity_summary')
  final WeeklyStatsModel activitySummary;
  final List<UpcomingItemModel> _whatsNext;
  @override
  @JsonKey(name: 'whats_next')
  List<UpcomingItemModel> get whatsNext {
    if (_whatsNext is EqualUnmodifiableListView) return _whatsNext;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_whatsNext);
  }

  final List<AttentionItemModel> _needsAttention;
  @override
  @JsonKey(name: 'needs_attention')
  List<AttentionItemModel> get needsAttention {
    if (_needsAttention is EqualUnmodifiableListView) return _needsAttention;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_needsAttention);
  }

  @override
  @JsonKey(name: 'detailed_breakdown')
  final DetailedBreakdownModel detailedBreakdown;
  @override
  @JsonKey(name: 'export_url')
  final String? exportUrl;

  @override
  String toString() {
    return 'WeeklyReportModel(reportId: $reportId, childId: $childId, week: $week, weekStart: $weekStart, weekEnd: $weekEnd, wins: $wins, activitySummary: $activitySummary, whatsNext: $whatsNext, needsAttention: $needsAttention, detailedBreakdown: $detailedBreakdown, exportUrl: $exportUrl)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$WeeklyReportModelImpl &&
            (identical(other.reportId, reportId) ||
                other.reportId == reportId) &&
            (identical(other.childId, childId) || other.childId == childId) &&
            (identical(other.week, week) || other.week == week) &&
            (identical(other.weekStart, weekStart) ||
                other.weekStart == weekStart) &&
            (identical(other.weekEnd, weekEnd) || other.weekEnd == weekEnd) &&
            const DeepCollectionEquality().equals(other._wins, _wins) &&
            (identical(other.activitySummary, activitySummary) ||
                other.activitySummary == activitySummary) &&
            const DeepCollectionEquality()
                .equals(other._whatsNext, _whatsNext) &&
            const DeepCollectionEquality()
                .equals(other._needsAttention, _needsAttention) &&
            (identical(other.detailedBreakdown, detailedBreakdown) ||
                other.detailedBreakdown == detailedBreakdown) &&
            (identical(other.exportUrl, exportUrl) ||
                other.exportUrl == exportUrl));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      reportId,
      childId,
      week,
      weekStart,
      weekEnd,
      const DeepCollectionEquality().hash(_wins),
      activitySummary,
      const DeepCollectionEquality().hash(_whatsNext),
      const DeepCollectionEquality().hash(_needsAttention),
      detailedBreakdown,
      exportUrl);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$WeeklyReportModelImplCopyWith<_$WeeklyReportModelImpl> get copyWith =>
      __$$WeeklyReportModelImplCopyWithImpl<_$WeeklyReportModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$WeeklyReportModelImplToJson(
      this,
    );
  }
}

abstract class _WeeklyReportModel extends WeeklyReportModel {
  const factory _WeeklyReportModel(
          {@JsonKey(name: 'report_id') required final String reportId,
          @JsonKey(name: 'child_id') required final String childId,
          required final String week,
          @JsonKey(name: 'week_start') required final DateTime weekStart,
          @JsonKey(name: 'week_end') required final DateTime weekEnd,
          final List<WinModel> wins,
          @JsonKey(name: 'activity_summary')
          required final WeeklyStatsModel activitySummary,
          @JsonKey(name: 'whats_next') final List<UpcomingItemModel> whatsNext,
          @JsonKey(name: 'needs_attention')
          final List<AttentionItemModel> needsAttention,
          @JsonKey(name: 'detailed_breakdown')
          required final DetailedBreakdownModel detailedBreakdown,
          @JsonKey(name: 'export_url') final String? exportUrl}) =
      _$WeeklyReportModelImpl;
  const _WeeklyReportModel._() : super._();

  factory _WeeklyReportModel.fromJson(Map<String, dynamic> json) =
      _$WeeklyReportModelImpl.fromJson;

  @override
  @JsonKey(name: 'report_id')
  String get reportId;
  @override
  @JsonKey(name: 'child_id')
  String get childId;
  @override
  String get week;
  @override
  @JsonKey(name: 'week_start')
  DateTime get weekStart;
  @override
  @JsonKey(name: 'week_end')
  DateTime get weekEnd;
  @override
  List<WinModel> get wins;
  @override
  @JsonKey(name: 'activity_summary')
  WeeklyStatsModel get activitySummary;
  @override
  @JsonKey(name: 'whats_next')
  List<UpcomingItemModel> get whatsNext;
  @override
  @JsonKey(name: 'needs_attention')
  List<AttentionItemModel> get needsAttention;
  @override
  @JsonKey(name: 'detailed_breakdown')
  DetailedBreakdownModel get detailedBreakdown;
  @override
  @JsonKey(name: 'export_url')
  String? get exportUrl;
  @override
  @JsonKey(ignore: true)
  _$$WeeklyReportModelImplCopyWith<_$WeeklyReportModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
