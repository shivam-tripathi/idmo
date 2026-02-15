// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cognitive_skills_overview_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

CognitiveSkillsOverviewModel _$CognitiveSkillsOverviewModelFromJson(
    Map<String, dynamic> json) {
  return _CognitiveSkillsOverviewModel.fromJson(json);
}

/// @nodoc
mixin _$CognitiveSkillsOverviewModel {
  @JsonKey(name: 'child_id')
  String get childId => throw _privateConstructorUsedError;
  List<CognitiveSkillSummaryModel> get skills =>
      throw _privateConstructorUsedError;
  @JsonKey(name: 'active_skills')
  List<String> get activeSkills => throw _privateConstructorUsedError;
  @JsonKey(name: 'radar_chart_data')
  List<RadarDataPointModel> get radarChartData =>
      throw _privateConstructorUsedError;
  @JsonKey(name: 'last_updated')
  String get lastUpdated => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $CognitiveSkillsOverviewModelCopyWith<CognitiveSkillsOverviewModel>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CognitiveSkillsOverviewModelCopyWith<$Res> {
  factory $CognitiveSkillsOverviewModelCopyWith(
          CognitiveSkillsOverviewModel value,
          $Res Function(CognitiveSkillsOverviewModel) then) =
      _$CognitiveSkillsOverviewModelCopyWithImpl<$Res,
          CognitiveSkillsOverviewModel>;
  @useResult
  $Res call(
      {@JsonKey(name: 'child_id') String childId,
      List<CognitiveSkillSummaryModel> skills,
      @JsonKey(name: 'active_skills') List<String> activeSkills,
      @JsonKey(name: 'radar_chart_data')
      List<RadarDataPointModel> radarChartData,
      @JsonKey(name: 'last_updated') String lastUpdated});
}

/// @nodoc
class _$CognitiveSkillsOverviewModelCopyWithImpl<$Res,
        $Val extends CognitiveSkillsOverviewModel>
    implements $CognitiveSkillsOverviewModelCopyWith<$Res> {
  _$CognitiveSkillsOverviewModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? childId = null,
    Object? skills = null,
    Object? activeSkills = null,
    Object? radarChartData = null,
    Object? lastUpdated = null,
  }) {
    return _then(_value.copyWith(
      childId: null == childId
          ? _value.childId
          : childId // ignore: cast_nullable_to_non_nullable
              as String,
      skills: null == skills
          ? _value.skills
          : skills // ignore: cast_nullable_to_non_nullable
              as List<CognitiveSkillSummaryModel>,
      activeSkills: null == activeSkills
          ? _value.activeSkills
          : activeSkills // ignore: cast_nullable_to_non_nullable
              as List<String>,
      radarChartData: null == radarChartData
          ? _value.radarChartData
          : radarChartData // ignore: cast_nullable_to_non_nullable
              as List<RadarDataPointModel>,
      lastUpdated: null == lastUpdated
          ? _value.lastUpdated
          : lastUpdated // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$CognitiveSkillsOverviewModelImplCopyWith<$Res>
    implements $CognitiveSkillsOverviewModelCopyWith<$Res> {
  factory _$$CognitiveSkillsOverviewModelImplCopyWith(
          _$CognitiveSkillsOverviewModelImpl value,
          $Res Function(_$CognitiveSkillsOverviewModelImpl) then) =
      __$$CognitiveSkillsOverviewModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'child_id') String childId,
      List<CognitiveSkillSummaryModel> skills,
      @JsonKey(name: 'active_skills') List<String> activeSkills,
      @JsonKey(name: 'radar_chart_data')
      List<RadarDataPointModel> radarChartData,
      @JsonKey(name: 'last_updated') String lastUpdated});
}

/// @nodoc
class __$$CognitiveSkillsOverviewModelImplCopyWithImpl<$Res>
    extends _$CognitiveSkillsOverviewModelCopyWithImpl<$Res,
        _$CognitiveSkillsOverviewModelImpl>
    implements _$$CognitiveSkillsOverviewModelImplCopyWith<$Res> {
  __$$CognitiveSkillsOverviewModelImplCopyWithImpl(
      _$CognitiveSkillsOverviewModelImpl _value,
      $Res Function(_$CognitiveSkillsOverviewModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? childId = null,
    Object? skills = null,
    Object? activeSkills = null,
    Object? radarChartData = null,
    Object? lastUpdated = null,
  }) {
    return _then(_$CognitiveSkillsOverviewModelImpl(
      childId: null == childId
          ? _value.childId
          : childId // ignore: cast_nullable_to_non_nullable
              as String,
      skills: null == skills
          ? _value._skills
          : skills // ignore: cast_nullable_to_non_nullable
              as List<CognitiveSkillSummaryModel>,
      activeSkills: null == activeSkills
          ? _value._activeSkills
          : activeSkills // ignore: cast_nullable_to_non_nullable
              as List<String>,
      radarChartData: null == radarChartData
          ? _value._radarChartData
          : radarChartData // ignore: cast_nullable_to_non_nullable
              as List<RadarDataPointModel>,
      lastUpdated: null == lastUpdated
          ? _value.lastUpdated
          : lastUpdated // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$CognitiveSkillsOverviewModelImpl extends _CognitiveSkillsOverviewModel {
  const _$CognitiveSkillsOverviewModelImpl(
      {@JsonKey(name: 'child_id') required this.childId,
      required final List<CognitiveSkillSummaryModel> skills,
      @JsonKey(name: 'active_skills') required final List<String> activeSkills,
      @JsonKey(name: 'radar_chart_data')
      required final List<RadarDataPointModel> radarChartData,
      @JsonKey(name: 'last_updated') required this.lastUpdated})
      : _skills = skills,
        _activeSkills = activeSkills,
        _radarChartData = radarChartData,
        super._();

  factory _$CognitiveSkillsOverviewModelImpl.fromJson(
          Map<String, dynamic> json) =>
      _$$CognitiveSkillsOverviewModelImplFromJson(json);

  @override
  @JsonKey(name: 'child_id')
  final String childId;
  final List<CognitiveSkillSummaryModel> _skills;
  @override
  List<CognitiveSkillSummaryModel> get skills {
    if (_skills is EqualUnmodifiableListView) return _skills;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_skills);
  }

  final List<String> _activeSkills;
  @override
  @JsonKey(name: 'active_skills')
  List<String> get activeSkills {
    if (_activeSkills is EqualUnmodifiableListView) return _activeSkills;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_activeSkills);
  }

  final List<RadarDataPointModel> _radarChartData;
  @override
  @JsonKey(name: 'radar_chart_data')
  List<RadarDataPointModel> get radarChartData {
    if (_radarChartData is EqualUnmodifiableListView) return _radarChartData;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_radarChartData);
  }

  @override
  @JsonKey(name: 'last_updated')
  final String lastUpdated;

  @override
  String toString() {
    return 'CognitiveSkillsOverviewModel(childId: $childId, skills: $skills, activeSkills: $activeSkills, radarChartData: $radarChartData, lastUpdated: $lastUpdated)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CognitiveSkillsOverviewModelImpl &&
            (identical(other.childId, childId) || other.childId == childId) &&
            const DeepCollectionEquality().equals(other._skills, _skills) &&
            const DeepCollectionEquality()
                .equals(other._activeSkills, _activeSkills) &&
            const DeepCollectionEquality()
                .equals(other._radarChartData, _radarChartData) &&
            (identical(other.lastUpdated, lastUpdated) ||
                other.lastUpdated == lastUpdated));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      childId,
      const DeepCollectionEquality().hash(_skills),
      const DeepCollectionEquality().hash(_activeSkills),
      const DeepCollectionEquality().hash(_radarChartData),
      lastUpdated);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$CognitiveSkillsOverviewModelImplCopyWith<
          _$CognitiveSkillsOverviewModelImpl>
      get copyWith => __$$CognitiveSkillsOverviewModelImplCopyWithImpl<
          _$CognitiveSkillsOverviewModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CognitiveSkillsOverviewModelImplToJson(
      this,
    );
  }
}

abstract class _CognitiveSkillsOverviewModel
    extends CognitiveSkillsOverviewModel {
  const factory _CognitiveSkillsOverviewModel(
      {@JsonKey(name: 'child_id') required final String childId,
      required final List<CognitiveSkillSummaryModel> skills,
      @JsonKey(name: 'active_skills') required final List<String> activeSkills,
      @JsonKey(name: 'radar_chart_data')
      required final List<RadarDataPointModel> radarChartData,
      @JsonKey(name: 'last_updated')
      required final String lastUpdated}) = _$CognitiveSkillsOverviewModelImpl;
  const _CognitiveSkillsOverviewModel._() : super._();

  factory _CognitiveSkillsOverviewModel.fromJson(Map<String, dynamic> json) =
      _$CognitiveSkillsOverviewModelImpl.fromJson;

  @override
  @JsonKey(name: 'child_id')
  String get childId;
  @override
  List<CognitiveSkillSummaryModel> get skills;
  @override
  @JsonKey(name: 'active_skills')
  List<String> get activeSkills;
  @override
  @JsonKey(name: 'radar_chart_data')
  List<RadarDataPointModel> get radarChartData;
  @override
  @JsonKey(name: 'last_updated')
  String get lastUpdated;
  @override
  @JsonKey(ignore: true)
  _$$CognitiveSkillsOverviewModelImplCopyWith<
          _$CognitiveSkillsOverviewModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}
