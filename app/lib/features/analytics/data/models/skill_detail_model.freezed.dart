// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'skill_detail_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

SkillDetailModel _$SkillDetailModelFromJson(Map<String, dynamic> json) {
  return _SkillDetailModel.fromJson(json);
}

/// @nodoc
mixin _$SkillDetailModel {
  @JsonKey(name: 'skill_id')
  String get skillId => throw _privateConstructorUsedError;
  @JsonKey(name: 'skill_name')
  String get skillName => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  @JsonKey(name: 'current_level')
  int get currentLevel => throw _privateConstructorUsedError;
  @JsonKey(name: 'level_progression')
  List<LevelChangeModel> get levelProgression =>
      throw _privateConstructorUsedError;
  @JsonKey(name: 'success_rate')
  double get successRate => throw _privateConstructorUsedError;
  @JsonKey(name: 'recent_examples')
  List<SkillExampleModel> get recentExamples =>
      throw _privateConstructorUsedError;
  @JsonKey(name: 'assessment_history')
  List<AssessmentSummaryModel> get assessmentHistory =>
      throw _privateConstructorUsedError;
  @JsonKey(name: 'next_milestone')
  String get nextMilestone => throw _privateConstructorUsedError;
  @JsonKey(name: 'estimated_time_to_next')
  int? get estimatedTimeToNext => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $SkillDetailModelCopyWith<SkillDetailModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SkillDetailModelCopyWith<$Res> {
  factory $SkillDetailModelCopyWith(
          SkillDetailModel value, $Res Function(SkillDetailModel) then) =
      _$SkillDetailModelCopyWithImpl<$Res, SkillDetailModel>;
  @useResult
  $Res call(
      {@JsonKey(name: 'skill_id') String skillId,
      @JsonKey(name: 'skill_name') String skillName,
      String description,
      @JsonKey(name: 'current_level') int currentLevel,
      @JsonKey(name: 'level_progression')
      List<LevelChangeModel> levelProgression,
      @JsonKey(name: 'success_rate') double successRate,
      @JsonKey(name: 'recent_examples') List<SkillExampleModel> recentExamples,
      @JsonKey(name: 'assessment_history')
      List<AssessmentSummaryModel> assessmentHistory,
      @JsonKey(name: 'next_milestone') String nextMilestone,
      @JsonKey(name: 'estimated_time_to_next') int? estimatedTimeToNext});
}

/// @nodoc
class _$SkillDetailModelCopyWithImpl<$Res, $Val extends SkillDetailModel>
    implements $SkillDetailModelCopyWith<$Res> {
  _$SkillDetailModelCopyWithImpl(this._value, this._then);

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
    Object? levelProgression = null,
    Object? successRate = null,
    Object? recentExamples = null,
    Object? assessmentHistory = null,
    Object? nextMilestone = null,
    Object? estimatedTimeToNext = freezed,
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
      levelProgression: null == levelProgression
          ? _value.levelProgression
          : levelProgression // ignore: cast_nullable_to_non_nullable
              as List<LevelChangeModel>,
      successRate: null == successRate
          ? _value.successRate
          : successRate // ignore: cast_nullable_to_non_nullable
              as double,
      recentExamples: null == recentExamples
          ? _value.recentExamples
          : recentExamples // ignore: cast_nullable_to_non_nullable
              as List<SkillExampleModel>,
      assessmentHistory: null == assessmentHistory
          ? _value.assessmentHistory
          : assessmentHistory // ignore: cast_nullable_to_non_nullable
              as List<AssessmentSummaryModel>,
      nextMilestone: null == nextMilestone
          ? _value.nextMilestone
          : nextMilestone // ignore: cast_nullable_to_non_nullable
              as String,
      estimatedTimeToNext: freezed == estimatedTimeToNext
          ? _value.estimatedTimeToNext
          : estimatedTimeToNext // ignore: cast_nullable_to_non_nullable
              as int?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SkillDetailModelImplCopyWith<$Res>
    implements $SkillDetailModelCopyWith<$Res> {
  factory _$$SkillDetailModelImplCopyWith(_$SkillDetailModelImpl value,
          $Res Function(_$SkillDetailModelImpl) then) =
      __$$SkillDetailModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'skill_id') String skillId,
      @JsonKey(name: 'skill_name') String skillName,
      String description,
      @JsonKey(name: 'current_level') int currentLevel,
      @JsonKey(name: 'level_progression')
      List<LevelChangeModel> levelProgression,
      @JsonKey(name: 'success_rate') double successRate,
      @JsonKey(name: 'recent_examples') List<SkillExampleModel> recentExamples,
      @JsonKey(name: 'assessment_history')
      List<AssessmentSummaryModel> assessmentHistory,
      @JsonKey(name: 'next_milestone') String nextMilestone,
      @JsonKey(name: 'estimated_time_to_next') int? estimatedTimeToNext});
}

/// @nodoc
class __$$SkillDetailModelImplCopyWithImpl<$Res>
    extends _$SkillDetailModelCopyWithImpl<$Res, _$SkillDetailModelImpl>
    implements _$$SkillDetailModelImplCopyWith<$Res> {
  __$$SkillDetailModelImplCopyWithImpl(_$SkillDetailModelImpl _value,
      $Res Function(_$SkillDetailModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? skillId = null,
    Object? skillName = null,
    Object? description = null,
    Object? currentLevel = null,
    Object? levelProgression = null,
    Object? successRate = null,
    Object? recentExamples = null,
    Object? assessmentHistory = null,
    Object? nextMilestone = null,
    Object? estimatedTimeToNext = freezed,
  }) {
    return _then(_$SkillDetailModelImpl(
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
      levelProgression: null == levelProgression
          ? _value._levelProgression
          : levelProgression // ignore: cast_nullable_to_non_nullable
              as List<LevelChangeModel>,
      successRate: null == successRate
          ? _value.successRate
          : successRate // ignore: cast_nullable_to_non_nullable
              as double,
      recentExamples: null == recentExamples
          ? _value._recentExamples
          : recentExamples // ignore: cast_nullable_to_non_nullable
              as List<SkillExampleModel>,
      assessmentHistory: null == assessmentHistory
          ? _value._assessmentHistory
          : assessmentHistory // ignore: cast_nullable_to_non_nullable
              as List<AssessmentSummaryModel>,
      nextMilestone: null == nextMilestone
          ? _value.nextMilestone
          : nextMilestone // ignore: cast_nullable_to_non_nullable
              as String,
      estimatedTimeToNext: freezed == estimatedTimeToNext
          ? _value.estimatedTimeToNext
          : estimatedTimeToNext // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SkillDetailModelImpl extends _SkillDetailModel {
  const _$SkillDetailModelImpl(
      {@JsonKey(name: 'skill_id') required this.skillId,
      @JsonKey(name: 'skill_name') required this.skillName,
      required this.description,
      @JsonKey(name: 'current_level') required this.currentLevel,
      @JsonKey(name: 'level_progression')
      required final List<LevelChangeModel> levelProgression,
      @JsonKey(name: 'success_rate') required this.successRate,
      @JsonKey(name: 'recent_examples')
      required final List<SkillExampleModel> recentExamples,
      @JsonKey(name: 'assessment_history')
      required final List<AssessmentSummaryModel> assessmentHistory,
      @JsonKey(name: 'next_milestone') required this.nextMilestone,
      @JsonKey(name: 'estimated_time_to_next') this.estimatedTimeToNext})
      : _levelProgression = levelProgression,
        _recentExamples = recentExamples,
        _assessmentHistory = assessmentHistory,
        super._();

  factory _$SkillDetailModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$SkillDetailModelImplFromJson(json);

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
  final List<LevelChangeModel> _levelProgression;
  @override
  @JsonKey(name: 'level_progression')
  List<LevelChangeModel> get levelProgression {
    if (_levelProgression is EqualUnmodifiableListView)
      return _levelProgression;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_levelProgression);
  }

  @override
  @JsonKey(name: 'success_rate')
  final double successRate;
  final List<SkillExampleModel> _recentExamples;
  @override
  @JsonKey(name: 'recent_examples')
  List<SkillExampleModel> get recentExamples {
    if (_recentExamples is EqualUnmodifiableListView) return _recentExamples;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_recentExamples);
  }

  final List<AssessmentSummaryModel> _assessmentHistory;
  @override
  @JsonKey(name: 'assessment_history')
  List<AssessmentSummaryModel> get assessmentHistory {
    if (_assessmentHistory is EqualUnmodifiableListView)
      return _assessmentHistory;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_assessmentHistory);
  }

  @override
  @JsonKey(name: 'next_milestone')
  final String nextMilestone;
  @override
  @JsonKey(name: 'estimated_time_to_next')
  final int? estimatedTimeToNext;

  @override
  String toString() {
    return 'SkillDetailModel(skillId: $skillId, skillName: $skillName, description: $description, currentLevel: $currentLevel, levelProgression: $levelProgression, successRate: $successRate, recentExamples: $recentExamples, assessmentHistory: $assessmentHistory, nextMilestone: $nextMilestone, estimatedTimeToNext: $estimatedTimeToNext)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SkillDetailModelImpl &&
            (identical(other.skillId, skillId) || other.skillId == skillId) &&
            (identical(other.skillName, skillName) ||
                other.skillName == skillName) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.currentLevel, currentLevel) ||
                other.currentLevel == currentLevel) &&
            const DeepCollectionEquality()
                .equals(other._levelProgression, _levelProgression) &&
            (identical(other.successRate, successRate) ||
                other.successRate == successRate) &&
            const DeepCollectionEquality()
                .equals(other._recentExamples, _recentExamples) &&
            const DeepCollectionEquality()
                .equals(other._assessmentHistory, _assessmentHistory) &&
            (identical(other.nextMilestone, nextMilestone) ||
                other.nextMilestone == nextMilestone) &&
            (identical(other.estimatedTimeToNext, estimatedTimeToNext) ||
                other.estimatedTimeToNext == estimatedTimeToNext));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      skillId,
      skillName,
      description,
      currentLevel,
      const DeepCollectionEquality().hash(_levelProgression),
      successRate,
      const DeepCollectionEquality().hash(_recentExamples),
      const DeepCollectionEquality().hash(_assessmentHistory),
      nextMilestone,
      estimatedTimeToNext);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SkillDetailModelImplCopyWith<_$SkillDetailModelImpl> get copyWith =>
      __$$SkillDetailModelImplCopyWithImpl<_$SkillDetailModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SkillDetailModelImplToJson(
      this,
    );
  }
}

abstract class _SkillDetailModel extends SkillDetailModel {
  const factory _SkillDetailModel(
      {@JsonKey(name: 'skill_id') required final String skillId,
      @JsonKey(name: 'skill_name') required final String skillName,
      required final String description,
      @JsonKey(name: 'current_level') required final int currentLevel,
      @JsonKey(name: 'level_progression')
      required final List<LevelChangeModel> levelProgression,
      @JsonKey(name: 'success_rate') required final double successRate,
      @JsonKey(name: 'recent_examples')
      required final List<SkillExampleModel> recentExamples,
      @JsonKey(name: 'assessment_history')
      required final List<AssessmentSummaryModel> assessmentHistory,
      @JsonKey(name: 'next_milestone') required final String nextMilestone,
      @JsonKey(name: 'estimated_time_to_next')
      final int? estimatedTimeToNext}) = _$SkillDetailModelImpl;
  const _SkillDetailModel._() : super._();

  factory _SkillDetailModel.fromJson(Map<String, dynamic> json) =
      _$SkillDetailModelImpl.fromJson;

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
  @JsonKey(name: 'level_progression')
  List<LevelChangeModel> get levelProgression;
  @override
  @JsonKey(name: 'success_rate')
  double get successRate;
  @override
  @JsonKey(name: 'recent_examples')
  List<SkillExampleModel> get recentExamples;
  @override
  @JsonKey(name: 'assessment_history')
  List<AssessmentSummaryModel> get assessmentHistory;
  @override
  @JsonKey(name: 'next_milestone')
  String get nextMilestone;
  @override
  @JsonKey(name: 'estimated_time_to_next')
  int? get estimatedTimeToNext;
  @override
  @JsonKey(ignore: true)
  _$$SkillDetailModelImplCopyWith<_$SkillDetailModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
