import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/message.dart';
import '../bloc/conversation_bloc.dart';
import '../bloc/conversation_event.dart';
import '../bloc/conversation_state.dart';
import '../widgets/message_list.dart';
import '../widgets/message_input.dart';
import '../widgets/streaming_indicator.dart';

/// Chat screen for conversations
class ChatPage extends StatelessWidget {
  final String childId;

  const ChatPage({
    Key? key,
    required this.childId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<ConversationBloc>()
        ..add(ConversationEvent.createSession(childId: childId)),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Chat with IDMO'),
          actions: [
            BlocBuilder<ConversationBloc, ConversationState>(
              builder: (context, state) {
                if (state.sessionId != null) {
                  return IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () {
                      context.read<ConversationBloc>().add(
                            const ConversationEvent.loadHistory(),
                          );
                    },
                    tooltip: 'Reload history',
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            BlocBuilder<ConversationBloc, ConversationState>(
              builder: (context, state) {
                if (state.sessionId != null) {
                  return IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () {
                      context.read<ConversationBloc>().add(
                            const ConversationEvent.deleteSession(),
                          );
                      Navigator.of(context).pop();
                    },
                    tooltip: 'Delete session',
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
        body: BlocConsumer<ConversationBloc, ConversationState>(
          listener: (context, state) {
            // Show snackbar for errors
            state.maybeWhen(
              error: (message, sessionId, childId, messages) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(message),
                    action: SnackBarAction(
                      label: 'Retry',
                      onPressed: () {
                        context.read<ConversationBloc>().add(
                              const ConversationEvent.retry(),
                            );
                      },
                    ),
                  ),
                );
              },
              orElse: () {},
            );
          },
          builder: (context, state) {
            return state.when(
              initial: () => _buildCentered('Initializing...'),
              creatingSession: () => _buildCentered('Creating session...'),
              sessionReady: (sessionId, childId) => _buildChatView(
                context,
                messages: const [],
                isLoading: false,
                streamingText: null,
              ),
              loadingHistory: (sessionId, childId) =>
                  _buildCentered('Loading history...'),
              sendingMessage: (sessionId, childId, messages, pendingMessage) =>
                  _buildChatView(
                context,
                messages: messages,
                isLoading: true,
                streamingText: null,
              ),
              streaming: (sessionId, childId, messages, streamingText, energyLevel) =>
                  _buildChatView(
                context,
                messages: messages,
                isLoading: false,
                streamingText: streamingText,
                energyLevel: energyLevel,
              ),
              messageSuccess: (sessionId, childId, messages, lastResponse) =>
                  _buildChatView(
                context,
                messages: messages,
                isLoading: false,
                streamingText: null,
              ),
              historyLoaded: (sessionId, childId, messages) => _buildChatView(
                context,
                messages: messages,
                isLoading: false,
                streamingText: null,
              ),
              error: (message, sessionId, childId, messages) => _buildChatView(
                context,
                messages: messages ?? [],
                isLoading: false,
                streamingText: null,
                errorMessage: message,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCentered(String text) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(text),
        ],
      ),
    );
  }

  Widget _buildChatView(
    BuildContext context, {
    required List<Message> messages,
    required bool isLoading,
    required String? streamingText,
    double? energyLevel,
    String? errorMessage,
  }) {
    return Column(
      children: [
        if (errorMessage != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            color: Colors.red.shade100,
            child: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.red),
                const SizedBox(width: 8),
                Expanded(child: Text(errorMessage)),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    context.read<ConversationBloc>().add(
                          const ConversationEvent.clearError(),
                        );
                  },
                ),
              ],
            ),
          ),
        Expanded(
          child: MessageList(
            messages: messages,
            streamingText: streamingText,
          ),
        ),
        if (isLoading || streamingText != null)
          StreamingIndicator(energyLevel: energyLevel),
        const MessageInput(),
      ],
    );
  }
}
