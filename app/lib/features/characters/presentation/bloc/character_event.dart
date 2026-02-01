import 'package:freezed_annotation/freezed_annotation.dart';

part 'character_event.freezed.dart';

@freezed
class CharacterEvent with _$CharacterEvent {
  /// Load all available characters from repository
  const factory CharacterEvent.loadCharacters() = LoadCharactersEvent;

  /// Select a character and update profile
  /// The child profile will be updated with selectedCharacterId
  /// Then navigates to chat screen
  const factory CharacterEvent.selectCharacter({
    required String childId,
    required String characterId,
  }) = SelectCharacterEvent;

  /// Force refresh characters from backend
  /// Bypasses cache TTL and fetches fresh data
  const factory CharacterEvent.refreshCharacters() = RefreshCharactersEvent;

  /// Clear the selected character
  const factory CharacterEvent.clearSelection() = ClearSelectionEvent;
}
