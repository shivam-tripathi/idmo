// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'academic_snapshot_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

AcademicSnapshotModel _$AcademicSnapshotModelFromJson(
    Map<String, dynamic> json) {
  return _AcademicSnapshotModel.fromJson(json);
}

/// @nodoc
mixin _$AcademicSnapshotModel {
  @JsonKey(name: 'track_id')
  String get trackId => throw _privateConstructorUsedError;
  @JsonKey(name: 'track_title')
  String get trackTitle => throw _privateConstructorUsedError;
  @JsonKey(name: 'objective_id')
  String get objectiveId => throw _privateConstructorUsedError;
  @JsonKey(name: 'objective_title')
  String get objectiveTitle => throw _privateConstructorUsedError;
  @JsonKey(name: 'progress_before')
  int get progressBefore => throw _privateConstructorUsedError;
  @JsonKey(name: 'progress_after')
  int get progressAfter => throw _privateConstructorUsedError;
  @JsonKey(name: 'mastered_in_session')
  bool get masteredInSession => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $AcademicSnapshotModelCopyWith<AcademicSnapshotModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AcademicSnapshotModelCopyWith<$Res> {
  factory $AcademicSnapshotModelCopyWith(AcademicSnapshotModel value,
          $Res Function(AcademicSnapshotModel) then) =
      _$AcademicSnapshotModelCopyWithImpl<$Res, AcademicSnapshotModel>;
  @useResult
  $Res call(
      {@JsonKey(name: 'track_id') String trackId,
      @JsonKey(name: 'track_title') String trackTitle,
      @JsonKey(name: 'objective_id') String objectiveId,
      @JsonKey(name: 'objective_title') String objectiveTitle,
      @JsonKey(name: 'progress_before') int progressBefore,
      @JsonKey(name: 'progress_after') int progressAfter,
      @JsonKey(name: 'mastered_in_session') bool masteredInSession});
}

/// @nodoc
class _$AcademicSnapshotModelCopyWithImpl<$Res,
        $Val extends AcademicSnapshotModel>
    implements $AcademicSnapshotModelCopyWith<$Res> {
  _$AcademicSnapshotModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? trackId = null,
    Object? trackTitle = null,
    Object? objectiveId = null,
    Object? objectiveTitle = null,
    Object? progressBefore = null,
    Object? progressAfter = null,
    Object? masteredInSession = null,
  }) {
    return _then(_value.copyWith(
      trackId: null == trackId
          ? _value.trackId
          : trackId // ignore: cast_nullable_to_non_nullable
              as String,
      trackTitle: null == trackTitle
          ? _value.trackTitle
          : trackTitle // ignore: cast_nullable_to_non_nullable
              as String,
      objectiveId: null == objectiveId
          ? _value.objectiveId
          : objectiveId // ignore: cast_nullable_to_non_nullable
              as String,
      objectiveTitle: null == objectiveTitle
          ? _value.objectiveTitle
          : objectiveTitle // ignore: cast_nullable_to_non_nullable
              as String,
      progressBefore: null == progressBefore
          ? _value.progressBefore
          : progressBefore // ignore: cast_nullable_to_non_nullable
              as int,
      progressAfter: null == progressAfter
          ? _value.progressAfter
          : progressAfter // ignore: cast_nullable_to_non_nullable
              as int,
      masteredInSession: null == masteredInSession
          ? _value.masteredInSession
          : masteredInSession // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$AcademicSnapshotModelImplCopyWith<$Res>
    implements $AcademicSnapshotModelCopyWith<$Res> {
  factory _$$AcademicSnapshotModelImplCopyWith(
          _$AcademicSnapshotModelImpl value,
          $Res Function(_$AcademicSnapshotModelImpl) then) =
      __$$AcademicSnapshotModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'track_id') String trackId,
      @JsonKey(name: 'track_title') String trackTitle,
      @JsonKey(name: 'objective_id') String objectiveId,
      @JsonKey(name: 'objective_title') String objectiveTitle,
      @JsonKey(name: 'progress_before') int progressBefore,
      @JsonKey(name: 'progress_after') int progressAfter,
      @JsonKey(name: 'mastered_in_session') bool masteredInSession});
}

/// @nodoc
class __$$AcademicSnapshotModelImplCopyWithImpl<$Res>
    extends _$AcademicSnapshotModelCopyWithImpl<$Res,
        _$AcademicSnapshotModelImpl>
    implements _$$AcademicSnapshotModelImplCopyWith<$Res> {
  __$$AcademicSnapshotModelImplCopyWithImpl(_$AcademicSnapshotModelImpl _value,
      $Res Function(_$AcademicSnapshotModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? trackId = null,
    Object? trackTitle = null,
    Object? objectiveId = null,
    Object? objectiveTitle = null,
    Object? progressBefore = null,
    Object? progressAfter = null,
    Object? masteredInSession = null,
  }) {
    return _then(_$AcademicSnapshotModelImpl(
      trackId: null == trackId
          ? _value.trackId
          : trackId // ignore: cast_nullable_to_non_nullable
              as String,
      trackTitle: null == trackTitle
          ? _value.trackTitle
          : trackTitle // ignore: cast_nullable_to_non_nullable
              as String,
      objectiveId: null == objectiveId
          ? _value.objectiveId
          : objectiveId // ignore: cast_nullable_to_non_nullable
              as String,
      objectiveTitle: null == objectiveTitle
          ? _value.objectiveTitle
          : objectiveTitle // ignore: cast_nullable_to_non_nullable
              as String,
      progressBefore: null == progressBefore
          ? _value.progressBefore
          : progressBefore // ignore: cast_nullable_to_non_nullable
              as int,
      progressAfter: null == progressAfter
          ? _value.progressAfter
          : progressAfter // ignore: cast_nullable_to_non_nullable
              as int,
      masteredInSession: null == masteredInSession
          ? _value.masteredInSession
          : masteredInSession // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$AcademicSnapshotModelImpl extends _AcademicSnapshotModel {
  const _$AcademicSnapshotModelImpl(
      {@JsonKey(name: 'track_id') required this.trackId,
      @JsonKey(name: 'track_title') required this.trackTitle,
      @JsonKey(name: 'objective_id') required this.objectiveId,
      @JsonKey(name: 'objective_title') required this.objectiveTitle,
      @JsonKey(name: 'progress_before') required this.progressBefore,
      @JsonKey(name: 'progress_after') required this.progressAfter,
      @JsonKey(name: 'mastered_in_session') this.masteredInSession = false})
      : super._();

  factory _$AcademicSnapshotModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$AcademicSnapshotModelImplFromJson(json);

  @override
  @JsonKey(name: 'track_id')
  final String trackId;
  @override
  @JsonKey(name: 'track_title')
  final String trackTitle;
  @override
  @JsonKey(name: 'objective_id')
  final String objectiveId;
  @override
  @JsonKey(name: 'objective_title')
  final String objectiveTitle;
  @override
  @JsonKey(name: 'progress_before')
  final int progressBefore;
  @override
  @JsonKey(name: 'progress_after')
  final int progressAfter;
  @override
  @JsonKey(name: 'mastered_in_session')
  final bool masteredInSession;

  @override
  String toString() {
    return 'AcademicSnapshotModel(trackId: $trackId, trackTitle: $trackTitle, objectiveId: $objectiveId, objectiveTitle: $objectiveTitle, progressBefore: $progressBefore, progressAfter: $progressAfter, masteredInSession: $masteredInSession)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AcademicSnapshotModelImpl &&
            (identical(other.trackId, trackId) || other.trackId == trackId) &&
            (identical(other.trackTitle, trackTitle) ||
                other.trackTitle == trackTitle) &&
            (identical(other.objectiveId, objectiveId) ||
                other.objectiveId == objectiveId) &&
            (identical(other.objectiveTitle, objectiveTitle) ||
                other.objectiveTitle == objectiveTitle) &&
            (identical(other.progressBefore, progressBefore) ||
                other.progressBefore == progressBefore) &&
            (identical(other.progressAfter, progressAfter) ||
                other.progressAfter == progressAfter) &&
            (identical(other.masteredInSession, masteredInSession) ||
                other.masteredInSession == masteredInSession));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, trackId, trackTitle, objectiveId,
      objectiveTitle, progressBefore, progressAfter, masteredInSession);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$AcademicSnapshotModelImplCopyWith<_$AcademicSnapshotModelImpl>
      get copyWith => __$$AcademicSnapshotModelImplCopyWithImpl<
          _$AcademicSnapshotModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$AcademicSnapshotModelImplToJson(
      this,
    );
  }
}

abstract class _AcademicSnapshotModel extends AcademicSnapshotModel {
  const factory _AcademicSnapshotModel(
      {@JsonKey(name: 'track_id') required final String trackId,
      @JsonKey(name: 'track_title') required final String trackTitle,
      @JsonKey(name: 'objective_id') required final String objectiveId,
      @JsonKey(name: 'objective_title') required final String objectiveTitle,
      @JsonKey(name: 'progress_before') required final int progressBefore,
      @JsonKey(name: 'progress_after') required final int progressAfter,
      @JsonKey(name: 'mastered_in_session')
      final bool masteredInSession}) = _$AcademicSnapshotModelImpl;
  const _AcademicSnapshotModel._() : super._();

  factory _AcademicSnapshotModel.fromJson(Map<String, dynamic> json) =
      _$AcademicSnapshotModelImpl.fromJson;

  @override
  @JsonKey(name: 'track_id')
  String get trackId;
  @override
  @JsonKey(name: 'track_title')
  String get trackTitle;
  @override
  @JsonKey(name: 'objective_id')
  String get objectiveId;
  @override
  @JsonKey(name: 'objective_title')
  String get objectiveTitle;
  @override
  @JsonKey(name: 'progress_before')
  int get progressBefore;
  @override
  @JsonKey(name: 'progress_after')
  int get progressAfter;
  @override
  @JsonKey(name: 'mastered_in_session')
  bool get masteredInSession;
  @override
  @JsonKey(ignore: true)
  _$$AcademicSnapshotModelImplCopyWith<_$AcademicSnapshotModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}
