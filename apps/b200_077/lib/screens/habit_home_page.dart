import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/day_utils.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/habit_tile.dart';

class HabitHomePage extends StatefulWidget {
  const HabitHomePage({super.key});

  @override
  State<HabitHomePage> createState() => _HabitHomePageState();
}

class _HabitHomePageState extends State<HabitHomePage> {
  final HabitStore _store = HabitStore();
  late final DateTime _today;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _today = startOfDay(DateTime.now());
    _selectedDate = _today;
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  bool get _isToday => isSameDay(_selectedDate, _today);

  bool get _canGoForward => _selectedDate.isBefore(_today);

  void _selectDate(DateTime date) {
    setState(() => _selectedDate = startOfDay(date));
  }

  void _shiftDay(int offset) {
    final next = _selectedDate.add(Duration(days: offset));
    if (next.isAfter(_today)) {
      return;
    }
    setState(() => _selectedDate = next);
  }

  Future<void> _openHabitSheet([Habit? habit]) async {
    final draft = await showModalBottomSheet<HabitDraft>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => AddHabitSheet(initial: habit),
    );
    if (draft == null) {
      return;
    }
    if (habit == null) {
      _store.addHabit(name: draft.name, emoji: draft.emoji);
    } else {
      _store.updateHabit(habit.id, name: draft.name, emoji: draft.emoji);
    }
  }

  Future<void> _confirmDelete(Habit habit) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete habit?'),
        content: Text(
          '“${habit.name}” and its check-in history will be removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete ?? false) {
      _store.deleteHabit(habit.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bound b200_077'),
        actions: [
          if (!_isToday)
            IconButton(
              tooltip: 'Back to today',
              onPressed: () => _selectDate(_today),
              icon: const Icon(Icons.today_rounded),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openHabitSheet,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New habit'),
      ),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          final habits = _store.habits;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            children: [
              _buildDateHeader(context),
              const SizedBox(height: 16),
              _buildWeekStrip(context),
              const SizedBox(height: 16),
              _buildSummary(context),
              const SizedBox(height: 24),
              _buildSectionHeader(context, habits.length),
              const SizedBox(height: 12),
              if (habits.isEmpty)
                _buildEmptyState(context)
              else
                ...habits.map(
                  (habit) => HabitTile(
                    habit: habit,
                    date: _selectedDate,
                    onToggle: () => _store.toggle(habit, _selectedDate),
                    onEdit: () => _openHabitSheet(habit),
                    onDelete: () => _confirmDelete(habit),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDateHeader(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isYesterday = isSameDay(
      _selectedDate,
      _today.subtract(const Duration(days: 1)),
    );
    final title = _isToday
        ? 'Today'
        : isYesterday
            ? 'Yesterday'
            : shortDate(_selectedDate);
    final subtitle = _isToday || isYesterday
        ? fullDate(_selectedDate)
        : '${fullDate(_selectedDate)} · '
            '${daysAgoLabel(daysBetween(_selectedDate, _today))}';

    return Row(
      children: [
        IconButton(
          tooltip: 'Previous day',
          onPressed: () => _shiftDay(-1),
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Next day',
          onPressed: _canGoForward ? () => _shiftDay(1) : null,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }

  Widget _buildWeekStrip(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final days = List<DateTime>.generate(
      7,
      (index) => _today.subtract(Duration(days: 6 - index)),
    );

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
        child: Row(
          children: [
            for (final day in days)
              Expanded(
                child: _DayCell(
                  day: day,
                  selected: isSameDay(day, _selectedDate),
                  isToday: isSameDay(day, _today),
                  progress: _store.progress(day),
                  allDone: _store.allDone(day),
                  onTap: () => _selectDate(day),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = _store.habits.length;
    final done = _store.completedCount(_selectedDate);
    final ratio = _store.progress(_selectedDate);
    final allDone = _store.allDone(_selectedDate);
    final dayLabel = _isToday ? 'today' : 'this day';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primary,
            Color.lerp(scheme.primary, scheme.tertiary, 0.55) ?? scheme.primary,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  allDone ? 'All done 🎉' : 'Daily progress',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${(ratio * 100).round()}%',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: scheme.onPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            total == 0
                ? 'Add a habit to start your checklist.'
                : allDone
                    ? 'Every habit is checked off for $dayLabel. Great work!'
                    : '$done of $total habits complete for $dayLabel.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onPrimary.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: scheme.onPrimary.withValues(alpha: 0.22),
              color: scheme.onPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, int total) {
    final theme = Theme.of(context);
    final done = _store.completedCount(_selectedDate);

    return Row(
      children: [
        Text(
          'Daily checklist',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '$done/$total',
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        children: [
          const Text('🌱', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 8),
          Text(
            'No habits yet',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Tap “New habit” to add your first daily check-in.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.selected,
    required this.isToday,
    required this.progress,
    required this.allDone,
    required this.onTap,
  });

  final DateTime day;
  final bool selected;
  final bool isToday;
  final double progress;
  final bool allDone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ratio = progress.clamp(0.0, 1.0);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              shortWeekday(day),
              style: theme.textTheme.labelSmall?.copyWith(
                color: selected ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? scheme.primary
                    : isToday
                        ? scheme.primaryContainer
                        : Colors.transparent,
                shape: BoxShape.circle,
                border: isToday && !selected
                    ? Border.all(color: scheme.primary.withValues(alpha: 0.5))
                    : null,
              ),
              child: Text(
                '${day.day}',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: selected
                      ? scheme.onPrimary
                      : isToday
                          ? scheme.onPrimaryContainer
                          : scheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: 22,
              height: 3,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 3,
                  backgroundColor: scheme.surfaceContainerHighest,
                  color: allDone ? scheme.tertiary : scheme.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
