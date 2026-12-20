import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';

class HabitSheetResult {
  const HabitSheetResult(this.message);

  final String message;
}

class HabitSheet extends StatefulWidget {
  const HabitSheet({
    super.key,
    required this.store,
    required this.scrollController,
    this.habit,
  });

  final HabitStore store;
  final ScrollController scrollController;
  final Habit? habit;

  static Future<HabitSheetResult?> show(
    BuildContext context, {
    required HabitStore store,
    Habit? habit,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return showModalBottomSheet<HabitSheetResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: scheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      clipBehavior: Clip.antiAlias,
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.9,
          minChildSize: 0.6,
          maxChildSize: 0.95,
          snap: true,
          snapSizes: const <double>[0.9, 0.95],
          builder: (context, scrollController) {
            return HabitSheet(
              store: store,
              habit: habit,
              scrollController: scrollController,
            );
          },
        );
      },
    );
  }

  @override
  State<HabitSheet> createState() => _HabitSheetState();
}

class _HabitSheetState extends State<HabitSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late String _emoji;
  late int _colorIndex;
  late DayPart _part;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _emoji = habit?.emoji ?? habitEmojiChoices.first;
    _colorIndex = habit?.colorIndex ?? 0;
    _part = habit?.part ?? DayPart.anytime;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    FocusScope.of(context).unfocus();
    final name = _nameController.text.trim();
    final existing = widget.habit;
    final String message;
    if (existing == null) {
      widget.store.addHabit(
        name: name,
        emoji: _emoji,
        colorIndex: _colorIndex,
        part: _part,
      );
      message = '$name added to your day';
    } else {
      widget.store.updateHabit(
        existing.copyWith(
          name: name,
          emoji: _emoji,
          colorIndex: _colorIndex,
          part: _part,
        ),
      );
      message = '$name updated';
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(HabitSheetResult(message));
  }

  Future<void> _delete() async {
    final habit = widget.habit;
    if (habit == null) return;
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          title: Text('Delete "${habit.name}"?'),
          content: const Text(
            'Its check-ins will be removed from your history too. This cannot be undone.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep it'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;
    widget.store.deleteHabit(habit.id);
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(HabitSheetResult('${habit.name} deleted'));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Form(
      key: _formKey,
      child: ListView(
        controller: widget.scrollController,
        padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + bottomInset),
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      _isEditing ? 'Edit habit' : 'New habit',
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isEditing
                          ? 'Adjust the name, icon, color, or time of day.'
                          : 'Small, specific actions are the easiest to keep.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                tooltip: 'Close',
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const _FieldLabel('Habit name'),
          const SizedBox(height: 8),
          TextFormField(
            controller: _nameController,
            maxLength: 40,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _save(),
            decoration: const InputDecoration(
              hintText: 'e.g. Walk after lunch',
              counterText: '',
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Give your habit a short name';
              }
              return null;
            },
          ),
          const SizedBox(height: 24),
          const _FieldLabel('Pick an icon'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (var i = 0; i < habitEmojiChoices.length; i++)
                _EmojiChoice(
                  emoji: habitEmojiChoices[i],
                  label: habitEmojiLabels[i],
                  selected: _emoji == habitEmojiChoices[i],
                  onTap: () {
                    setState(() => _emoji = habitEmojiChoices[i]);
                    HapticFeedback.selectionClick();
                  },
                ),
            ],
          ),
          const SizedBox(height: 24),
          const _FieldLabel('Color'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              for (var i = 0; i < HabitPalette.colors.length; i++)
                _ColorChoice(
                  color: HabitPalette.of(i),
                  name: HabitPalette.nameOf(i),
                  selected: _colorIndex == i,
                  onTap: () {
                    setState(() => _colorIndex = i);
                    HapticFeedback.selectionClick();
                  },
                ),
            ],
          ),
          const SizedBox(height: 24),
          const _FieldLabel('When'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final part in DayPart.values)
                ChoiceChip(
                  label: Text(part.label),
                  avatar: Icon(part.icon, size: 18),
                  selected: _part == part,
                  showCheckmark: false,
                  onSelected: (_) {
                    setState(() => _part = part);
                    HapticFeedback.selectionClick();
                  },
                ),
            ],
          ),
          const SizedBox(height: 28),
          Row(
            children: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _save,
                  icon: Icon(
                    _isEditing ? Icons.check_rounded : Icons.add_task_rounded,
                  ),
                  label: Text(_isEditing ? 'Save changes' : 'Add habit'),
                ),
              ),
            ],
          ),
          if (_isEditing) ...<Widget>[
            const SizedBox(height: 8),
            Center(
              child: TextButton.icon(
                onPressed: _delete,
                style: TextButton.styleFrom(foregroundColor: scheme.error),
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Delete habit'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _EmojiChoice extends StatelessWidget {
  const _EmojiChoice({
    required this.emoji,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: '$label icon',
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected
                  ? scheme.primaryContainer
                  : scheme.surfaceContainerHighest.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? scheme.primary : Colors.transparent,
                width: 2,
              ),
            ),
            child: Text(
              emoji,
              textScaler: TextScaler.noScaling,
              style: const TextStyle(fontSize: 24, height: 1.1),
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({
    required this.color,
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: '$name color',
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: name,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? scheme.onSurface : Colors.transparent,
                    width: 3,
                  ),
                ),
                child: selected
                    ? const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 22,
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
