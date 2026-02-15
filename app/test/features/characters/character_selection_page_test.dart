import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mockito/mockito.dart';
import 'package:app/features/characters/presentation/pages/character_selection_page.dart';
import 'package:app/features/characters/presentation/bloc/character_bloc.dart';
import 'package:app/features/characters/presentation/bloc/character_state.dart';
import 'package:app/features/characters/domain/entities/character.dart';

class MockCharacterBloc extends Mock implements CharacterBloc {}

void main() {
  late MockCharacterBloc mockBloc;

  setUp(() {
    mockBloc = MockCharacterBloc();
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: BlocProvider<CharacterBloc>.value(
        value: mockBloc,
        child: const CharacterSelectionPage(childId: 'test_child_123'),
      ),
    );
  }

  group('CharacterSelectionPage', () {
    testWidgets('displays loading state initially', (tester) async {
      // Arrange
      when(mockBloc.state).thenReturn(const CharacterState.loading());

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('displays characters when loaded', (tester) async {
      // Arrange
      final characters = [
        const Character(
          id: 'sparky_001',
          name: 'Sparky',
          description: 'A friendly robot',
          personaPrompt: 'You are Sparky',
          greetingMessage: 'Hello! I am Sparky!',
          avatarUrl: 'https://example.com/sparky.png',
          ageBandMin: 6,
          ageBandMax: 10,
          baseEnergyLevel: 8,
          specializedInterests: ['space', 'robots'],
          preferredSkills: ['curiosity'],
          isActive: true,
        ),
        const Character(
          id: 'luna_001',
          name: 'Luna',
          description: 'A magical cat',
          personaPrompt: 'You are Luna',
          greetingMessage: 'Hello! I am Luna!',
          avatarUrl: 'https://example.com/luna.png',
          ageBandMin: 6,
          ageBandMax: 10,
          baseEnergyLevel: 6,
          specializedInterests: ['nature', 'animals'],
          preferredSkills: ['empathy'],
          isActive: true,
        ),
      ];

      when(mockBloc.state).thenReturn(
        CharacterState.loaded(characters: characters),
      );

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Sparky'), findsOneWidget);
      expect(find.text('Luna'), findsOneWidget);
      expect(find.text('A friendly robot'), findsOneWidget);
      expect(find.text('A magical cat'), findsOneWidget);
    });

    testWidgets('shows error message when loading fails', (tester) async {
      // Arrange
      when(mockBloc.state).thenReturn(
        const CharacterState.error(message: 'Failed to load characters'),
      );

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Failed to load characters'), findsOneWidget);
    });

    testWidgets('displays character selection UI elements', (tester) async {
      // Arrange
      final characters = [
        const Character(
          id: 'sparky_001',
          name: 'Sparky',
          description: 'A friendly robot',
          personaPrompt: 'You are Sparky',
          greetingMessage: 'Hello! I am Sparky!',
          avatarUrl: 'https://example.com/sparky.png',
          ageBandMin: 6,
          ageBandMax: 10,
          baseEnergyLevel: 8,
          specializedInterests: ['space', 'robots'],
          preferredSkills: ['curiosity'],
          isActive: true,
        ),
      ];

      when(mockBloc.state).thenReturn(
        CharacterState.loaded(characters: characters),
      );

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Assert - Check for common UI elements
      expect(find.byType(Card), findsWidgets); // Character cards
      expect(find.byType(Image), findsWidgets); // Character avatars
    });

    testWidgets('handles character selection', (tester) async {
      // Arrange
      final characters = [
        const Character(
          id: 'sparky_001',
          name: 'Sparky',
          description: 'A friendly robot',
          personaPrompt: 'You are Sparky',
          greetingMessage: 'Hello! I am Sparky!',
          avatarUrl: 'https://example.com/sparky.png',
          ageBandMin: 6,
          ageBandMax: 10,
          baseEnergyLevel: 8,
          specializedInterests: ['space', 'robots'],
          preferredSkills: ['curiosity'],
          isActive: true,
        ),
      ];

      when(mockBloc.state).thenReturn(
        CharacterState.loaded(characters: characters),
      );

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Find and tap a character card (assuming there's a tap-able area)
      // Note: This would need to be adjusted based on the actual UI implementation
      final characterCards = find.byType(Card);
      expect(characterCards, findsWidgets);

      // This test verifies the UI renders correctly and is ready for interaction
      // Full interaction testing would require more detailed knowledge of the UI structure
    });
  });
}
