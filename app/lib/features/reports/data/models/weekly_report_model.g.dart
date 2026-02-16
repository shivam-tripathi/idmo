// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weekly_report_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WeeklyReportModel _$WeeklyReportModelFromJson(Map<String, dynamic> json) =>
    WeeklyReportModel(
      reportId: json['report_id'] as String,
      childId: json['child_id'] as String,
      week: json['week'] as String,
      weekStart: DateTime.parse(json['week_start'] as String),
      weekEnd: DateTime.parse(json['week_end'] as String),
      wins: (json['wins'] as List<dynamic>)
          .map((e) => WinModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      activitySummary: WeeklyStatsModel.fromJson(
          json['activity_summary'] as Map<String, dynamic>),
      whatsNext: (json['whats_next'] as List<dynamic>)
          .map((e) => UpcomingItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      needsAttention: (json['needs_attention'] as List<dynamic>)
          .map((e) => AttentionItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      detailedBreakdown: DetailedBreakdownModel.fromJson(
          json['detailed_breakdown'] as Map<String, dynamic>),
      exportUrl: json['export_url'] as String?,
    );

Map<String, dynamic> _$WeeklyReportModelToJson(WeeklyReportModel instance) =>
    <String, dynamic>{
      'report_id': instance.reportId,
      'child_id': instance.childId,
      'week': instance.week,
      'week_start': instance.weekStart.toIso8601String(),
      'week_end': instance.weekEnd.toIso8601String(),
      'wins': instance.wins,
      'activity_summary': instance.activitySummary,
      'whats_next': instance.whatsNext,
      'needs_attention': instance.needsAttention,
      'detailed_breakdown': instance.detailedBreakdown,
      'export_url': instance.exportUrl,
    };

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
