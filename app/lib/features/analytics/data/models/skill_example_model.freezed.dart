// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'skill_example_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

SkillExampleModel _$SkillExampleModelFromJson(Map<String, dynamic> json) {
  return _SkillExampleModel.fromJson(json);
}

/// @nodoc
mixin _$SkillExampleModel {
  @JsonKey(name: 'session_id')
  String get sessionId => throw _privateConstructorUsedError;
  String get timestamp => throw _privateConstructorUsedError;
  String get context => throw _privateConstructorUsedError;
  @JsonKey(name: 'child_response')
  String get childResponse => throw _privateConstructorUsedError;
  @JsonKey(name: 'assessment_category')
  String get assessmentCategory => throw _privateConstructorUsedError;
  double get score => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $SkillExampleModelCopyWith<SkillExampleModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SkillExampleModelCopyWith<$Res> {
  factory $SkillExampleModelCopyWith(
          SkillExampleModel value, $Res Function(SkillExampleModel) then) =
      _$SkillExampleModelCopyWithImpl<$Res, SkillExampleModel>;
  @useResult
  $Res call(
      {@JsonKey(name: 'session_id') String sessionId,
      String timestamp,
      String context,
      @JsonKey(name: 'child_response') String childResponse,
      @JsonKey(name: 'assessment_category') String assessmentCategory,
      double score});
}

/// @nodoc
class _$SkillExampleModelCopyWithImpl<$Res, $Val extends SkillExampleModel>
    implements $SkillExampleModelCopyWith<$Res> {
  _$SkillExampleModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = null,
    Object? timestamp = null,
    Object? context = null,
    Object? childResponse = null,
    Object? assessmentCategory = null,
    Object? score = null,
  }) {
    return _then(_value.copyWith(
      sessionId: null == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as String,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as String,
      context: null == context
          ? _value.context
          : context // ignore: cast_nullable_to_non_nullable
              as String,
      childResponse: null == childResponse
          ? _value.childResponse
          : childResponse // ignore: cast_nullable_to_non_nullable
              as String,
      assessmentCategory: null == assessmentCategory
          ? _value.assessmentCategory
          : assessmentCategory // ignore: cast_nullable_to_non_nullable
              as String,
      score: null == score
          ? _value.score
          : score // ignore: cast_nullable_to_non_nullable
              as double,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SkillExampleModelImplCopyWith<$Res>
    implements $SkillExampleModelCopyWith<$Res> {
  factory _$$SkillExampleModelImplCopyWith(_$SkillExampleModelImpl value,
          $Res Function(_$SkillExampleModelImpl) then) =
      __$$SkillExampleModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'session_id') String sessionId,
      String timestamp,
      String context,
      @JsonKey(name: 'child_response') String childResponse,
      @JsonKey(name: 'assessment_category') String assessmentCategory,
      double score});
}

/// @nodoc
class __$$SkillExampleModelImplCopyWithImpl<$Res>
    extends _$SkillExampleModelCopyWithImpl<$Res, _$SkillExampleModelImpl>
    implements _$$SkillExampleModelImplCopyWith<$Res> {
  __$$SkillExampleModelImplCopyWithImpl(_$SkillExampleModelImpl _value,
      $Res Function(_$SkillExampleModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = null,
    Object? timestamp = null,
    Object? context = null,
    Object? childResponse = null,
    Object? assessmentCategory = null,
    Object? score = null,
  }) {
    return _then(_$SkillExampleModelImpl(
      sessionId: null == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as String,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as String,
      context: null == context
          ? _value.context
          : context // ignore: cast_nullable_to_non_nullable
              as String,
      childResponse: null == childResponse
          ? _value.childResponse
          : childResponse // ignore: cast_nullable_to_non_nullable
              as String,
      assessmentCategory: null == assessmentCategory
          ? _value.assessmentCategory
          : assessmentCategory // ignore: cast_nullable_to_non_nullable
              as String,
      score: null == score
          ? _value.score
          : score // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SkillExampleModelImpl extends _SkillExampleModel {
  const _$SkillExampleModelImpl(
      {@JsonKey(name: 'session_id') required this.sessionId,
      required this.timestamp,
      required this.context,
      @JsonKey(name: 'child_response') required this.childResponse,
      @JsonKey(name: 'assessment_category') required this.assessmentCategory,
      required this.score})
      : super._();

  factory _$SkillExampleModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$SkillExampleModelImplFromJson(json);

  @override
  @JsonKey(name: 'session_id')
  final String sessionId;
  @override
  final String timestamp;
  @override
  final String context;
  @override
  @JsonKey(name: 'child_response')
  final String childResponse;
  @override
  @JsonKey(name: 'assessment_category')
  final String assessmentCategory;
  @override
  final double score;

  @override
  String toString() {
    return 'SkillExampleModel(sessionId: $sessionId, timestamp: $timestamp, context: $context, childResponse: $childResponse, assessmentCategory: $assessmentCategory, score: $score)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SkillExampleModelImpl &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp) &&
            (identical(other.context, context) || other.context == context) &&
            (identical(other.childResponse, childResponse) ||
                other.childResponse == childResponse) &&
            (identical(other.assessmentCategory, assessmentCategory) ||
                other.assessmentCategory == assessmentCategory) &&
            (identical(other.score, score) || other.score == score));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, sessionId, timestamp, context,
      childResponse, assessmentCategory, score);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SkillExampleModelImplCopyWith<_$SkillExampleModelImpl> get copyWith =>
      __$$SkillExampleModelImplCopyWithImpl<_$SkillExampleModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SkillExampleModelImplToJson(
      this,
    );
  }
}

abstract class _SkillExampleModel extends SkillExampleModel {
  const factory _SkillExampleModel(
      {@JsonKey(name: 'session_id') required final String sessionId,
      required final String timestamp,
      required final String context,
      @JsonKey(name: 'child_response') required final String childResponse,
      @JsonKey(name: 'assessment_category')
      required final String assessmentCategory,
      required final double score}) = _$SkillExampleModelImpl;
  const _SkillExampleModel._() : super._();

  factory _SkillExampleModel.fromJson(Map<String, dynamic> json) =
      _$SkillExampleModelImpl.fromJson;

  @override
  @JsonKey(name: 'session_id')
  String get sessionId;
  @override
  String get timestamp;
  @override
  String get context;
  @override
  @JsonKey(name: 'child_response')
  String get childResponse;
  @override
  @JsonKey(name: 'assessment_category')
  String get assessmentCategory;
  @override
  double get score;
  @override
  @JsonKey(ignore: true)
  _$$SkillExampleModelImplCopyWith<_$SkillExampleModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
