// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'highlight_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

HighlightModel _$HighlightModelFromJson(Map<String, dynamic> json) {
  return _HighlightModel.fromJson(json);
}

/// @nodoc
mixin _$HighlightModel {
  String get type => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  String get icon => throw _privateConstructorUsedError;
  DateTime get timestamp => throw _privateConstructorUsedError;
  @JsonKey(name: 'related_id')
  String? get relatedId => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $HighlightModelCopyWith<HighlightModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $HighlightModelCopyWith<$Res> {
  factory $HighlightModelCopyWith(
          HighlightModel value, $Res Function(HighlightModel) then) =
      _$HighlightModelCopyWithImpl<$Res, HighlightModel>;
  @useResult
  $Res call(
      {String type,
      String title,
      String description,
      String icon,
      DateTime timestamp,
      @JsonKey(name: 'related_id') String? relatedId});
}

/// @nodoc
class _$HighlightModelCopyWithImpl<$Res, $Val extends HighlightModel>
    implements $HighlightModelCopyWith<$Res> {
  _$HighlightModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? title = null,
    Object? description = null,
    Object? icon = null,
    Object? timestamp = null,
    Object? relatedId = freezed,
  }) {
    return _then(_value.copyWith(
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      icon: null == icon
          ? _value.icon
          : icon // ignore: cast_nullable_to_non_nullable
              as String,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      relatedId: freezed == relatedId
          ? _value.relatedId
          : relatedId // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$HighlightModelImplCopyWith<$Res>
    implements $HighlightModelCopyWith<$Res> {
  factory _$$HighlightModelImplCopyWith(_$HighlightModelImpl value,
          $Res Function(_$HighlightModelImpl) then) =
      __$$HighlightModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String type,
      String title,
      String description,
      String icon,
      DateTime timestamp,
      @JsonKey(name: 'related_id') String? relatedId});
}

/// @nodoc
class __$$HighlightModelImplCopyWithImpl<$Res>
    extends _$HighlightModelCopyWithImpl<$Res, _$HighlightModelImpl>
    implements _$$HighlightModelImplCopyWith<$Res> {
  __$$HighlightModelImplCopyWithImpl(
      _$HighlightModelImpl _value, $Res Function(_$HighlightModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? title = null,
    Object? description = null,
    Object? icon = null,
    Object? timestamp = null,
    Object? relatedId = freezed,
  }) {
    return _then(_$HighlightModelImpl(
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      icon: null == icon
          ? _value.icon
          : icon // ignore: cast_nullable_to_non_nullable
              as String,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      relatedId: freezed == relatedId
          ? _value.relatedId
          : relatedId // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$HighlightModelImpl extends _HighlightModel {
  const _$HighlightModelImpl(
      {required this.type,
      required this.title,
      required this.description,
      required this.icon,
      required this.timestamp,
      @JsonKey(name: 'related_id') this.relatedId})
      : super._();

  factory _$HighlightModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$HighlightModelImplFromJson(json);

  @override
  final String type;
  @override
  final String title;
  @override
  final String description;
  @override
  final String icon;
  @override
  final DateTime timestamp;
  @override
  @JsonKey(name: 'related_id')
  final String? relatedId;

  @override
  String toString() {
    return 'HighlightModel(type: $type, title: $title, description: $description, icon: $icon, timestamp: $timestamp, relatedId: $relatedId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HighlightModelImpl &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.icon, icon) || other.icon == icon) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp) &&
            (identical(other.relatedId, relatedId) ||
                other.relatedId == relatedId));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType, type, title, description, icon, timestamp, relatedId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$HighlightModelImplCopyWith<_$HighlightModelImpl> get copyWith =>
      __$$HighlightModelImplCopyWithImpl<_$HighlightModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$HighlightModelImplToJson(
      this,
    );
  }
}

abstract class _HighlightModel extends HighlightModel {
  const factory _HighlightModel(
          {required final String type,
          required final String title,
          required final String description,
          required final String icon,
          required final DateTime timestamp,
          @JsonKey(name: 'related_id') final String? relatedId}) =
      _$HighlightModelImpl;
  const _HighlightModel._() : super._();

  factory _HighlightModel.fromJson(Map<String, dynamic> json) =
      _$HighlightModelImpl.fromJson;

  @override
  String get type;
  @override
  String get title;
  @override
  String get description;
  @override
  String get icon;
  @override
  DateTime get timestamp;
  @override
  @JsonKey(name: 'related_id')
  String? get relatedId;
  @override
  @JsonKey(ignore: true)
  _$$HighlightModelImplCopyWith<_$HighlightModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
