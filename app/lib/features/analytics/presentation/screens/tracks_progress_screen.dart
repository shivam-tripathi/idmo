import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/progress_bar_widget.dart';
import 'track_detail_screen.dart';

// Placeholder models for tracks
class Track {
  final String id;
  final String name;
  final String description;
  final double progress;
  final int totalObjectives;
  final int completedObjectives;
  final bool isActive;

  const Track({
    required this.id,
    required this.name,
    required this.description,
    required this.progress,
    required this.totalObjectives,
    required this.completedObjectives,
    required this.isActive,
  });
}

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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Academic Tracks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              // Refresh data
            },
          ),
        ],
      ),
      body: _buildPlaceholderContent(context),
      // Actual implementation would fetch and display real track data
    );
  }

  Widget _buildPlaceholderContent(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Sample tracks for demonstration
    final sampleTracks = [
      const Track(
        id: '1',
        name: 'Mathematics - Grade 3',
        description: 'Core mathematical concepts',
        progress: 0.65,
        totalObjectives: 20,
        completedObjectives: 13,
        isActive: true,
      ),
      const Track(
        id: '2',
        name: 'Reading Comprehension',
        description: 'Building reading skills',
        progress: 0.40,
        totalObjectives: 15,
        completedObjectives: 6,
        isActive: true,
      ),
      const Track(
        id: '3',
        name: 'Science Exploration',
        description: 'Introduction to scientific thinking',
        progress: 0.25,
        totalObjectives: 12,
        completedObjectives: 3,
        isActive: false,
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
                  _buildActiveTracksSection(sampleTracks, theme),
                  const SizedBox(height: 24),
                  _buildAllTracksSection(sampleTracks, theme),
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
          'Learning Tracks',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Monitor progress across academic tracks',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildActiveTracksSection(List<Track> tracks, ThemeData theme) {
    final activeTracks = tracks.where((t) => t.isActive).toList();

    if (activeTracks.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Active Tracks',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        ...activeTracks.map(
          (track) => Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: _buildTrackCard(track, theme, isActive: true),
          ),
        ),
      ],
    );
  }

  Widget _buildAllTracksSection(List<Track> tracks, ThemeData theme) {
    final inactiveTracks = tracks.where((t) => !t.isActive).toList();

    if (inactiveTracks.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Other Tracks',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        ...inactiveTracks.map(
          (track) => Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: _buildTrackCard(track, theme, isActive: false),
          ),
        ),
      ],
    );
  }

  Widget _buildTrackCard(Track track, ThemeData theme,
      {required bool isActive}) {
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: isActive ? 2 : 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isActive ? colorScheme.primary : colorScheme.outlineVariant,
          width: isActive ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: () => _navigateToTrackDetail(track.id),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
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
                          track.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: isActive ? colorScheme.primary : null,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          track.description,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isActive)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Active',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              ProgressBarWidget(
                progress: track.progress,
                label: 'Progress',
                sublabel:
                    '${track.completedObjectives}/${track.totalObjectives} objectives completed',
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatChip(
                    icon: Icons.check_circle_outline,
                    label:
                        '${track.completedObjectives}/${track.totalObjectives}',
                    subtitle: 'Completed',
                    theme: theme,
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatChip({
    required IconData icon,
    required String label,
    required String subtitle,
    required ThemeData theme,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              subtitle,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _navigateToTrackDetail(String trackId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => TrackDetailScreen(
          childId: widget.childId,
          trackId: trackId,
        ),
      ),
    );
  }
}
