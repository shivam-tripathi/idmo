import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/highlight.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/highlight_card.dart';
import 'session_detail_screen.dart';

/// Screen displaying recent highlights with filtering options
class HighlightsScreen extends ConsumerStatefulWidget {
  final String childId;

  const HighlightsScreen({
    super.key,
    required this.childId,
  });

  @override
  ConsumerState<HighlightsScreen> createState() => _HighlightsScreenState();
}

class _HighlightsScreenState extends ConsumerState<HighlightsScreen> {
  int _selectedDays = 7;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final highlightsAsync = ref.watch(
      highlightsProvider(
        HighlightsParams(
          childId: widget.childId,
          days: _selectedDays,
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Highlights'),
      ),
      body: Column(
        children: [
          // Filter Chips
          _FilterSelector(
            selectedDays: _selectedDays,
            onDaysSelected: (days) {
              setState(() {
                _selectedDays = days;
              });
            },
          ),

          // Highlights List
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(highlightsProvider);
              },
              child: highlightsAsync.when(
                data: (highlights) {
                  if (highlights.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.emoji_events_outlined,
                            size: 64,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No highlights yet',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Keep learning to unlock achievements!',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  // Group highlights by date
                  final groupedHighlights = _groupHighlightsByDate(highlights);

                  return ListView.builder(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: groupedHighlights.length,
                    itemBuilder: (context, index) {
                      final entry = groupedHighlights.entries.elementAt(index);
                      final date = entry.key;
                      final dayHighlights = entry.value;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Date Header
                          _DateHeader(date: date, theme: theme),

                          // Highlights for this date
                          ...dayHighlights.map((highlight) => HighlightCard(
                                highlight: highlight,
                                onTap: highlight.relatedId != null
                                    ? () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                SessionDetailScreen(
                                              childId: widget.childId,
                                              sessionId: highlight.relatedId!,
                                            ),
                                          ),
                                        );
                                      }
                                    : null,
                              )),
                        ],
                      );
                    },
                  );
                },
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
                        'Error loading highlights',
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
                          ref.invalidate(highlightsProvider);
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Map<String, List<Highlight>> _groupHighlightsByDate(List<Highlight> highlights) {
    final grouped = <String, List<Highlight>>{};
    final dateFormat = DateFormat('EEEE, MMM d, yyyy');

    for (final highlight in highlights) {
      final dateKey = dateFormat.format(highlight.timestamp);
      grouped.putIfAbsent(dateKey, () => []).add(highlight);
    }

    return grouped;
  }
}

/// Filter selector for choosing time range
class _FilterSelector extends StatelessWidget {
  final int selectedDays;
  final ValueChanged<int> onDaysSelected;

  const _FilterSelector({
    required this.selectedDays,
    required this.onDaysSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Text(
            'Show:',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChip(
                    label: 'Last 7 days',
                    value: 7,
                    selectedValue: selectedDays,
                    onSelected: onDaysSelected,
                    theme: theme,
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Last 14 days',
                    value: 14,
                    selectedValue: selectedDays,
                    onSelected: onDaysSelected,
                    theme: theme,
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Last 30 days',
                    value: 30,
                    selectedValue: selectedDays,
                    onSelected: onDaysSelected,
                    theme: theme,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final int value;
  final int selectedValue;
  final ValueChanged<int> onSelected;
  final ThemeData theme;

  const _FilterChip({
    required this.label,
    required this.value,
    required this.selectedValue,
    required this.onSelected,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = value == selectedValue;

    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(value),
      backgroundColor: theme.colorScheme.surface,
      selectedColor: theme.colorScheme.primaryContainer,
      labelStyle: TextStyle(
        color: isSelected
            ? theme.colorScheme.onPrimaryContainer
            : theme.colorScheme.onSurface,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      checkmarkColor: theme.colorScheme.onPrimaryContainer,
    );
  }
}

/// Date header for grouped highlights
class _DateHeader extends StatelessWidget {
  final String date;
  final ThemeData theme;

  const _DateHeader({
    required this.date,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final today = DateFormat('EEEE, MMM d, yyyy').format(DateTime.now());
    final yesterday = DateFormat('EEEE, MMM d, yyyy')
        .format(DateTime.now().subtract(const Duration(days: 1)));

    String displayDate = date;
    if (date == today) {
      displayDate = 'Today - $date';
    } else if (date == yesterday) {
      displayDate = 'Yesterday - $date';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      margin: const EdgeInsets.only(top: 8),
      color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
      child: Row(
        children: [
          Icon(
            Icons.calendar_today,
            size: 16,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Text(
            displayDate,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
