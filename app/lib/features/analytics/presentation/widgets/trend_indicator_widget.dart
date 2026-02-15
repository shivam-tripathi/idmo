import 'package:flutter/material.dart';

class TrendIndicatorWidget extends StatelessWidget {
  final String trend;
  final double size;

  const TrendIndicatorWidget({
    super.key,
    required this.trend,
    this.size = 24.0,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    IconData icon;
    Color color;

    switch (trend.toLowerCase()) {
      case 'up':
      case 'improving':
        icon = Icons.trending_up;
        color = colorScheme.primary;
        break;
      case 'down':
      case 'declining':
        icon = Icons.trending_down;
        color = colorScheme.error;
        break;
      case 'stable':
      case 'neutral':
      default:
        icon = Icons.trending_flat;
        color = colorScheme.onSurfaceVariant;
        break;
    }

    return Icon(
      icon,
      size: size,
      color: color,
    );
  }
}
