// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'character_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$CharacterEvent {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() loadCharacters,
    required TResult Function(String childId, String characterId)
        selectCharacter,
    required TResult Function() refreshCharacters,
    required TResult Function() clearSelection,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? loadCharacters,
    TResult? Function(String childId, String characterId)? selectCharacter,
    TResult? Function()? refreshCharacters,
    TResult? Function()? clearSelection,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? loadCharacters,
    TResult Function(String childId, String characterId)? selectCharacter,
    TResult Function()? refreshCharacters,
    TResult Function()? clearSelection,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(LoadCharactersEvent value) loadCharacters,
    required TResult Function(SelectCharacterEvent value) selectCharacter,
    required TResult Function(RefreshCharactersEvent value) refreshCharacters,
    required TResult Function(ClearSelectionEvent value) clearSelection,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(LoadCharactersEvent value)? loadCharacters,
    TResult? Function(SelectCharacterEvent value)? selectCharacter,
    TResult? Function(RefreshCharactersEvent value)? refreshCharacters,
    TResult? Function(ClearSelectionEvent value)? clearSelection,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(LoadCharactersEvent value)? loadCharacters,
    TResult Function(SelectCharacterEvent value)? selectCharacter,
    TResult Function(RefreshCharactersEvent value)? refreshCharacters,
    TResult Function(ClearSelectionEvent value)? clearSelection,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CharacterEventCopyWith<$Res> {
  factory $CharacterEventCopyWith(
          CharacterEvent value, $Res Function(CharacterEvent) then) =
      _$CharacterEventCopyWithImpl<$Res, CharacterEvent>;
}

/// @nodoc
class _$CharacterEventCopyWithImpl<$Res, $Val extends CharacterEvent>
    implements $CharacterEventCopyWith<$Res> {
  _$CharacterEventCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;
}

/// @nodoc
abstract class _$$LoadCharactersEventImplCopyWith<$Res> {
  factory _$$LoadCharactersEventImplCopyWith(_$LoadCharactersEventImpl value,
          $Res Function(_$LoadCharactersEventImpl) then) =
      __$$LoadCharactersEventImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$LoadCharactersEventImplCopyWithImpl<$Res>
    extends _$CharacterEventCopyWithImpl<$Res, _$LoadCharactersEventImpl>
    implements _$$LoadCharactersEventImplCopyWith<$Res> {
  __$$LoadCharactersEventImplCopyWithImpl(_$LoadCharactersEventImpl _value,
      $Res Function(_$LoadCharactersEventImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$LoadCharactersEventImpl implements LoadCharactersEvent {
  const _$LoadCharactersEventImpl();

  @override
  String toString() {
    return 'CharacterEvent.loadCharacters()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LoadCharactersEventImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() loadCharacters,
    required TResult Function(String childId, String characterId)
        selectCharacter,
    required TResult Function() refreshCharacters,
    required TResult Function() clearSelection,
  }) {
    return loadCharacters();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? loadCharacters,
    TResult? Function(String childId, String characterId)? selectCharacter,
    TResult? Function()? refreshCharacters,
    TResult? Function()? clearSelection,
  }) {
    return loadCharacters?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? loadCharacters,
    TResult Function(String childId, String characterId)? selectCharacter,
    TResult Function()? refreshCharacters,
    TResult Function()? clearSelection,
    required TResult orElse(),
  }) {
    if (loadCharacters != null) {
      return loadCharacters();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(LoadCharactersEvent value) loadCharacters,
    required TResult Function(SelectCharacterEvent value) selectCharacter,
    required TResult Function(RefreshCharactersEvent value) refreshCharacters,
    required TResult Function(ClearSelectionEvent value) clearSelection,
  }) {
    return loadCharacters(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(LoadCharactersEvent value)? loadCharacters,
    TResult? Function(SelectCharacterEvent value)? selectCharacter,
    TResult? Function(RefreshCharactersEvent value)? refreshCharacters,
    TResult? Function(ClearSelectionEvent value)? clearSelection,
  }) {
    return loadCharacters?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(LoadCharactersEvent value)? loadCharacters,
    TResult Function(SelectCharacterEvent value)? selectCharacter,
    TResult Function(RefreshCharactersEvent value)? refreshCharacters,
    TResult Function(ClearSelectionEvent value)? clearSelection,
    required TResult orElse(),
  }) {
    if (loadCharacters != null) {
      return loadCharacters(this);
    }
    return orElse();
  }
}

abstract class LoadCharactersEvent implements CharacterEvent {
  const factory LoadCharactersEvent() = _$LoadCharactersEventImpl;
}

/// @nodoc
abstract class _$$SelectCharacterEventImplCopyWith<$Res> {
  factory _$$SelectCharacterEventImplCopyWith(_$SelectCharacterEventImpl value,
          $Res Function(_$SelectCharacterEventImpl) then) =
      __$$SelectCharacterEventImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String childId, String characterId});
}

/// @nodoc
class __$$SelectCharacterEventImplCopyWithImpl<$Res>
    extends _$CharacterEventCopyWithImpl<$Res, _$SelectCharacterEventImpl>
    implements _$$SelectCharacterEventImplCopyWith<$Res> {
  __$$SelectCharacterEventImplCopyWithImpl(_$SelectCharacterEventImpl _value,
      $Res Function(_$SelectCharacterEventImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? childId = null,
    Object? characterId = null,
  }) {
    return _then(_$SelectCharacterEventImpl(
      childId: null == childId
          ? _value.childId
          : childId // ignore: cast_nullable_to_non_nullable
              as String,
      characterId: null == characterId
          ? _value.characterId
          : characterId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$SelectCharacterEventImpl implements SelectCharacterEvent {
  const _$SelectCharacterEventImpl(
      {required this.childId, required this.characterId});

  @override
  final String childId;
  @override
  final String characterId;

  @override
  String toString() {
    return 'CharacterEvent.selectCharacter(childId: $childId, characterId: $characterId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SelectCharacterEventImpl &&
            (identical(other.childId, childId) || other.childId == childId) &&
            (identical(other.characterId, characterId) ||
                other.characterId == characterId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, childId, characterId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SelectCharacterEventImplCopyWith<_$SelectCharacterEventImpl>
      get copyWith =>
          __$$SelectCharacterEventImplCopyWithImpl<_$SelectCharacterEventImpl>(
              this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() loadCharacters,
    required TResult Function(String childId, String characterId)
        selectCharacter,
    required TResult Function() refreshCharacters,
    required TResult Function() clearSelection,
  }) {
    return selectCharacter(childId, characterId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? loadCharacters,
    TResult? Function(String childId, String characterId)? selectCharacter,
    TResult? Function()? refreshCharacters,
    TResult? Function()? clearSelection,
  }) {
    return selectCharacter?.call(childId, characterId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? loadCharacters,
    TResult Function(String childId, String characterId)? selectCharacter,
    TResult Function()? refreshCharacters,
    TResult Function()? clearSelection,
    required TResult orElse(),
  }) {
    if (selectCharacter != null) {
      return selectCharacter(childId, characterId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(LoadCharactersEvent value) loadCharacters,
    required TResult Function(SelectCharacterEvent value) selectCharacter,
    required TResult Function(RefreshCharactersEvent value) refreshCharacters,
    required TResult Function(ClearSelectionEvent value) clearSelection,
  }) {
    return selectCharacter(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(LoadCharactersEvent value)? loadCharacters,
    TResult? Function(SelectCharacterEvent value)? selectCharacter,
    TResult? Function(RefreshCharactersEvent value)? refreshCharacters,
    TResult? Function(ClearSelectionEvent value)? clearSelection,
  }) {
    return selectCharacter?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(LoadCharactersEvent value)? loadCharacters,
    TResult Function(SelectCharacterEvent value)? selectCharacter,
    TResult Function(RefreshCharactersEvent value)? refreshCharacters,
    TResult Function(ClearSelectionEvent value)? clearSelection,
    required TResult orElse(),
  }) {
    if (selectCharacter != null) {
      return selectCharacter(this);
    }
    return orElse();
  }
}

abstract class SelectCharacterEvent implements CharacterEvent {
  const factory SelectCharacterEvent(
      {required final String childId,
      required final String characterId}) = _$SelectCharacterEventImpl;

  String get childId;
  String get characterId;
  @JsonKey(ignore: true)
  _$$SelectCharacterEventImplCopyWith<_$SelectCharacterEventImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$RefreshCharactersEventImplCopyWith<$Res> {
  factory _$$RefreshCharactersEventImplCopyWith(
          _$RefreshCharactersEventImpl value,
          $Res Function(_$RefreshCharactersEventImpl) then) =
      __$$RefreshCharactersEventImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$RefreshCharactersEventImplCopyWithImpl<$Res>
    extends _$CharacterEventCopyWithImpl<$Res, _$RefreshCharactersEventImpl>
    implements _$$RefreshCharactersEventImplCopyWith<$Res> {
  __$$RefreshCharactersEventImplCopyWithImpl(
      _$RefreshCharactersEventImpl _value,
      $Res Function(_$RefreshCharactersEventImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$RefreshCharactersEventImpl implements RefreshCharactersEvent {
  const _$RefreshCharactersEventImpl();

  @override
  String toString() {
    return 'CharacterEvent.refreshCharacters()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RefreshCharactersEventImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() loadCharacters,
    required TResult Function(String childId, String characterId)
        selectCharacter,
    required TResult Function() refreshCharacters,
    required TResult Function() clearSelection,
  }) {
    return refreshCharacters();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? loadCharacters,
    TResult? Function(String childId, String characterId)? selectCharacter,
    TResult? Function()? refreshCharacters,
    TResult? Function()? clearSelection,
  }) {
    return refreshCharacters?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? loadCharacters,
    TResult Function(String childId, String characterId)? selectCharacter,
    TResult Function()? refreshCharacters,
    TResult Function()? clearSelection,
    required TResult orElse(),
  }) {
    if (refreshCharacters != null) {
      return refreshCharacters();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(LoadCharactersEvent value) loadCharacters,
    required TResult Function(SelectCharacterEvent value) selectCharacter,
    required TResult Function(RefreshCharactersEvent value) refreshCharacters,
    required TResult Function(ClearSelectionEvent value) clearSelection,
  }) {
    return refreshCharacters(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(LoadCharactersEvent value)? loadCharacters,
    TResult? Function(SelectCharacterEvent value)? selectCharacter,
    TResult? Function(RefreshCharactersEvent value)? refreshCharacters,
    TResult? Function(ClearSelectionEvent value)? clearSelection,
  }) {
    return refreshCharacters?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(LoadCharactersEvent value)? loadCharacters,
    TResult Function(SelectCharacterEvent value)? selectCharacter,
    TResult Function(RefreshCharactersEvent value)? refreshCharacters,
    TResult Function(ClearSelectionEvent value)? clearSelection,
    required TResult orElse(),
  }) {
    if (refreshCharacters != null) {
      return refreshCharacters(this);
    }
    return orElse();
  }
}

abstract class RefreshCharactersEvent implements CharacterEvent {
  const factory RefreshCharactersEvent() = _$RefreshCharactersEventImpl;
}

/// @nodoc
abstract class _$$ClearSelectionEventImplCopyWith<$Res> {
  factory _$$ClearSelectionEventImplCopyWith(_$ClearSelectionEventImpl value,
          $Res Function(_$ClearSelectionEventImpl) then) =
      __$$ClearSelectionEventImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$ClearSelectionEventImplCopyWithImpl<$Res>
    extends _$CharacterEventCopyWithImpl<$Res, _$ClearSelectionEventImpl>
    implements _$$ClearSelectionEventImplCopyWith<$Res> {
  __$$ClearSelectionEventImplCopyWithImpl(_$ClearSelectionEventImpl _value,
      $Res Function(_$ClearSelectionEventImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$ClearSelectionEventImpl implements ClearSelectionEvent {
  const _$ClearSelectionEventImpl();

  @override
  String toString() {
    return 'CharacterEvent.clearSelection()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ClearSelectionEventImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() loadCharacters,
    required TResult Function(String childId, String characterId)
        selectCharacter,
    required TResult Function() refreshCharacters,
    required TResult Function() clearSelection,
  }) {
    return clearSelection();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? loadCharacters,
    TResult? Function(String childId, String characterId)? selectCharacter,
    TResult? Function()? refreshCharacters,
    TResult? Function()? clearSelection,
  }) {
    return clearSelection?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? loadCharacters,
    TResult Function(String childId, String characterId)? selectCharacter,
    TResult Function()? refreshCharacters,
    TResult Function()? clearSelection,
    required TResult orElse(),
  }) {
    if (clearSelection != null) {
      return clearSelection();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(LoadCharactersEvent value) loadCharacters,
    required TResult Function(SelectCharacterEvent value) selectCharacter,
    required TResult Function(RefreshCharactersEvent value) refreshCharacters,
    required TResult Function(ClearSelectionEvent value) clearSelection,
  }) {
    return clearSelection(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(LoadCharactersEvent value)? loadCharacters,
    TResult? Function(SelectCharacterEvent value)? selectCharacter,
    TResult? Function(RefreshCharactersEvent value)? refreshCharacters,
    TResult? Function(ClearSelectionEvent value)? clearSelection,
  }) {
    return clearSelection?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(LoadCharactersEvent value)? loadCharacters,
    TResult Function(SelectCharacterEvent value)? selectCharacter,
    TResult Function(RefreshCharactersEvent value)? refreshCharacters,
    TResult Function(ClearSelectionEvent value)? clearSelection,
    required TResult orElse(),
  }) {
    if (clearSelection != null) {
      return clearSelection(this);
    }
    return orElse();
  }
}

abstract class ClearSelectionEvent implements CharacterEvent {
  const factory ClearSelectionEvent() = _$ClearSelectionEventImpl;
}
