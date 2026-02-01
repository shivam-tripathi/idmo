import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/message.dart';
import '../bloc/conversation_bloc.dart';
import '../bloc/conversation_event.dart';
import '../bloc/conversation_state.dart';
import '../../../characters/domain/entities/character.dart';
import '../../../characters/presentation/pages/character_selection_page.dart';

/// Immersive, voice-first chat screen for student experience
class ChatPage extends StatelessWidget {
  final String childId;
  final String? characterId;

  const ChatPage({
    Key? key,
    required this.childId,
    this.characterId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Get character info from mock data (in real app, use a repository)
    final character = CharacterSelectionPage.mockCharacters.firstWhere(
      (c) => c.id == characterId,
      orElse: () => CharacterSelectionPage.mockCharacters.first,
    );

    return BlocProvider(
      create: (context) => sl<ConversationBloc>()
        ..add(ConversationEvent.createSession(
          childId: childId,
          characterId: characterId,
        )),
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                _getGradientColor(character.id).shade900,
                _getGradientColor(character.id).shade800,
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                _buildHeader(context, character),
                Expanded(
                  child: BlocConsumer<ConversationBloc, ConversationState>(
                    listener: (context, state) {
                      state.maybeWhen(
                        error: (message, _, __, ___) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(message)),
                          );
                        },
                        orElse: () {},
                      );
                    },
                    builder: (context, state) {
                      final messages = state.maybeWhen(
                        sessionReady: (_, __) => <Message>[],
                        sendingMessage: (_, __, m, ___) => m,
                        streaming: (_, __, m, ___, ____) => m,
                        messageSuccess: (_, __, m, ___) => m,
                        historyLoaded: (_, __, m) => m,
                        error: (_, __, ___, m) => m ?? [],
                        orElse: () => <Message>[],
                      );

                      final streamingText = state.maybeWhen(
                        streaming: (_, __, ___, text, ____) => text,
                        orElse: () => null,
                      );

                      final isLoading = state.maybeWhen(
                        sendingMessage: (_, __, ___, ____) => true,
                        orElse: () => false,
                      );

                      return _buildImmersiveContent(
                        context,
                        character: character,
                        messages: messages,
                        streamingText: streamingText,
                        isLoading: isLoading,
                      );
                    },
                  ),
                ),
                _buildVoiceControls(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  MaterialColor _getGradientColor(String charId) {
    if (charId.contains('sparky')) return Colors.indigo;
    if (charId.contains('luna')) return Colors.purple;
    if (charId.contains('dexter')) return Colors.orange;
    return Colors.indigo;
  }

  Widget _buildHeader(BuildContext context, Character character) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
          Column(
            children: [
              Text(
                character.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.greenAccent,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildImmersiveContent(
    BuildContext context, {
    required Character character,
    required List<Message> messages,
    required String? streamingText,
    required bool isLoading,
  }) {
    final lastAssistantMessage = streamingText ??
        (messages.isNotEmpty
            ? messages.last.role == MessageRole.assistant
                ? messages.last.content
                : ''
            : character.greetingMessage);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Spacer(),
        // Character Avatar with Glow
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withOpacity(0.2),
                    blurRadius: 40,
                    spreadRadius: 10,
                  ),
                ],
              ),
            ),
            Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withOpacity(0.5), width: 8),
              ),
              child: ClipOval(
                child: Image.network(
                  character.avatarUrl ?? '',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 40),
        // Speech Bubble
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Text(
              lastAssistantMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                color: Colors.indigo,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ),
        ),
        const Spacer(),
      ],
    );
  }

  Widget _buildVoiceControls(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 40),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildSmallButton(Icons.keyboard_outlined, () {
            // Show keyboard input
          }),
          GestureDetector(
            onTap: () {
              // Start voice recognition
            },
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withOpacity(0.3),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(
                Icons.mic,
                size: 45,
                color: Colors.indigo,
              ),
            ),
          ),
          _buildSmallButton(Icons.volume_up_outlined, () {
            // Toggle sound
          }),
        ],
      ),
    );
  }

  Widget _buildSmallButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 28),
      ),
    );
  }
}