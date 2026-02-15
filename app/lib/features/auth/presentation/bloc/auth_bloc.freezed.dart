// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$AuthEvent {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() appStarted,
    required TResult Function(String email, String password, String name)
        register,
    required TResult Function(String email, String password) login,
    required TResult Function() googleLoginRequested,
    required TResult Function() logout,
    required TResult Function(
            String childId, String name, int age, List<String> interests)
        onboardChild,
    required TResult Function(String childId) childSelected,
    required TResult Function() refreshProfile,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? appStarted,
    TResult? Function(String email, String password, String name)? register,
    TResult? Function(String email, String password)? login,
    TResult? Function()? googleLoginRequested,
    TResult? Function()? logout,
    TResult? Function(
            String childId, String name, int age, List<String> interests)?
        onboardChild,
    TResult? Function(String childId)? childSelected,
    TResult? Function()? refreshProfile,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? appStarted,
    TResult Function(String email, String password, String name)? register,
    TResult Function(String email, String password)? login,
    TResult Function()? googleLoginRequested,
    TResult Function()? logout,
    TResult Function(
            String childId, String name, int age, List<String> interests)?
        onboardChild,
    TResult Function(String childId)? childSelected,
    TResult Function()? refreshProfile,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_AppStarted value) appStarted,
    required TResult Function(_Register value) register,
    required TResult Function(_Login value) login,
    required TResult Function(_GoogleLoginRequested value) googleLoginRequested,
    required TResult Function(_Logout value) logout,
    required TResult Function(_OnboardChild value) onboardChild,
    required TResult Function(_ChildSelected value) childSelected,
    required TResult Function(_RefreshProfile value) refreshProfile,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_AppStarted value)? appStarted,
    TResult? Function(_Register value)? register,
    TResult? Function(_Login value)? login,
    TResult? Function(_GoogleLoginRequested value)? googleLoginRequested,
    TResult? Function(_Logout value)? logout,
    TResult? Function(_OnboardChild value)? onboardChild,
    TResult? Function(_ChildSelected value)? childSelected,
    TResult? Function(_RefreshProfile value)? refreshProfile,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_AppStarted value)? appStarted,
    TResult Function(_Register value)? register,
    TResult Function(_Login value)? login,
    TResult Function(_GoogleLoginRequested value)? googleLoginRequested,
    TResult Function(_Logout value)? logout,
    TResult Function(_OnboardChild value)? onboardChild,
    TResult Function(_ChildSelected value)? childSelected,
    TResult Function(_RefreshProfile value)? refreshProfile,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AuthEventCopyWith<$Res> {
  factory $AuthEventCopyWith(AuthEvent value, $Res Function(AuthEvent) then) =
      _$AuthEventCopyWithImpl<$Res, AuthEvent>;
}

/// @nodoc
class _$AuthEventCopyWithImpl<$Res, $Val extends AuthEvent>
    implements $AuthEventCopyWith<$Res> {
  _$AuthEventCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;
}

/// @nodoc
abstract class _$$AppStartedImplCopyWith<$Res> {
  factory _$$AppStartedImplCopyWith(
          _$AppStartedImpl value, $Res Function(_$AppStartedImpl) then) =
      __$$AppStartedImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$AppStartedImplCopyWithImpl<$Res>
    extends _$AuthEventCopyWithImpl<$Res, _$AppStartedImpl>
    implements _$$AppStartedImplCopyWith<$Res> {
  __$$AppStartedImplCopyWithImpl(
      _$AppStartedImpl _value, $Res Function(_$AppStartedImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$AppStartedImpl implements _AppStarted {
  const _$AppStartedImpl();

  @override
  String toString() {
    return 'AuthEvent.appStarted()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$AppStartedImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() appStarted,
    required TResult Function(String email, String password, String name)
        register,
    required TResult Function(String email, String password) login,
    required TResult Function() googleLoginRequested,
    required TResult Function() logout,
    required TResult Function(
            String childId, String name, int age, List<String> interests)
        onboardChild,
    required TResult Function(String childId) childSelected,
    required TResult Function() refreshProfile,
  }) {
    return appStarted();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? appStarted,
    TResult? Function(String email, String password, String name)? register,
    TResult? Function(String email, String password)? login,
    TResult? Function()? googleLoginRequested,
    TResult? Function()? logout,
    TResult? Function(
            String childId, String name, int age, List<String> interests)?
        onboardChild,
    TResult? Function(String childId)? childSelected,
    TResult? Function()? refreshProfile,
  }) {
    return appStarted?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? appStarted,
    TResult Function(String email, String password, String name)? register,
    TResult Function(String email, String password)? login,
    TResult Function()? googleLoginRequested,
    TResult Function()? logout,
    TResult Function(
            String childId, String name, int age, List<String> interests)?
        onboardChild,
    TResult Function(String childId)? childSelected,
    TResult Function()? refreshProfile,
    required TResult orElse(),
  }) {
    if (appStarted != null) {
      return appStarted();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_AppStarted value) appStarted,
    required TResult Function(_Register value) register,
    required TResult Function(_Login value) login,
    required TResult Function(_GoogleLoginRequested value) googleLoginRequested,
    required TResult Function(_Logout value) logout,
    required TResult Function(_OnboardChild value) onboardChild,
    required TResult Function(_ChildSelected value) childSelected,
    required TResult Function(_RefreshProfile value) refreshProfile,
  }) {
    return appStarted(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_AppStarted value)? appStarted,
    TResult? Function(_Register value)? register,
    TResult? Function(_Login value)? login,
    TResult? Function(_GoogleLoginRequested value)? googleLoginRequested,
    TResult? Function(_Logout value)? logout,
    TResult? Function(_OnboardChild value)? onboardChild,
    TResult? Function(_ChildSelected value)? childSelected,
    TResult? Function(_RefreshProfile value)? refreshProfile,
  }) {
    return appStarted?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_AppStarted value)? appStarted,
    TResult Function(_Register value)? register,
    TResult Function(_Login value)? login,
    TResult Function(_GoogleLoginRequested value)? googleLoginRequested,
    TResult Function(_Logout value)? logout,
    TResult Function(_OnboardChild value)? onboardChild,
    TResult Function(_ChildSelected value)? childSelected,
    TResult Function(_RefreshProfile value)? refreshProfile,
    required TResult orElse(),
  }) {
    if (appStarted != null) {
      return appStarted(this);
    }
    return orElse();
  }
}

abstract class _AppStarted implements AuthEvent {
  const factory _AppStarted() = _$AppStartedImpl;
}

/// @nodoc
abstract class _$$RegisterImplCopyWith<$Res> {
  factory _$$RegisterImplCopyWith(
          _$RegisterImpl value, $Res Function(_$RegisterImpl) then) =
      __$$RegisterImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String email, String password, String name});
}

/// @nodoc
class __$$RegisterImplCopyWithImpl<$Res>
    extends _$AuthEventCopyWithImpl<$Res, _$RegisterImpl>
    implements _$$RegisterImplCopyWith<$Res> {
  __$$RegisterImplCopyWithImpl(
      _$RegisterImpl _value, $Res Function(_$RegisterImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? email = null,
    Object? password = null,
    Object? name = null,
  }) {
    return _then(_$RegisterImpl(
      email: null == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      password: null == password
          ? _value.password
          : password // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$RegisterImpl implements _Register {
  const _$RegisterImpl(
      {required this.email, required this.password, required this.name});

  @override
  final String email;
  @override
  final String password;
  @override
  final String name;

  @override
  String toString() {
    return 'AuthEvent.register(email: $email, password: $password, name: $name)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RegisterImpl &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.password, password) ||
                other.password == password) &&
            (identical(other.name, name) || other.name == name));
  }

  @override
  int get hashCode => Object.hash(runtimeType, email, password, name);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$RegisterImplCopyWith<_$RegisterImpl> get copyWith =>
      __$$RegisterImplCopyWithImpl<_$RegisterImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() appStarted,
    required TResult Function(String email, String password, String name)
        register,
    required TResult Function(String email, String password) login,
    required TResult Function() googleLoginRequested,
    required TResult Function() logout,
    required TResult Function(
            String childId, String name, int age, List<String> interests)
        onboardChild,
    required TResult Function(String childId) childSelected,
    required TResult Function() refreshProfile,
  }) {
    return register(email, password, name);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? appStarted,
    TResult? Function(String email, String password, String name)? register,
    TResult? Function(String email, String password)? login,
    TResult? Function()? googleLoginRequested,
    TResult? Function()? logout,
    TResult? Function(
            String childId, String name, int age, List<String> interests)?
        onboardChild,
    TResult? Function(String childId)? childSelected,
    TResult? Function()? refreshProfile,
  }) {
    return register?.call(email, password, name);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? appStarted,
    TResult Function(String email, String password, String name)? register,
    TResult Function(String email, String password)? login,
    TResult Function()? googleLoginRequested,
    TResult Function()? logout,
    TResult Function(
            String childId, String name, int age, List<String> interests)?
        onboardChild,
    TResult Function(String childId)? childSelected,
    TResult Function()? refreshProfile,
    required TResult orElse(),
  }) {
    if (register != null) {
      return register(email, password, name);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_AppStarted value) appStarted,
    required TResult Function(_Register value) register,
    required TResult Function(_Login value) login,
    required TResult Function(_GoogleLoginRequested value) googleLoginRequested,
    required TResult Function(_Logout value) logout,
    required TResult Function(_OnboardChild value) onboardChild,
    required TResult Function(_ChildSelected value) childSelected,
    required TResult Function(_RefreshProfile value) refreshProfile,
  }) {
    return register(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_AppStarted value)? appStarted,
    TResult? Function(_Register value)? register,
    TResult? Function(_Login value)? login,
    TResult? Function(_GoogleLoginRequested value)? googleLoginRequested,
    TResult? Function(_Logout value)? logout,
    TResult? Function(_OnboardChild value)? onboardChild,
    TResult? Function(_ChildSelected value)? childSelected,
    TResult? Function(_RefreshProfile value)? refreshProfile,
  }) {
    return register?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_AppStarted value)? appStarted,
    TResult Function(_Register value)? register,
    TResult Function(_Login value)? login,
    TResult Function(_GoogleLoginRequested value)? googleLoginRequested,
    TResult Function(_Logout value)? logout,
    TResult Function(_OnboardChild value)? onboardChild,
    TResult Function(_ChildSelected value)? childSelected,
    TResult Function(_RefreshProfile value)? refreshProfile,
    required TResult orElse(),
  }) {
    if (register != null) {
      return register(this);
    }
    return orElse();
  }
}

abstract class _Register implements AuthEvent {
  const factory _Register(
      {required final String email,
      required final String password,
      required final String name}) = _$RegisterImpl;

  String get email;
  String get password;
  String get name;
  @JsonKey(ignore: true)
  _$$RegisterImplCopyWith<_$RegisterImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$LoginImplCopyWith<$Res> {
  factory _$$LoginImplCopyWith(
          _$LoginImpl value, $Res Function(_$LoginImpl) then) =
      __$$LoginImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String email, String password});
}

/// @nodoc
class __$$LoginImplCopyWithImpl<$Res>
    extends _$AuthEventCopyWithImpl<$Res, _$LoginImpl>
    implements _$$LoginImplCopyWith<$Res> {
  __$$LoginImplCopyWithImpl(
      _$LoginImpl _value, $Res Function(_$LoginImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? email = null,
    Object? password = null,
  }) {
    return _then(_$LoginImpl(
      email: null == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      password: null == password
          ? _value.password
          : password // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$LoginImpl implements _Login {
  const _$LoginImpl({required this.email, required this.password});

  @override
  final String email;
  @override
  final String password;

  @override
  String toString() {
    return 'AuthEvent.login(email: $email, password: $password)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LoginImpl &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.password, password) ||
                other.password == password));
  }

  @override
  int get hashCode => Object.hash(runtimeType, email, password);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$LoginImplCopyWith<_$LoginImpl> get copyWith =>
      __$$LoginImplCopyWithImpl<_$LoginImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() appStarted,
    required TResult Function(String email, String password, String name)
        register,
    required TResult Function(String email, String password) login,
    required TResult Function() googleLoginRequested,
    required TResult Function() logout,
    required TResult Function(
            String childId, String name, int age, List<String> interests)
        onboardChild,
    required TResult Function(String childId) childSelected,
    required TResult Function() refreshProfile,
  }) {
    return login(email, password);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? appStarted,
    TResult? Function(String email, String password, String name)? register,
    TResult? Function(String email, String password)? login,
    TResult? Function()? googleLoginRequested,
    TResult? Function()? logout,
    TResult? Function(
            String childId, String name, int age, List<String> interests)?
        onboardChild,
    TResult? Function(String childId)? childSelected,
    TResult? Function()? refreshProfile,
  }) {
    return login?.call(email, password);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? appStarted,
    TResult Function(String email, String password, String name)? register,
    TResult Function(String email, String password)? login,
    TResult Function()? googleLoginRequested,
    TResult Function()? logout,
    TResult Function(
            String childId, String name, int age, List<String> interests)?
        onboardChild,
    TResult Function(String childId)? childSelected,
    TResult Function()? refreshProfile,
    required TResult orElse(),
  }) {
    if (login != null) {
      return login(email, password);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_AppStarted value) appStarted,
    required TResult Function(_Register value) register,
    required TResult Function(_Login value) login,
    required TResult Function(_GoogleLoginRequested value) googleLoginRequested,
    required TResult Function(_Logout value) logout,
    required TResult Function(_OnboardChild value) onboardChild,
    required TResult Function(_ChildSelected value) childSelected,
    required TResult Function(_RefreshProfile value) refreshProfile,
  }) {
    return login(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_AppStarted value)? appStarted,
    TResult? Function(_Register value)? register,
    TResult? Function(_Login value)? login,
    TResult? Function(_GoogleLoginRequested value)? googleLoginRequested,
    TResult? Function(_Logout value)? logout,
    TResult? Function(_OnboardChild value)? onboardChild,
    TResult? Function(_ChildSelected value)? childSelected,
    TResult? Function(_RefreshProfile value)? refreshProfile,
  }) {
    return login?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_AppStarted value)? appStarted,
    TResult Function(_Register value)? register,
    TResult Function(_Login value)? login,
    TResult Function(_GoogleLoginRequested value)? googleLoginRequested,
    TResult Function(_Logout value)? logout,
    TResult Function(_OnboardChild value)? onboardChild,
    TResult Function(_ChildSelected value)? childSelected,
    TResult Function(_RefreshProfile value)? refreshProfile,
    required TResult orElse(),
  }) {
    if (login != null) {
      return login(this);
    }
    return orElse();
  }
}

abstract class _Login implements AuthEvent {
  const factory _Login(
      {required final String email,
      required final String password}) = _$LoginImpl;

  String get email;
  String get password;
  @JsonKey(ignore: true)
  _$$LoginImplCopyWith<_$LoginImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$GoogleLoginRequestedImplCopyWith<$Res> {
  factory _$$GoogleLoginRequestedImplCopyWith(_$GoogleLoginRequestedImpl value,
          $Res Function(_$GoogleLoginRequestedImpl) then) =
      __$$GoogleLoginRequestedImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$GoogleLoginRequestedImplCopyWithImpl<$Res>
    extends _$AuthEventCopyWithImpl<$Res, _$GoogleLoginRequestedImpl>
    implements _$$GoogleLoginRequestedImplCopyWith<$Res> {
  __$$GoogleLoginRequestedImplCopyWithImpl(_$GoogleLoginRequestedImpl _value,
      $Res Function(_$GoogleLoginRequestedImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$GoogleLoginRequestedImpl implements _GoogleLoginRequested {
  const _$GoogleLoginRequestedImpl();

  @override
  String toString() {
    return 'AuthEvent.googleLoginRequested()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$GoogleLoginRequestedImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() appStarted,
    required TResult Function(String email, String password, String name)
        register,
    required TResult Function(String email, String password) login,
    required TResult Function() googleLoginRequested,
    required TResult Function() logout,
    required TResult Function(
            String childId, String name, int age, List<String> interests)
        onboardChild,
    required TResult Function(String childId) childSelected,
    required TResult Function() refreshProfile,
  }) {
    return googleLoginRequested();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? appStarted,
    TResult? Function(String email, String password, String name)? register,
    TResult? Function(String email, String password)? login,
    TResult? Function()? googleLoginRequested,
    TResult? Function()? logout,
    TResult? Function(
            String childId, String name, int age, List<String> interests)?
        onboardChild,
    TResult? Function(String childId)? childSelected,
    TResult? Function()? refreshProfile,
  }) {
    return googleLoginRequested?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? appStarted,
    TResult Function(String email, String password, String name)? register,
    TResult Function(String email, String password)? login,
    TResult Function()? googleLoginRequested,
    TResult Function()? logout,
    TResult Function(
            String childId, String name, int age, List<String> interests)?
        onboardChild,
    TResult Function(String childId)? childSelected,
    TResult Function()? refreshProfile,
    required TResult orElse(),
  }) {
    if (googleLoginRequested != null) {
      return googleLoginRequested();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_AppStarted value) appStarted,
    required TResult Function(_Register value) register,
    required TResult Function(_Login value) login,
    required TResult Function(_GoogleLoginRequested value) googleLoginRequested,
    required TResult Function(_Logout value) logout,
    required TResult Function(_OnboardChild value) onboardChild,
    required TResult Function(_ChildSelected value) childSelected,
    required TResult Function(_RefreshProfile value) refreshProfile,
  }) {
    return googleLoginRequested(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_AppStarted value)? appStarted,
    TResult? Function(_Register value)? register,
    TResult? Function(_Login value)? login,
    TResult? Function(_GoogleLoginRequested value)? googleLoginRequested,
    TResult? Function(_Logout value)? logout,
    TResult? Function(_OnboardChild value)? onboardChild,
    TResult? Function(_ChildSelected value)? childSelected,
    TResult? Function(_RefreshProfile value)? refreshProfile,
  }) {
    return googleLoginRequested?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_AppStarted value)? appStarted,
    TResult Function(_Register value)? register,
    TResult Function(_Login value)? login,
    TResult Function(_GoogleLoginRequested value)? googleLoginRequested,
    TResult Function(_Logout value)? logout,
    TResult Function(_OnboardChild value)? onboardChild,
    TResult Function(_ChildSelected value)? childSelected,
    TResult Function(_RefreshProfile value)? refreshProfile,
    required TResult orElse(),
  }) {
    if (googleLoginRequested != null) {
      return googleLoginRequested(this);
    }
    return orElse();
  }
}

abstract class _GoogleLoginRequested implements AuthEvent {
  const factory _GoogleLoginRequested() = _$GoogleLoginRequestedImpl;
}

/// @nodoc
abstract class _$$LogoutImplCopyWith<$Res> {
  factory _$$LogoutImplCopyWith(
          _$LogoutImpl value, $Res Function(_$LogoutImpl) then) =
      __$$LogoutImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$LogoutImplCopyWithImpl<$Res>
    extends _$AuthEventCopyWithImpl<$Res, _$LogoutImpl>
    implements _$$LogoutImplCopyWith<$Res> {
  __$$LogoutImplCopyWithImpl(
      _$LogoutImpl _value, $Res Function(_$LogoutImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$LogoutImpl implements _Logout {
  const _$LogoutImpl();

  @override
  String toString() {
    return 'AuthEvent.logout()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$LogoutImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() appStarted,
    required TResult Function(String email, String password, String name)
        register,
    required TResult Function(String email, String password) login,
    required TResult Function() googleLoginRequested,
    required TResult Function() logout,
    required TResult Function(
            String childId, String name, int age, List<String> interests)
        onboardChild,
    required TResult Function(String childId) childSelected,
    required TResult Function() refreshProfile,
  }) {
    return logout();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? appStarted,
    TResult? Function(String email, String password, String name)? register,
    TResult? Function(String email, String password)? login,
    TResult? Function()? googleLoginRequested,
    TResult? Function()? logout,
    TResult? Function(
            String childId, String name, int age, List<String> interests)?
        onboardChild,
    TResult? Function(String childId)? childSelected,
    TResult? Function()? refreshProfile,
  }) {
    return logout?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? appStarted,
    TResult Function(String email, String password, String name)? register,
    TResult Function(String email, String password)? login,
    TResult Function()? googleLoginRequested,
    TResult Function()? logout,
    TResult Function(
            String childId, String name, int age, List<String> interests)?
        onboardChild,
    TResult Function(String childId)? childSelected,
    TResult Function()? refreshProfile,
    required TResult orElse(),
  }) {
    if (logout != null) {
      return logout();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_AppStarted value) appStarted,
    required TResult Function(_Register value) register,
    required TResult Function(_Login value) login,
    required TResult Function(_GoogleLoginRequested value) googleLoginRequested,
    required TResult Function(_Logout value) logout,
    required TResult Function(_OnboardChild value) onboardChild,
    required TResult Function(_ChildSelected value) childSelected,
    required TResult Function(_RefreshProfile value) refreshProfile,
  }) {
    return logout(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_AppStarted value)? appStarted,
    TResult? Function(_Register value)? register,
    TResult? Function(_Login value)? login,
    TResult? Function(_GoogleLoginRequested value)? googleLoginRequested,
    TResult? Function(_Logout value)? logout,
    TResult? Function(_OnboardChild value)? onboardChild,
    TResult? Function(_ChildSelected value)? childSelected,
    TResult? Function(_RefreshProfile value)? refreshProfile,
  }) {
    return logout?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_AppStarted value)? appStarted,
    TResult Function(_Register value)? register,
    TResult Function(_Login value)? login,
    TResult Function(_GoogleLoginRequested value)? googleLoginRequested,
    TResult Function(_Logout value)? logout,
    TResult Function(_OnboardChild value)? onboardChild,
    TResult Function(_ChildSelected value)? childSelected,
    TResult Function(_RefreshProfile value)? refreshProfile,
    required TResult orElse(),
  }) {
    if (logout != null) {
      return logout(this);
    }
    return orElse();
  }
}

abstract class _Logout implements AuthEvent {
  const factory _Logout() = _$LogoutImpl;
}

/// @nodoc
abstract class _$$OnboardChildImplCopyWith<$Res> {
  factory _$$OnboardChildImplCopyWith(
          _$OnboardChildImpl value, $Res Function(_$OnboardChildImpl) then) =
      __$$OnboardChildImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String childId, String name, int age, List<String> interests});
}

/// @nodoc
class __$$OnboardChildImplCopyWithImpl<$Res>
    extends _$AuthEventCopyWithImpl<$Res, _$OnboardChildImpl>
    implements _$$OnboardChildImplCopyWith<$Res> {
  __$$OnboardChildImplCopyWithImpl(
      _$OnboardChildImpl _value, $Res Function(_$OnboardChildImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? childId = null,
    Object? name = null,
    Object? age = null,
    Object? interests = null,
  }) {
    return _then(_$OnboardChildImpl(
      childId: null == childId
          ? _value.childId
          : childId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      age: null == age
          ? _value.age
          : age // ignore: cast_nullable_to_non_nullable
              as int,
      interests: null == interests
          ? _value._interests
          : interests // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// @nodoc

class _$OnboardChildImpl implements _OnboardChild {
  const _$OnboardChildImpl(
      {required this.childId,
      required this.name,
      required this.age,
      required final List<String> interests})
      : _interests = interests;

  @override
  final String childId;
  @override
  final String name;
  @override
  final int age;
  final List<String> _interests;
  @override
  List<String> get interests {
    if (_interests is EqualUnmodifiableListView) return _interests;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_interests);
  }

  @override
  String toString() {
    return 'AuthEvent.onboardChild(childId: $childId, name: $name, age: $age, interests: $interests)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OnboardChildImpl &&
            (identical(other.childId, childId) || other.childId == childId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.age, age) || other.age == age) &&
            const DeepCollectionEquality()
                .equals(other._interests, _interests));
  }

  @override
  int get hashCode => Object.hash(runtimeType, childId, name, age,
      const DeepCollectionEquality().hash(_interests));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$OnboardChildImplCopyWith<_$OnboardChildImpl> get copyWith =>
      __$$OnboardChildImplCopyWithImpl<_$OnboardChildImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() appStarted,
    required TResult Function(String email, String password, String name)
        register,
    required TResult Function(String email, String password) login,
    required TResult Function() googleLoginRequested,
    required TResult Function() logout,
    required TResult Function(
            String childId, String name, int age, List<String> interests)
        onboardChild,
    required TResult Function(String childId) childSelected,
    required TResult Function() refreshProfile,
  }) {
    return onboardChild(childId, name, age, interests);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? appStarted,
    TResult? Function(String email, String password, String name)? register,
    TResult? Function(String email, String password)? login,
    TResult? Function()? googleLoginRequested,
    TResult? Function()? logout,
    TResult? Function(
            String childId, String name, int age, List<String> interests)?
        onboardChild,
    TResult? Function(String childId)? childSelected,
    TResult? Function()? refreshProfile,
  }) {
    return onboardChild?.call(childId, name, age, interests);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? appStarted,
    TResult Function(String email, String password, String name)? register,
    TResult Function(String email, String password)? login,
    TResult Function()? googleLoginRequested,
    TResult Function()? logout,
    TResult Function(
            String childId, String name, int age, List<String> interests)?
        onboardChild,
    TResult Function(String childId)? childSelected,
    TResult Function()? refreshProfile,
    required TResult orElse(),
  }) {
    if (onboardChild != null) {
      return onboardChild(childId, name, age, interests);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_AppStarted value) appStarted,
    required TResult Function(_Register value) register,
    required TResult Function(_Login value) login,
    required TResult Function(_GoogleLoginRequested value) googleLoginRequested,
    required TResult Function(_Logout value) logout,
    required TResult Function(_OnboardChild value) onboardChild,
    required TResult Function(_ChildSelected value) childSelected,
    required TResult Function(_RefreshProfile value) refreshProfile,
  }) {
    return onboardChild(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_AppStarted value)? appStarted,
    TResult? Function(_Register value)? register,
    TResult? Function(_Login value)? login,
    TResult? Function(_GoogleLoginRequested value)? googleLoginRequested,
    TResult? Function(_Logout value)? logout,
    TResult? Function(_OnboardChild value)? onboardChild,
    TResult? Function(_ChildSelected value)? childSelected,
    TResult? Function(_RefreshProfile value)? refreshProfile,
  }) {
    return onboardChild?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_AppStarted value)? appStarted,
    TResult Function(_Register value)? register,
    TResult Function(_Login value)? login,
    TResult Function(_GoogleLoginRequested value)? googleLoginRequested,
    TResult Function(_Logout value)? logout,
    TResult Function(_OnboardChild value)? onboardChild,
    TResult Function(_ChildSelected value)? childSelected,
    TResult Function(_RefreshProfile value)? refreshProfile,
    required TResult orElse(),
  }) {
    if (onboardChild != null) {
      return onboardChild(this);
    }
    return orElse();
  }
}

abstract class _OnboardChild implements AuthEvent {
  const factory _OnboardChild(
      {required final String childId,
      required final String name,
      required final int age,
      required final List<String> interests}) = _$OnboardChildImpl;

  String get childId;
  String get name;
  int get age;
  List<String> get interests;
  @JsonKey(ignore: true)
  _$$OnboardChildImplCopyWith<_$OnboardChildImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ChildSelectedImplCopyWith<$Res> {
  factory _$$ChildSelectedImplCopyWith(
          _$ChildSelectedImpl value, $Res Function(_$ChildSelectedImpl) then) =
      __$$ChildSelectedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String childId});
}

/// @nodoc
class __$$ChildSelectedImplCopyWithImpl<$Res>
    extends _$AuthEventCopyWithImpl<$Res, _$ChildSelectedImpl>
    implements _$$ChildSelectedImplCopyWith<$Res> {
  __$$ChildSelectedImplCopyWithImpl(
      _$ChildSelectedImpl _value, $Res Function(_$ChildSelectedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? childId = null,
  }) {
    return _then(_$ChildSelectedImpl(
      childId: null == childId
          ? _value.childId
          : childId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$ChildSelectedImpl implements _ChildSelected {
  const _$ChildSelectedImpl({required this.childId});

  @override
  final String childId;

  @override
  String toString() {
    return 'AuthEvent.childSelected(childId: $childId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ChildSelectedImpl &&
            (identical(other.childId, childId) || other.childId == childId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, childId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ChildSelectedImplCopyWith<_$ChildSelectedImpl> get copyWith =>
      __$$ChildSelectedImplCopyWithImpl<_$ChildSelectedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() appStarted,
    required TResult Function(String email, String password, String name)
        register,
    required TResult Function(String email, String password) login,
    required TResult Function() googleLoginRequested,
    required TResult Function() logout,
    required TResult Function(
            String childId, String name, int age, List<String> interests)
        onboardChild,
    required TResult Function(String childId) childSelected,
    required TResult Function() refreshProfile,
  }) {
    return childSelected(childId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? appStarted,
    TResult? Function(String email, String password, String name)? register,
    TResult? Function(String email, String password)? login,
    TResult? Function()? googleLoginRequested,
    TResult? Function()? logout,
    TResult? Function(
            String childId, String name, int age, List<String> interests)?
        onboardChild,
    TResult? Function(String childId)? childSelected,
    TResult? Function()? refreshProfile,
  }) {
    return childSelected?.call(childId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? appStarted,
    TResult Function(String email, String password, String name)? register,
    TResult Function(String email, String password)? login,
    TResult Function()? googleLoginRequested,
    TResult Function()? logout,
    TResult Function(
            String childId, String name, int age, List<String> interests)?
        onboardChild,
    TResult Function(String childId)? childSelected,
    TResult Function()? refreshProfile,
    required TResult orElse(),
  }) {
    if (childSelected != null) {
      return childSelected(childId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_AppStarted value) appStarted,
    required TResult Function(_Register value) register,
    required TResult Function(_Login value) login,
    required TResult Function(_GoogleLoginRequested value) googleLoginRequested,
    required TResult Function(_Logout value) logout,
    required TResult Function(_OnboardChild value) onboardChild,
    required TResult Function(_ChildSelected value) childSelected,
    required TResult Function(_RefreshProfile value) refreshProfile,
  }) {
    return childSelected(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_AppStarted value)? appStarted,
    TResult? Function(_Register value)? register,
    TResult? Function(_Login value)? login,
    TResult? Function(_GoogleLoginRequested value)? googleLoginRequested,
    TResult? Function(_Logout value)? logout,
    TResult? Function(_OnboardChild value)? onboardChild,
    TResult? Function(_ChildSelected value)? childSelected,
    TResult? Function(_RefreshProfile value)? refreshProfile,
  }) {
    return childSelected?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_AppStarted value)? appStarted,
    TResult Function(_Register value)? register,
    TResult Function(_Login value)? login,
    TResult Function(_GoogleLoginRequested value)? googleLoginRequested,
    TResult Function(_Logout value)? logout,
    TResult Function(_OnboardChild value)? onboardChild,
    TResult Function(_ChildSelected value)? childSelected,
    TResult Function(_RefreshProfile value)? refreshProfile,
    required TResult orElse(),
  }) {
    if (childSelected != null) {
      return childSelected(this);
    }
    return orElse();
  }
}

abstract class _ChildSelected implements AuthEvent {
  const factory _ChildSelected({required final String childId}) =
      _$ChildSelectedImpl;

  String get childId;
  @JsonKey(ignore: true)
  _$$ChildSelectedImplCopyWith<_$ChildSelectedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$RefreshProfileImplCopyWith<$Res> {
  factory _$$RefreshProfileImplCopyWith(_$RefreshProfileImpl value,
          $Res Function(_$RefreshProfileImpl) then) =
      __$$RefreshProfileImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$RefreshProfileImplCopyWithImpl<$Res>
    extends _$AuthEventCopyWithImpl<$Res, _$RefreshProfileImpl>
    implements _$$RefreshProfileImplCopyWith<$Res> {
  __$$RefreshProfileImplCopyWithImpl(
      _$RefreshProfileImpl _value, $Res Function(_$RefreshProfileImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$RefreshProfileImpl implements _RefreshProfile {
  const _$RefreshProfileImpl();

  @override
  String toString() {
    return 'AuthEvent.refreshProfile()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$RefreshProfileImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() appStarted,
    required TResult Function(String email, String password, String name)
        register,
    required TResult Function(String email, String password) login,
    required TResult Function() googleLoginRequested,
    required TResult Function() logout,
    required TResult Function(
            String childId, String name, int age, List<String> interests)
        onboardChild,
    required TResult Function(String childId) childSelected,
    required TResult Function() refreshProfile,
  }) {
    return refreshProfile();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? appStarted,
    TResult? Function(String email, String password, String name)? register,
    TResult? Function(String email, String password)? login,
    TResult? Function()? googleLoginRequested,
    TResult? Function()? logout,
    TResult? Function(
            String childId, String name, int age, List<String> interests)?
        onboardChild,
    TResult? Function(String childId)? childSelected,
    TResult? Function()? refreshProfile,
  }) {
    return refreshProfile?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? appStarted,
    TResult Function(String email, String password, String name)? register,
    TResult Function(String email, String password)? login,
    TResult Function()? googleLoginRequested,
    TResult Function()? logout,
    TResult Function(
            String childId, String name, int age, List<String> interests)?
        onboardChild,
    TResult Function(String childId)? childSelected,
    TResult Function()? refreshProfile,
    required TResult orElse(),
  }) {
    if (refreshProfile != null) {
      return refreshProfile();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_AppStarted value) appStarted,
    required TResult Function(_Register value) register,
    required TResult Function(_Login value) login,
    required TResult Function(_GoogleLoginRequested value) googleLoginRequested,
    required TResult Function(_Logout value) logout,
    required TResult Function(_OnboardChild value) onboardChild,
    required TResult Function(_ChildSelected value) childSelected,
    required TResult Function(_RefreshProfile value) refreshProfile,
  }) {
    return refreshProfile(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_AppStarted value)? appStarted,
    TResult? Function(_Register value)? register,
    TResult? Function(_Login value)? login,
    TResult? Function(_GoogleLoginRequested value)? googleLoginRequested,
    TResult? Function(_Logout value)? logout,
    TResult? Function(_OnboardChild value)? onboardChild,
    TResult? Function(_ChildSelected value)? childSelected,
    TResult? Function(_RefreshProfile value)? refreshProfile,
  }) {
    return refreshProfile?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_AppStarted value)? appStarted,
    TResult Function(_Register value)? register,
    TResult Function(_Login value)? login,
    TResult Function(_GoogleLoginRequested value)? googleLoginRequested,
    TResult Function(_Logout value)? logout,
    TResult Function(_OnboardChild value)? onboardChild,
    TResult Function(_ChildSelected value)? childSelected,
    TResult Function(_RefreshProfile value)? refreshProfile,
    required TResult orElse(),
  }) {
    if (refreshProfile != null) {
      return refreshProfile(this);
    }
    return orElse();
  }
}

abstract class _RefreshProfile implements AuthEvent {
  const factory _RefreshProfile() = _$RefreshProfileImpl;
}

/// @nodoc
mixin _$AuthState {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function() unauthenticated,
    required TResult Function(AppUser user) onboardingRequired,
    required TResult Function(
            AppUser user, List<ChildProfile> children, String selectedChildId)
        authenticated,
    required TResult Function(String message) error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function()? unauthenticated,
    TResult? Function(AppUser user)? onboardingRequired,
    TResult? Function(
            AppUser user, List<ChildProfile> children, String selectedChildId)?
        authenticated,
    TResult? Function(String message)? error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function()? unauthenticated,
    TResult Function(AppUser user)? onboardingRequired,
    TResult Function(
            AppUser user, List<ChildProfile> children, String selectedChildId)?
        authenticated,
    TResult Function(String message)? error,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Loading value) loading,
    required TResult Function(_Unauthenticated value) unauthenticated,
    required TResult Function(_OnboardingRequired value) onboardingRequired,
    required TResult Function(_Authenticated value) authenticated,
    required TResult Function(_Error value) error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Unauthenticated value)? unauthenticated,
    TResult? Function(_OnboardingRequired value)? onboardingRequired,
    TResult? Function(_Authenticated value)? authenticated,
    TResult? Function(_Error value)? error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Unauthenticated value)? unauthenticated,
    TResult Function(_OnboardingRequired value)? onboardingRequired,
    TResult Function(_Authenticated value)? authenticated,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AuthStateCopyWith<$Res> {
  factory $AuthStateCopyWith(AuthState value, $Res Function(AuthState) then) =
      _$AuthStateCopyWithImpl<$Res, AuthState>;
}

/// @nodoc
class _$AuthStateCopyWithImpl<$Res, $Val extends AuthState>
    implements $AuthStateCopyWith<$Res> {
  _$AuthStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;
}

/// @nodoc
abstract class _$$InitialImplCopyWith<$Res> {
  factory _$$InitialImplCopyWith(
          _$InitialImpl value, $Res Function(_$InitialImpl) then) =
      __$$InitialImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$InitialImplCopyWithImpl<$Res>
    extends _$AuthStateCopyWithImpl<$Res, _$InitialImpl>
    implements _$$InitialImplCopyWith<$Res> {
  __$$InitialImplCopyWithImpl(
      _$InitialImpl _value, $Res Function(_$InitialImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$InitialImpl implements _Initial {
  const _$InitialImpl();

  @override
  String toString() {
    return 'AuthState.initial()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$InitialImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function() unauthenticated,
    required TResult Function(AppUser user) onboardingRequired,
    required TResult Function(
            AppUser user, List<ChildProfile> children, String selectedChildId)
        authenticated,
    required TResult Function(String message) error,
  }) {
    return initial();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function()? unauthenticated,
    TResult? Function(AppUser user)? onboardingRequired,
    TResult? Function(
            AppUser user, List<ChildProfile> children, String selectedChildId)?
        authenticated,
    TResult? Function(String message)? error,
  }) {
    return initial?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function()? unauthenticated,
    TResult Function(AppUser user)? onboardingRequired,
    TResult Function(
            AppUser user, List<ChildProfile> children, String selectedChildId)?
        authenticated,
    TResult Function(String message)? error,
    required TResult orElse(),
  }) {
    if (initial != null) {
      return initial();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Loading value) loading,
    required TResult Function(_Unauthenticated value) unauthenticated,
    required TResult Function(_OnboardingRequired value) onboardingRequired,
    required TResult Function(_Authenticated value) authenticated,
    required TResult Function(_Error value) error,
  }) {
    return initial(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Unauthenticated value)? unauthenticated,
    TResult? Function(_OnboardingRequired value)? onboardingRequired,
    TResult? Function(_Authenticated value)? authenticated,
    TResult? Function(_Error value)? error,
  }) {
    return initial?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Unauthenticated value)? unauthenticated,
    TResult Function(_OnboardingRequired value)? onboardingRequired,
    TResult Function(_Authenticated value)? authenticated,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (initial != null) {
      return initial(this);
    }
    return orElse();
  }
}

abstract class _Initial implements AuthState {
  const factory _Initial() = _$InitialImpl;
}

/// @nodoc
abstract class _$$LoadingImplCopyWith<$Res> {
  factory _$$LoadingImplCopyWith(
          _$LoadingImpl value, $Res Function(_$LoadingImpl) then) =
      __$$LoadingImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$LoadingImplCopyWithImpl<$Res>
    extends _$AuthStateCopyWithImpl<$Res, _$LoadingImpl>
    implements _$$LoadingImplCopyWith<$Res> {
  __$$LoadingImplCopyWithImpl(
      _$LoadingImpl _value, $Res Function(_$LoadingImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$LoadingImpl implements _Loading {
  const _$LoadingImpl();

  @override
  String toString() {
    return 'AuthState.loading()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$LoadingImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function() unauthenticated,
    required TResult Function(AppUser user) onboardingRequired,
    required TResult Function(
            AppUser user, List<ChildProfile> children, String selectedChildId)
        authenticated,
    required TResult Function(String message) error,
  }) {
    return loading();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function()? unauthenticated,
    TResult? Function(AppUser user)? onboardingRequired,
    TResult? Function(
            AppUser user, List<ChildProfile> children, String selectedChildId)?
        authenticated,
    TResult? Function(String message)? error,
  }) {
    return loading?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function()? unauthenticated,
    TResult Function(AppUser user)? onboardingRequired,
    TResult Function(
            AppUser user, List<ChildProfile> children, String selectedChildId)?
        authenticated,
    TResult Function(String message)? error,
    required TResult orElse(),
  }) {
    if (loading != null) {
      return loading();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Loading value) loading,
    required TResult Function(_Unauthenticated value) unauthenticated,
    required TResult Function(_OnboardingRequired value) onboardingRequired,
    required TResult Function(_Authenticated value) authenticated,
    required TResult Function(_Error value) error,
  }) {
    return loading(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Unauthenticated value)? unauthenticated,
    TResult? Function(_OnboardingRequired value)? onboardingRequired,
    TResult? Function(_Authenticated value)? authenticated,
    TResult? Function(_Error value)? error,
  }) {
    return loading?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Unauthenticated value)? unauthenticated,
    TResult Function(_OnboardingRequired value)? onboardingRequired,
    TResult Function(_Authenticated value)? authenticated,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (loading != null) {
      return loading(this);
    }
    return orElse();
  }
}

abstract class _Loading implements AuthState {
  const factory _Loading() = _$LoadingImpl;
}

/// @nodoc
abstract class _$$UnauthenticatedImplCopyWith<$Res> {
  factory _$$UnauthenticatedImplCopyWith(_$UnauthenticatedImpl value,
          $Res Function(_$UnauthenticatedImpl) then) =
      __$$UnauthenticatedImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$UnauthenticatedImplCopyWithImpl<$Res>
    extends _$AuthStateCopyWithImpl<$Res, _$UnauthenticatedImpl>
    implements _$$UnauthenticatedImplCopyWith<$Res> {
  __$$UnauthenticatedImplCopyWithImpl(
      _$UnauthenticatedImpl _value, $Res Function(_$UnauthenticatedImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$UnauthenticatedImpl implements _Unauthenticated {
  const _$UnauthenticatedImpl();

  @override
  String toString() {
    return 'AuthState.unauthenticated()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$UnauthenticatedImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function() unauthenticated,
    required TResult Function(AppUser user) onboardingRequired,
    required TResult Function(
            AppUser user, List<ChildProfile> children, String selectedChildId)
        authenticated,
    required TResult Function(String message) error,
  }) {
    return unauthenticated();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function()? unauthenticated,
    TResult? Function(AppUser user)? onboardingRequired,
    TResult? Function(
            AppUser user, List<ChildProfile> children, String selectedChildId)?
        authenticated,
    TResult? Function(String message)? error,
  }) {
    return unauthenticated?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function()? unauthenticated,
    TResult Function(AppUser user)? onboardingRequired,
    TResult Function(
            AppUser user, List<ChildProfile> children, String selectedChildId)?
        authenticated,
    TResult Function(String message)? error,
    required TResult orElse(),
  }) {
    if (unauthenticated != null) {
      return unauthenticated();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Loading value) loading,
    required TResult Function(_Unauthenticated value) unauthenticated,
    required TResult Function(_OnboardingRequired value) onboardingRequired,
    required TResult Function(_Authenticated value) authenticated,
    required TResult Function(_Error value) error,
  }) {
    return unauthenticated(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Unauthenticated value)? unauthenticated,
    TResult? Function(_OnboardingRequired value)? onboardingRequired,
    TResult? Function(_Authenticated value)? authenticated,
    TResult? Function(_Error value)? error,
  }) {
    return unauthenticated?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Unauthenticated value)? unauthenticated,
    TResult Function(_OnboardingRequired value)? onboardingRequired,
    TResult Function(_Authenticated value)? authenticated,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (unauthenticated != null) {
      return unauthenticated(this);
    }
    return orElse();
  }
}

abstract class _Unauthenticated implements AuthState {
  const factory _Unauthenticated() = _$UnauthenticatedImpl;
}

/// @nodoc
abstract class _$$OnboardingRequiredImplCopyWith<$Res> {
  factory _$$OnboardingRequiredImplCopyWith(_$OnboardingRequiredImpl value,
          $Res Function(_$OnboardingRequiredImpl) then) =
      __$$OnboardingRequiredImplCopyWithImpl<$Res>;
  @useResult
  $Res call({AppUser user});
}

/// @nodoc
class __$$OnboardingRequiredImplCopyWithImpl<$Res>
    extends _$AuthStateCopyWithImpl<$Res, _$OnboardingRequiredImpl>
    implements _$$OnboardingRequiredImplCopyWith<$Res> {
  __$$OnboardingRequiredImplCopyWithImpl(_$OnboardingRequiredImpl _value,
      $Res Function(_$OnboardingRequiredImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? user = null,
  }) {
    return _then(_$OnboardingRequiredImpl(
      user: null == user
          ? _value.user
          : user // ignore: cast_nullable_to_non_nullable
              as AppUser,
    ));
  }
}

/// @nodoc

class _$OnboardingRequiredImpl implements _OnboardingRequired {
  const _$OnboardingRequiredImpl({required this.user});

  @override
  final AppUser user;

  @override
  String toString() {
    return 'AuthState.onboardingRequired(user: $user)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OnboardingRequiredImpl &&
            (identical(other.user, user) || other.user == user));
  }

  @override
  int get hashCode => Object.hash(runtimeType, user);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$OnboardingRequiredImplCopyWith<_$OnboardingRequiredImpl> get copyWith =>
      __$$OnboardingRequiredImplCopyWithImpl<_$OnboardingRequiredImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function() unauthenticated,
    required TResult Function(AppUser user) onboardingRequired,
    required TResult Function(
            AppUser user, List<ChildProfile> children, String selectedChildId)
        authenticated,
    required TResult Function(String message) error,
  }) {
    return onboardingRequired(user);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function()? unauthenticated,
    TResult? Function(AppUser user)? onboardingRequired,
    TResult? Function(
            AppUser user, List<ChildProfile> children, String selectedChildId)?
        authenticated,
    TResult? Function(String message)? error,
  }) {
    return onboardingRequired?.call(user);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function()? unauthenticated,
    TResult Function(AppUser user)? onboardingRequired,
    TResult Function(
            AppUser user, List<ChildProfile> children, String selectedChildId)?
        authenticated,
    TResult Function(String message)? error,
    required TResult orElse(),
  }) {
    if (onboardingRequired != null) {
      return onboardingRequired(user);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Loading value) loading,
    required TResult Function(_Unauthenticated value) unauthenticated,
    required TResult Function(_OnboardingRequired value) onboardingRequired,
    required TResult Function(_Authenticated value) authenticated,
    required TResult Function(_Error value) error,
  }) {
    return onboardingRequired(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Unauthenticated value)? unauthenticated,
    TResult? Function(_OnboardingRequired value)? onboardingRequired,
    TResult? Function(_Authenticated value)? authenticated,
    TResult? Function(_Error value)? error,
  }) {
    return onboardingRequired?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Unauthenticated value)? unauthenticated,
    TResult Function(_OnboardingRequired value)? onboardingRequired,
    TResult Function(_Authenticated value)? authenticated,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (onboardingRequired != null) {
      return onboardingRequired(this);
    }
    return orElse();
  }
}

abstract class _OnboardingRequired implements AuthState {
  const factory _OnboardingRequired({required final AppUser user}) =
      _$OnboardingRequiredImpl;

  AppUser get user;
  @JsonKey(ignore: true)
  _$$OnboardingRequiredImplCopyWith<_$OnboardingRequiredImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$AuthenticatedImplCopyWith<$Res> {
  factory _$$AuthenticatedImplCopyWith(
          _$AuthenticatedImpl value, $Res Function(_$AuthenticatedImpl) then) =
      __$$AuthenticatedImplCopyWithImpl<$Res>;
  @useResult
  $Res call(
      {AppUser user, List<ChildProfile> children, String selectedChildId});
}

/// @nodoc
class __$$AuthenticatedImplCopyWithImpl<$Res>
    extends _$AuthStateCopyWithImpl<$Res, _$AuthenticatedImpl>
    implements _$$AuthenticatedImplCopyWith<$Res> {
  __$$AuthenticatedImplCopyWithImpl(
      _$AuthenticatedImpl _value, $Res Function(_$AuthenticatedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? user = null,
    Object? children = null,
    Object? selectedChildId = null,
  }) {
    return _then(_$AuthenticatedImpl(
      user: null == user
          ? _value.user
          : user // ignore: cast_nullable_to_non_nullable
              as AppUser,
      children: null == children
          ? _value._children
          : children // ignore: cast_nullable_to_non_nullable
              as List<ChildProfile>,
      selectedChildId: null == selectedChildId
          ? _value.selectedChildId
          : selectedChildId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$AuthenticatedImpl implements _Authenticated {
  const _$AuthenticatedImpl(
      {required this.user,
      required final List<ChildProfile> children,
      required this.selectedChildId})
      : _children = children;

  @override
  final AppUser user;
  final List<ChildProfile> _children;
  @override
  List<ChildProfile> get children {
    if (_children is EqualUnmodifiableListView) return _children;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_children);
  }

  @override
  final String selectedChildId;

  @override
  String toString() {
    return 'AuthState.authenticated(user: $user, children: $children, selectedChildId: $selectedChildId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AuthenticatedImpl &&
            (identical(other.user, user) || other.user == user) &&
            const DeepCollectionEquality().equals(other._children, _children) &&
            (identical(other.selectedChildId, selectedChildId) ||
                other.selectedChildId == selectedChildId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, user,
      const DeepCollectionEquality().hash(_children), selectedChildId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$AuthenticatedImplCopyWith<_$AuthenticatedImpl> get copyWith =>
      __$$AuthenticatedImplCopyWithImpl<_$AuthenticatedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function() unauthenticated,
    required TResult Function(AppUser user) onboardingRequired,
    required TResult Function(
            AppUser user, List<ChildProfile> children, String selectedChildId)
        authenticated,
    required TResult Function(String message) error,
  }) {
    return authenticated(user, children, selectedChildId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function()? unauthenticated,
    TResult? Function(AppUser user)? onboardingRequired,
    TResult? Function(
            AppUser user, List<ChildProfile> children, String selectedChildId)?
        authenticated,
    TResult? Function(String message)? error,
  }) {
    return authenticated?.call(user, children, selectedChildId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function()? unauthenticated,
    TResult Function(AppUser user)? onboardingRequired,
    TResult Function(
            AppUser user, List<ChildProfile> children, String selectedChildId)?
        authenticated,
    TResult Function(String message)? error,
    required TResult orElse(),
  }) {
    if (authenticated != null) {
      return authenticated(user, children, selectedChildId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Loading value) loading,
    required TResult Function(_Unauthenticated value) unauthenticated,
    required TResult Function(_OnboardingRequired value) onboardingRequired,
    required TResult Function(_Authenticated value) authenticated,
    required TResult Function(_Error value) error,
  }) {
    return authenticated(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Unauthenticated value)? unauthenticated,
    TResult? Function(_OnboardingRequired value)? onboardingRequired,
    TResult? Function(_Authenticated value)? authenticated,
    TResult? Function(_Error value)? error,
  }) {
    return authenticated?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Unauthenticated value)? unauthenticated,
    TResult Function(_OnboardingRequired value)? onboardingRequired,
    TResult Function(_Authenticated value)? authenticated,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (authenticated != null) {
      return authenticated(this);
    }
    return orElse();
  }
}

abstract class _Authenticated implements AuthState {
  const factory _Authenticated(
      {required final AppUser user,
      required final List<ChildProfile> children,
      required final String selectedChildId}) = _$AuthenticatedImpl;

  AppUser get user;
  List<ChildProfile> get children;
  String get selectedChildId;
  @JsonKey(ignore: true)
  _$$AuthenticatedImplCopyWith<_$AuthenticatedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ErrorImplCopyWith<$Res> {
  factory _$$ErrorImplCopyWith(
          _$ErrorImpl value, $Res Function(_$ErrorImpl) then) =
      __$$ErrorImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String message});
}

/// @nodoc
class __$$ErrorImplCopyWithImpl<$Res>
    extends _$AuthStateCopyWithImpl<$Res, _$ErrorImpl>
    implements _$$ErrorImplCopyWith<$Res> {
  __$$ErrorImplCopyWithImpl(
      _$ErrorImpl _value, $Res Function(_$ErrorImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = null,
  }) {
    return _then(_$ErrorImpl(
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$ErrorImpl implements _Error {
  const _$ErrorImpl({required this.message});

  @override
  final String message;

  @override
  String toString() {
    return 'AuthState.error(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ErrorImpl &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ErrorImplCopyWith<_$ErrorImpl> get copyWith =>
      __$$ErrorImplCopyWithImpl<_$ErrorImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function() unauthenticated,
    required TResult Function(AppUser user) onboardingRequired,
    required TResult Function(
            AppUser user, List<ChildProfile> children, String selectedChildId)
        authenticated,
    required TResult Function(String message) error,
  }) {
    return error(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function()? unauthenticated,
    TResult? Function(AppUser user)? onboardingRequired,
    TResult? Function(
            AppUser user, List<ChildProfile> children, String selectedChildId)?
        authenticated,
    TResult? Function(String message)? error,
  }) {
    return error?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function()? unauthenticated,
    TResult Function(AppUser user)? onboardingRequired,
    TResult Function(
            AppUser user, List<ChildProfile> children, String selectedChildId)?
        authenticated,
    TResult Function(String message)? error,
    required TResult orElse(),
  }) {
    if (error != null) {
      return error(message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Loading value) loading,
    required TResult Function(_Unauthenticated value) unauthenticated,
    required TResult Function(_OnboardingRequired value) onboardingRequired,
    required TResult Function(_Authenticated value) authenticated,
    required TResult Function(_Error value) error,
  }) {
    return error(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Unauthenticated value)? unauthenticated,
    TResult? Function(_OnboardingRequired value)? onboardingRequired,
    TResult? Function(_Authenticated value)? authenticated,
    TResult? Function(_Error value)? error,
  }) {
    return error?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Unauthenticated value)? unauthenticated,
    TResult Function(_OnboardingRequired value)? onboardingRequired,
    TResult Function(_Authenticated value)? authenticated,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (error != null) {
      return error(this);
    }
    return orElse();
  }
}

abstract class _Error implements AuthState {
  const factory _Error({required final String message}) = _$ErrorImpl;

  String get message;
  @JsonKey(ignore: true)
  _$$ErrorImplCopyWith<_$ErrorImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
