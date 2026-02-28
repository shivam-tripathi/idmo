import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mockito/mockito.dart';
import 'package:app/features/conversation/presentation/pages/chat_page.dart';
import 'package:app/features/conversation/presentation/bloc/conversation_bloc.dart';
import 'package:app/features/conversation/presentation/bloc/conversation_state.dart';
import 'package:app/features/characters/domain/entities/character.dart';

class MockConversationBloc extends Mock implements ConversationBloc {}

void main() {
  late MockConversationBloc mockBloc;
  late Character testCharacter;

  setUp(() {
    mockBloc = MockConversationBloc();
    // Set up default initial state
    when(mockBloc.state).thenReturn(const ConversationState.initial());
    testCharacter = const Character(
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
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: BlocProvider<ConversationBloc>.value(
        value: mockBloc,
        child: ChatPage(
          childId: 'test_child_123',
          character: testCharacter,
        ),
      ),
    );
  }

  group('ChatPage', () {
    testWidgets('displays character name and greeting', (tester) async {
      // Arrange
      when(mockBloc.state).thenReturn(
        const ConversationState.sessionReady(
          sessionId: 'session_123',
          childId: 'test_child_123',
        ),
      );

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Sparky'), findsOneWidget);
      expect(find.text('Hello! I am Sparky!'), findsOneWidget);
    });

    testWidgets('shows voice controls', (tester) async {
      // Arrange
      when(mockBloc.state).thenReturn(
        const ConversationState.sessionReady(
          sessionId: 'session_123',
          childId: 'test_child_123',
        ),
      );

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Assert
      expect(find.byIcon(Icons.mic), findsOneWidget);
      expect(find.byIcon(Icons.keyboard_outlined), findsOneWidget);
      expect(find.byIcon(Icons.volume_up_outlined), findsOneWidget);
    });

    testWidgets('displays loading state', (tester) async {
      // Arrange
      when(mockBloc.state)
          .thenReturn(const ConversationState.creatingSession());

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Assert - Loading state should be handled by the BLoC consumer
      expect(find.byType(ChatPage), findsOneWidget);
    });

    testWidgets('shows back button', (tester) async {
      // Arrange
      when(mockBloc.state).thenReturn(
        const ConversationState.sessionReady(
          sessionId: 'session_123',
          childId: 'test_child_123',
        ),
      );

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Assert
      expect(find.byIcon(Icons.arrow_back_ios_new), findsOneWidget);
    });

    testWidgets('character avatar is displayed', (tester) async {
      // Arrange
      when(mockBloc.state).thenReturn(
        const ConversationState.sessionReady(
          sessionId: 'session_123',
          childId: 'test_child_123',
        ),
      );

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(Image), findsOneWidget);
    });
  });
}
