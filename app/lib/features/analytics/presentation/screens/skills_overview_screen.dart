import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/cognitive_skills_overview.dart';
import '../providers/analytics_provider.dart';
import '../widgets/radar_chart_widget.dart';
import '../widgets/skill_card.dart';
import 'skill_detail_screen.dart';

class SkillsOverviewScreen extends ConsumerStatefulWidget {
  final String childId;

  const SkillsOverviewScreen({
    super.key,
    required this.childId,
  });

  @override
  ConsumerState<SkillsOverviewScreen> createState() =>
      _SkillsOverviewScreenState();
}

class _SkillsOverviewScreenState extends ConsumerState<SkillsOverviewScreen> {
  @override
  void initState() {
    super.initState();
    // Load data on initialization
    // Note: This would need to be updated once proper provider setup is done
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   ref.read(cognitiveSkillsOverviewProvider(widget.childId).notifier).load();
    // });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // This is a placeholder - would be replaced with actual provider watch
    // final overviewState = ref.watch(cognitiveSkillsOverviewProvider(widget.childId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cognitive Skills'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              // Refresh data
              // ref.read(cognitiveSkillsOverviewProvider(widget.childId).notifier).refresh();
            },
          ),
        ],
      ),
      body: _buildPlaceholderContent(context),
      // Actual implementation would be:
      // body: overviewState.isLoading
      //     ? const Center(child: CircularProgressIndicator())
      //     : overviewState.error != null
      //         ? _buildErrorState(overviewState.error!)
      //         : overviewState.data != null
      //             ? _buildContent(overviewState.data!)
      //             : const Center(child: Text('No data available')),
    );
  }

  Widget _buildPlaceholderContent(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.psychology_outlined,
              size: 64,
              color: colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Skills Overview',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Connect data source to view cognitive skills analytics',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(CognitiveSkillsOverview overview) {
    return RefreshIndicator(
      onRefresh: () async {
        // ref.read(cognitiveSkillsOverviewProvider(widget.childId).notifier).refresh();
      },
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildRadarChartSection(overview),
                  const SizedBox(height: 24),
                  _buildActiveSkillsSection(overview),
                  const SizedBox(height: 24),
                  _buildAllSkillsSection(overview),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRadarChartSection(CognitiveSkillsOverview overview) {
    final theme = Theme.of(context);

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
              'Skills Radar',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Visual overview of all 15 cognitive skills',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 300,
              child: RadarChartWidget(
                dataPoints: overview.radarChartData,
                activeSkills: overview.activeSkills,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveSkillsSection(CognitiveSkillsOverview overview) {
    final theme = Theme.of(context);
    final activeSkills = overview.skills
        .where((skill) => overview.activeSkills.contains(skill.skillId))
        .toList();

    if (activeSkills.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Active Skills',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Currently being practiced',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        ...activeSkills.map(
          (skill) => Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: SkillCard(
              skill: skill,
              onTap: () => _navigateToSkillDetail(skill.skillId),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAllSkillsSection(CognitiveSkillsOverview overview) {
    final theme = Theme.of(context);
    final inactiveSkills = overview.skills
        .where((skill) => !overview.activeSkills.contains(skill.skillId))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'All Skills',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${overview.skills.length} cognitive skills tracked',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        ...inactiveSkills.map(
          (skill) => Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: SkillCard(
              skill: skill,
              onTap: () => _navigateToSkillDetail(skill.skillId),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState(dynamic error) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Error loading skills',
              style: theme.textTheme.titleLarge?.copyWith(
                color: colorScheme.error,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () {
                // ref.read(cognitiveSkillsOverviewProvider(widget.childId).notifier).refresh();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToSkillDetail(String skillId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => SkillDetailScreen(
          childId: widget.childId,
          skillId: skillId,
        ),
      ),
    );
  }
}
