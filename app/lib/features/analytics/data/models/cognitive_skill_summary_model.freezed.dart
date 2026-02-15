// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cognitive_skill_summary_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

CognitiveSkillSummaryModel _$CognitiveSkillSummaryModelFromJson(
    Map<String, dynamic> json) {
  return _CognitiveSkillSummaryModel.fromJson(json);
}

/// @nodoc
mixin _$CognitiveSkillSummaryModel {
  @JsonKey(name: 'skill_id')
  String get skillId => throw _privateConstructorUsedError;
  @JsonKey(name: 'skill_name')
  String get skillName => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  @JsonKey(name: 'current_level')
  int get currentLevel => throw _privateConstructorUsedError;
  double get progress => throw _privateConstructorUsedError;
  String get trend => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_active')
  bool get isActive => throw _privateConstructorUsedError;
  int get attempts => throw _privateConstructorUsedError;
  @JsonKey(name: 'success_rate')
  double get successRate => throw _privateConstructorUsedError;
  @JsonKey(name: 'last_practiced')
  String? get lastPracticed => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $CognitiveSkillSummaryModelCopyWith<CognitiveSkillSummaryModel>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CognitiveSkillSummaryModelCopyWith<$Res> {
  factory $CognitiveSkillSummaryModelCopyWith(CognitiveSkillSummaryModel value,
          $Res Function(CognitiveSkillSummaryModel) then) =
      _$CognitiveSkillSummaryModelCopyWithImpl<$Res,
          CognitiveSkillSummaryModel>;
  @useResult
  $Res call(
      {@JsonKey(name: 'skill_id') String skillId,
      @JsonKey(name: 'skill_name') String skillName,
      String description,
      @JsonKey(name: 'current_level') int currentLevel,
      double progress,
      String trend,
      @JsonKey(name: 'is_active') bool isActive,
      int attempts,
      @JsonKey(name: 'success_rate') double successRate,
      @JsonKey(name: 'last_practiced') String? lastPracticed});
}

/// @nodoc
class _$CognitiveSkillSummaryModelCopyWithImpl<$Res,
        $Val extends CognitiveSkillSummaryModel>
    implements $CognitiveSkillSummaryModelCopyWith<$Res> {
  _$CognitiveSkillSummaryModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? skillId = null,
    Object? skillName = null,
    Object? description = null,
    Object? currentLevel = null,
    Object? progress = null,
    Object? trend = null,
    Object? isActive = null,
    Object? attempts = null,
    Object? successRate = null,
    Object? lastPracticed = freezed,
  }) {
    return _then(_value.copyWith(
      skillId: null == skillId
          ? _value.skillId
          : skillId // ignore: cast_nullable_to_non_nullable
              as String,
      skillName: null == skillName
          ? _value.skillName
          : skillName // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      currentLevel: null == currentLevel
          ? _value.currentLevel
          : currentLevel // ignore: cast_nullable_to_non_nullable
              as int,
      progress: null == progress
          ? _value.progress
          : progress // ignore: cast_nullable_to_non_nullable
              as double,
      trend: null == trend
          ? _value.trend
          : trend // ignore: cast_nullable_to_non_nullable
              as String,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      attempts: null == attempts
          ? _value.attempts
          : attempts // ignore: cast_nullable_to_non_nullable
              as int,
      successRate: null == successRate
          ? _value.successRate
          : successRate // ignore: cast_nullable_to_non_nullable
              as double,
      lastPracticed: freezed == lastPracticed
          ? _value.lastPracticed
          : lastPracticed // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$CognitiveSkillSummaryModelImplCopyWith<$Res>
    implements $CognitiveSkillSummaryModelCopyWith<$Res> {
  factory _$$CognitiveSkillSummaryModelImplCopyWith(
          _$CognitiveSkillSummaryModelImpl value,
          $Res Function(_$CognitiveSkillSummaryModelImpl) then) =
      __$$CognitiveSkillSummaryModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'skill_id') String skillId,
      @JsonKey(name: 'skill_name') String skillName,
      String description,
      @JsonKey(name: 'current_level') int currentLevel,
      double progress,
      String trend,
      @JsonKey(name: 'is_active') bool isActive,
      int attempts,
      @JsonKey(name: 'success_rate') double successRate,
      @JsonKey(name: 'last_practiced') String? lastPracticed});
}

/// @nodoc
class __$$CognitiveSkillSummaryModelImplCopyWithImpl<$Res>
    extends _$CognitiveSkillSummaryModelCopyWithImpl<$Res,
        _$CognitiveSkillSummaryModelImpl>
    implements _$$CognitiveSkillSummaryModelImplCopyWith<$Res> {
  __$$CognitiveSkillSummaryModelImplCopyWithImpl(
      _$CognitiveSkillSummaryModelImpl _value,
      $Res Function(_$CognitiveSkillSummaryModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? skillId = null,
    Object? skillName = null,
    Object? description = null,
    Object? currentLevel = null,
    Object? progress = null,
    Object? trend = null,
    Object? isActive = null,
    Object? attempts = null,
    Object? successRate = null,
    Object? lastPracticed = freezed,
  }) {
    return _then(_$CognitiveSkillSummaryModelImpl(
      skillId: null == skillId
          ? _value.skillId
          : skillId // ignore: cast_nullable_to_non_nullable
              as String,
      skillName: null == skillName
          ? _value.skillName
          : skillName // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      currentLevel: null == currentLevel
          ? _value.currentLevel
          : currentLevel // ignore: cast_nullable_to_non_nullable
              as int,
      progress: null == progress
          ? _value.progress
          : progress // ignore: cast_nullable_to_non_nullable
              as double,
      trend: null == trend
          ? _value.trend
          : trend // ignore: cast_nullable_to_non_nullable
              as String,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      attempts: null == attempts
          ? _value.attempts
          : attempts // ignore: cast_nullable_to_non_nullable
              as int,
      successRate: null == successRate
          ? _value.successRate
          : successRate // ignore: cast_nullable_to_non_nullable
              as double,
      lastPracticed: freezed == lastPracticed
          ? _value.lastPracticed
          : lastPracticed // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$CognitiveSkillSummaryModelImpl extends _CognitiveSkillSummaryModel {
  const _$CognitiveSkillSummaryModelImpl(
      {@JsonKey(name: 'skill_id') required this.skillId,
      @JsonKey(name: 'skill_name') required this.skillName,
      required this.description,
      @JsonKey(name: 'current_level') required this.currentLevel,
      required this.progress,
      required this.trend,
      @JsonKey(name: 'is_active') required this.isActive,
      required this.attempts,
      @JsonKey(name: 'success_rate') required this.successRate,
      @JsonKey(name: 'last_practiced') this.lastPracticed})
      : super._();

  factory _$CognitiveSkillSummaryModelImpl.fromJson(
          Map<String, dynamic> json) =>
      _$$CognitiveSkillSummaryModelImplFromJson(json);

  @override
  @JsonKey(name: 'skill_id')
  final String skillId;
  @override
  @JsonKey(name: 'skill_name')
  final String skillName;
  @override
  final String description;
  @override
  @JsonKey(name: 'current_level')
  final int currentLevel;
  @override
  final double progress;
  @override
  final String trend;
  @override
  @JsonKey(name: 'is_active')
  final bool isActive;
  @override
  final int attempts;
  @override
  @JsonKey(name: 'success_rate')
  final double successRate;
  @override
  @JsonKey(name: 'last_practiced')
  final String? lastPracticed;

  @override
  String toString() {
    return 'CognitiveSkillSummaryModel(skillId: $skillId, skillName: $skillName, description: $description, currentLevel: $currentLevel, progress: $progress, trend: $trend, isActive: $isActive, attempts: $attempts, successRate: $successRate, lastPracticed: $lastPracticed)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CognitiveSkillSummaryModelImpl &&
            (identical(other.skillId, skillId) || other.skillId == skillId) &&
            (identical(other.skillName, skillName) ||
                other.skillName == skillName) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.currentLevel, currentLevel) ||
                other.currentLevel == currentLevel) &&
            (identical(other.progress, progress) ||
                other.progress == progress) &&
            (identical(other.trend, trend) || other.trend == trend) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive) &&
            (identical(other.attempts, attempts) ||
                other.attempts == attempts) &&
            (identical(other.successRate, successRate) ||
                other.successRate == successRate) &&
            (identical(other.lastPracticed, lastPracticed) ||
                other.lastPracticed == lastPracticed));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      skillId,
      skillName,
      description,
      currentLevel,
      progress,
      trend,
      isActive,
      attempts,
      successRate,
      lastPracticed);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$CognitiveSkillSummaryModelImplCopyWith<_$CognitiveSkillSummaryModelImpl>
      get copyWith => __$$CognitiveSkillSummaryModelImplCopyWithImpl<
          _$CognitiveSkillSummaryModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CognitiveSkillSummaryModelImplToJson(
      this,
    );
  }
}

abstract class _CognitiveSkillSummaryModel extends CognitiveSkillSummaryModel {
  const factory _CognitiveSkillSummaryModel(
          {@JsonKey(name: 'skill_id') required final String skillId,
          @JsonKey(name: 'skill_name') required final String skillName,
          required final String description,
          @JsonKey(name: 'current_level') required final int currentLevel,
          required final double progress,
          required final String trend,
          @JsonKey(name: 'is_active') required final bool isActive,
          required final int attempts,
          @JsonKey(name: 'success_rate') required final double successRate,
          @JsonKey(name: 'last_practiced') final String? lastPracticed}) =
      _$CognitiveSkillSummaryModelImpl;
  const _CognitiveSkillSummaryModel._() : super._();

  factory _CognitiveSkillSummaryModel.fromJson(Map<String, dynamic> json) =
      _$CognitiveSkillSummaryModelImpl.fromJson;

  @override
  @JsonKey(name: 'skill_id')
  String get skillId;
  @override
  @JsonKey(name: 'skill_name')
  String get skillName;
  @override
  String get description;
  @override
  @JsonKey(name: 'current_level')
  int get currentLevel;
  @override
  double get progress;
  @override
  String get trend;
  @override
  @JsonKey(name: 'is_active')
  bool get isActive;
  @override
  int get attempts;
  @override
  @JsonKey(name: 'success_rate')
  double get successRate;
  @override
  @JsonKey(name: 'last_practiced')
  String? get lastPracticed;
  @override
  @JsonKey(ignore: true)
  _$$CognitiveSkillSummaryModelImplCopyWith<_$CognitiveSkillSummaryModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}
