import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/highlight.dart';

/// Card widget displaying a highlight/achievement/insight
class HighlightCard extends StatelessWidget {
  final Highlight highlight;
  final VoidCallback? onTap;

  const HighlightCard({
    super.key,
    required this.highlight,
    this.onTap,
  });

  IconData _getIconData(String iconName) {
    // Map icon names to Material Icons
    final iconMap = {
      'star': Icons.star,
      'celebration': Icons.celebration,
      'emoji_events': Icons.emoji_events,
      'lightbulb': Icons.lightbulb,
      'psychology': Icons.psychology,
      'favorite': Icons.favorite,
      'thumb_up': Icons.thumb_up,
      'trending_up': Icons.trending_up,
      'school': Icons.school,
      'rocket_launch': Icons.rocket_launch,
    };

    return iconMap[iconName] ?? Icons.emoji_events;
  }

  Color _getIconColor(String type, ThemeData theme) {
    // Color based on highlight type
    switch (type.toLowerCase()) {
      case 'achievement':
        return Colors.amber;
      case 'milestone':
        return Colors.purple;
      case 'insight':
        return Colors.blue;
      case 'progress':
        return Colors.green;
      default:
        return theme.colorScheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconColor = _getIconColor(highlight.type, theme);
    final dateFormat = DateFormat('MMM d, h:mm a');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Icon(
                  _getIconData(highlight.icon),
                  color: iconColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Type badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: iconColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        highlight.type.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: iconColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Title
                    Text(
                      highlight.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Description
                    Text(
                      highlight.description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Timestamp
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 12,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          dateFormat.format(highlight.timestamp),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Chevron if tappable
              if (onTap != null)
                Icon(
                  Icons.chevron_right,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
