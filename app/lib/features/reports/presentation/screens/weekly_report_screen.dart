import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import '../../../../core/navigation/app_router.dart';
import '../../domain/entities/weekly_report.dart';
import '../providers/reports_provider.dart';
import '../widgets/wins_section.dart';
import '../widgets/stats_section.dart';
import '../widgets/whats_next_section.dart';
import '../widgets/attention_items_section.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/error_display_widget.dart';
import '../../../../core/error/failures.dart';

class WeeklyReportScreen extends ConsumerStatefulWidget {
  final String childId;
  final String? initialWeek;

  const WeeklyReportScreen({
    super.key,
    required this.childId,
    this.initialWeek,
  });

  @override
  ConsumerState<WeeklyReportScreen> createState() => _WeeklyReportScreenState();
}

class _WeeklyReportScreenState extends ConsumerState<WeeklyReportScreen> {
  late String _selectedWeek;
  bool _showDetailedBreakdown = false;

  @override
  void initState() {
    super.initState();
    _selectedWeek = widget.initialWeek ?? _getCurrentWeek();
  }

  @override
  void didUpdateWidget(WeeklyReportScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialWeek != oldWidget.initialWeek &&
        widget.initialWeek != null) {
      _selectedWeek = widget.initialWeek!;
    }
  }

  String _getCurrentWeek() {
    final now = DateTime.now();
    final yearWeek = DateFormat('yyyy-\'W\'ww').format(now);
    return yearWeek;
  }

  void _changeWeek(int delta) {
    // Parse current week
    final parts = _selectedWeek.split('-W');
    if (parts.length != 2) return;

    final year = int.tryParse(parts[0]);
    final week = int.tryParse(parts[1]);
    if (year == null || week == null) return;

    // Calculate new week (simplified - just for demo)
    int newWeek = week + delta;
    int newYear = year;

    if (newWeek > 52) {
      newWeek = 1;
      newYear++;
    } else if (newWeek < 1) {
      newWeek = 52;
      newYear--;
    }

    setState(() {
      _selectedWeek = '$newYear-W${newWeek.toString().padLeft(2, '0')}';
    });
  }

  Future<void> _exportReport() async {
    try {
      final downloadUrl = await ref.read(
        exportReportProvider(
          ExportReportParams(
            childId: widget.childId,
            week: _selectedWeek,
          ),
        ).future,
      );

      if (mounted) {
        final uri = Uri.parse(downloadUrl);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Report exported! Opening in browser...'),
            ),
          );
        } else {
          throw 'Could not launch $downloadUrl';
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Export failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final reportAsync = ref.watch(
      weeklyReportProvider(
        WeeklyReportParams(
          childId: widget.childId,
          week: _selectedWeek,
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekly Report'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded),
            onPressed: () => context.push(AppRouter.reportsHistory),
            tooltip: 'Report History',
          ),
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: _exportReport,
            tooltip: 'Export as PDF',
          ),
        ],
      ),
      body: reportAsync.when(
        data: (report) => _buildReportContent(report),
        loading: () => const LoadingWidget(message: 'Loading report...'),
        error: (error, _) => ErrorDisplayWidget(
          failure: ServerFailure(error.toString()),
          onRetry: () {
            ref.invalidate(weeklyReportProvider);
          },
        ),
      ),
    );
  }

  Widget _buildReportContent(WeeklyReport report) {
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(weeklyReportProvider);
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Week Selector
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left),
                      onPressed: () => _changeWeek(-1),
                    ),
                    Column(
                      children: [
                        Text(
                          'Week $_selectedWeek',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        Text(
                          '${DateFormat('MMM d').format(report.weekStart)} - ${DateFormat('MMM d, yyyy').format(report.weekEnd)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right),
                      onPressed: () => _changeWeek(1),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Wins Section
            WinsSection(wins: report.wins),
            const SizedBox(height: 16),

            // Stats Cards
            StatsSection(stats: report.activitySummary),
            const SizedBox(height: 16),

            // What's Next Section
            WhatsNextSection(items: report.whatsNext),
            const SizedBox(height: 16),

            // Needs Attention Section
            AttentionItemsSection(items: report.needsAttention),
            const SizedBox(height: 16),

            // Detailed Breakdown (Collapsible)
            Card(
              child: ExpansionTile(
                title: const Text('Detailed Breakdown'),
                leading: const Icon(Icons.analytics),
                initiallyExpanded: _showDetailedBreakdown,
                onExpansionChanged: (expanded) {
                  setState(() {
                    _showDetailedBreakdown = expanded;
                  });
                },
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Daily Breakdown',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Daily activity breakdown coming soon',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
