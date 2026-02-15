import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../domain/entities/radar_data_point.dart';

class RadarChartWidget extends StatelessWidget {
  final List<RadarDataPoint> dataPoints;
  final List<String> activeSkills;

  const RadarChartWidget({
    super.key,
    required this.dataPoints,
    required this.activeSkills,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (dataPoints.isEmpty) {
      return Center(
        child: Text(
          'No data available',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }

    return RadarChart(
      RadarChartData(
        radarShape: RadarShape.polygon,
        tickCount: 5,
        ticksTextStyle: TextStyle(
          color: colorScheme.onSurfaceVariant,
          fontSize: 10,
        ),
        tickBorderData: BorderSide(
          color: colorScheme.outlineVariant,
          width: 1,
        ),
        gridBorderData: BorderSide(
          color: colorScheme.outlineVariant,
          width: 1,
        ),
        radarBorderData: BorderSide(
          color: colorScheme.primary,
          width: 2,
        ),
        titleTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        titlePositionPercentageOffset: 0.15,
        dataSets: [
          RadarDataSet(
            fillColor: colorScheme.primary.withOpacity(0.2),
            borderColor: colorScheme.primary,
            borderWidth: 2,
            entryRadius: 3,
            dataEntries: dataPoints
                .map((point) => RadarEntry(value: point.value))
                .toList(),
          ),
        ],
        getTitle: (index, angle) {
          if (index >= dataPoints.length) return const RadarChartTitle(text: '');

          final point = dataPoints[index];
          final isActive = activeSkills.contains(point.skillId);

          return RadarChartTitle(
            text: point.label,
            angle: angle,
          );
        },
      ),
      swapAnimationDuration: const Duration(milliseconds: 400),
    );
  }
}
