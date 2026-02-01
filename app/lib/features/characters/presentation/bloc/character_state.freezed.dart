// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'character_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$CharacterState {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(
            List<Character> characters, String? selectedCharacterId)
        loaded,
    required TResult Function(List<Character> characters, String characterId)
        selecting,
    required TResult Function(
            List<Character> characters, Character selectedCharacter)
        selected,
    required TResult Function(String message, List<Character>? cachedCharacters)
        error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(List<Character> characters, String? selectedCharacterId)?
        loaded,
    TResult? Function(List<Character> characters, String characterId)?
        selecting,
    TResult? Function(List<Character> characters, Character selectedCharacter)?
        selected,
    TResult? Function(String message, List<Character>? cachedCharacters)? error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(List<Character> characters, String? selectedCharacterId)?
        loaded,
    TResult Function(List<Character> characters, String characterId)? selecting,
    TResult Function(List<Character> characters, Character selectedCharacter)?
        selected,
    TResult Function(String message, List<Character>? cachedCharacters)? error,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Loading value) loading,
    required TResult Function(_Loaded value) loaded,
    required TResult Function(_Selecting value) selecting,
    required TResult Function(_Selected value) selected,
    required TResult Function(_Error value) error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Loaded value)? loaded,
    TResult? Function(_Selecting value)? selecting,
    TResult? Function(_Selected value)? selected,
    TResult? Function(_Error value)? error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Loaded value)? loaded,
    TResult Function(_Selecting value)? selecting,
    TResult Function(_Selected value)? selected,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CharacterStateCopyWith<$Res> {
  factory $CharacterStateCopyWith(
          CharacterState value, $Res Function(CharacterState) then) =
      _$CharacterStateCopyWithImpl<$Res, CharacterState>;
}

/// @nodoc
class _$CharacterStateCopyWithImpl<$Res, $Val extends CharacterState>
    implements $CharacterStateCopyWith<$Res> {
  _$CharacterStateCopyWithImpl(this._value, this._then);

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
    extends _$CharacterStateCopyWithImpl<$Res, _$InitialImpl>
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
    return 'CharacterState.initial()';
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
    required TResult Function(
            List<Character> characters, String? selectedCharacterId)
        loaded,
    required TResult Function(List<Character> characters, String characterId)
        selecting,
    required TResult Function(
            List<Character> characters, Character selectedCharacter)
        selected,
    required TResult Function(String message, List<Character>? cachedCharacters)
        error,
  }) {
    return initial();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(List<Character> characters, String? selectedCharacterId)?
        loaded,
    TResult? Function(List<Character> characters, String characterId)?
        selecting,
    TResult? Function(List<Character> characters, Character selectedCharacter)?
        selected,
    TResult? Function(String message, List<Character>? cachedCharacters)? error,
  }) {
    return initial?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(List<Character> characters, String? selectedCharacterId)?
        loaded,
    TResult Function(List<Character> characters, String characterId)? selecting,
    TResult Function(List<Character> characters, Character selectedCharacter)?
        selected,
    TResult Function(String message, List<Character>? cachedCharacters)? error,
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
    required TResult Function(_Loaded value) loaded,
    required TResult Function(_Selecting value) selecting,
    required TResult Function(_Selected value) selected,
    required TResult Function(_Error value) error,
  }) {
    return initial(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Loaded value)? loaded,
    TResult? Function(_Selecting value)? selecting,
    TResult? Function(_Selected value)? selected,
    TResult? Function(_Error value)? error,
  }) {
    return initial?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Loaded value)? loaded,
    TResult Function(_Selecting value)? selecting,
    TResult Function(_Selected value)? selected,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (initial != null) {
      return initial(this);
    }
    return orElse();
  }
}

abstract class _Initial implements CharacterState {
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
    extends _$CharacterStateCopyWithImpl<$Res, _$LoadingImpl>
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
    return 'CharacterState.loading()';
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
    required TResult Function(
            List<Character> characters, String? selectedCharacterId)
        loaded,
    required TResult Function(List<Character> characters, String characterId)
        selecting,
    required TResult Function(
            List<Character> characters, Character selectedCharacter)
        selected,
    required TResult Function(String message, List<Character>? cachedCharacters)
        error,
  }) {
    return loading();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(List<Character> characters, String? selectedCharacterId)?
        loaded,
    TResult? Function(List<Character> characters, String characterId)?
        selecting,
    TResult? Function(List<Character> characters, Character selectedCharacter)?
        selected,
    TResult? Function(String message, List<Character>? cachedCharacters)? error,
  }) {
    return loading?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(List<Character> characters, String? selectedCharacterId)?
        loaded,
    TResult Function(List<Character> characters, String characterId)? selecting,
    TResult Function(List<Character> characters, Character selectedCharacter)?
        selected,
    TResult Function(String message, List<Character>? cachedCharacters)? error,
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
    required TResult Function(_Loaded value) loaded,
    required TResult Function(_Selecting value) selecting,
    required TResult Function(_Selected value) selected,
    required TResult Function(_Error value) error,
  }) {
    return loading(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Loaded value)? loaded,
    TResult? Function(_Selecting value)? selecting,
    TResult? Function(_Selected value)? selected,
    TResult? Function(_Error value)? error,
  }) {
    return loading?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Loaded value)? loaded,
    TResult Function(_Selecting value)? selecting,
    TResult Function(_Selected value)? selected,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (loading != null) {
      return loading(this);
    }
    return orElse();
  }
}

abstract class _Loading implements CharacterState {
  const factory _Loading() = _$LoadingImpl;
}

/// @nodoc
abstract class _$$LoadedImplCopyWith<$Res> {
  factory _$$LoadedImplCopyWith(
          _$LoadedImpl value, $Res Function(_$LoadedImpl) then) =
      __$$LoadedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({List<Character> characters, String? selectedCharacterId});
}

/// @nodoc
class __$$LoadedImplCopyWithImpl<$Res>
    extends _$CharacterStateCopyWithImpl<$Res, _$LoadedImpl>
    implements _$$LoadedImplCopyWith<$Res> {
  __$$LoadedImplCopyWithImpl(
      _$LoadedImpl _value, $Res Function(_$LoadedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? characters = null,
    Object? selectedCharacterId = freezed,
  }) {
    return _then(_$LoadedImpl(
      characters: null == characters
          ? _value._characters
          : characters // ignore: cast_nullable_to_non_nullable
              as List<Character>,
      selectedCharacterId: freezed == selectedCharacterId
          ? _value.selectedCharacterId
          : selectedCharacterId // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$LoadedImpl implements _Loaded {
  const _$LoadedImpl(
      {required final List<Character> characters, this.selectedCharacterId})
      : _characters = characters;

  final List<Character> _characters;
  @override
  List<Character> get characters {
    if (_characters is EqualUnmodifiableListView) return _characters;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_characters);
  }

  @override
  final String? selectedCharacterId;

  @override
  String toString() {
    return 'CharacterState.loaded(characters: $characters, selectedCharacterId: $selectedCharacterId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LoadedImpl &&
            const DeepCollectionEquality()
                .equals(other._characters, _characters) &&
            (identical(other.selectedCharacterId, selectedCharacterId) ||
                other.selectedCharacterId == selectedCharacterId));
  }

  @override
  int get hashCode => Object.hash(runtimeType,
      const DeepCollectionEquality().hash(_characters), selectedCharacterId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$LoadedImplCopyWith<_$LoadedImpl> get copyWith =>
      __$$LoadedImplCopyWithImpl<_$LoadedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(
            List<Character> characters, String? selectedCharacterId)
        loaded,
    required TResult Function(List<Character> characters, String characterId)
        selecting,
    required TResult Function(
            List<Character> characters, Character selectedCharacter)
        selected,
    required TResult Function(String message, List<Character>? cachedCharacters)
        error,
  }) {
    return loaded(characters, selectedCharacterId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(List<Character> characters, String? selectedCharacterId)?
        loaded,
    TResult? Function(List<Character> characters, String characterId)?
        selecting,
    TResult? Function(List<Character> characters, Character selectedCharacter)?
        selected,
    TResult? Function(String message, List<Character>? cachedCharacters)? error,
  }) {
    return loaded?.call(characters, selectedCharacterId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(List<Character> characters, String? selectedCharacterId)?
        loaded,
    TResult Function(List<Character> characters, String characterId)? selecting,
    TResult Function(List<Character> characters, Character selectedCharacter)?
        selected,
    TResult Function(String message, List<Character>? cachedCharacters)? error,
    required TResult orElse(),
  }) {
    if (loaded != null) {
      return loaded(characters, selectedCharacterId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Loading value) loading,
    required TResult Function(_Loaded value) loaded,
    required TResult Function(_Selecting value) selecting,
    required TResult Function(_Selected value) selected,
    required TResult Function(_Error value) error,
  }) {
    return loaded(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Loaded value)? loaded,
    TResult? Function(_Selecting value)? selecting,
    TResult? Function(_Selected value)? selected,
    TResult? Function(_Error value)? error,
  }) {
    return loaded?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Loaded value)? loaded,
    TResult Function(_Selecting value)? selecting,
    TResult Function(_Selected value)? selected,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (loaded != null) {
      return loaded(this);
    }
    return orElse();
  }
}

abstract class _Loaded implements CharacterState {
  const factory _Loaded(
      {required final List<Character> characters,
      final String? selectedCharacterId}) = _$LoadedImpl;

  List<Character> get characters;
  String? get selectedCharacterId;
  @JsonKey(ignore: true)
  _$$LoadedImplCopyWith<_$LoadedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$SelectingImplCopyWith<$Res> {
  factory _$$SelectingImplCopyWith(
          _$SelectingImpl value, $Res Function(_$SelectingImpl) then) =
      __$$SelectingImplCopyWithImpl<$Res>;
  @useResult
  $Res call({List<Character> characters, String characterId});
}

/// @nodoc
class __$$SelectingImplCopyWithImpl<$Res>
    extends _$CharacterStateCopyWithImpl<$Res, _$SelectingImpl>
    implements _$$SelectingImplCopyWith<$Res> {
  __$$SelectingImplCopyWithImpl(
      _$SelectingImpl _value, $Res Function(_$SelectingImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? characters = null,
    Object? characterId = null,
  }) {
    return _then(_$SelectingImpl(
      characters: null == characters
          ? _value._characters
          : characters // ignore: cast_nullable_to_non_nullable
              as List<Character>,
      characterId: null == characterId
          ? _value.characterId
          : characterId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$SelectingImpl implements _Selecting {
  const _$SelectingImpl(
      {required final List<Character> characters, required this.characterId})
      : _characters = characters;

  final List<Character> _characters;
  @override
  List<Character> get characters {
    if (_characters is EqualUnmodifiableListView) return _characters;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_characters);
  }

  @override
  final String characterId;

  @override
  String toString() {
    return 'CharacterState.selecting(characters: $characters, characterId: $characterId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SelectingImpl &&
            const DeepCollectionEquality()
                .equals(other._characters, _characters) &&
            (identical(other.characterId, characterId) ||
                other.characterId == characterId));
  }

  @override
  int get hashCode => Object.hash(runtimeType,
      const DeepCollectionEquality().hash(_characters), characterId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SelectingImplCopyWith<_$SelectingImpl> get copyWith =>
      __$$SelectingImplCopyWithImpl<_$SelectingImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(
            List<Character> characters, String? selectedCharacterId)
        loaded,
    required TResult Function(List<Character> characters, String characterId)
        selecting,
    required TResult Function(
            List<Character> characters, Character selectedCharacter)
        selected,
    required TResult Function(String message, List<Character>? cachedCharacters)
        error,
  }) {
    return selecting(characters, characterId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(List<Character> characters, String? selectedCharacterId)?
        loaded,
    TResult? Function(List<Character> characters, String characterId)?
        selecting,
    TResult? Function(List<Character> characters, Character selectedCharacter)?
        selected,
    TResult? Function(String message, List<Character>? cachedCharacters)? error,
  }) {
    return selecting?.call(characters, characterId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(List<Character> characters, String? selectedCharacterId)?
        loaded,
    TResult Function(List<Character> characters, String characterId)? selecting,
    TResult Function(List<Character> characters, Character selectedCharacter)?
        selected,
    TResult Function(String message, List<Character>? cachedCharacters)? error,
    required TResult orElse(),
  }) {
    if (selecting != null) {
      return selecting(characters, characterId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Loading value) loading,
    required TResult Function(_Loaded value) loaded,
    required TResult Function(_Selecting value) selecting,
    required TResult Function(_Selected value) selected,
    required TResult Function(_Error value) error,
  }) {
    return selecting(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Loaded value)? loaded,
    TResult? Function(_Selecting value)? selecting,
    TResult? Function(_Selected value)? selected,
    TResult? Function(_Error value)? error,
  }) {
    return selecting?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Loaded value)? loaded,
    TResult Function(_Selecting value)? selecting,
    TResult Function(_Selected value)? selected,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (selecting != null) {
      return selecting(this);
    }
    return orElse();
  }
}

abstract class _Selecting implements CharacterState {
  const factory _Selecting(
      {required final List<Character> characters,
      required final String characterId}) = _$SelectingImpl;

  List<Character> get characters;
  String get characterId;
  @JsonKey(ignore: true)
  _$$SelectingImplCopyWith<_$SelectingImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$SelectedImplCopyWith<$Res> {
  factory _$$SelectedImplCopyWith(
          _$SelectedImpl value, $Res Function(_$SelectedImpl) then) =
      __$$SelectedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({List<Character> characters, Character selectedCharacter});
}

/// @nodoc
class __$$SelectedImplCopyWithImpl<$Res>
    extends _$CharacterStateCopyWithImpl<$Res, _$SelectedImpl>
    implements _$$SelectedImplCopyWith<$Res> {
  __$$SelectedImplCopyWithImpl(
      _$SelectedImpl _value, $Res Function(_$SelectedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? characters = null,
    Object? selectedCharacter = null,
  }) {
    return _then(_$SelectedImpl(
      characters: null == characters
          ? _value._characters
          : characters // ignore: cast_nullable_to_non_nullable
              as List<Character>,
      selectedCharacter: null == selectedCharacter
          ? _value.selectedCharacter
          : selectedCharacter // ignore: cast_nullable_to_non_nullable
              as Character,
    ));
  }
}

/// @nodoc

class _$SelectedImpl implements _Selected {
  const _$SelectedImpl(
      {required final List<Character> characters,
      required this.selectedCharacter})
      : _characters = characters;

  final List<Character> _characters;
  @override
  List<Character> get characters {
    if (_characters is EqualUnmodifiableListView) return _characters;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_characters);
  }

  @override
  final Character selectedCharacter;

  @override
  String toString() {
    return 'CharacterState.selected(characters: $characters, selectedCharacter: $selectedCharacter)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SelectedImpl &&
            const DeepCollectionEquality()
                .equals(other._characters, _characters) &&
            (identical(other.selectedCharacter, selectedCharacter) ||
                other.selectedCharacter == selectedCharacter));
  }

  @override
  int get hashCode => Object.hash(runtimeType,
      const DeepCollectionEquality().hash(_characters), selectedCharacter);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SelectedImplCopyWith<_$SelectedImpl> get copyWith =>
      __$$SelectedImplCopyWithImpl<_$SelectedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(
            List<Character> characters, String? selectedCharacterId)
        loaded,
    required TResult Function(List<Character> characters, String characterId)
        selecting,
    required TResult Function(
            List<Character> characters, Character selectedCharacter)
        selected,
    required TResult Function(String message, List<Character>? cachedCharacters)
        error,
  }) {
    return selected(characters, selectedCharacter);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(List<Character> characters, String? selectedCharacterId)?
        loaded,
    TResult? Function(List<Character> characters, String characterId)?
        selecting,
    TResult? Function(List<Character> characters, Character selectedCharacter)?
        selected,
    TResult? Function(String message, List<Character>? cachedCharacters)? error,
  }) {
    return selected?.call(characters, selectedCharacter);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(List<Character> characters, String? selectedCharacterId)?
        loaded,
    TResult Function(List<Character> characters, String characterId)? selecting,
    TResult Function(List<Character> characters, Character selectedCharacter)?
        selected,
    TResult Function(String message, List<Character>? cachedCharacters)? error,
    required TResult orElse(),
  }) {
    if (selected != null) {
      return selected(characters, selectedCharacter);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Loading value) loading,
    required TResult Function(_Loaded value) loaded,
    required TResult Function(_Selecting value) selecting,
    required TResult Function(_Selected value) selected,
    required TResult Function(_Error value) error,
  }) {
    return selected(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Loaded value)? loaded,
    TResult? Function(_Selecting value)? selecting,
    TResult? Function(_Selected value)? selected,
    TResult? Function(_Error value)? error,
  }) {
    return selected?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Loaded value)? loaded,
    TResult Function(_Selecting value)? selecting,
    TResult Function(_Selected value)? selected,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (selected != null) {
      return selected(this);
    }
    return orElse();
  }
}

abstract class _Selected implements CharacterState {
  const factory _Selected(
      {required final List<Character> characters,
      required final Character selectedCharacter}) = _$SelectedImpl;

  List<Character> get characters;
  Character get selectedCharacter;
  @JsonKey(ignore: true)
  _$$SelectedImplCopyWith<_$SelectedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ErrorImplCopyWith<$Res> {
  factory _$$ErrorImplCopyWith(
          _$ErrorImpl value, $Res Function(_$ErrorImpl) then) =
      __$$ErrorImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String message, List<Character>? cachedCharacters});
}

/// @nodoc
class __$$ErrorImplCopyWithImpl<$Res>
    extends _$CharacterStateCopyWithImpl<$Res, _$ErrorImpl>
    implements _$$ErrorImplCopyWith<$Res> {
  __$$ErrorImplCopyWithImpl(
      _$ErrorImpl _value, $Res Function(_$ErrorImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = null,
    Object? cachedCharacters = freezed,
  }) {
    return _then(_$ErrorImpl(
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      cachedCharacters: freezed == cachedCharacters
          ? _value._cachedCharacters
          : cachedCharacters // ignore: cast_nullable_to_non_nullable
              as List<Character>?,
    ));
  }
}

/// @nodoc

class _$ErrorImpl implements _Error {
  const _$ErrorImpl(
      {required this.message, final List<Character>? cachedCharacters})
      : _cachedCharacters = cachedCharacters;

  @override
  final String message;
  final List<Character>? _cachedCharacters;
  @override
  List<Character>? get cachedCharacters {
    final value = _cachedCharacters;
    if (value == null) return null;
    if (_cachedCharacters is EqualUnmodifiableListView)
      return _cachedCharacters;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  String toString() {
    return 'CharacterState.error(message: $message, cachedCharacters: $cachedCharacters)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ErrorImpl &&
            (identical(other.message, message) || other.message == message) &&
            const DeepCollectionEquality()
                .equals(other._cachedCharacters, _cachedCharacters));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message,
      const DeepCollectionEquality().hash(_cachedCharacters));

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
    required TResult Function(
            List<Character> characters, String? selectedCharacterId)
        loaded,
    required TResult Function(List<Character> characters, String characterId)
        selecting,
    required TResult Function(
            List<Character> characters, Character selectedCharacter)
        selected,
    required TResult Function(String message, List<Character>? cachedCharacters)
        error,
  }) {
    return error(message, cachedCharacters);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(List<Character> characters, String? selectedCharacterId)?
        loaded,
    TResult? Function(List<Character> characters, String characterId)?
        selecting,
    TResult? Function(List<Character> characters, Character selectedCharacter)?
        selected,
    TResult? Function(String message, List<Character>? cachedCharacters)? error,
  }) {
    return error?.call(message, cachedCharacters);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(List<Character> characters, String? selectedCharacterId)?
        loaded,
    TResult Function(List<Character> characters, String characterId)? selecting,
    TResult Function(List<Character> characters, Character selectedCharacter)?
        selected,
    TResult Function(String message, List<Character>? cachedCharacters)? error,
    required TResult orElse(),
  }) {
    if (error != null) {
      return error(message, cachedCharacters);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Loading value) loading,
    required TResult Function(_Loaded value) loaded,
    required TResult Function(_Selecting value) selecting,
    required TResult Function(_Selected value) selected,
    required TResult Function(_Error value) error,
  }) {
    return error(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Loaded value)? loaded,
    TResult? Function(_Selecting value)? selecting,
    TResult? Function(_Selected value)? selected,
    TResult? Function(_Error value)? error,
  }) {
    return error?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Loaded value)? loaded,
    TResult Function(_Selecting value)? selecting,
    TResult Function(_Selected value)? selected,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (error != null) {
      return error(this);
    }
    return orElse();
  }
}

abstract class _Error implements CharacterState {
  const factory _Error(
      {required final String message,
      final List<Character>? cachedCharacters}) = _$ErrorImpl;

  String get message;
  List<Character>? get cachedCharacters;
  @JsonKey(ignore: true)
  _$$ErrorImplCopyWith<_$ErrorImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
