import 'package:flutter/material.dart';

class ObjectiveListItem extends StatelessWidget {
  final String title;
  final String status;
  final int attempts;
  final int correctCount;
  final bool isCurrent;
  final List<String>? misconceptionIds;
  final VoidCallback? onTap;

  const ObjectiveListItem({
    super.key,
    required this.title,
    required this.status,
    required this.attempts,
    required this.correctCount,
    this.isCurrent = false,
    this.misconceptionIds,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final statusIcon = _getStatusIcon(status);
    final statusColor = _getStatusColor(status, colorScheme);

    return Card(
      elevation: isCurrent ? 2 : 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isCurrent ? colorScheme.primary : colorScheme.outlineVariant,
          width: isCurrent ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  statusIcon,
                  color: statusColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w500,
                        color: isCurrent ? colorScheme.primary : null,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          '$correctCount/$attempts correct',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (misconceptionIds != null &&
                            misconceptionIds!.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.errorContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.warning_amber_rounded,
                                  size: 12,
                                  color: colorScheme.onErrorContainer,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  '${misconceptionIds!.length}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colorScheme.onErrorContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'mastered':
        return Icons.check_circle;
      case 'in_progress':
      case 'active':
        return Icons.play_circle;
      case 'pending':
      case 'locked':
        return Icons.lock;
      default:
        return Icons.circle_outlined;
    }
  }

  Color _getStatusColor(String status, ColorScheme colorScheme) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'mastered':
        return colorScheme.primary;
      case 'in_progress':
      case 'active':
        return colorScheme.tertiary;
      case 'pending':
      case 'locked':
        return colorScheme.onSurfaceVariant;
      default:
        return colorScheme.onSurfaceVariant;
    }
  }
}
