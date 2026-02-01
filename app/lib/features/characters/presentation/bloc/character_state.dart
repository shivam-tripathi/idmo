import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/character.dart';

part 'character_state.freezed.dart';

@freezed
class CharacterState with _$CharacterState {
  /// Initial state - app just started
  const factory CharacterState.initial() = _Initial;

  /// Loading characters from repository
  const factory CharacterState.loading() = _Loading;

  /// Successfully loaded characters
  const factory CharacterState.loaded({
    required List<Character> characters,
    String? selectedCharacterId,
  }) = _Loaded;

  /// Selecting a character - waiting for profile update
  const factory CharacterState.selecting({
    required List<Character> characters,
    required String characterId,
  }) = _Selecting;

  /// Successfully selected character and updated profile
  /// Ready to navigate to chat screen
  const factory CharacterState.selected({
    required List<Character> characters,
    required Character selectedCharacter,
  }) = _Selected;

  /// Error occurred during loading or selection
  const factory CharacterState.error({
    required String message,
    List<Character>? cachedCharacters,
  }) = _Error;
}
