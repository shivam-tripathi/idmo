// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'assessment_summary_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

AssessmentSummaryModel _$AssessmentSummaryModelFromJson(
    Map<String, dynamic> json) {
  return _AssessmentSummaryModel.fromJson(json);
}

/// @nodoc
mixin _$AssessmentSummaryModel {
  String get timestamp => throw _privateConstructorUsedError;
  String get category => throw _privateConstructorUsedError;
  double get score => throw _privateConstructorUsedError;
  double get confidence => throw _privateConstructorUsedError;
  String get evidence => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $AssessmentSummaryModelCopyWith<AssessmentSummaryModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AssessmentSummaryModelCopyWith<$Res> {
  factory $AssessmentSummaryModelCopyWith(AssessmentSummaryModel value,
          $Res Function(AssessmentSummaryModel) then) =
      _$AssessmentSummaryModelCopyWithImpl<$Res, AssessmentSummaryModel>;
  @useResult
  $Res call(
      {String timestamp,
      String category,
      double score,
      double confidence,
      String evidence});
}

/// @nodoc
class _$AssessmentSummaryModelCopyWithImpl<$Res,
        $Val extends AssessmentSummaryModel>
    implements $AssessmentSummaryModelCopyWith<$Res> {
  _$AssessmentSummaryModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? timestamp = null,
    Object? category = null,
    Object? score = null,
    Object? confidence = null,
    Object? evidence = null,
  }) {
    return _then(_value.copyWith(
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as String,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as String,
      score: null == score
          ? _value.score
          : score // ignore: cast_nullable_to_non_nullable
              as double,
      confidence: null == confidence
          ? _value.confidence
          : confidence // ignore: cast_nullable_to_non_nullable
              as double,
      evidence: null == evidence
          ? _value.evidence
          : evidence // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$AssessmentSummaryModelImplCopyWith<$Res>
    implements $AssessmentSummaryModelCopyWith<$Res> {
  factory _$$AssessmentSummaryModelImplCopyWith(
          _$AssessmentSummaryModelImpl value,
          $Res Function(_$AssessmentSummaryModelImpl) then) =
      __$$AssessmentSummaryModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String timestamp,
      String category,
      double score,
      double confidence,
      String evidence});
}

/// @nodoc
class __$$AssessmentSummaryModelImplCopyWithImpl<$Res>
    extends _$AssessmentSummaryModelCopyWithImpl<$Res,
        _$AssessmentSummaryModelImpl>
    implements _$$AssessmentSummaryModelImplCopyWith<$Res> {
  __$$AssessmentSummaryModelImplCopyWithImpl(
      _$AssessmentSummaryModelImpl _value,
      $Res Function(_$AssessmentSummaryModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? timestamp = null,
    Object? category = null,
    Object? score = null,
    Object? confidence = null,
    Object? evidence = null,
  }) {
    return _then(_$AssessmentSummaryModelImpl(
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as String,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as String,
      score: null == score
          ? _value.score
          : score // ignore: cast_nullable_to_non_nullable
              as double,
      confidence: null == confidence
          ? _value.confidence
          : confidence // ignore: cast_nullable_to_non_nullable
              as double,
      evidence: null == evidence
          ? _value.evidence
          : evidence // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$AssessmentSummaryModelImpl extends _AssessmentSummaryModel {
  const _$AssessmentSummaryModelImpl(
      {required this.timestamp,
      required this.category,
      required this.score,
      required this.confidence,
      required this.evidence})
      : super._();

  factory _$AssessmentSummaryModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$AssessmentSummaryModelImplFromJson(json);

  @override
  final String timestamp;
  @override
  final String category;
  @override
  final double score;
  @override
  final double confidence;
  @override
  final String evidence;

  @override
  String toString() {
    return 'AssessmentSummaryModel(timestamp: $timestamp, category: $category, score: $score, confidence: $confidence, evidence: $evidence)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AssessmentSummaryModelImpl &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.score, score) || other.score == score) &&
            (identical(other.confidence, confidence) ||
                other.confidence == confidence) &&
            (identical(other.evidence, evidence) ||
                other.evidence == evidence));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType, timestamp, category, score, confidence, evidence);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$AssessmentSummaryModelImplCopyWith<_$AssessmentSummaryModelImpl>
      get copyWith => __$$AssessmentSummaryModelImplCopyWithImpl<
          _$AssessmentSummaryModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$AssessmentSummaryModelImplToJson(
      this,
    );
  }
}

abstract class _AssessmentSummaryModel extends AssessmentSummaryModel {
  const factory _AssessmentSummaryModel(
      {required final String timestamp,
      required final String category,
      required final double score,
      required final double confidence,
      required final String evidence}) = _$AssessmentSummaryModelImpl;
  const _AssessmentSummaryModel._() : super._();

  factory _AssessmentSummaryModel.fromJson(Map<String, dynamic> json) =
      _$AssessmentSummaryModelImpl.fromJson;

  @override
  String get timestamp;
  @override
  String get category;
  @override
  double get score;
  @override
  double get confidence;
  @override
  String get evidence;
  @override
  @JsonKey(ignore: true)
  _$$AssessmentSummaryModelImplCopyWith<_$AssessmentSummaryModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}
