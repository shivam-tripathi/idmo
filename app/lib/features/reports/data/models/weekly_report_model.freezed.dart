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
  String get reportId => throw _privateConstructorUsedError;
  String get childId => throw _privateConstructorUsedError;
  String get week => throw _privateConstructorUsedError;
  DateTime get weekStart => throw _privateConstructorUsedError;
  DateTime get weekEnd => throw _privateConstructorUsedError;
  List<WinModel> get wins => throw _privateConstructorUsedError;
  WeeklyStatsModel get activitySummary => throw _privateConstructorUsedError;
  List<UpcomingItemModel> get whatsNext => throw _privateConstructorUsedError;
  List<AttentionItemModel> get needsAttention =>
      throw _privateConstructorUsedError;
  DetailedBreakdownModel get detailedBreakdown =>
      throw _privateConstructorUsedError;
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
      {String reportId,
      String childId,
      String week,
      DateTime weekStart,
      DateTime weekEnd,
      List<WinModel> wins,
      WeeklyStatsModel activitySummary,
      List<UpcomingItemModel> whatsNext,
      List<AttentionItemModel> needsAttention,
      DetailedBreakdownModel detailedBreakdown,
      String? exportUrl});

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
      {String reportId,
      String childId,
      String week,
      DateTime weekStart,
      DateTime weekEnd,
      List<WinModel> wins,
      WeeklyStatsModel activitySummary,
      List<UpcomingItemModel> whatsNext,
      List<AttentionItemModel> needsAttention,
      DetailedBreakdownModel detailedBreakdown,
      String? exportUrl});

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

@JsonSerializable(fieldRename: FieldRename.snake)
class _$WeeklyReportModelImpl extends _WeeklyReportModel {
  const _$WeeklyReportModelImpl(
      {required this.reportId,
      required this.childId,
      required this.week,
      required this.weekStart,
      required this.weekEnd,
      final List<WinModel> wins = const [],
      required this.activitySummary,
      final List<UpcomingItemModel> whatsNext = const [],
      final List<AttentionItemModel> needsAttention = const [],
      required this.detailedBreakdown,
      this.exportUrl})
      : _wins = wins,
        _whatsNext = whatsNext,
        _needsAttention = needsAttention,
        super._();

  factory _$WeeklyReportModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$WeeklyReportModelImplFromJson(json);

  @override
  final String reportId;
  @override
  final String childId;
  @override
  final String week;
  @override
  final DateTime weekStart;
  @override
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
  final WeeklyStatsModel activitySummary;
  final List<UpcomingItemModel> _whatsNext;
  @override
  @JsonKey()
  List<UpcomingItemModel> get whatsNext {
    if (_whatsNext is EqualUnmodifiableListView) return _whatsNext;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_whatsNext);
  }

  final List<AttentionItemModel> _needsAttention;
  @override
  @JsonKey()
  List<AttentionItemModel> get needsAttention {
    if (_needsAttention is EqualUnmodifiableListView) return _needsAttention;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_needsAttention);
  }

  @override
  final DetailedBreakdownModel detailedBreakdown;
  @override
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
      {required final String reportId,
      required final String childId,
      required final String week,
      required final DateTime weekStart,
      required final DateTime weekEnd,
      final List<WinModel> wins,
      required final WeeklyStatsModel activitySummary,
      final List<UpcomingItemModel> whatsNext,
      final List<AttentionItemModel> needsAttention,
      required final DetailedBreakdownModel detailedBreakdown,
      final String? exportUrl}) = _$WeeklyReportModelImpl;
  const _WeeklyReportModel._() : super._();

  factory _WeeklyReportModel.fromJson(Map<String, dynamic> json) =
      _$WeeklyReportModelImpl.fromJson;

  @override
  String get reportId;
  @override
  String get childId;
  @override
  String get week;
  @override
  DateTime get weekStart;
  @override
  DateTime get weekEnd;
  @override
  List<WinModel> get wins;
  @override
  WeeklyStatsModel get activitySummary;
  @override
  List<UpcomingItemModel> get whatsNext;
  @override
  List<AttentionItemModel> get needsAttention;
  @override
  DetailedBreakdownModel get detailedBreakdown;
  @override
  String? get exportUrl;
  @override
  @JsonKey(ignore: true)
  _$$WeeklyReportModelImplCopyWith<_$WeeklyReportModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
