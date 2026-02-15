import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/misconception.dart';
import '../providers/analytics_provider.dart';
import '../widgets/conversation_snippet_widget.dart';

class MisconceptionDetailScreen extends ConsumerStatefulWidget {
  final String childId;
  final String misconceptionId;

  const MisconceptionDetailScreen({
    super.key,
    required this.childId,
    required this.misconceptionId,
  });

  @override
  ConsumerState<MisconceptionDetailScreen> createState() =>
      _MisconceptionDetailScreenState();
}

class _MisconceptionDetailScreenState
    extends ConsumerState<MisconceptionDetailScreen> {
  final _notesController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    // Load data on initialization
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   final params = MisconceptionDetailParams(
    //     childId: widget.childId,
    //     misconceptionId: widget.misconceptionId,
    //   );
    //   ref.read(misconceptionDetailProvider(params).notifier).load();
    // });
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // This is a placeholder - would be replaced with actual provider watch
    // final params = MisconceptionDetailParams(
    //   childId: widget.childId,
    //   misconceptionId: widget.misconceptionId,
    // );
    // final detailState = ref.watch(misconceptionDetailProvider(params));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Misconception Detail'),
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
      // Actual implementation would be:
      // body: detailState.isLoading
      //     ? const Center(child: CircularProgressIndicator())
      //     : detailState.error != null
      //         ? _buildErrorState(detailState.error!)
      //         : detailState.data != null
      //             ? _buildContent(detailState.data!)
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
              Icons.warning_amber_rounded,
              size: 64,
              color: colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Misconception Detail',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Connect data source to view misconception details',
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

  Widget _buildContent(Misconception misconception) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(misconception),
                const SizedBox(height: 24),
                _buildDescription(misconception),
                const SizedBox(height: 24),
                _buildConversationSnippet(misconception),
                const SizedBox(height: 24),
                _buildAgentCorrection(misconception),
                const SizedBox(height: 24),
                _buildParentNotes(misconception),
                const SizedBox(height: 24),
                _buildActionButtons(misconception),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(Misconception misconception) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: _getStatusColor(misconception.status, colorScheme)
                    .withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                misconception.status.toUpperCase(),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: _getStatusColor(misconception.status, colorScheme),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Icon(
              Icons.access_time,
              size: 16,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Text(
              'Detected: ${_formatDate(misconception.detectedAt)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        if (misconception.reviewedAt != null) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                Icons.visibility,
                size: 16,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                'Reviewed: ${_formatDate(misconception.reviewedAt!)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildDescription(Misconception misconception) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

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
            Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Description',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              misconception.description,
              style: theme.textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConversationSnippet(Misconception misconception) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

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
            Row(
              children: [
                Icon(
                  Icons.chat_bubble_outline,
                  color: colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Conversation Evidence',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ConversationSnippetWidget(snippet: misconception.evidence),
          ],
        ),
      ),
    );
  }

  Widget _buildAgentCorrection(Misconception misconception) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      color: colorScheme.tertiaryContainer.withOpacity(0.3),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.psychology,
                  color: colorScheme.onTertiaryContainer,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Agent\'s Approach',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onTertiaryContainer,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              misconception.agentCorrection.approach,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onTertiaryContainer,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),
            Text(
              'Explanation',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colorScheme.onTertiaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              misconception.agentCorrection.explanation,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onTertiaryContainer,
              ),
            ),
            if (misconception.agentCorrection.effectiveness != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    'Effectiveness: ',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onTertiaryContainer,
                    ),
                  ),
                  Text(
                    '${(misconception.agentCorrection.effectiveness! * 100).toStringAsFixed(0)}%',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onTertiaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildParentNotes(Misconception misconception) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Pre-fill controller if notes exist
    if (misconception.parentNotes != null &&
        _notesController.text.isEmpty) {
      _notesController.text = misconception.parentNotes!;
    }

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
            Row(
              children: [
                Icon(
                  Icons.notes,
                  color: colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Parent Notes',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText:
                    'Add your observations or notes about this misconception...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: colorScheme.surface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(Misconception misconception) {
    final theme = Theme.of(context);

    final isReviewed = misconception.status.toLowerCase() == 'reviewed' ||
        misconception.status.toLowerCase() == 'resolved';

    return Column(
      children: [
        if (!isReviewed)
          FilledButton.icon(
            onPressed: _isSubmitting ? null : () => _markAsReviewed(),
            icon: _isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check_circle),
            label: Text(_isSubmitting ? 'Saving...' : 'Mark as Reviewed'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
            ),
          ),
        if (isReviewed) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'This misconception has been reviewed',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _markAsReviewed() async {
    setState(() {
      _isSubmitting = true;
    });

    try {
      final notes =
          _notesController.text.trim().isEmpty ? null : _notesController.text;

      // Call the provider to mark as reviewed
      // final params = MisconceptionDetailParams(
      //   childId: widget.childId,
      //   misconceptionId: widget.misconceptionId,
      // );
      // await ref.read(misconceptionDetailProvider(params).notifier).markAsReviewed(notes);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Misconception marked as reviewed'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return '${difference.inMinutes} min ago';
      }
      return '${difference.inHours} hours ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  Color _getStatusColor(String status, ColorScheme colorScheme) {
    switch (status.toLowerCase()) {
      case 'new':
        return colorScheme.error;
      case 'reviewed':
        return colorScheme.tertiary;
      case 'resolved':
        return colorScheme.primary;
      case 'persistent':
        return colorScheme.secondary;
      default:
        return colorScheme.onSurfaceVariant;
    }
  }
}
