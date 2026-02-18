import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/widgets/bouncy_tap.dart';
import '../../domain/entities/learning_track.dart';
import '../../domain/usecases/get_tracks.dart';
import '../providers/track_provider.dart';

class TrackSelectionPage extends ConsumerStatefulWidget {
  final String childId;
  final int? childAge;

  const TrackSelectionPage({
    super.key,
    required this.childId,
    this.childAge,
  });

  @override
  ConsumerState<TrackSelectionPage> createState() => _TrackSelectionPageState();
}

class _TrackSelectionPageState extends ConsumerState<TrackSelectionPage> {
  String? _selectedSubject;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Filter tracks by child's age if available
    final tracksAsync = ref.watch(
      tracksProvider(GetTracksParams(age: widget.childAge)),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Learning Track'),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRouter.home),
        ),
      ),
      body: tracksAsync.when(
        data: (tracks) {
          // Filter by selected subject if any
          final filteredTracks = _selectedSubject == null
              ? tracks
              : tracks.where((t) => t.subject == _selectedSubject).toList();

          // Get unique subjects for filter
          final subjects = tracks.map((t) => t.subject).toSet().toList()..sort();

          return Column(
            children: [
              // Subject filter chips
              if (subjects.length > 1)
                Container(
                  padding: const EdgeInsets.all(16),
                  color: theme.colorScheme.surfaceContainerHighest,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        FilterChip(
                          label: const Text('All'),
                          selected: _selectedSubject == null,
                          onSelected: (_) {
                            setState(() => _selectedSubject = null);
                          },
                        ),
                        const SizedBox(width: 8),
                        ...subjects.map((subject) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text(_capitalizeSubject(subject)),
                                selected: _selectedSubject == subject,
                                onSelected: (_) {
                                  setState(() => _selectedSubject = subject);
                                },
                              ),
                            )),
                      ],
                    ),
                  ),
                ),

              // Tracks list
              Expanded(
                child: filteredTracks.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.school_outlined,
                              size: 64,
                              color: theme.colorScheme.outline,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No tracks available',
                              style: theme.textTheme.titleMedium,
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredTracks.length,
                        itemBuilder: (context, index) {
                          final track = filteredTracks[index];
                          return _TrackCard(
                            track: track,
                            onTap: () => _onTrackSelected(track),
                          );
                        },
                      ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
              const SizedBox(height: 16),
              Text('Error loading tracks: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(tracksProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onTrackSelected(LearningTrack track) {
    // Navigate to character selection with selected track
    context.push(
      AppRouter.characterSelection,
      extra: {
        'childId': widget.childId,
        'trackId': track.trackId,
      },
    );
  }

  String _capitalizeSubject(String subject) {
    if (subject.isEmpty) return subject;
    return subject[0].toUpperCase() + subject.substring(1);
  }
}

class _TrackCard extends StatelessWidget {
  final LearningTrack track;
  final VoidCallback onTap;

  const _TrackCard({
    required this.track,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Subject color mapping
    final subjectColor = _getSubjectColor(track.subject);

    return BouncyTap(
      onTap: onTap,
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Subject badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: subjectColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _capitalizeSubject(track.subject),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: subjectColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Grade level badge
                  if (track.gradeLevel != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        track.gradeLevel!,
                        style: theme.textTheme.labelSmall,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // Title
              Text(
                track.title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              // Description
              Text(
                track.description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),

              // Stats row
              Row(
                children: [
                  Icon(
                    Icons.list_alt,
                    size: 16,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${track.totalObjectives} objectives',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(width: 16),
                  Icon(
                    Icons.schedule,
                    size: 16,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '~${track.estimatedHours.toStringAsFixed(1)} hours',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getSubjectColor(String subject) {
    switch (subject.toLowerCase()) {
      case 'math':
        return Colors.blue;
      case 'english':
        return Colors.green;
      case 'science':
        return Colors.purple;
      case 'hindi':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _capitalizeSubject(String subject) {
    if (subject.isEmpty) return subject;
    return subject[0].toUpperCase() + subject.substring(1);
  }
}
