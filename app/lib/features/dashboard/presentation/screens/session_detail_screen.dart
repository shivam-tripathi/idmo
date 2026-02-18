import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/providers/app_providers.dart';
import '../../domain/entities/conversation_message.dart';
import '../../domain/usecases/get_conversation_history.dart'
    show ConversationHistoryParams;
import '../providers/dashboard_provider.dart';
import '../widgets/key_moment_widget.dart';
import '../widgets/skill_progress_widget.dart';

/// Screen displaying detailed information about a session
class SessionDetailScreen extends ConsumerWidget {
  final String childId;
  final String sessionId;

  const SessionDetailScreen({
    super.key,
    required this.childId,
    required this.sessionId,
  });

  void _resumeSession(
    BuildContext context,
    WidgetRef ref,
    String characterId,
    String? trackId,
  ) async {
    try {
      // Fetch character details
      final characterRepository = ref.read(characterRepositoryProvider);
      final result = await characterRepository.getCharacterById(characterId);

      result.fold(
        (failure) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error loading character: ${failure.message}')),
            );
          }
        },
        (character) {
          if (context.mounted) {
            // Navigate to chat with character, session, and track context
            context.go(
              AppRouter.chat,
              extra: {
                'childId': childId,
                'character': character,
                'sessionId': sessionId,
                if (trackId != null) 'trackId': trackId,
              },
            );
          }
        },
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final sessionAsync = ref.watch(
      sessionDetailProvider(
        SessionDetailParams(
          childId: childId,
          sessionId: sessionId,
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Session Details'),
      ),
      floatingActionButton: sessionAsync.maybeWhen(
        data: (session) => FloatingActionButton.extended(
          onPressed: () => _resumeSession(
            context,
            ref,
            session.characterId,
            session.academicSnapshot?.trackId,
          ),
          icon: const Icon(Icons.play_arrow),
          label: const Text('Resume'),
        ),
        orElse: () => null,
      ),
      body: sessionAsync.when(
        data: (session) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(sessionDetailProvider);
          },
          child: CustomScrollView(
            slivers: [
              // Header Card
              SliverToBoxAdapter(
                child: _SessionHeader(
                  session: session,
                  theme: theme,
                ),
              ),

              // AI Summary Section
              SliverToBoxAdapter(
                child: _SectionHeader(
                  icon: Icons.auto_awesome,
                  title: 'AI-Generated Summary',
                  theme: theme,
                ),
              ),
              SliverToBoxAdapter(
                child: _SummaryCard(
                  summary: session.conversationSummary,
                  theme: theme,
                ),
              ),

              // Energy Trend Section
              if (session.energyTrend.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: _SectionHeader(
                    icon: Icons.show_chart,
                    title: 'Energy Trend',
                    theme: theme,
                  ),
                ),
                SliverToBoxAdapter(
                  child: _EnergyTrendChart(
                    energyTrend: session.energyTrend,
                    theme: theme,
                  ),
                ),
              ],

              // Key Moments Section
              if (session.keyMoments.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: _SectionHeader(
                    icon: Icons.stars,
                    title: 'Key Moments',
                    theme: theme,
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return KeyMomentWidget(
                          keyMoment: session.keyMoments[index],
                        );
                      },
                      childCount: session.keyMoments.length,
                    ),
                  ),
                ),
              ],

              // Skills Practiced Section
              if (session.skillsPracticed.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: _SectionHeader(
                    icon: Icons.trending_up,
                    title: 'Skills Practiced',
                    theme: theme,
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return SkillProgressWidget(
                          skillProgress: session.skillsPracticed[index],
                        );
                      },
                      childCount: session.skillsPracticed.length,
                    ),
                  ),
                ),
              ],

              // Academic Progress Section
              if (session.academicSnapshot != null) ...[
                SliverToBoxAdapter(
                  child: _SectionHeader(
                    icon: Icons.school,
                    title: 'Academic Progress',
                    theme: theme,
                  ),
                ),
                SliverToBoxAdapter(
                  child: _AcademicProgressCard(
                    snapshot: session.academicSnapshot!,
                    theme: theme,
                  ),
                ),
              ],

              // Full Conversation Section
              SliverToBoxAdapter(
                child: _SectionHeader(
                  icon: Icons.chat,
                  title: 'Full Conversation',
                  theme: theme,
                ),
              ),
              SliverToBoxAdapter(
                child: _ConversationSection(
                  childId: childId,
                  sessionId: sessionId,
                ),
              ),

              // Bottom padding
              const SliverToBoxAdapter(
                child: SizedBox(height: 32),
              ),
            ],
          ),
        ),
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                'Error loading session details',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  error.toString(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  ref.invalidate(sessionDetailProvider);
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SessionHeader extends StatelessWidget {
  final dynamic session;
  final ThemeData theme;

  const _SessionHeader({
    required this.session,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('EEEE, MMM d, yyyy');
    final timeFormat = DateFormat('h:mm a');

    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Icon(
                    Icons.person,
                    size: 28,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Character ID: ${session.characterId}',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dateFormat.format(session.startedAt),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatPill(
                  icon: Icons.access_time,
                  label: '${session.durationMinutes.toInt()} min',
                  theme: theme,
                ),
                _StatPill(
                  icon: Icons.chat_bubble_outline,
                  label: '${session.messageCount} messages',
                  theme: theme,
                ),
                _StatPill(
                  icon: Icons.schedule,
                  label: timeFormat.format(session.startedAt),
                  theme: theme,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final ThemeData theme;

  const _StatPill({
    required this.icon,
    required this.label,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final ThemeData theme;

  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Row(
        children: [
          Icon(icon, size: 24, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String summary;
  final ThemeData theme;

  const _SummaryCard({
    required this.summary,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final isEmpty = summary.trim().isEmpty;
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: isEmpty
            ? Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: theme.colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Summary will be generated after the session completes.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              )
            : Text(
                summary,
                style: theme.textTheme.bodyLarge?.copyWith(
                  height: 1.6,
                ),
              ),
      ),
    );
  }
}

class _EnergyTrendChart extends StatelessWidget {
  final List<int> energyTrend;
  final ThemeData theme;

  const _EnergyTrendChart({
    required this.energyTrend,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final maxEnergy = energyTrend.reduce((a, b) => a > b ? a : b).toDouble();
    final avgEnergy = energyTrend.reduce((a, b) => a + b) / energyTrend.length;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Chart
            SizedBox(
              height: 120,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: energyTrend.asMap().entries.map((entry) {
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Container(
                        height: (entry.value / maxEnergy) * 120,
                        decoration: BoxDecoration(
                          color: _getEnergyColor(entry.value),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            // Average Energy
            Text(
              'Average Energy: ${avgEnergy.toInt()}%',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: _getEnergyColor(avgEnergy.toInt()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getEnergyColor(int energy) {
    if (energy >= 80) return Colors.green;
    if (energy >= 60) return Colors.lightGreen;
    if (energy >= 40) return Colors.orange;
    if (energy >= 20) return Colors.deepOrange;
    return Colors.red;
  }
}

class _AcademicProgressCard extends StatelessWidget {
  final dynamic snapshot;
  final ThemeData theme;

  const _AcademicProgressCard({
    required this.snapshot,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final progress = snapshot.progressAfter - snapshot.progressBefore;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.book,
                  color: theme.colorScheme.primary,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        snapshot.trackTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        snapshot.objectiveTitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Progress bar
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Progress',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '${snapshot.progressBefore}% → ${snapshot.progressAfter}%',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: progress > 0 ? Colors.green : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: snapshot.progressAfter / 100,
                    minHeight: 10,
                    backgroundColor: theme.colorScheme.surfaceVariant,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),

            if (snapshot.masteredInSession) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.green.withOpacity(0.5),
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Mastered in this session!',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ConversationSection extends ConsumerWidget {
  final String childId;
  final String sessionId;

  const _ConversationSection({
    required this.childId,
    required this.sessionId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(
      conversationHistoryProvider(
        ConversationHistoryParams(
          childId: childId,
          sessionId: sessionId,
        ),
      ),
    );

    return historyAsync.when(
      data: (messages) {
        if (messages.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(32),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.chat_bubble_outline, size: 48, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No messages in this conversation yet.'),
                ],
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                '${messages.length} messages',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: messages.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final message = messages[index];
                  return _MessageBubble(message: message);
                },
              ),
            ),
            if (messages.length >= 200) // Show indicator if at limit
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Showing last 200 messages',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
          ],
        );
      },
      loading: () => const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text('Error loading conversation: $error'),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ConversationMessage message;

  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUser = message.isUser;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isUser
              ? theme.colorScheme.primary
              : theme.colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          message.content,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: isUser
                ? theme.colorScheme.onPrimary
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
