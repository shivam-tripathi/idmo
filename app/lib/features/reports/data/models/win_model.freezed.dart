// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'win_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

WinModel _$WinModelFromJson(Map<String, dynamic> json) {
  return _WinModel.fromJson(json);
}

/// @nodoc
mixin _$WinModel {
  String get type => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  String get icon => throw _privateConstructorUsedError;
  DateTime get date => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $WinModelCopyWith<WinModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $WinModelCopyWith<$Res> {
  factory $WinModelCopyWith(WinModel value, $Res Function(WinModel) then) =
      _$WinModelCopyWithImpl<$Res, WinModel>;
  @useResult
  $Res call(
      {String type,
      String title,
      String description,
      String icon,
      DateTime date});
}

/// @nodoc
class _$WinModelCopyWithImpl<$Res, $Val extends WinModel>
    implements $WinModelCopyWith<$Res> {
  _$WinModelCopyWithImpl(this._value, this._then);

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
    Object? date = null,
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
      date: null == date
          ? _value.date
          : date // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$WinModelImplCopyWith<$Res>
    implements $WinModelCopyWith<$Res> {
  factory _$$WinModelImplCopyWith(
          _$WinModelImpl value, $Res Function(_$WinModelImpl) then) =
      __$$WinModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String type,
      String title,
      String description,
      String icon,
      DateTime date});
}

/// @nodoc
class __$$WinModelImplCopyWithImpl<$Res>
    extends _$WinModelCopyWithImpl<$Res, _$WinModelImpl>
    implements _$$WinModelImplCopyWith<$Res> {
  __$$WinModelImplCopyWithImpl(
      _$WinModelImpl _value, $Res Function(_$WinModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? title = null,
    Object? description = null,
    Object? icon = null,
    Object? date = null,
  }) {
    return _then(_$WinModelImpl(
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
      date: null == date
          ? _value.date
          : date // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$WinModelImpl extends _WinModel {
  const _$WinModelImpl(
      {required this.type,
      required this.title,
      required this.description,
      required this.icon,
      required this.date})
      : super._();

  factory _$WinModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$WinModelImplFromJson(json);

  @override
  final String type;
  @override
  final String title;
  @override
  final String description;
  @override
  final String icon;
  @override
  final DateTime date;

  @override
  String toString() {
    return 'WinModel(type: $type, title: $title, description: $description, icon: $icon, date: $date)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$WinModelImpl &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.icon, icon) || other.icon == icon) &&
            (identical(other.date, date) || other.date == date));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode =>
      Object.hash(runtimeType, type, title, description, icon, date);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$WinModelImplCopyWith<_$WinModelImpl> get copyWith =>
      __$$WinModelImplCopyWithImpl<_$WinModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$WinModelImplToJson(
      this,
    );
  }
}

abstract class _WinModel extends WinModel {
  const factory _WinModel(
      {required final String type,
      required final String title,
      required final String description,
      required final String icon,
      required final DateTime date}) = _$WinModelImpl;
  const _WinModel._() : super._();

  factory _WinModel.fromJson(Map<String, dynamic> json) =
      _$WinModelImpl.fromJson;

  @override
  String get type;
  @override
  String get title;
  @override
  String get description;
  @override
  String get icon;
  @override
  DateTime get date;
  @override
  @JsonKey(ignore: true)
  _$$WinModelImplCopyWith<_$WinModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
