import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../widgets/progress_bar_widget.dart';
import '../providers/analytics_provider.dart';
import '../../domain/entities/track_assignment.dart';
import 'track_detail_screen.dart';
import '../../../../core/theme/brand_theme.dart';
import '../../../../core/widgets/bouncy_tap.dart';
import '../../../../core/navigation/app_router.dart';

class TracksProgressScreen extends ConsumerStatefulWidget {
  final String childId;

  const TracksProgressScreen({
    super.key,
    required this.childId,
  });

  @override
  ConsumerState<TracksProgressScreen> createState() =>
      _TracksProgressScreenState();
}

class _TracksProgressScreenState extends ConsumerState<TracksProgressScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final assignmentsAsync = ref.watch(childTrackAssignmentsProvider(widget.childId));

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        title: const Text('Academic Tracks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              ref.invalidate(childTrackAssignmentsProvider(widget.childId));
            },
          ),
        ],
      ),
      body: assignmentsAsync.when(
        data: (assignments) => _buildContent(context, assignments),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _buildErrorState(error.toString()),
      ),
    );
  }

  Widget _buildContent(BuildContext context, List<TrackAssignment> assignments) {
    final theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(childTrackAssignmentsProvider(widget.childId));
      },
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(theme),
                  const SizedBox(height: 32),
                  if (assignments.any((a) => a.status == 'active')) ...[
                    _buildSectionHeader(theme, 'Active Tracks'),
                    const SizedBox(height: 12),
                    ...assignments
                        .where((a) => a.status == 'active')
                        .map((a) => _buildTrackCard(a, theme)),
                  ],
                  if (assignments.any((a) => a.status != 'active')) ...[
                    const SizedBox(height: 32),
                    _buildSectionHeader(theme, 'Completed & Other'),
                    const SizedBox(height: 12),
                    ...assignments
                        .where((a) => a.status != 'active')
                        .map((a) => _buildTrackCard(a, theme)),
                  ],
                  if (assignments.isEmpty)
                    _buildEmptyState(theme),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Learning Journey',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2D3436),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Monitor your child\'s progress across academic subjects',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: BrandTheme.primaryPurple,
      ),
    );
  }

  Widget _buildTrackCard(TrackAssignment track, ThemeData theme) {
    final isActive = track.status == 'active';
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: BouncyTap(
        onTap: () => _navigateToTrackDetail(track.assignmentId),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(BrandTheme.cornerRadiusLarge),
            boxShadow: BrandTheme.softShadow,
            border: isActive ? Border.all(color: BrandTheme.primaryPurple.withOpacity(0.3), width: 2) : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          track.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF2D3436),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          track.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: const Color(0xFF636E72),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isActive)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: BrandTheme.mintGreen.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'ACTIVE',
                        style: TextStyle(
                          color: Color(0xFF00B894),
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              ProgressBarWidget(
                progress: track.completionPercentage / 100,
                label: 'Track Progress',
                sublabel: '${track.completedObjectives}/${track.totalObjectives} lessons',
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      _buildMiniStat(Icons.stars_rounded, track.masteredObjectives.toString(), 'Mastered', BrandTheme.accentYellow),
                      const SizedBox(width: 16),
                      _buildMiniStat(Icons.check_circle_rounded, track.completedObjectives.toString(), 'Finished', BrandTheme.secondaryBlue),
                    ],
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Color(0xFFB2BEC3)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniStat(IconData icon, String value, String label, Color color) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        ),
        const SizedBox(width: 2),
        Text(
          label,
          style: const TextStyle(color: Color(0xFF636E72), fontSize: 10),
        ),
      ],
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 64.0),
        child: Column(
          children: [
            const Icon(Icons.map_outlined, size: 64, color: Color(0xFFB2BEC3)),
            const SizedBox(height: 16),
            const Text('No learning tracks assigned yet.'),
            TextButton(onPressed: () {}, child: const Text('Browse Library')),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline_rounded, size: 48, color: Colors.redAccent),
          const SizedBox(height: 16),
          Text(message),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => ref.invalidate(childTrackAssignmentsProvider(widget.childId)),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  void _navigateToTrackDetail(String assignmentId) {
    context.push('${AppRouter.progress}/tracks/$assignmentId');
  }
}
