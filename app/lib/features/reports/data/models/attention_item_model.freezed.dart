// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'attention_item_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

AttentionItemModel _$AttentionItemModelFromJson(Map<String, dynamic> json) {
  return _AttentionItemModel.fromJson(json);
}

/// @nodoc
mixin _$AttentionItemModel {
  String get type => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  String get severity => throw _privateConstructorUsedError;
  @JsonKey(name: 'related_id')
  String? get relatedId => throw _privateConstructorUsedError;
  @JsonKey(name: 'action_url')
  String? get actionUrl => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $AttentionItemModelCopyWith<AttentionItemModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AttentionItemModelCopyWith<$Res> {
  factory $AttentionItemModelCopyWith(
          AttentionItemModel value, $Res Function(AttentionItemModel) then) =
      _$AttentionItemModelCopyWithImpl<$Res, AttentionItemModel>;
  @useResult
  $Res call(
      {String type,
      String title,
      String description,
      String severity,
      @JsonKey(name: 'related_id') String? relatedId,
      @JsonKey(name: 'action_url') String? actionUrl});
}

/// @nodoc
class _$AttentionItemModelCopyWithImpl<$Res, $Val extends AttentionItemModel>
    implements $AttentionItemModelCopyWith<$Res> {
  _$AttentionItemModelCopyWithImpl(this._value, this._then);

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
    Object? severity = null,
    Object? relatedId = freezed,
    Object? actionUrl = freezed,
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
      severity: null == severity
          ? _value.severity
          : severity // ignore: cast_nullable_to_non_nullable
              as String,
      relatedId: freezed == relatedId
          ? _value.relatedId
          : relatedId // ignore: cast_nullable_to_non_nullable
              as String?,
      actionUrl: freezed == actionUrl
          ? _value.actionUrl
          : actionUrl // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$AttentionItemModelImplCopyWith<$Res>
    implements $AttentionItemModelCopyWith<$Res> {
  factory _$$AttentionItemModelImplCopyWith(_$AttentionItemModelImpl value,
          $Res Function(_$AttentionItemModelImpl) then) =
      __$$AttentionItemModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String type,
      String title,
      String description,
      String severity,
      @JsonKey(name: 'related_id') String? relatedId,
      @JsonKey(name: 'action_url') String? actionUrl});
}

/// @nodoc
class __$$AttentionItemModelImplCopyWithImpl<$Res>
    extends _$AttentionItemModelCopyWithImpl<$Res, _$AttentionItemModelImpl>
    implements _$$AttentionItemModelImplCopyWith<$Res> {
  __$$AttentionItemModelImplCopyWithImpl(_$AttentionItemModelImpl _value,
      $Res Function(_$AttentionItemModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? title = null,
    Object? description = null,
    Object? severity = null,
    Object? relatedId = freezed,
    Object? actionUrl = freezed,
  }) {
    return _then(_$AttentionItemModelImpl(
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
      severity: null == severity
          ? _value.severity
          : severity // ignore: cast_nullable_to_non_nullable
              as String,
      relatedId: freezed == relatedId
          ? _value.relatedId
          : relatedId // ignore: cast_nullable_to_non_nullable
              as String?,
      actionUrl: freezed == actionUrl
          ? _value.actionUrl
          : actionUrl // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$AttentionItemModelImpl extends _AttentionItemModel {
  const _$AttentionItemModelImpl(
      {required this.type,
      required this.title,
      required this.description,
      required this.severity,
      @JsonKey(name: 'related_id') this.relatedId,
      @JsonKey(name: 'action_url') this.actionUrl})
      : super._();

  factory _$AttentionItemModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$AttentionItemModelImplFromJson(json);

  @override
  final String type;
  @override
  final String title;
  @override
  final String description;
  @override
  final String severity;
  @override
  @JsonKey(name: 'related_id')
  final String? relatedId;
  @override
  @JsonKey(name: 'action_url')
  final String? actionUrl;

  @override
  String toString() {
    return 'AttentionItemModel(type: $type, title: $title, description: $description, severity: $severity, relatedId: $relatedId, actionUrl: $actionUrl)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AttentionItemModelImpl &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.severity, severity) ||
                other.severity == severity) &&
            (identical(other.relatedId, relatedId) ||
                other.relatedId == relatedId) &&
            (identical(other.actionUrl, actionUrl) ||
                other.actionUrl == actionUrl));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType, type, title, description, severity, relatedId, actionUrl);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$AttentionItemModelImplCopyWith<_$AttentionItemModelImpl> get copyWith =>
      __$$AttentionItemModelImplCopyWithImpl<_$AttentionItemModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$AttentionItemModelImplToJson(
      this,
    );
  }
}

abstract class _AttentionItemModel extends AttentionItemModel {
  const factory _AttentionItemModel(
          {required final String type,
          required final String title,
          required final String description,
          required final String severity,
          @JsonKey(name: 'related_id') final String? relatedId,
          @JsonKey(name: 'action_url') final String? actionUrl}) =
      _$AttentionItemModelImpl;
  const _AttentionItemModel._() : super._();

  factory _AttentionItemModel.fromJson(Map<String, dynamic> json) =
      _$AttentionItemModelImpl.fromJson;

  @override
  String get type;
  @override
  String get title;
  @override
  String get description;
  @override
  String get severity;
  @override
  @JsonKey(name: 'related_id')
  String? get relatedId;
  @override
  @JsonKey(name: 'action_url')
  String? get actionUrl;
  @override
  @JsonKey(ignore: true)
  _$$AttentionItemModelImplCopyWith<_$AttentionItemModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
