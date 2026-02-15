import 'package:flutter/material.dart';
import '../../domain/entities/conversation_snippet.dart';

class ConversationSnippetWidget extends StatelessWidget {
  final ConversationSnippet snippet;

  const ConversationSnippetWidget({
    super.key,
    required this.snippet,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (snippet.context.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.surfaceVariant.withOpacity(0.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 16,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    snippet.context,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        ...snippet.turns.map((turn) => _ConversationBubble(turn: turn)),
      ],
    );
  }
}

class _ConversationBubble extends StatelessWidget {
  final ConversationTurn turn;

  const _ConversationBubble({required this.turn});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final isChild = turn.role.toLowerCase() == 'child' ||
        turn.role.toLowerCase() == 'user';
    final isAgent = turn.role.toLowerCase() == 'agent' ||
        turn.role.toLowerCase() == 'assistant';

    final alignment = isChild ? Alignment.centerRight : Alignment.centerLeft;
    final backgroundColor = isChild
        ? colorScheme.primaryContainer
        : isAgent
            ? colorScheme.tertiaryContainer
            : colorScheme.surfaceVariant;
    final textColor = isChild
        ? colorScheme.onPrimaryContainer
        : isAgent
            ? colorScheme.onTertiaryContainer
            : colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Align(
        alignment: alignment,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          child: Column(
            crossAxisAlignment:
                isChild ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Text(
                _getRoleName(turn.role),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(16).copyWith(
                    topRight: isChild ? const Radius.circular(4) : null,
                    topLeft: !isChild ? const Radius.circular(4) : null,
                  ),
                ),
                child: Text(
                  turn.content,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: textColor,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _formatTime(turn.timestamp),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant.withOpacity(0.6),
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getRoleName(String role) {
    switch (role.toLowerCase()) {
      case 'child':
      case 'user':
        return 'Child';
      case 'agent':
      case 'assistant':
        return 'Agent';
      default:
        return role;
    }
  }

  String _formatTime(DateTime timestamp) {
    final hour = timestamp.hour.toString().padLeft(2, '0');
    final minute = timestamp.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
