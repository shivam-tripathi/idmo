// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'upcoming_item_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

UpcomingItemModel _$UpcomingItemModelFromJson(Map<String, dynamic> json) {
  return _UpcomingItemModel.fromJson(json);
}

/// @nodoc
mixin _$UpcomingItemModel {
  String get type => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  @JsonKey(name: 'estimated_date')
  DateTime? get estimatedDate => throw _privateConstructorUsedError;
  @JsonKey(name: 'eta_sessions')
  int? get etaSessions => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $UpcomingItemModelCopyWith<UpcomingItemModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UpcomingItemModelCopyWith<$Res> {
  factory $UpcomingItemModelCopyWith(
          UpcomingItemModel value, $Res Function(UpcomingItemModel) then) =
      _$UpcomingItemModelCopyWithImpl<$Res, UpcomingItemModel>;
  @useResult
  $Res call(
      {String type,
      String title,
      String description,
      @JsonKey(name: 'estimated_date') DateTime? estimatedDate,
      @JsonKey(name: 'eta_sessions') int? etaSessions});
}

/// @nodoc
class _$UpcomingItemModelCopyWithImpl<$Res, $Val extends UpcomingItemModel>
    implements $UpcomingItemModelCopyWith<$Res> {
  _$UpcomingItemModelCopyWithImpl(this._value, this._then);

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
    Object? estimatedDate = freezed,
    Object? etaSessions = freezed,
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
      estimatedDate: freezed == estimatedDate
          ? _value.estimatedDate
          : estimatedDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      etaSessions: freezed == etaSessions
          ? _value.etaSessions
          : etaSessions // ignore: cast_nullable_to_non_nullable
              as int?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$UpcomingItemModelImplCopyWith<$Res>
    implements $UpcomingItemModelCopyWith<$Res> {
  factory _$$UpcomingItemModelImplCopyWith(_$UpcomingItemModelImpl value,
          $Res Function(_$UpcomingItemModelImpl) then) =
      __$$UpcomingItemModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String type,
      String title,
      String description,
      @JsonKey(name: 'estimated_date') DateTime? estimatedDate,
      @JsonKey(name: 'eta_sessions') int? etaSessions});
}

/// @nodoc
class __$$UpcomingItemModelImplCopyWithImpl<$Res>
    extends _$UpcomingItemModelCopyWithImpl<$Res, _$UpcomingItemModelImpl>
    implements _$$UpcomingItemModelImplCopyWith<$Res> {
  __$$UpcomingItemModelImplCopyWithImpl(_$UpcomingItemModelImpl _value,
      $Res Function(_$UpcomingItemModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? title = null,
    Object? description = null,
    Object? estimatedDate = freezed,
    Object? etaSessions = freezed,
  }) {
    return _then(_$UpcomingItemModelImpl(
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
      estimatedDate: freezed == estimatedDate
          ? _value.estimatedDate
          : estimatedDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      etaSessions: freezed == etaSessions
          ? _value.etaSessions
          : etaSessions // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$UpcomingItemModelImpl extends _UpcomingItemModel {
  const _$UpcomingItemModelImpl(
      {required this.type,
      required this.title,
      required this.description,
      @JsonKey(name: 'estimated_date') this.estimatedDate,
      @JsonKey(name: 'eta_sessions') this.etaSessions})
      : super._();

  factory _$UpcomingItemModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$UpcomingItemModelImplFromJson(json);

  @override
  final String type;
  @override
  final String title;
  @override
  final String description;
  @override
  @JsonKey(name: 'estimated_date')
  final DateTime? estimatedDate;
  @override
  @JsonKey(name: 'eta_sessions')
  final int? etaSessions;

  @override
  String toString() {
    return 'UpcomingItemModel(type: $type, title: $title, description: $description, estimatedDate: $estimatedDate, etaSessions: $etaSessions)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UpcomingItemModelImpl &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.estimatedDate, estimatedDate) ||
                other.estimatedDate == estimatedDate) &&
            (identical(other.etaSessions, etaSessions) ||
                other.etaSessions == etaSessions));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType, type, title, description, estimatedDate, etaSessions);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$UpcomingItemModelImplCopyWith<_$UpcomingItemModelImpl> get copyWith =>
      __$$UpcomingItemModelImplCopyWithImpl<_$UpcomingItemModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$UpcomingItemModelImplToJson(
      this,
    );
  }
}

abstract class _UpcomingItemModel extends UpcomingItemModel {
  const factory _UpcomingItemModel(
          {required final String type,
          required final String title,
          required final String description,
          @JsonKey(name: 'estimated_date') final DateTime? estimatedDate,
          @JsonKey(name: 'eta_sessions') final int? etaSessions}) =
      _$UpcomingItemModelImpl;
  const _UpcomingItemModel._() : super._();

  factory _UpcomingItemModel.fromJson(Map<String, dynamic> json) =
      _$UpcomingItemModelImpl.fromJson;

  @override
  String get type;
  @override
  String get title;
  @override
  String get description;
  @override
  @JsonKey(name: 'estimated_date')
  DateTime? get estimatedDate;
  @override
  @JsonKey(name: 'eta_sessions')
  int? get etaSessions;
  @override
  @JsonKey(ignore: true)
  _$$UpcomingItemModelImplCopyWith<_$UpcomingItemModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
