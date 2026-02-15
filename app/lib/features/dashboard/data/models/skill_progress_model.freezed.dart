// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'skill_progress_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

SkillProgressModel _$SkillProgressModelFromJson(Map<String, dynamic> json) {
  return _SkillProgressModel.fromJson(json);
}

/// @nodoc
mixin _$SkillProgressModel {
  @JsonKey(name: 'skill_id')
  String get skillId => throw _privateConstructorUsedError;
  @JsonKey(name: 'skill_name')
  String get skillName => throw _privateConstructorUsedError;
  int get demonstrations => throw _privateConstructorUsedError;
  String get trend => throw _privateConstructorUsedError;
  List<String> get examples => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $SkillProgressModelCopyWith<SkillProgressModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SkillProgressModelCopyWith<$Res> {
  factory $SkillProgressModelCopyWith(
          SkillProgressModel value, $Res Function(SkillProgressModel) then) =
      _$SkillProgressModelCopyWithImpl<$Res, SkillProgressModel>;
  @useResult
  $Res call(
      {@JsonKey(name: 'skill_id') String skillId,
      @JsonKey(name: 'skill_name') String skillName,
      int demonstrations,
      String trend,
      List<String> examples});
}

/// @nodoc
class _$SkillProgressModelCopyWithImpl<$Res, $Val extends SkillProgressModel>
    implements $SkillProgressModelCopyWith<$Res> {
  _$SkillProgressModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? skillId = null,
    Object? skillName = null,
    Object? demonstrations = null,
    Object? trend = null,
    Object? examples = null,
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
      demonstrations: null == demonstrations
          ? _value.demonstrations
          : demonstrations // ignore: cast_nullable_to_non_nullable
              as int,
      trend: null == trend
          ? _value.trend
          : trend // ignore: cast_nullable_to_non_nullable
              as String,
      examples: null == examples
          ? _value.examples
          : examples // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SkillProgressModelImplCopyWith<$Res>
    implements $SkillProgressModelCopyWith<$Res> {
  factory _$$SkillProgressModelImplCopyWith(_$SkillProgressModelImpl value,
          $Res Function(_$SkillProgressModelImpl) then) =
      __$$SkillProgressModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'skill_id') String skillId,
      @JsonKey(name: 'skill_name') String skillName,
      int demonstrations,
      String trend,
      List<String> examples});
}

/// @nodoc
class __$$SkillProgressModelImplCopyWithImpl<$Res>
    extends _$SkillProgressModelCopyWithImpl<$Res, _$SkillProgressModelImpl>
    implements _$$SkillProgressModelImplCopyWith<$Res> {
  __$$SkillProgressModelImplCopyWithImpl(_$SkillProgressModelImpl _value,
      $Res Function(_$SkillProgressModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? skillId = null,
    Object? skillName = null,
    Object? demonstrations = null,
    Object? trend = null,
    Object? examples = null,
  }) {
    return _then(_$SkillProgressModelImpl(
      skillId: null == skillId
          ? _value.skillId
          : skillId // ignore: cast_nullable_to_non_nullable
              as String,
      skillName: null == skillName
          ? _value.skillName
          : skillName // ignore: cast_nullable_to_non_nullable
              as String,
      demonstrations: null == demonstrations
          ? _value.demonstrations
          : demonstrations // ignore: cast_nullable_to_non_nullable
              as int,
      trend: null == trend
          ? _value.trend
          : trend // ignore: cast_nullable_to_non_nullable
              as String,
      examples: null == examples
          ? _value._examples
          : examples // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SkillProgressModelImpl extends _SkillProgressModel {
  const _$SkillProgressModelImpl(
      {@JsonKey(name: 'skill_id') required this.skillId,
      @JsonKey(name: 'skill_name') required this.skillName,
      required this.demonstrations,
      required this.trend,
      final List<String> examples = const []})
      : _examples = examples,
        super._();

  factory _$SkillProgressModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$SkillProgressModelImplFromJson(json);

  @override
  @JsonKey(name: 'skill_id')
  final String skillId;
  @override
  @JsonKey(name: 'skill_name')
  final String skillName;
  @override
  final int demonstrations;
  @override
  final String trend;
  final List<String> _examples;
  @override
  @JsonKey()
  List<String> get examples {
    if (_examples is EqualUnmodifiableListView) return _examples;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_examples);
  }

  @override
  String toString() {
    return 'SkillProgressModel(skillId: $skillId, skillName: $skillName, demonstrations: $demonstrations, trend: $trend, examples: $examples)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SkillProgressModelImpl &&
            (identical(other.skillId, skillId) || other.skillId == skillId) &&
            (identical(other.skillName, skillName) ||
                other.skillName == skillName) &&
            (identical(other.demonstrations, demonstrations) ||
                other.demonstrations == demonstrations) &&
            (identical(other.trend, trend) || other.trend == trend) &&
            const DeepCollectionEquality().equals(other._examples, _examples));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, skillId, skillName,
      demonstrations, trend, const DeepCollectionEquality().hash(_examples));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SkillProgressModelImplCopyWith<_$SkillProgressModelImpl> get copyWith =>
      __$$SkillProgressModelImplCopyWithImpl<_$SkillProgressModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SkillProgressModelImplToJson(
      this,
    );
  }
}

abstract class _SkillProgressModel extends SkillProgressModel {
  const factory _SkillProgressModel(
      {@JsonKey(name: 'skill_id') required final String skillId,
      @JsonKey(name: 'skill_name') required final String skillName,
      required final int demonstrations,
      required final String trend,
      final List<String> examples}) = _$SkillProgressModelImpl;
  const _SkillProgressModel._() : super._();

  factory _SkillProgressModel.fromJson(Map<String, dynamic> json) =
      _$SkillProgressModelImpl.fromJson;

  @override
  @JsonKey(name: 'skill_id')
  String get skillId;
  @override
  @JsonKey(name: 'skill_name')
  String get skillName;
  @override
  int get demonstrations;
  @override
  String get trend;
  @override
  List<String> get examples;
  @override
  @JsonKey(ignore: true)
  _$$SkillProgressModelImplCopyWith<_$SkillProgressModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
