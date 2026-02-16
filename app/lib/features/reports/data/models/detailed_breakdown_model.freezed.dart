// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'detailed_breakdown_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

DetailedBreakdownModel _$DetailedBreakdownModelFromJson(
    Map<String, dynamic> json) {
  return _DetailedBreakdownModel.fromJson(json);
}

/// @nodoc
mixin _$DetailedBreakdownModel {
  List<SessionSummaryModel> get sessions => throw _privateConstructorUsedError;
  @JsonKey(name: 'skill_breakdown')
  Map<String, dynamic> get skillBreakdown => throw _privateConstructorUsedError;
  @JsonKey(name: 'track_progress')
  Map<String, dynamic> get trackProgress => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $DetailedBreakdownModelCopyWith<DetailedBreakdownModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DetailedBreakdownModelCopyWith<$Res> {
  factory $DetailedBreakdownModelCopyWith(DetailedBreakdownModel value,
          $Res Function(DetailedBreakdownModel) then) =
      _$DetailedBreakdownModelCopyWithImpl<$Res, DetailedBreakdownModel>;
  @useResult
  $Res call(
      {List<SessionSummaryModel> sessions,
      @JsonKey(name: 'skill_breakdown') Map<String, dynamic> skillBreakdown,
      @JsonKey(name: 'track_progress') Map<String, dynamic> trackProgress});
}

/// @nodoc
class _$DetailedBreakdownModelCopyWithImpl<$Res,
        $Val extends DetailedBreakdownModel>
    implements $DetailedBreakdownModelCopyWith<$Res> {
  _$DetailedBreakdownModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessions = null,
    Object? skillBreakdown = null,
    Object? trackProgress = null,
  }) {
    return _then(_value.copyWith(
      sessions: null == sessions
          ? _value.sessions
          : sessions // ignore: cast_nullable_to_non_nullable
              as List<SessionSummaryModel>,
      skillBreakdown: null == skillBreakdown
          ? _value.skillBreakdown
          : skillBreakdown // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      trackProgress: null == trackProgress
          ? _value.trackProgress
          : trackProgress // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DetailedBreakdownModelImplCopyWith<$Res>
    implements $DetailedBreakdownModelCopyWith<$Res> {
  factory _$$DetailedBreakdownModelImplCopyWith(
          _$DetailedBreakdownModelImpl value,
          $Res Function(_$DetailedBreakdownModelImpl) then) =
      __$$DetailedBreakdownModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<SessionSummaryModel> sessions,
      @JsonKey(name: 'skill_breakdown') Map<String, dynamic> skillBreakdown,
      @JsonKey(name: 'track_progress') Map<String, dynamic> trackProgress});
}

/// @nodoc
class __$$DetailedBreakdownModelImplCopyWithImpl<$Res>
    extends _$DetailedBreakdownModelCopyWithImpl<$Res,
        _$DetailedBreakdownModelImpl>
    implements _$$DetailedBreakdownModelImplCopyWith<$Res> {
  __$$DetailedBreakdownModelImplCopyWithImpl(
      _$DetailedBreakdownModelImpl _value,
      $Res Function(_$DetailedBreakdownModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessions = null,
    Object? skillBreakdown = null,
    Object? trackProgress = null,
  }) {
    return _then(_$DetailedBreakdownModelImpl(
      sessions: null == sessions
          ? _value._sessions
          : sessions // ignore: cast_nullable_to_non_nullable
              as List<SessionSummaryModel>,
      skillBreakdown: null == skillBreakdown
          ? _value._skillBreakdown
          : skillBreakdown // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      trackProgress: null == trackProgress
          ? _value._trackProgress
          : trackProgress // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$DetailedBreakdownModelImpl extends _DetailedBreakdownModel {
  const _$DetailedBreakdownModelImpl(
      {final List<SessionSummaryModel> sessions = const [],
      @JsonKey(name: 'skill_breakdown')
      final Map<String, dynamic> skillBreakdown = const {},
      @JsonKey(name: 'track_progress')
      final Map<String, dynamic> trackProgress = const {}})
      : _sessions = sessions,
        _skillBreakdown = skillBreakdown,
        _trackProgress = trackProgress,
        super._();

  factory _$DetailedBreakdownModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$DetailedBreakdownModelImplFromJson(json);

  final List<SessionSummaryModel> _sessions;
  @override
  @JsonKey()
  List<SessionSummaryModel> get sessions {
    if (_sessions is EqualUnmodifiableListView) return _sessions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_sessions);
  }

  final Map<String, dynamic> _skillBreakdown;
  @override
  @JsonKey(name: 'skill_breakdown')
  Map<String, dynamic> get skillBreakdown {
    if (_skillBreakdown is EqualUnmodifiableMapView) return _skillBreakdown;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_skillBreakdown);
  }

  final Map<String, dynamic> _trackProgress;
  @override
  @JsonKey(name: 'track_progress')
  Map<String, dynamic> get trackProgress {
    if (_trackProgress is EqualUnmodifiableMapView) return _trackProgress;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_trackProgress);
  }

  @override
  String toString() {
    return 'DetailedBreakdownModel(sessions: $sessions, skillBreakdown: $skillBreakdown, trackProgress: $trackProgress)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DetailedBreakdownModelImpl &&
            const DeepCollectionEquality().equals(other._sessions, _sessions) &&
            const DeepCollectionEquality()
                .equals(other._skillBreakdown, _skillBreakdown) &&
            const DeepCollectionEquality()
                .equals(other._trackProgress, _trackProgress));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_sessions),
      const DeepCollectionEquality().hash(_skillBreakdown),
      const DeepCollectionEquality().hash(_trackProgress));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$DetailedBreakdownModelImplCopyWith<_$DetailedBreakdownModelImpl>
      get copyWith => __$$DetailedBreakdownModelImplCopyWithImpl<
          _$DetailedBreakdownModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DetailedBreakdownModelImplToJson(
      this,
    );
  }
}

abstract class _DetailedBreakdownModel extends DetailedBreakdownModel {
  const factory _DetailedBreakdownModel(
      {final List<SessionSummaryModel> sessions,
      @JsonKey(name: 'skill_breakdown')
      final Map<String, dynamic> skillBreakdown,
      @JsonKey(name: 'track_progress')
      final Map<String, dynamic> trackProgress}) = _$DetailedBreakdownModelImpl;
  const _DetailedBreakdownModel._() : super._();

  factory _DetailedBreakdownModel.fromJson(Map<String, dynamic> json) =
      _$DetailedBreakdownModelImpl.fromJson;

  @override
  List<SessionSummaryModel> get sessions;
  @override
  @JsonKey(name: 'skill_breakdown')
  Map<String, dynamic> get skillBreakdown;
  @override
  @JsonKey(name: 'track_progress')
  Map<String, dynamic> get trackProgress;
  @override
  @JsonKey(ignore: true)
  _$$DetailedBreakdownModelImplCopyWith<_$DetailedBreakdownModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}
