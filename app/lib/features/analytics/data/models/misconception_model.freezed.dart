// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'misconception_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

MisconceptionModel _$MisconceptionModelFromJson(Map<String, dynamic> json) {
  return _MisconceptionModel.fromJson(json);
}

/// @nodoc
mixin _$MisconceptionModel {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'child_id')
  String get childId => throw _privateConstructorUsedError;
  @JsonKey(name: 'track_id')
  String get trackId => throw _privateConstructorUsedError;
  @JsonKey(name: 'objective_id')
  String get objectiveId => throw _privateConstructorUsedError;
  @JsonKey(name: 'detected_at')
  String get detectedAt => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  ConversationSnippetModel get evidence => throw _privateConstructorUsedError;
  @JsonKey(name: 'agent_correction')
  AgentCorrectionModel get agentCorrection =>
      throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  @JsonKey(name: 'parent_notes')
  String? get parentNotes => throw _privateConstructorUsedError;
  @JsonKey(name: 'reviewed_at')
  String? get reviewedAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'resolution_date')
  String? get resolutionDate => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $MisconceptionModelCopyWith<MisconceptionModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MisconceptionModelCopyWith<$Res> {
  factory $MisconceptionModelCopyWith(
          MisconceptionModel value, $Res Function(MisconceptionModel) then) =
      _$MisconceptionModelCopyWithImpl<$Res, MisconceptionModel>;
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'child_id') String childId,
      @JsonKey(name: 'track_id') String trackId,
      @JsonKey(name: 'objective_id') String objectiveId,
      @JsonKey(name: 'detected_at') String detectedAt,
      String description,
      ConversationSnippetModel evidence,
      @JsonKey(name: 'agent_correction') AgentCorrectionModel agentCorrection,
      String status,
      @JsonKey(name: 'parent_notes') String? parentNotes,
      @JsonKey(name: 'reviewed_at') String? reviewedAt,
      @JsonKey(name: 'resolution_date') String? resolutionDate});

  $ConversationSnippetModelCopyWith<$Res> get evidence;
  $AgentCorrectionModelCopyWith<$Res> get agentCorrection;
}

/// @nodoc
class _$MisconceptionModelCopyWithImpl<$Res, $Val extends MisconceptionModel>
    implements $MisconceptionModelCopyWith<$Res> {
  _$MisconceptionModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? childId = null,
    Object? trackId = null,
    Object? objectiveId = null,
    Object? detectedAt = null,
    Object? description = null,
    Object? evidence = null,
    Object? agentCorrection = null,
    Object? status = null,
    Object? parentNotes = freezed,
    Object? reviewedAt = freezed,
    Object? resolutionDate = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      childId: null == childId
          ? _value.childId
          : childId // ignore: cast_nullable_to_non_nullable
              as String,
      trackId: null == trackId
          ? _value.trackId
          : trackId // ignore: cast_nullable_to_non_nullable
              as String,
      objectiveId: null == objectiveId
          ? _value.objectiveId
          : objectiveId // ignore: cast_nullable_to_non_nullable
              as String,
      detectedAt: null == detectedAt
          ? _value.detectedAt
          : detectedAt // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      evidence: null == evidence
          ? _value.evidence
          : evidence // ignore: cast_nullable_to_non_nullable
              as ConversationSnippetModel,
      agentCorrection: null == agentCorrection
          ? _value.agentCorrection
          : agentCorrection // ignore: cast_nullable_to_non_nullable
              as AgentCorrectionModel,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      parentNotes: freezed == parentNotes
          ? _value.parentNotes
          : parentNotes // ignore: cast_nullable_to_non_nullable
              as String?,
      reviewedAt: freezed == reviewedAt
          ? _value.reviewedAt
          : reviewedAt // ignore: cast_nullable_to_non_nullable
              as String?,
      resolutionDate: freezed == resolutionDate
          ? _value.resolutionDate
          : resolutionDate // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }

  @override
  @pragma('vm:prefer-inline')
  $ConversationSnippetModelCopyWith<$Res> get evidence {
    return $ConversationSnippetModelCopyWith<$Res>(_value.evidence, (value) {
      return _then(_value.copyWith(evidence: value) as $Val);
    });
  }

  @override
  @pragma('vm:prefer-inline')
  $AgentCorrectionModelCopyWith<$Res> get agentCorrection {
    return $AgentCorrectionModelCopyWith<$Res>(_value.agentCorrection, (value) {
      return _then(_value.copyWith(agentCorrection: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$MisconceptionModelImplCopyWith<$Res>
    implements $MisconceptionModelCopyWith<$Res> {
  factory _$$MisconceptionModelImplCopyWith(_$MisconceptionModelImpl value,
          $Res Function(_$MisconceptionModelImpl) then) =
      __$$MisconceptionModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'child_id') String childId,
      @JsonKey(name: 'track_id') String trackId,
      @JsonKey(name: 'objective_id') String objectiveId,
      @JsonKey(name: 'detected_at') String detectedAt,
      String description,
      ConversationSnippetModel evidence,
      @JsonKey(name: 'agent_correction') AgentCorrectionModel agentCorrection,
      String status,
      @JsonKey(name: 'parent_notes') String? parentNotes,
      @JsonKey(name: 'reviewed_at') String? reviewedAt,
      @JsonKey(name: 'resolution_date') String? resolutionDate});

  @override
  $ConversationSnippetModelCopyWith<$Res> get evidence;
  @override
  $AgentCorrectionModelCopyWith<$Res> get agentCorrection;
}

/// @nodoc
class __$$MisconceptionModelImplCopyWithImpl<$Res>
    extends _$MisconceptionModelCopyWithImpl<$Res, _$MisconceptionModelImpl>
    implements _$$MisconceptionModelImplCopyWith<$Res> {
  __$$MisconceptionModelImplCopyWithImpl(_$MisconceptionModelImpl _value,
      $Res Function(_$MisconceptionModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? childId = null,
    Object? trackId = null,
    Object? objectiveId = null,
    Object? detectedAt = null,
    Object? description = null,
    Object? evidence = null,
    Object? agentCorrection = null,
    Object? status = null,
    Object? parentNotes = freezed,
    Object? reviewedAt = freezed,
    Object? resolutionDate = freezed,
  }) {
    return _then(_$MisconceptionModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      childId: null == childId
          ? _value.childId
          : childId // ignore: cast_nullable_to_non_nullable
              as String,
      trackId: null == trackId
          ? _value.trackId
          : trackId // ignore: cast_nullable_to_non_nullable
              as String,
      objectiveId: null == objectiveId
          ? _value.objectiveId
          : objectiveId // ignore: cast_nullable_to_non_nullable
              as String,
      detectedAt: null == detectedAt
          ? _value.detectedAt
          : detectedAt // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      evidence: null == evidence
          ? _value.evidence
          : evidence // ignore: cast_nullable_to_non_nullable
              as ConversationSnippetModel,
      agentCorrection: null == agentCorrection
          ? _value.agentCorrection
          : agentCorrection // ignore: cast_nullable_to_non_nullable
              as AgentCorrectionModel,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      parentNotes: freezed == parentNotes
          ? _value.parentNotes
          : parentNotes // ignore: cast_nullable_to_non_nullable
              as String?,
      reviewedAt: freezed == reviewedAt
          ? _value.reviewedAt
          : reviewedAt // ignore: cast_nullable_to_non_nullable
              as String?,
      resolutionDate: freezed == resolutionDate
          ? _value.resolutionDate
          : resolutionDate // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$MisconceptionModelImpl extends _MisconceptionModel {
  const _$MisconceptionModelImpl(
      {required this.id,
      @JsonKey(name: 'child_id') required this.childId,
      @JsonKey(name: 'track_id') required this.trackId,
      @JsonKey(name: 'objective_id') required this.objectiveId,
      @JsonKey(name: 'detected_at') required this.detectedAt,
      required this.description,
      required this.evidence,
      @JsonKey(name: 'agent_correction') required this.agentCorrection,
      required this.status,
      @JsonKey(name: 'parent_notes') this.parentNotes,
      @JsonKey(name: 'reviewed_at') this.reviewedAt,
      @JsonKey(name: 'resolution_date') this.resolutionDate})
      : super._();

  factory _$MisconceptionModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$MisconceptionModelImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'child_id')
  final String childId;
  @override
  @JsonKey(name: 'track_id')
  final String trackId;
  @override
  @JsonKey(name: 'objective_id')
  final String objectiveId;
  @override
  @JsonKey(name: 'detected_at')
  final String detectedAt;
  @override
  final String description;
  @override
  final ConversationSnippetModel evidence;
  @override
  @JsonKey(name: 'agent_correction')
  final AgentCorrectionModel agentCorrection;
  @override
  final String status;
  @override
  @JsonKey(name: 'parent_notes')
  final String? parentNotes;
  @override
  @JsonKey(name: 'reviewed_at')
  final String? reviewedAt;
  @override
  @JsonKey(name: 'resolution_date')
  final String? resolutionDate;

  @override
  String toString() {
    return 'MisconceptionModel(id: $id, childId: $childId, trackId: $trackId, objectiveId: $objectiveId, detectedAt: $detectedAt, description: $description, evidence: $evidence, agentCorrection: $agentCorrection, status: $status, parentNotes: $parentNotes, reviewedAt: $reviewedAt, resolutionDate: $resolutionDate)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MisconceptionModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.childId, childId) || other.childId == childId) &&
            (identical(other.trackId, trackId) || other.trackId == trackId) &&
            (identical(other.objectiveId, objectiveId) ||
                other.objectiveId == objectiveId) &&
            (identical(other.detectedAt, detectedAt) ||
                other.detectedAt == detectedAt) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.evidence, evidence) ||
                other.evidence == evidence) &&
            (identical(other.agentCorrection, agentCorrection) ||
                other.agentCorrection == agentCorrection) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.parentNotes, parentNotes) ||
                other.parentNotes == parentNotes) &&
            (identical(other.reviewedAt, reviewedAt) ||
                other.reviewedAt == reviewedAt) &&
            (identical(other.resolutionDate, resolutionDate) ||
                other.resolutionDate == resolutionDate));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      childId,
      trackId,
      objectiveId,
      detectedAt,
      description,
      evidence,
      agentCorrection,
      status,
      parentNotes,
      reviewedAt,
      resolutionDate);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$MisconceptionModelImplCopyWith<_$MisconceptionModelImpl> get copyWith =>
      __$$MisconceptionModelImplCopyWithImpl<_$MisconceptionModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$MisconceptionModelImplToJson(
      this,
    );
  }
}

abstract class _MisconceptionModel extends MisconceptionModel {
  const factory _MisconceptionModel(
          {required final String id,
          @JsonKey(name: 'child_id') required final String childId,
          @JsonKey(name: 'track_id') required final String trackId,
          @JsonKey(name: 'objective_id') required final String objectiveId,
          @JsonKey(name: 'detected_at') required final String detectedAt,
          required final String description,
          required final ConversationSnippetModel evidence,
          @JsonKey(name: 'agent_correction')
          required final AgentCorrectionModel agentCorrection,
          required final String status,
          @JsonKey(name: 'parent_notes') final String? parentNotes,
          @JsonKey(name: 'reviewed_at') final String? reviewedAt,
          @JsonKey(name: 'resolution_date') final String? resolutionDate}) =
      _$MisconceptionModelImpl;
  const _MisconceptionModel._() : super._();

  factory _MisconceptionModel.fromJson(Map<String, dynamic> json) =
      _$MisconceptionModelImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'child_id')
  String get childId;
  @override
  @JsonKey(name: 'track_id')
  String get trackId;
  @override
  @JsonKey(name: 'objective_id')
  String get objectiveId;
  @override
  @JsonKey(name: 'detected_at')
  String get detectedAt;
  @override
  String get description;
  @override
  ConversationSnippetModel get evidence;
  @override
  @JsonKey(name: 'agent_correction')
  AgentCorrectionModel get agentCorrection;
  @override
  String get status;
  @override
  @JsonKey(name: 'parent_notes')
  String? get parentNotes;
  @override
  @JsonKey(name: 'reviewed_at')
  String? get reviewedAt;
  @override
  @JsonKey(name: 'resolution_date')
  String? get resolutionDate;
  @override
  @JsonKey(ignore: true)
  _$$MisconceptionModelImplCopyWith<_$MisconceptionModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
