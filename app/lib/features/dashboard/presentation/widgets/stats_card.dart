import 'package:flutter/material.dart';
import '../../domain/entities/daily_stats.dart';

/// Card widget displaying daily statistics
class StatsCard extends StatelessWidget {
  final DailyStats stats;

  const StatsCard({
    super.key,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Today\'s Activity',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Stats Grid
            Row(
              children: [
                Expanded(
                  child: _StatItem(
                    icon: Icons.play_circle_outline,
                    label: 'Sessions',
                    value: stats.sessionCount.toString(),
                    theme: theme,
                  ),
                ),
                Expanded(
                  child: _StatItem(
                    icon: Icons.timer_outlined,
                    label: 'Minutes',
                    value: stats.totalMinutes.toInt().toString(),
                    theme: theme,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _StatItem(
                    icon: Icons.trending_up,
                    label: 'Skills',
                    value: stats.skillsPracticed.toString(),
                    theme: theme,
                  ),
                ),
                Expanded(
                  child: _StatItem(
                    icon: Icons.check_circle_outline,
                    label: 'Mastered',
                    value: stats.objectivesMastered.toString(),
                    theme: theme,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Energy Level Bar
            _EnergyLevelBar(
              energyLevel: stats.avgEnergyLevel,
              theme: theme,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final ThemeData theme;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(
          icon,
          size: 32,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _EnergyLevelBar extends StatelessWidget {
  final double energyLevel;
  final ThemeData theme;

  const _EnergyLevelBar({
    required this.energyLevel,
    required this.theme,
  });

  String _getEnergyLabel(double energy) {
    if (energy >= 80) return 'Highly Engaged';
    if (energy >= 60) return 'Good Energy';
    if (energy >= 40) return 'Moderate Energy';
    if (energy >= 20) return 'Low Energy';
    return 'Very Low Energy';
  }

  Color _getEnergyColor(double energy) {
    if (energy >= 80) return Colors.green;
    if (energy >= 60) return Colors.lightGreen;
    if (energy >= 40) return Colors.orange;
    if (energy >= 20) return Colors.deepOrange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final energyColor = _getEnergyColor(energyLevel);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Average Energy',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              _getEnergyLabel(energyLevel),
              style: theme.textTheme.bodySmall?.copyWith(
                color: energyColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Energy bar
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: energyLevel / 100,
            minHeight: 12,
            backgroundColor: theme.colorScheme.surfaceVariant,
            valueColor: AlwaysStoppedAnimation<Color>(energyColor),
          ),
        ),
      ],
    );
  }
}
