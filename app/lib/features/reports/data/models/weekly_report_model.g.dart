// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weekly_report_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$WeeklyReportModelImpl _$$WeeklyReportModelImplFromJson(
        Map<String, dynamic> json) =>
    _$WeeklyReportModelImpl(
      reportId: json['reportId'] as String,
      childId: json['childId'] as String,
      week: json['week'] as String,
      weekStart: DateTime.parse(json['weekStart'] as String),
      weekEnd: DateTime.parse(json['weekEnd'] as String),
      wins: (json['wins'] as List<dynamic>?)
              ?.map((e) => WinModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      activitySummary: WeeklyStatsModel.fromJson(
          json['activitySummary'] as Map<String, dynamic>),
      whatsNext: (json['whatsNext'] as List<dynamic>?)
              ?.map(
                  (e) => UpcomingItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      needsAttention: (json['needsAttention'] as List<dynamic>?)
              ?.map(
                  (e) => AttentionItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      detailedBreakdown: DetailedBreakdownModel.fromJson(
          json['detailedBreakdown'] as Map<String, dynamic>),
      exportUrl: json['exportUrl'] as String?,
    );

Map<String, dynamic> _$$WeeklyReportModelImplToJson(
        _$WeeklyReportModelImpl instance) =>
    <String, dynamic>{
      'reportId': instance.reportId,
      'childId': instance.childId,
      'week': instance.week,
      'weekStart': instance.weekStart.toIso8601String(),
      'weekEnd': instance.weekEnd.toIso8601String(),
      'wins': instance.wins,
      'activitySummary': instance.activitySummary,
      'whatsNext': instance.whatsNext,
      'needsAttention': instance.needsAttention,
      'detailedBreakdown': instance.detailedBreakdown,
      'exportUrl': instance.exportUrl,
    };
