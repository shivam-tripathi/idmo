import 'package:flutter/material.dart';
import '../../domain/entities/message.dart';
import 'message_bubble.dart';

/// Scrollable list of messages
class MessageList extends StatefulWidget {
  final List<Message> messages;
  final String? streamingText;

  const MessageList({
    Key? key,
    required this.messages,
    this.streamingText,
  }) : super(key: key);

  @override
  State<MessageList> createState() => _MessageListState();
}

class _MessageListState extends State<MessageList> {
  final ScrollController _scrollController = ScrollController();

  @override
  void didUpdateWidget(MessageList oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Auto-scroll to bottom when new messages arrive
    if (widget.messages.length != oldWidget.messages.length ||
        widget.streamingText != oldWidget.streamingText) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.messages.isEmpty && widget.streamingText == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Start a conversation!',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: widget.messages.length + (widget.streamingText != null ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < widget.messages.length) {
          return MessageBubble(message: widget.messages[index]);
        } else {
          // Streaming message
          return MessageBubble(
            message: Message(
              id: 'streaming',
              sessionId: '',
              role: MessageRole.assistant,
              content: widget.streamingText!,
              timestamp: DateTime.now(),
              safetyFlags: null,
            ),
            isStreaming: true,
          );
        }
      },
    );
  }
}
