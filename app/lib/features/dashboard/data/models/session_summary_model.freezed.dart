// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'session_summary_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

SessionSummaryModel _$SessionSummaryModelFromJson(Map<String, dynamic> json) {
  return _SessionSummaryModel.fromJson(json);
}

/// @nodoc
mixin _$SessionSummaryModel {
  @JsonKey(name: 'session_id')
  String get sessionId => throw _privateConstructorUsedError;
  @JsonKey(name: 'child_id')
  String get childId => throw _privateConstructorUsedError;
  @JsonKey(name: 'character_id')
  String get characterId => throw _privateConstructorUsedError;
  @JsonKey(name: 'started_at')
  DateTime get startedAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'ended_at')
  DateTime? get endedAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'duration_minutes')
  double get durationMinutes => throw _privateConstructorUsedError;
  @JsonKey(name: 'message_count')
  int get messageCount => throw _privateConstructorUsedError;
  @JsonKey(name: 'conversation_summary')
  String get conversationSummary => throw _privateConstructorUsedError;
  @JsonKey(name: 'key_moments')
  List<KeyMomentModel> get keyMoments => throw _privateConstructorUsedError;
  @JsonKey(name: 'skills_practiced')
  List<SkillProgressModel> get skillsPracticed =>
      throw _privateConstructorUsedError;
  @JsonKey(name: 'academic_snapshot')
  AcademicSnapshotModel? get academicSnapshot =>
      throw _privateConstructorUsedError;
  @JsonKey(name: 'energy_trend')
  List<int> get energyTrend => throw _privateConstructorUsedError;
  @JsonKey(name: 'generated_at')
  DateTime get generatedAt => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $SessionSummaryModelCopyWith<SessionSummaryModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SessionSummaryModelCopyWith<$Res> {
  factory $SessionSummaryModelCopyWith(
          SessionSummaryModel value, $Res Function(SessionSummaryModel) then) =
      _$SessionSummaryModelCopyWithImpl<$Res, SessionSummaryModel>;
  @useResult
  $Res call(
      {@JsonKey(name: 'session_id') String sessionId,
      @JsonKey(name: 'child_id') String childId,
      @JsonKey(name: 'character_id') String characterId,
      @JsonKey(name: 'started_at') DateTime startedAt,
      @JsonKey(name: 'ended_at') DateTime? endedAt,
      @JsonKey(name: 'duration_minutes') double durationMinutes,
      @JsonKey(name: 'message_count') int messageCount,
      @JsonKey(name: 'conversation_summary') String conversationSummary,
      @JsonKey(name: 'key_moments') List<KeyMomentModel> keyMoments,
      @JsonKey(name: 'skills_practiced')
      List<SkillProgressModel> skillsPracticed,
      @JsonKey(name: 'academic_snapshot')
      AcademicSnapshotModel? academicSnapshot,
      @JsonKey(name: 'energy_trend') List<int> energyTrend,
      @JsonKey(name: 'generated_at') DateTime generatedAt});

  $AcademicSnapshotModelCopyWith<$Res>? get academicSnapshot;
}

/// @nodoc
class _$SessionSummaryModelCopyWithImpl<$Res, $Val extends SessionSummaryModel>
    implements $SessionSummaryModelCopyWith<$Res> {
  _$SessionSummaryModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = null,
    Object? childId = null,
    Object? characterId = null,
    Object? startedAt = null,
    Object? endedAt = freezed,
    Object? durationMinutes = null,
    Object? messageCount = null,
    Object? conversationSummary = null,
    Object? keyMoments = null,
    Object? skillsPracticed = null,
    Object? academicSnapshot = freezed,
    Object? energyTrend = null,
    Object? generatedAt = null,
  }) {
    return _then(_value.copyWith(
      sessionId: null == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as String,
      childId: null == childId
          ? _value.childId
          : childId // ignore: cast_nullable_to_non_nullable
              as String,
      characterId: null == characterId
          ? _value.characterId
          : characterId // ignore: cast_nullable_to_non_nullable
              as String,
      startedAt: null == startedAt
          ? _value.startedAt
          : startedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endedAt: freezed == endedAt
          ? _value.endedAt
          : endedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      durationMinutes: null == durationMinutes
          ? _value.durationMinutes
          : durationMinutes // ignore: cast_nullable_to_non_nullable
              as double,
      messageCount: null == messageCount
          ? _value.messageCount
          : messageCount // ignore: cast_nullable_to_non_nullable
              as int,
      conversationSummary: null == conversationSummary
          ? _value.conversationSummary
          : conversationSummary // ignore: cast_nullable_to_non_nullable
              as String,
      keyMoments: null == keyMoments
          ? _value.keyMoments
          : keyMoments // ignore: cast_nullable_to_non_nullable
              as List<KeyMomentModel>,
      skillsPracticed: null == skillsPracticed
          ? _value.skillsPracticed
          : skillsPracticed // ignore: cast_nullable_to_non_nullable
              as List<SkillProgressModel>,
      academicSnapshot: freezed == academicSnapshot
          ? _value.academicSnapshot
          : academicSnapshot // ignore: cast_nullable_to_non_nullable
              as AcademicSnapshotModel?,
      energyTrend: null == energyTrend
          ? _value.energyTrend
          : energyTrend // ignore: cast_nullable_to_non_nullable
              as List<int>,
      generatedAt: null == generatedAt
          ? _value.generatedAt
          : generatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }

  @override
  @pragma('vm:prefer-inline')
  $AcademicSnapshotModelCopyWith<$Res>? get academicSnapshot {
    if (_value.academicSnapshot == null) {
      return null;
    }

    return $AcademicSnapshotModelCopyWith<$Res>(_value.academicSnapshot!,
        (value) {
      return _then(_value.copyWith(academicSnapshot: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$SessionSummaryModelImplCopyWith<$Res>
    implements $SessionSummaryModelCopyWith<$Res> {
  factory _$$SessionSummaryModelImplCopyWith(_$SessionSummaryModelImpl value,
          $Res Function(_$SessionSummaryModelImpl) then) =
      __$$SessionSummaryModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'session_id') String sessionId,
      @JsonKey(name: 'child_id') String childId,
      @JsonKey(name: 'character_id') String characterId,
      @JsonKey(name: 'started_at') DateTime startedAt,
      @JsonKey(name: 'ended_at') DateTime? endedAt,
      @JsonKey(name: 'duration_minutes') double durationMinutes,
      @JsonKey(name: 'message_count') int messageCount,
      @JsonKey(name: 'conversation_summary') String conversationSummary,
      @JsonKey(name: 'key_moments') List<KeyMomentModel> keyMoments,
      @JsonKey(name: 'skills_practiced')
      List<SkillProgressModel> skillsPracticed,
      @JsonKey(name: 'academic_snapshot')
      AcademicSnapshotModel? academicSnapshot,
      @JsonKey(name: 'energy_trend') List<int> energyTrend,
      @JsonKey(name: 'generated_at') DateTime generatedAt});

  @override
  $AcademicSnapshotModelCopyWith<$Res>? get academicSnapshot;
}

/// @nodoc
class __$$SessionSummaryModelImplCopyWithImpl<$Res>
    extends _$SessionSummaryModelCopyWithImpl<$Res, _$SessionSummaryModelImpl>
    implements _$$SessionSummaryModelImplCopyWith<$Res> {
  __$$SessionSummaryModelImplCopyWithImpl(_$SessionSummaryModelImpl _value,
      $Res Function(_$SessionSummaryModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = null,
    Object? childId = null,
    Object? characterId = null,
    Object? startedAt = null,
    Object? endedAt = freezed,
    Object? durationMinutes = null,
    Object? messageCount = null,
    Object? conversationSummary = null,
    Object? keyMoments = null,
    Object? skillsPracticed = null,
    Object? academicSnapshot = freezed,
    Object? energyTrend = null,
    Object? generatedAt = null,
  }) {
    return _then(_$SessionSummaryModelImpl(
      sessionId: null == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as String,
      childId: null == childId
          ? _value.childId
          : childId // ignore: cast_nullable_to_non_nullable
              as String,
      characterId: null == characterId
          ? _value.characterId
          : characterId // ignore: cast_nullable_to_non_nullable
              as String,
      startedAt: null == startedAt
          ? _value.startedAt
          : startedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endedAt: freezed == endedAt
          ? _value.endedAt
          : endedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      durationMinutes: null == durationMinutes
          ? _value.durationMinutes
          : durationMinutes // ignore: cast_nullable_to_non_nullable
              as double,
      messageCount: null == messageCount
          ? _value.messageCount
          : messageCount // ignore: cast_nullable_to_non_nullable
              as int,
      conversationSummary: null == conversationSummary
          ? _value.conversationSummary
          : conversationSummary // ignore: cast_nullable_to_non_nullable
              as String,
      keyMoments: null == keyMoments
          ? _value._keyMoments
          : keyMoments // ignore: cast_nullable_to_non_nullable
              as List<KeyMomentModel>,
      skillsPracticed: null == skillsPracticed
          ? _value._skillsPracticed
          : skillsPracticed // ignore: cast_nullable_to_non_nullable
              as List<SkillProgressModel>,
      academicSnapshot: freezed == academicSnapshot
          ? _value.academicSnapshot
          : academicSnapshot // ignore: cast_nullable_to_non_nullable
              as AcademicSnapshotModel?,
      energyTrend: null == energyTrend
          ? _value._energyTrend
          : energyTrend // ignore: cast_nullable_to_non_nullable
              as List<int>,
      generatedAt: null == generatedAt
          ? _value.generatedAt
          : generatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SessionSummaryModelImpl extends _SessionSummaryModel {
  const _$SessionSummaryModelImpl(
      {@JsonKey(name: 'session_id') required this.sessionId,
      @JsonKey(name: 'child_id') required this.childId,
      @JsonKey(name: 'character_id') required this.characterId,
      @JsonKey(name: 'started_at') required this.startedAt,
      @JsonKey(name: 'ended_at') this.endedAt,
      @JsonKey(name: 'duration_minutes') required this.durationMinutes,
      @JsonKey(name: 'message_count') required this.messageCount,
      @JsonKey(name: 'conversation_summary') required this.conversationSummary,
      @JsonKey(name: 'key_moments')
      final List<KeyMomentModel> keyMoments = const [],
      @JsonKey(name: 'skills_practiced')
      final List<SkillProgressModel> skillsPracticed = const [],
      @JsonKey(name: 'academic_snapshot') this.academicSnapshot,
      @JsonKey(name: 'energy_trend') final List<int> energyTrend = const [],
      @JsonKey(name: 'generated_at') required this.generatedAt})
      : _keyMoments = keyMoments,
        _skillsPracticed = skillsPracticed,
        _energyTrend = energyTrend,
        super._();

  factory _$SessionSummaryModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$SessionSummaryModelImplFromJson(json);

  @override
  @JsonKey(name: 'session_id')
  final String sessionId;
  @override
  @JsonKey(name: 'child_id')
  final String childId;
  @override
  @JsonKey(name: 'character_id')
  final String characterId;
  @override
  @JsonKey(name: 'started_at')
  final DateTime startedAt;
  @override
  @JsonKey(name: 'ended_at')
  final DateTime? endedAt;
  @override
  @JsonKey(name: 'duration_minutes')
  final double durationMinutes;
  @override
  @JsonKey(name: 'message_count')
  final int messageCount;
  @override
  @JsonKey(name: 'conversation_summary')
  final String conversationSummary;
  final List<KeyMomentModel> _keyMoments;
  @override
  @JsonKey(name: 'key_moments')
  List<KeyMomentModel> get keyMoments {
    if (_keyMoments is EqualUnmodifiableListView) return _keyMoments;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_keyMoments);
  }

  final List<SkillProgressModel> _skillsPracticed;
  @override
  @JsonKey(name: 'skills_practiced')
  List<SkillProgressModel> get skillsPracticed {
    if (_skillsPracticed is EqualUnmodifiableListView) return _skillsPracticed;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_skillsPracticed);
  }

  @override
  @JsonKey(name: 'academic_snapshot')
  final AcademicSnapshotModel? academicSnapshot;
  final List<int> _energyTrend;
  @override
  @JsonKey(name: 'energy_trend')
  List<int> get energyTrend {
    if (_energyTrend is EqualUnmodifiableListView) return _energyTrend;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_energyTrend);
  }

  @override
  @JsonKey(name: 'generated_at')
  final DateTime generatedAt;

  @override
  String toString() {
    return 'SessionSummaryModel(sessionId: $sessionId, childId: $childId, characterId: $characterId, startedAt: $startedAt, endedAt: $endedAt, durationMinutes: $durationMinutes, messageCount: $messageCount, conversationSummary: $conversationSummary, keyMoments: $keyMoments, skillsPracticed: $skillsPracticed, academicSnapshot: $academicSnapshot, energyTrend: $energyTrend, generatedAt: $generatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SessionSummaryModelImpl &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            (identical(other.childId, childId) || other.childId == childId) &&
            (identical(other.characterId, characterId) ||
                other.characterId == characterId) &&
            (identical(other.startedAt, startedAt) ||
                other.startedAt == startedAt) &&
            (identical(other.endedAt, endedAt) || other.endedAt == endedAt) &&
            (identical(other.durationMinutes, durationMinutes) ||
                other.durationMinutes == durationMinutes) &&
            (identical(other.messageCount, messageCount) ||
                other.messageCount == messageCount) &&
            (identical(other.conversationSummary, conversationSummary) ||
                other.conversationSummary == conversationSummary) &&
            const DeepCollectionEquality()
                .equals(other._keyMoments, _keyMoments) &&
            const DeepCollectionEquality()
                .equals(other._skillsPracticed, _skillsPracticed) &&
            (identical(other.academicSnapshot, academicSnapshot) ||
                other.academicSnapshot == academicSnapshot) &&
            const DeepCollectionEquality()
                .equals(other._energyTrend, _energyTrend) &&
            (identical(other.generatedAt, generatedAt) ||
                other.generatedAt == generatedAt));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      sessionId,
      childId,
      characterId,
      startedAt,
      endedAt,
      durationMinutes,
      messageCount,
      conversationSummary,
      const DeepCollectionEquality().hash(_keyMoments),
      const DeepCollectionEquality().hash(_skillsPracticed),
      academicSnapshot,
      const DeepCollectionEquality().hash(_energyTrend),
      generatedAt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SessionSummaryModelImplCopyWith<_$SessionSummaryModelImpl> get copyWith =>
      __$$SessionSummaryModelImplCopyWithImpl<_$SessionSummaryModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SessionSummaryModelImplToJson(
      this,
    );
  }
}

abstract class _SessionSummaryModel extends SessionSummaryModel {
  const factory _SessionSummaryModel(
      {@JsonKey(name: 'session_id') required final String sessionId,
      @JsonKey(name: 'child_id') required final String childId,
      @JsonKey(name: 'character_id') required final String characterId,
      @JsonKey(name: 'started_at') required final DateTime startedAt,
      @JsonKey(name: 'ended_at') final DateTime? endedAt,
      @JsonKey(name: 'duration_minutes') required final double durationMinutes,
      @JsonKey(name: 'message_count') required final int messageCount,
      @JsonKey(name: 'conversation_summary')
      required final String conversationSummary,
      @JsonKey(name: 'key_moments') final List<KeyMomentModel> keyMoments,
      @JsonKey(name: 'skills_practiced')
      final List<SkillProgressModel> skillsPracticed,
      @JsonKey(name: 'academic_snapshot')
      final AcademicSnapshotModel? academicSnapshot,
      @JsonKey(name: 'energy_trend') final List<int> energyTrend,
      @JsonKey(name: 'generated_at')
      required final DateTime generatedAt}) = _$SessionSummaryModelImpl;
  const _SessionSummaryModel._() : super._();

  factory _SessionSummaryModel.fromJson(Map<String, dynamic> json) =
      _$SessionSummaryModelImpl.fromJson;

  @override
  @JsonKey(name: 'session_id')
  String get sessionId;
  @override
  @JsonKey(name: 'child_id')
  String get childId;
  @override
  @JsonKey(name: 'character_id')
  String get characterId;
  @override
  @JsonKey(name: 'started_at')
  DateTime get startedAt;
  @override
  @JsonKey(name: 'ended_at')
  DateTime? get endedAt;
  @override
  @JsonKey(name: 'duration_minutes')
  double get durationMinutes;
  @override
  @JsonKey(name: 'message_count')
  int get messageCount;
  @override
  @JsonKey(name: 'conversation_summary')
  String get conversationSummary;
  @override
  @JsonKey(name: 'key_moments')
  List<KeyMomentModel> get keyMoments;
  @override
  @JsonKey(name: 'skills_practiced')
  List<SkillProgressModel> get skillsPracticed;
  @override
  @JsonKey(name: 'academic_snapshot')
  AcademicSnapshotModel? get academicSnapshot;
  @override
  @JsonKey(name: 'energy_trend')
  List<int> get energyTrend;
  @override
  @JsonKey(name: 'generated_at')
  DateTime get generatedAt;
  @override
  @JsonKey(ignore: true)
  _$$SessionSummaryModelImplCopyWith<_$SessionSummaryModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
