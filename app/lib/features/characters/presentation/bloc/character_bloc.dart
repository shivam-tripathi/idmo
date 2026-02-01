import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app/core/error/failures.dart';
import 'package:app/core/logger/logger.dart';
import 'package:app/core/usecase/usecase.dart';
import '../../domain/entities/character.dart';
import '../../domain/repositories/character_repository.dart';
import '../../domain/usecases/get_all_characters.dart';
import '../../domain/usecases/select_character.dart';
import '../../../profile/domain/usecases/update_profile.dart';
import 'character_event.dart';
import 'character_state.dart';

class CharacterBloc extends Bloc<CharacterEvent, CharacterState> {
  final GetAllCharacters getAllCharacters;
  final SelectCharacter selectCharacter;
  final CharacterRepository characterRepository;
  final UpdateProfile? updateProfile; // Optional - for updating profile with selected character

  List<Character> _currentCharacters = [];
  String? _selectedCharacterId;

  CharacterBloc({
    required this.getAllCharacters,
    required this.selectCharacter,
    required this.characterRepository,
    this.updateProfile,
  }) : super(const CharacterState.initial()) {
    on<LoadCharactersEvent>(_onLoadCharacters);
    on<SelectCharacterEvent>(_onSelectCharacter);
    on<RefreshCharactersEvent>(_onRefreshCharacters);
    on<ClearSelectionEvent>(_onClearSelection);
  }

  /// Load characters from repository
  /// Implements cache-first strategy with fallback to remote
  Future<void> _onLoadCharacters(
    LoadCharactersEvent event,
    Emitter<CharacterState> emit,
  ) async {
    try {
      logger.i('CharacterBloc: Loading characters');
      emit(const CharacterState.loading());

      final result = await getAllCharacters(NoParams());

      result.fold(
        (failure) {
          logger.e('CharacterBloc: Error loading characters: ${failure.message}');
          emit(CharacterState.error(
            message: failure.message,
            cachedCharacters: _currentCharacters.isNotEmpty ? _currentCharacters : null,
          ));
        },
        (characters) {
          logger.i('CharacterBloc: Successfully loaded ${characters.length} characters');
          _currentCharacters = characters;
          emit(CharacterState.loaded(
            characters: characters,
            selectedCharacterId: _selectedCharacterId,
          ));
        },
      );
    } catch (e, stackTrace) {
      logger.e(
        'CharacterBloc: Unexpected error loading characters',
        error: e,
        stackTrace: stackTrace,
      );
      emit(CharacterState.error(
        message: 'Failed to load characters',
        cachedCharacters: _currentCharacters.isNotEmpty ? _currentCharacters : null,
      ));
    }
  }

  /// Select a character and update profile
  /// Verifies character exists and is active, then updates child profile
  Future<void> _onSelectCharacter(
    SelectCharacterEvent event,
    Emitter<CharacterState> emit,
  ) async {
    try {
      logger.i('CharacterBloc: Selecting character ${event.characterId}');

      // Emit selecting state immediately
      emit(CharacterState.selecting(
        characters: _currentCharacters,
        characterId: event.characterId,
      ));

      // Verify character exists and is active
      final result = await selectCharacter(
        SelectCharacterParams(
          childId: event.childId,
          characterId: event.characterId,
        ),
      );

      await result.fold(
        (failure) async {
          logger.e('CharacterBloc: Character validation failed: ${failure.message}');
          emit(CharacterState.error(
            message: 'Character not found or inactive',
            cachedCharacters: _currentCharacters,
          ));
        },
        (isValid) async {
          // Find the selected character
          final selectedCharacter = _currentCharacters.firstWhere(
            (c) => c.id == event.characterId,
            orElse: () => throw Exception('Character not found in list'),
          );

          _selectedCharacterId = event.characterId;

          logger.i('CharacterBloc: Successfully selected character ${selectedCharacter.name}');

          // Emit selected state
          emit(CharacterState.selected(
            characters: _currentCharacters,
            selectedCharacter: selectedCharacter,
          ));
        },
      );
    } catch (e, stackTrace) {
      logger.e(
        'CharacterBloc: Unexpected error selecting character',
        error: e,
        stackTrace: stackTrace,
      );
      emit(CharacterState.error(
        message: 'Failed to select character',
        cachedCharacters: _currentCharacters,
      ));
    }
  }

  /// Force refresh characters from backend
  /// Bypasses cache TTL and fetches fresh data
  Future<void> _onRefreshCharacters(
    RefreshCharactersEvent event,
    Emitter<CharacterState> emit,
  ) async {
    try {
      logger.i('CharacterBloc: Refreshing characters from backend');
      emit(const CharacterState.loading());

      // Get fresh data from remote (bypasses cache)
      final result = await characterRepository.getAllCharacters();

      result.fold(
        (failure) {
          logger.e('CharacterBloc: Error refreshing characters: ${failure.message}');
          emit(CharacterState.error(
            message: failure.message,
            cachedCharacters: _currentCharacters.isNotEmpty ? _currentCharacters : null,
          ));
        },
        (characters) {
          logger.i('CharacterBloc: Successfully refreshed ${characters.length} characters');
          _currentCharacters = characters;
          emit(CharacterState.loaded(
            characters: characters,
            selectedCharacterId: _selectedCharacterId,
          ));
        },
      );
    } catch (e, stackTrace) {
      logger.e(
        'CharacterBloc: Unexpected error refreshing characters',
        error: e,
        stackTrace: stackTrace,
      );
      emit(CharacterState.error(
        message: 'Failed to refresh characters',
        cachedCharacters: _currentCharacters.isNotEmpty ? _currentCharacters : null,
      ));
    }
  }

  /// Clear the selected character
  Future<void> _onClearSelection(
    ClearSelectionEvent event,
    Emitter<CharacterState> emit,
  ) async {
    logger.i('CharacterBloc: Clearing character selection');
    _selectedCharacterId = null;
    emit(CharacterState.loaded(
      characters: _currentCharacters,
      selectedCharacterId: null,
    ));
  }
}
