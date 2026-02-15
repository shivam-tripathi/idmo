import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/objective_list_item.dart';
import '../widgets/progress_bar_widget.dart';

// Placeholder models for track objectives
class TrackObjective {
  final String id;
  final String title;
  final String status;
  final int attempts;
  final int correctCount;
  final bool isCurrent;
  final List<String> misconceptionIds;

  const TrackObjective({
    required this.id,
    required this.title,
    required this.status,
    required this.attempts,
    required this.correctCount,
    required this.isCurrent,
    required this.misconceptionIds,
  });
}

class TrackDetailScreen extends ConsumerStatefulWidget {
  final String childId;
  final String trackId;

  const TrackDetailScreen({
    super.key,
    required this.childId,
    required this.trackId,
  });

  @override
  ConsumerState<TrackDetailScreen> createState() => _TrackDetailScreenState();
}

class _TrackDetailScreenState extends ConsumerState<TrackDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Track Detail'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              // Refresh data
            },
          ),
        ],
      ),
      body: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Sample objectives for demonstration
    final objectives = [
      const TrackObjective(
        id: '1',
        title: 'Understanding Place Value',
        status: 'completed',
        attempts: 15,
        correctCount: 13,
        isCurrent: false,
        misconceptionIds: [],
      ),
      const TrackObjective(
        id: '2',
        title: 'Addition with Regrouping',
        status: 'in_progress',
        attempts: 8,
        correctCount: 5,
        isCurrent: true,
        misconceptionIds: ['m1', 'm2'],
      ),
      const TrackObjective(
        id: '3',
        title: 'Subtraction Basics',
        status: 'pending',
        attempts: 0,
        correctCount: 0,
        isCurrent: false,
        misconceptionIds: [],
      ),
    ];

    return RefreshIndicator(
      onRefresh: () async {
        // Refresh logic
      },
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(theme),
                  const SizedBox(height: 24),
                  _buildOverallProgress(objectives, theme),
                  const SizedBox(height: 24),
                  _buildObjectivesSection(objectives, theme),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mathematics - Grade 3',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Core mathematical concepts for third grade',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.school,
                size: 16,
                color: colorScheme.onPrimaryContainer,
              ),
              const SizedBox(width: 6),
              Text(
                'Active Track',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOverallProgress(
      List<TrackObjective> objectives, ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final completed =
        objectives.where((o) => o.status == 'completed').length;
    final total = objectives.length;
    final progress = total > 0 ? completed / total : 0.0;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Overall Progress',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            ProgressBarWidget(
              progress: progress,
              label: 'Track Completion',
              sublabel: '$completed of $total objectives completed',
              height: 12,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    icon: Icons.check_circle,
                    label: '$completed',
                    subtitle: 'Completed',
                    color: colorScheme.primary,
                    theme: theme,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    icon: Icons.play_circle,
                    label: '${objectives.where((o) => o.status == 'in_progress').length}',
                    subtitle: 'In Progress',
                    color: colorScheme.tertiary,
                    theme: theme,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    icon: Icons.pending,
                    label: '${objectives.where((o) => o.status == 'pending').length}',
                    subtitle: 'Pending',
                    color: colorScheme.onSurfaceVariant,
                    theme: theme,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String subtitle,
    required Color color,
    required ThemeData theme,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          Text(
            subtitle,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildObjectivesSection(
      List<TrackObjective> objectives, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Learning Objectives',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${objectives.length} objectives in this track',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        ...objectives.map(
          (objective) => Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: ObjectiveListItem(
              title: objective.title,
              status: objective.status,
              attempts: objective.attempts,
              correctCount: objective.correctCount,
              isCurrent: objective.isCurrent,
              misconceptionIds: objective.misconceptionIds.isNotEmpty
                  ? objective.misconceptionIds
                  : null,
              onTap: () => _showObjectiveDetail(objective),
            ),
          ),
        ),
      ],
    );
  }

  void _showObjectiveDetail(TrackObjective objective) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Padding(
          padding: const EdgeInsets.all(24.0),
          child: ListView(
            controller: scrollController,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colorScheme.onSurfaceVariant.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                objective.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(objective.status, colorScheme)
                          .withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      objective.status.toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: _getStatusColor(objective.status, colorScheme),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (objective.isCurrent) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'CURRENT',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 24),
              _buildDetailRow(
                icon: Icons.replay,
                label: 'Attempts',
                value: '${objective.attempts}',
                theme: theme,
              ),
              const SizedBox(height: 12),
              _buildDetailRow(
                icon: Icons.check,
                label: 'Correct',
                value: '${objective.correctCount}',
                theme: theme,
              ),
              const SizedBox(height: 12),
              _buildDetailRow(
                icon: Icons.percent,
                label: 'Success Rate',
                value: objective.attempts > 0
                    ? '${((objective.correctCount / objective.attempts) * 100).toStringAsFixed(1)}%'
                    : 'N/A',
                theme: theme,
              ),
              if (objective.misconceptionIds.isNotEmpty) ...[
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colorScheme.errorContainer.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: colorScheme.error,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Misconceptions Detected',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onErrorContainer,
                              ),
                            ),
                            Text(
                              '${objective.misconceptionIds.length} misconception(s) need attention',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onErrorContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    required ThemeData theme,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status, ColorScheme colorScheme) {
    switch (status.toLowerCase()) {
      case 'completed':
        return colorScheme.primary;
      case 'in_progress':
        return colorScheme.tertiary;
      case 'pending':
        return colorScheme.onSurfaceVariant;
      default:
        return colorScheme.onSurfaceVariant;
    }
  }
}
