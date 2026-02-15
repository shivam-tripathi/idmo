import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/key_moment.dart';

/// Widget displaying a key moment from a session
class KeyMomentWidget extends StatelessWidget {
  final KeyMoment keyMoment;

  const KeyMomentWidget({
    super.key,
    required this.keyMoment,
  });

  IconData _getIconForType(String type) {
    final typeMap = {
      'achievement': Icons.emoji_events,
      'breakthrough': Icons.lightbulb,
      'struggle': Icons.help_outline,
      'creative': Icons.palette,
      'analytical': Icons.psychology,
      'social': Icons.people,
      'emotional': Icons.favorite,
      'question': Icons.question_answer,
      'discovery': Icons.explore,
      'mastery': Icons.star,
    };

    return typeMap[type.toLowerCase()] ?? Icons.fiber_manual_record;
  }

  Color _getColorForType(String type, ThemeData theme) {
    final typeMap = {
      'achievement': Colors.amber,
      'breakthrough': Colors.lightBlue,
      'struggle': Colors.orange,
      'creative': Colors.purple,
      'analytical': Colors.green,
      'social': Colors.pink,
      'emotional': Colors.red,
      'question': Colors.indigo,
      'discovery': Colors.teal,
      'mastery': Colors.deepOrange,
    };

    return typeMap[type.toLowerCase()] ?? theme.colorScheme.primary;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final timeFormat = DateFormat('h:mm a');
    final color = _getColorForType(keyMoment.type, theme);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                _getIconForType(keyMoment.type),
                color: color,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Type and Time
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          keyMoment.type.toUpperCase(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.access_time,
                        size: 12,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        timeFormat.format(keyMoment.timestamp),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Description
                  Text(
                    keyMoment.description,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Evidence
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.format_quote,
                          size: 16,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            keyMoment.evidence,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Context (if available)
                  if (keyMoment.context != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      keyMoment.context!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
