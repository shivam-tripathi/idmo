// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_preferences_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

NotificationPreferencesModel _$NotificationPreferencesModelFromJson(
    Map<String, dynamic> json) {
  return _NotificationPreferencesModel.fromJson(json);
}

/// @nodoc
mixin _$NotificationPreferencesModel {
  @JsonKey(name: 'parent_id')
  String get parentId => throw _privateConstructorUsedError;
  @JsonKey(name: 'daily_summary')
  bool get dailySummary => throw _privateConstructorUsedError;
  @JsonKey(name: 'weekly_digest')
  bool get weeklyDigest => throw _privateConstructorUsedError;
  @JsonKey(name: 'milestone_alerts')
  bool get milestoneAlerts => throw _privateConstructorUsedError;
  @JsonKey(name: 'misconception_alerts')
  bool get misconceptionAlerts => throw _privateConstructorUsedError;
  @JsonKey(name: 'email_enabled')
  bool get emailEnabled => throw _privateConstructorUsedError;
  @JsonKey(name: 'push_enabled')
  bool get pushEnabled => throw _privateConstructorUsedError;
  @JsonKey(name: 'quiet_hours_start')
  int? get quietHoursStart => throw _privateConstructorUsedError;
  @JsonKey(name: 'quiet_hours_end')
  int? get quietHoursEnd => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $NotificationPreferencesModelCopyWith<NotificationPreferencesModel>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NotificationPreferencesModelCopyWith<$Res> {
  factory $NotificationPreferencesModelCopyWith(
          NotificationPreferencesModel value,
          $Res Function(NotificationPreferencesModel) then) =
      _$NotificationPreferencesModelCopyWithImpl<$Res,
          NotificationPreferencesModel>;
  @useResult
  $Res call(
      {@JsonKey(name: 'parent_id') String parentId,
      @JsonKey(name: 'daily_summary') bool dailySummary,
      @JsonKey(name: 'weekly_digest') bool weeklyDigest,
      @JsonKey(name: 'milestone_alerts') bool milestoneAlerts,
      @JsonKey(name: 'misconception_alerts') bool misconceptionAlerts,
      @JsonKey(name: 'email_enabled') bool emailEnabled,
      @JsonKey(name: 'push_enabled') bool pushEnabled,
      @JsonKey(name: 'quiet_hours_start') int? quietHoursStart,
      @JsonKey(name: 'quiet_hours_end') int? quietHoursEnd});
}

/// @nodoc
class _$NotificationPreferencesModelCopyWithImpl<$Res,
        $Val extends NotificationPreferencesModel>
    implements $NotificationPreferencesModelCopyWith<$Res> {
  _$NotificationPreferencesModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? parentId = null,
    Object? dailySummary = null,
    Object? weeklyDigest = null,
    Object? milestoneAlerts = null,
    Object? misconceptionAlerts = null,
    Object? emailEnabled = null,
    Object? pushEnabled = null,
    Object? quietHoursStart = freezed,
    Object? quietHoursEnd = freezed,
  }) {
    return _then(_value.copyWith(
      parentId: null == parentId
          ? _value.parentId
          : parentId // ignore: cast_nullable_to_non_nullable
              as String,
      dailySummary: null == dailySummary
          ? _value.dailySummary
          : dailySummary // ignore: cast_nullable_to_non_nullable
              as bool,
      weeklyDigest: null == weeklyDigest
          ? _value.weeklyDigest
          : weeklyDigest // ignore: cast_nullable_to_non_nullable
              as bool,
      milestoneAlerts: null == milestoneAlerts
          ? _value.milestoneAlerts
          : milestoneAlerts // ignore: cast_nullable_to_non_nullable
              as bool,
      misconceptionAlerts: null == misconceptionAlerts
          ? _value.misconceptionAlerts
          : misconceptionAlerts // ignore: cast_nullable_to_non_nullable
              as bool,
      emailEnabled: null == emailEnabled
          ? _value.emailEnabled
          : emailEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      pushEnabled: null == pushEnabled
          ? _value.pushEnabled
          : pushEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      quietHoursStart: freezed == quietHoursStart
          ? _value.quietHoursStart
          : quietHoursStart // ignore: cast_nullable_to_non_nullable
              as int?,
      quietHoursEnd: freezed == quietHoursEnd
          ? _value.quietHoursEnd
          : quietHoursEnd // ignore: cast_nullable_to_non_nullable
              as int?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$NotificationPreferencesModelImplCopyWith<$Res>
    implements $NotificationPreferencesModelCopyWith<$Res> {
  factory _$$NotificationPreferencesModelImplCopyWith(
          _$NotificationPreferencesModelImpl value,
          $Res Function(_$NotificationPreferencesModelImpl) then) =
      __$$NotificationPreferencesModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'parent_id') String parentId,
      @JsonKey(name: 'daily_summary') bool dailySummary,
      @JsonKey(name: 'weekly_digest') bool weeklyDigest,
      @JsonKey(name: 'milestone_alerts') bool milestoneAlerts,
      @JsonKey(name: 'misconception_alerts') bool misconceptionAlerts,
      @JsonKey(name: 'email_enabled') bool emailEnabled,
      @JsonKey(name: 'push_enabled') bool pushEnabled,
      @JsonKey(name: 'quiet_hours_start') int? quietHoursStart,
      @JsonKey(name: 'quiet_hours_end') int? quietHoursEnd});
}

/// @nodoc
class __$$NotificationPreferencesModelImplCopyWithImpl<$Res>
    extends _$NotificationPreferencesModelCopyWithImpl<$Res,
        _$NotificationPreferencesModelImpl>
    implements _$$NotificationPreferencesModelImplCopyWith<$Res> {
  __$$NotificationPreferencesModelImplCopyWithImpl(
      _$NotificationPreferencesModelImpl _value,
      $Res Function(_$NotificationPreferencesModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? parentId = null,
    Object? dailySummary = null,
    Object? weeklyDigest = null,
    Object? milestoneAlerts = null,
    Object? misconceptionAlerts = null,
    Object? emailEnabled = null,
    Object? pushEnabled = null,
    Object? quietHoursStart = freezed,
    Object? quietHoursEnd = freezed,
  }) {
    return _then(_$NotificationPreferencesModelImpl(
      parentId: null == parentId
          ? _value.parentId
          : parentId // ignore: cast_nullable_to_non_nullable
              as String,
      dailySummary: null == dailySummary
          ? _value.dailySummary
          : dailySummary // ignore: cast_nullable_to_non_nullable
              as bool,
      weeklyDigest: null == weeklyDigest
          ? _value.weeklyDigest
          : weeklyDigest // ignore: cast_nullable_to_non_nullable
              as bool,
      milestoneAlerts: null == milestoneAlerts
          ? _value.milestoneAlerts
          : milestoneAlerts // ignore: cast_nullable_to_non_nullable
              as bool,
      misconceptionAlerts: null == misconceptionAlerts
          ? _value.misconceptionAlerts
          : misconceptionAlerts // ignore: cast_nullable_to_non_nullable
              as bool,
      emailEnabled: null == emailEnabled
          ? _value.emailEnabled
          : emailEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      pushEnabled: null == pushEnabled
          ? _value.pushEnabled
          : pushEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      quietHoursStart: freezed == quietHoursStart
          ? _value.quietHoursStart
          : quietHoursStart // ignore: cast_nullable_to_non_nullable
              as int?,
      quietHoursEnd: freezed == quietHoursEnd
          ? _value.quietHoursEnd
          : quietHoursEnd // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$NotificationPreferencesModelImpl extends _NotificationPreferencesModel {
  const _$NotificationPreferencesModelImpl(
      {@JsonKey(name: 'parent_id') required this.parentId,
      @JsonKey(name: 'daily_summary') this.dailySummary = true,
      @JsonKey(name: 'weekly_digest') this.weeklyDigest = true,
      @JsonKey(name: 'milestone_alerts') this.milestoneAlerts = true,
      @JsonKey(name: 'misconception_alerts') this.misconceptionAlerts = true,
      @JsonKey(name: 'email_enabled') this.emailEnabled = true,
      @JsonKey(name: 'push_enabled') this.pushEnabled = false,
      @JsonKey(name: 'quiet_hours_start') this.quietHoursStart,
      @JsonKey(name: 'quiet_hours_end') this.quietHoursEnd})
      : super._();

  factory _$NotificationPreferencesModelImpl.fromJson(
          Map<String, dynamic> json) =>
      _$$NotificationPreferencesModelImplFromJson(json);

  @override
  @JsonKey(name: 'parent_id')
  final String parentId;
  @override
  @JsonKey(name: 'daily_summary')
  final bool dailySummary;
  @override
  @JsonKey(name: 'weekly_digest')
  final bool weeklyDigest;
  @override
  @JsonKey(name: 'milestone_alerts')
  final bool milestoneAlerts;
  @override
  @JsonKey(name: 'misconception_alerts')
  final bool misconceptionAlerts;
  @override
  @JsonKey(name: 'email_enabled')
  final bool emailEnabled;
  @override
  @JsonKey(name: 'push_enabled')
  final bool pushEnabled;
  @override
  @JsonKey(name: 'quiet_hours_start')
  final int? quietHoursStart;
  @override
  @JsonKey(name: 'quiet_hours_end')
  final int? quietHoursEnd;

  @override
  String toString() {
    return 'NotificationPreferencesModel(parentId: $parentId, dailySummary: $dailySummary, weeklyDigest: $weeklyDigest, milestoneAlerts: $milestoneAlerts, misconceptionAlerts: $misconceptionAlerts, emailEnabled: $emailEnabled, pushEnabled: $pushEnabled, quietHoursStart: $quietHoursStart, quietHoursEnd: $quietHoursEnd)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotificationPreferencesModelImpl &&
            (identical(other.parentId, parentId) ||
                other.parentId == parentId) &&
            (identical(other.dailySummary, dailySummary) ||
                other.dailySummary == dailySummary) &&
            (identical(other.weeklyDigest, weeklyDigest) ||
                other.weeklyDigest == weeklyDigest) &&
            (identical(other.milestoneAlerts, milestoneAlerts) ||
                other.milestoneAlerts == milestoneAlerts) &&
            (identical(other.misconceptionAlerts, misconceptionAlerts) ||
                other.misconceptionAlerts == misconceptionAlerts) &&
            (identical(other.emailEnabled, emailEnabled) ||
                other.emailEnabled == emailEnabled) &&
            (identical(other.pushEnabled, pushEnabled) ||
                other.pushEnabled == pushEnabled) &&
            (identical(other.quietHoursStart, quietHoursStart) ||
                other.quietHoursStart == quietHoursStart) &&
            (identical(other.quietHoursEnd, quietHoursEnd) ||
                other.quietHoursEnd == quietHoursEnd));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      parentId,
      dailySummary,
      weeklyDigest,
      milestoneAlerts,
      misconceptionAlerts,
      emailEnabled,
      pushEnabled,
      quietHoursStart,
      quietHoursEnd);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$NotificationPreferencesModelImplCopyWith<
          _$NotificationPreferencesModelImpl>
      get copyWith => __$$NotificationPreferencesModelImplCopyWithImpl<
          _$NotificationPreferencesModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$NotificationPreferencesModelImplToJson(
      this,
    );
  }
}

abstract class _NotificationPreferencesModel
    extends NotificationPreferencesModel {
  const factory _NotificationPreferencesModel(
          {@JsonKey(name: 'parent_id') required final String parentId,
          @JsonKey(name: 'daily_summary') final bool dailySummary,
          @JsonKey(name: 'weekly_digest') final bool weeklyDigest,
          @JsonKey(name: 'milestone_alerts') final bool milestoneAlerts,
          @JsonKey(name: 'misconception_alerts') final bool misconceptionAlerts,
          @JsonKey(name: 'email_enabled') final bool emailEnabled,
          @JsonKey(name: 'push_enabled') final bool pushEnabled,
          @JsonKey(name: 'quiet_hours_start') final int? quietHoursStart,
          @JsonKey(name: 'quiet_hours_end') final int? quietHoursEnd}) =
      _$NotificationPreferencesModelImpl;
  const _NotificationPreferencesModel._() : super._();

  factory _NotificationPreferencesModel.fromJson(Map<String, dynamic> json) =
      _$NotificationPreferencesModelImpl.fromJson;

  @override
  @JsonKey(name: 'parent_id')
  String get parentId;
  @override
  @JsonKey(name: 'daily_summary')
  bool get dailySummary;
  @override
  @JsonKey(name: 'weekly_digest')
  bool get weeklyDigest;
  @override
  @JsonKey(name: 'milestone_alerts')
  bool get milestoneAlerts;
  @override
  @JsonKey(name: 'misconception_alerts')
  bool get misconceptionAlerts;
  @override
  @JsonKey(name: 'email_enabled')
  bool get emailEnabled;
  @override
  @JsonKey(name: 'push_enabled')
  bool get pushEnabled;
  @override
  @JsonKey(name: 'quiet_hours_start')
  int? get quietHoursStart;
  @override
  @JsonKey(name: 'quiet_hours_end')
  int? get quietHoursEnd;
  @override
  @JsonKey(ignore: true)
  _$$NotificationPreferencesModelImplCopyWith<
          _$NotificationPreferencesModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}
