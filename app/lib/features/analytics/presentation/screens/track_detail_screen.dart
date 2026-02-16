import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/objective_list_item.dart';
import '../widgets/progress_bar_widget.dart';
import '../providers/analytics_provider.dart';
import '../../domain/entities/track_assignment.dart';
import '../../../../core/theme/brand_theme.dart';

class TrackDetailScreen extends ConsumerStatefulWidget {
  final String childId;
  final String assignmentId;

  const TrackDetailScreen({
    super.key,
    required this.childId,
    required this.assignmentId,
  });

  @override
  ConsumerState<TrackDetailScreen> createState() => _TrackDetailScreenState();
}

class _TrackDetailScreenState extends ConsumerState<TrackDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final detailAsync = ref.watch(
      trackAssignmentDetailProvider(
        TrackAssignmentDetailParams(
          childId: widget.childId,
          assignmentId: widget.assignmentId,
        ),
      ),
    );

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        title: const Text('Track Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              ref.invalidate(
                trackAssignmentDetailProvider(
                  TrackAssignmentDetailParams(
                    childId: widget.childId,
                    assignmentId: widget.assignmentId,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: detailAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (detail) => _buildContent(context, detail),
      ),
    );
  }

  Widget _buildContent(BuildContext context, TrackAssignment detail) {
    final theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(
          trackAssignmentDetailProvider(
            TrackAssignmentDetailParams(
              childId: widget.childId,
              assignmentId: widget.assignmentId,
            ),
          ),
        );
      },
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(theme, detail),
                  const SizedBox(height: 24),
                  _buildOverallProgress(detail, theme),
                  const SizedBox(height: 32),
                  _buildObjectivesSection(detail.objectiveProgress, detail.currentObjectiveId, theme),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, TrackAssignment detail) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          detail.title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2D3436),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          detail.description,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: BrandTheme.primaryPurple.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.flag_rounded,
                size: 16,
                color: BrandTheme.primaryPurple,
              ),
              const SizedBox(width: 6),
              Text(
                detail.status.toUpperCase(),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: BrandTheme.primaryPurple,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOverallProgress(TrackAssignment detail, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(BrandTheme.cornerRadiusLarge),
        boxShadow: BrandTheme.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Journey Progress',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          ProgressBarWidget(
            progress: detail.completionPercentage / 100,
            label: 'Completion',
            sublabel: '${detail.completedObjectives} of ${detail.totalObjectives} lessons finished',
            height: 14,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  icon: Icons.stars_rounded,
                  label: '${detail.masteredObjectives}',
                  subtitle: 'Mastered',
                  color: BrandTheme.accentYellow,
                  theme: theme,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  icon: Icons.check_circle_rounded,
                  label: '${detail.completedObjectives}',
                  subtitle: 'Completed',
                  color: BrandTheme.mintGreen,
                  theme: theme,
                ),
              ),
            ],
          ),
        ],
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(BrandTheme.cornerRadiusMedium),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            label,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D3436),
            ),
          ),
          Text(
            subtitle,
            style: theme.textTheme.labelSmall?.copyWith(
              color: const Color(0xFF636E72),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildObjectivesSection(
      List<TrackObjectiveProgress> objectives, String? currentId, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Learning Map',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        ...objectives.map(
          (objective) => Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: ObjectiveListItem(
              title: 'Objective: ${objective.objectiveId}',
              status: _normalizeStatus(objective.status),
              attempts: objective.attempts,
              correctCount: objective.correctAttempts,
              isCurrent: objective.objectiveId == currentId,
              onTap: () => _showObjectiveDetail(objective, objective.objectiveId == currentId),
            ),
          ),
        ),
      ],
    );
  }

  String _normalizeStatus(String status) {
    if (status == 'mastered' || status == 'practiced') return 'completed';
    return status;
  }

  void _showObjectiveDetail(TrackObjectiveProgress objective, bool isCurrent) {
    // Keep original detail sheet but with BrandTheme
    final theme = Theme.of(context);
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Lesson Detail',
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text('ID: ${objective.objectiveId}'),
            const SizedBox(height: 24),
            _buildDetailRow(Icons.replay_rounded, 'Attempts', '${objective.attempts}', theme),
            const SizedBox(height: 12),
            _buildDetailRow(Icons.check_circle_outline_rounded, 'Correct', '${objective.correctAttempts}', theme),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value, ThemeData theme) {
    return Row(
      children: [
        Icon(icon, size: 20, color: BrandTheme.primaryPurple),
        const SizedBox(width: 12),
        Expanded(child: Text(label)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
