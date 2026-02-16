import 'package:flutter/material.dart';
import '../../domain/entities/daily_stats.dart';
import '../../../../core/theme/brand_theme.dart';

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

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(BrandTheme.cornerRadiusLarge),
        boxShadow: BrandTheme.softShadow,
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: BrandTheme.primaryPurple.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.insights_rounded,
                    color: BrandTheme.primaryPurple,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Today\'s Activity',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D3436),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Stats Grid
            Row(
              children: [
                Expanded(
                  child: _StatItem(
                    icon: Icons.play_circle_rounded,
                    label: 'Sessions',
                    value: stats.sessionCount.toString(),
                    color: BrandTheme.primaryPurple,
                  ),
                ),
                Expanded(
                  child: _StatItem(
                    icon: Icons.timer_rounded,
                    label: 'Minutes',
                    value: stats.totalMinutes.toInt().toString(),
                    color: BrandTheme.secondaryBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: _StatItem(
                    icon: Icons.auto_graph_rounded,
                    label: 'Skills',
                    value: stats.skillsPracticed.toString(),
                    color: BrandTheme.playfulPink,
                  ),
                ),
                Expanded(
                  child: _StatItem(
                    icon: Icons.verified_rounded,
                    label: 'Mastered',
                    value: stats.objectivesMastered.toString(),
                    color: BrandTheme.mintGreen,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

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
  final Color color;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 28,
            color: color,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          value,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2D3436),
          ),
        ),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: const Color(0xFF636E72),
            fontWeight: FontWeight.w500,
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
    if (energy >= 80) return 'Highly Engaged 🚀';
    if (energy >= 60) return 'Good Energy ✨';
    if (energy >= 40) return 'Moderate Energy 🌊';
    if (energy >= 20) return 'Low Energy ☁️';
    return 'Very Low Energy 😴';
  }

  Color _getEnergyColor(double energy) {
    if (energy >= 80) return BrandTheme.mintGreen;
    if (energy >= 60) return BrandTheme.secondaryBlue;
    if (energy >= 40) return BrandTheme.accentYellow;
    if (energy >= 20) return BrandTheme.playfulPink;
    return Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    final energyColor = _getEnergyColor(energyLevel);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant.withOpacity(0.15),
        borderRadius: BorderRadius.circular(BrandTheme.cornerRadiusMedium),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Average Energy',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2D3436),
                ),
              ),
              Text(
                _getEnergyLabel(energyLevel),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: energyColor,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Energy bar
          LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  Container(
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 1000),
                    curve: Curves.easeOutCubic,
                    height: 12,
                    width: constraints.maxWidth * (energyLevel / 100),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [energyColor.withOpacity(0.6), energyColor],
                      ),
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: [
                        BoxShadow(
                          color: energyColor.withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
