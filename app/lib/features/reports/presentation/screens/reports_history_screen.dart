import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/reports_provider.dart';
import 'weekly_report_screen.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/error_display_widget.dart';
import '../../../../core/error/failures.dart';

class ReportsHistoryScreen extends ConsumerWidget {
  final String childId;

  const ReportsHistoryScreen({
    super.key,
    required this.childId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportsHistoryAsync = ref.watch(
      reportsHistoryProvider(childId),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports History'),
      ),
      body: reportsHistoryAsync.when(
        data: (reports) => _buildHistoryList(context, ref, reports),
        loading: () => const LoadingWidget(message: 'Loading reports...'),
        error: (error, stack) => ErrorDisplayWidget(
          failure: ServerFailure(error.toString()),
          onRetry: () {
            ref.invalidate(reportsHistoryProvider);
          },
        ),
      ),
    );
  }

  Widget _buildHistoryList(
    BuildContext context,
    WidgetRef ref,
    List<Map<String, dynamic>> reports,
  ) {
    if (reports.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.description_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'No reports available yet',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Reports are generated weekly after your child completes sessions',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(reportsHistoryProvider);
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: reports.length,
        itemBuilder: (context, index) {
          final report = reports[index];
          return _ReportHistoryCard(
            report: report,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => WeeklyReportScreen(
                    childId: childId,
                    initialWeek: report['week'] as String,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _ReportHistoryCard extends StatelessWidget {
  final Map<String, dynamic> report;
  final VoidCallback onTap;

  const _ReportHistoryCard({
    required this.report,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final week = report['week'] as String;
    final weekStart = DateTime.parse(report['week_start'] as String);
    final weekEnd = DateTime.parse(report['week_end'] as String);
    final totalSessions = report['sessions'] as int? ?? 0;
    final totalMinutes = (report['total_minutes'] as num?)?.toDouble();
    final winsCount = report['wins_count'] as int? ?? 0;
    final attentionCount = report['attention_count'] as int?;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Week $week',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${DateFormat('MMM d').format(weekStart)} - ${DateFormat('MMM d, yyyy').format(weekEnd)}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _StatChip(
                    icon: Icons.play_circle_outline,
                    label: '$totalSessions sessions',
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  _StatChip(
                    icon: Icons.access_time,
                    label: totalMinutes == null
                        ? '—'
                        : '${totalMinutes.toStringAsFixed(0)}m',
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  if (winsCount > 0)
                    _StatChip(
                      icon: Icons.emoji_events,
                      label: '$winsCount wins',
                      color: Colors.amber,
                    ),
                  if (attentionCount != null && attentionCount > 0)
                    _StatChip(
                      icon: Icons.priority_high,
                      label: '$attentionCount',
                      color: Colors.orange,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w500,
              ),
        ),
      ],
    );
  }
}
