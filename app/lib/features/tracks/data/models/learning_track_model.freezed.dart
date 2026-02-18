// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'learning_track_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

LearningTrackModel _$LearningTrackModelFromJson(Map<String, dynamic> json) {
  return _LearningTrackModel.fromJson(json);
}

/// @nodoc
mixin _$LearningTrackModel {
  @JsonKey(name: 'track_id')
  String get trackId => throw _privateConstructorUsedError;
  String get slug => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  String get subject => throw _privateConstructorUsedError;
  String? get board => throw _privateConstructorUsedError;
  @JsonKey(name: 'grade_level')
  String? get gradeLevel => throw _privateConstructorUsedError;
  @JsonKey(name: 'age_range')
  List<int> get ageRange => throw _privateConstructorUsedError;
  @JsonKey(name: 'total_objectives')
  int get totalObjectives => throw _privateConstructorUsedError;
  @JsonKey(name: 'estimated_hours')
  double get estimatedHours => throw _privateConstructorUsedError;
  List<String> get tags => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_active')
  bool get isActive => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $LearningTrackModelCopyWith<LearningTrackModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $LearningTrackModelCopyWith<$Res> {
  factory $LearningTrackModelCopyWith(
          LearningTrackModel value, $Res Function(LearningTrackModel) then) =
      _$LearningTrackModelCopyWithImpl<$Res, LearningTrackModel>;
  @useResult
  $Res call(
      {@JsonKey(name: 'track_id') String trackId,
      String slug,
      String title,
      String description,
      String subject,
      String? board,
      @JsonKey(name: 'grade_level') String? gradeLevel,
      @JsonKey(name: 'age_range') List<int> ageRange,
      @JsonKey(name: 'total_objectives') int totalObjectives,
      @JsonKey(name: 'estimated_hours') double estimatedHours,
      List<String> tags,
      @JsonKey(name: 'is_active') bool isActive});
}

/// @nodoc
class _$LearningTrackModelCopyWithImpl<$Res, $Val extends LearningTrackModel>
    implements $LearningTrackModelCopyWith<$Res> {
  _$LearningTrackModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? trackId = null,
    Object? slug = null,
    Object? title = null,
    Object? description = null,
    Object? subject = null,
    Object? board = freezed,
    Object? gradeLevel = freezed,
    Object? ageRange = null,
    Object? totalObjectives = null,
    Object? estimatedHours = null,
    Object? tags = null,
    Object? isActive = null,
  }) {
    return _then(_value.copyWith(
      trackId: null == trackId
          ? _value.trackId
          : trackId // ignore: cast_nullable_to_non_nullable
              as String,
      slug: null == slug
          ? _value.slug
          : slug // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      subject: null == subject
          ? _value.subject
          : subject // ignore: cast_nullable_to_non_nullable
              as String,
      board: freezed == board
          ? _value.board
          : board // ignore: cast_nullable_to_non_nullable
              as String?,
      gradeLevel: freezed == gradeLevel
          ? _value.gradeLevel
          : gradeLevel // ignore: cast_nullable_to_non_nullable
              as String?,
      ageRange: null == ageRange
          ? _value.ageRange
          : ageRange // ignore: cast_nullable_to_non_nullable
              as List<int>,
      totalObjectives: null == totalObjectives
          ? _value.totalObjectives
          : totalObjectives // ignore: cast_nullable_to_non_nullable
              as int,
      estimatedHours: null == estimatedHours
          ? _value.estimatedHours
          : estimatedHours // ignore: cast_nullable_to_non_nullable
              as double,
      tags: null == tags
          ? _value.tags
          : tags // ignore: cast_nullable_to_non_nullable
              as List<String>,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$LearningTrackModelImplCopyWith<$Res>
    implements $LearningTrackModelCopyWith<$Res> {
  factory _$$LearningTrackModelImplCopyWith(_$LearningTrackModelImpl value,
          $Res Function(_$LearningTrackModelImpl) then) =
      __$$LearningTrackModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'track_id') String trackId,
      String slug,
      String title,
      String description,
      String subject,
      String? board,
      @JsonKey(name: 'grade_level') String? gradeLevel,
      @JsonKey(name: 'age_range') List<int> ageRange,
      @JsonKey(name: 'total_objectives') int totalObjectives,
      @JsonKey(name: 'estimated_hours') double estimatedHours,
      List<String> tags,
      @JsonKey(name: 'is_active') bool isActive});
}

/// @nodoc
class __$$LearningTrackModelImplCopyWithImpl<$Res>
    extends _$LearningTrackModelCopyWithImpl<$Res, _$LearningTrackModelImpl>
    implements _$$LearningTrackModelImplCopyWith<$Res> {
  __$$LearningTrackModelImplCopyWithImpl(_$LearningTrackModelImpl _value,
      $Res Function(_$LearningTrackModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? trackId = null,
    Object? slug = null,
    Object? title = null,
    Object? description = null,
    Object? subject = null,
    Object? board = freezed,
    Object? gradeLevel = freezed,
    Object? ageRange = null,
    Object? totalObjectives = null,
    Object? estimatedHours = null,
    Object? tags = null,
    Object? isActive = null,
  }) {
    return _then(_$LearningTrackModelImpl(
      trackId: null == trackId
          ? _value.trackId
          : trackId // ignore: cast_nullable_to_non_nullable
              as String,
      slug: null == slug
          ? _value.slug
          : slug // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      subject: null == subject
          ? _value.subject
          : subject // ignore: cast_nullable_to_non_nullable
              as String,
      board: freezed == board
          ? _value.board
          : board // ignore: cast_nullable_to_non_nullable
              as String?,
      gradeLevel: freezed == gradeLevel
          ? _value.gradeLevel
          : gradeLevel // ignore: cast_nullable_to_non_nullable
              as String?,
      ageRange: null == ageRange
          ? _value._ageRange
          : ageRange // ignore: cast_nullable_to_non_nullable
              as List<int>,
      totalObjectives: null == totalObjectives
          ? _value.totalObjectives
          : totalObjectives // ignore: cast_nullable_to_non_nullable
              as int,
      estimatedHours: null == estimatedHours
          ? _value.estimatedHours
          : estimatedHours // ignore: cast_nullable_to_non_nullable
              as double,
      tags: null == tags
          ? _value._tags
          : tags // ignore: cast_nullable_to_non_nullable
              as List<String>,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$LearningTrackModelImpl extends _LearningTrackModel {
  const _$LearningTrackModelImpl(
      {@JsonKey(name: 'track_id') required this.trackId,
      required this.slug,
      required this.title,
      required this.description,
      required this.subject,
      this.board,
      @JsonKey(name: 'grade_level') this.gradeLevel,
      @JsonKey(name: 'age_range') required final List<int> ageRange,
      @JsonKey(name: 'total_objectives') required this.totalObjectives,
      @JsonKey(name: 'estimated_hours') required this.estimatedHours,
      required final List<String> tags,
      @JsonKey(name: 'is_active') this.isActive = true})
      : _ageRange = ageRange,
        _tags = tags,
        super._();

  factory _$LearningTrackModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$LearningTrackModelImplFromJson(json);

  @override
  @JsonKey(name: 'track_id')
  final String trackId;
  @override
  final String slug;
  @override
  final String title;
  @override
  final String description;
  @override
  final String subject;
  @override
  final String? board;
  @override
  @JsonKey(name: 'grade_level')
  final String? gradeLevel;
  final List<int> _ageRange;
  @override
  @JsonKey(name: 'age_range')
  List<int> get ageRange {
    if (_ageRange is EqualUnmodifiableListView) return _ageRange;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_ageRange);
  }

  @override
  @JsonKey(name: 'total_objectives')
  final int totalObjectives;
  @override
  @JsonKey(name: 'estimated_hours')
  final double estimatedHours;
  final List<String> _tags;
  @override
  List<String> get tags {
    if (_tags is EqualUnmodifiableListView) return _tags;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_tags);
  }

  @override
  @JsonKey(name: 'is_active')
  final bool isActive;

  @override
  String toString() {
    return 'LearningTrackModel(trackId: $trackId, slug: $slug, title: $title, description: $description, subject: $subject, board: $board, gradeLevel: $gradeLevel, ageRange: $ageRange, totalObjectives: $totalObjectives, estimatedHours: $estimatedHours, tags: $tags, isActive: $isActive)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LearningTrackModelImpl &&
            (identical(other.trackId, trackId) || other.trackId == trackId) &&
            (identical(other.slug, slug) || other.slug == slug) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.subject, subject) || other.subject == subject) &&
            (identical(other.board, board) || other.board == board) &&
            (identical(other.gradeLevel, gradeLevel) ||
                other.gradeLevel == gradeLevel) &&
            const DeepCollectionEquality().equals(other._ageRange, _ageRange) &&
            (identical(other.totalObjectives, totalObjectives) ||
                other.totalObjectives == totalObjectives) &&
            (identical(other.estimatedHours, estimatedHours) ||
                other.estimatedHours == estimatedHours) &&
            const DeepCollectionEquality().equals(other._tags, _tags) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      trackId,
      slug,
      title,
      description,
      subject,
      board,
      gradeLevel,
      const DeepCollectionEquality().hash(_ageRange),
      totalObjectives,
      estimatedHours,
      const DeepCollectionEquality().hash(_tags),
      isActive);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$LearningTrackModelImplCopyWith<_$LearningTrackModelImpl> get copyWith =>
      __$$LearningTrackModelImplCopyWithImpl<_$LearningTrackModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$LearningTrackModelImplToJson(
      this,
    );
  }
}

abstract class _LearningTrackModel extends LearningTrackModel {
  const factory _LearningTrackModel(
      {@JsonKey(name: 'track_id') required final String trackId,
      required final String slug,
      required final String title,
      required final String description,
      required final String subject,
      final String? board,
      @JsonKey(name: 'grade_level') final String? gradeLevel,
      @JsonKey(name: 'age_range') required final List<int> ageRange,
      @JsonKey(name: 'total_objectives') required final int totalObjectives,
      @JsonKey(name: 'estimated_hours') required final double estimatedHours,
      required final List<String> tags,
      @JsonKey(name: 'is_active')
      final bool isActive}) = _$LearningTrackModelImpl;
  const _LearningTrackModel._() : super._();

  factory _LearningTrackModel.fromJson(Map<String, dynamic> json) =
      _$LearningTrackModelImpl.fromJson;

  @override
  @JsonKey(name: 'track_id')
  String get trackId;
  @override
  String get slug;
  @override
  String get title;
  @override
  String get description;
  @override
  String get subject;
  @override
  String? get board;
  @override
  @JsonKey(name: 'grade_level')
  String? get gradeLevel;
  @override
  @JsonKey(name: 'age_range')
  List<int> get ageRange;
  @override
  @JsonKey(name: 'total_objectives')
  int get totalObjectives;
  @override
  @JsonKey(name: 'estimated_hours')
  double get estimatedHours;
  @override
  List<String> get tags;
  @override
  @JsonKey(name: 'is_active')
  bool get isActive;
  @override
  @JsonKey(ignore: true)
  _$$LearningTrackModelImplCopyWith<_$LearningTrackModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
