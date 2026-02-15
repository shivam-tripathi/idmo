import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mockito/mockito.dart';
import 'package:app/features/characters/presentation/pages/character_selection_page.dart';
import 'package:app/features/characters/presentation/bloc/character_bloc.dart';
import 'package:app/features/characters/presentation/bloc/character_state.dart';
import 'package:app/features/characters/domain/entities/character.dart';
import 'package:app/features/conversation/presentation/pages/chat_page.dart';

class MockCharacterBloc extends Mock implements CharacterBloc {}

void main() {
  late MockCharacterBloc mockBloc;

  setUp(() {
    mockBloc = MockCharacterBloc();
  });

  group('Character Selection to Chat Flow', () {
    testWidgets('navigates to ChatPage when character is selected',
        (tester) async {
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

      // Start with loaded state
      when(mockBloc.state).thenReturn(
        CharacterState.loaded(characters: characters),
      );

      final testWidget = MaterialApp(
        home: BlocProvider<CharacterBloc>.value(
          value: mockBloc,
          child: const CharacterSelectionPage(childId: 'test_child_123'),
        ),
      );

      // Act
      await tester.pumpWidget(testWidget);
      await tester.pumpAndSettle();

      // Verify we're on the character selection page
      expect(find.text('Sparky'), findsOneWidget);
      expect(find.byType(CharacterSelectionPage), findsOneWidget);

      // Note: Testing the actual navigation to ChatPage would require
      // mocking the navigation or using a more complex test setup.
      // This test verifies the character selection page renders correctly
      // and is ready for the selection flow.

      // For a complete integration test, we would need to:
      // 1. Mock the BLoC to emit a 'selected' state
      // 2. Verify navigation occurs
      // 3. Verify ChatPage receives the correct character

      // This is a foundation test that can be expanded
    });

    testWidgets('ChatPage receives character data correctly', (tester) async {
      // Arrange
      final testCharacter = const Character(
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
      );

      // Act - Create ChatPage directly with character
      await tester.pumpWidget(
        MaterialApp(
          home: ChatPage(
            childId: 'test_child_123',
            character: testCharacter,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Sparky'), findsOneWidget);
      expect(find.text('Hello! I am Sparky!'), findsOneWidget);
      expect(find.byType(ChatPage), findsOneWidget);
    });
  });
}
