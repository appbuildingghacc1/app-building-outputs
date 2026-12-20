import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';

const List<String> _emojiChoices = <String>[
  '🧘',
  '💧',
  '📖',
  '🌙',
  '🏃',
  '🥗',
  '💊',
  '✍️',
  '🎸',
  '🧹',
  '☀️',
  '🚶',
];

Future<void> showHabitEditor(
  BuildContext context, {
  required HabitStore store,
  Habit? habit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext context) {
      return HabitEditorSheet(store: store, habit: habit);
    },
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({
    super.key,
    required this.store,
    this.habit,
  });

  final HabitStore store;
  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  late final TextEditingController _nameController;
  late String _emoji;
  late int _colorValue;
  late final List<String> _emojis;
  String? _error;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.habit?.name ?? '');
    _emoji = widget.habit?.emoji ?? _emojiChoices.first;
    _colorValue = widget.habit?.colorValue ?? habitPalette.first;
    _emojis = <String>[
      ..._emojiChoices,
      if (widget.habit != null && !_emojiChoices.contains(widget.habit!.emoji))
        widget.habit!.emoji,
    ];
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final double availableHeight =
        MediaQuery.sizeOf(context).height - bottomInset;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: availableHeight * 0.9,
          maxWidth: 640,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      _isEditing ? 'Edit habit' : 'New habit',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Keep it small enough to repeat every day.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _nameController,
                      autofocus: !_isEditing,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.done,
                      onChanged: (_) {
                        if (_error != null) {
                          setState(() => _error = null);
                        }
                      },
                      onSubmitted: (_) => _save(),
                      decoration: InputDecoration(
                        labelText: 'Habit name',
                        hintText: 'e.g. Drink more water',
                        errorText: _error,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Pick an icon',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: _emojis.map(_buildEmojiChoice).toList(),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Pick a color',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: habitColors.map(_buildColorChoice).toList(),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  FilledButton.icon(
                    onPressed: _save,
                    icon: Icon(
                      _isEditing ? Icons.check_rounded : Icons.add_rounded,
                    ),
                    label: Text(_isEditing ? 'Save changes' : 'Add habit'),
                  ),
                  if (_isEditing) ...<Widget>[
                    const SizedBox(height: 4),
                    TextButton.icon(
                      onPressed: _confirmDelete,
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: const Text('Delete habit'),
                      style: TextButton.styleFrom(
                        foregroundColor: colors.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmojiChoice(String emoji) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool selected = _emoji == emoji;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Habit icon $emoji',
      child: Material(
        color:
            selected ? colors.primaryContainer : colors.surfaceContainerHighest,
        shape: CircleBorder(
          side: BorderSide(
            color: selected ? colors.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => setState(() => _emoji = emoji),
          child: SizedBox(
            width: 52,
            height: 52,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Text(emoji, style: const TextStyle(fontSize: 24)),
                if (selected)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: colors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        size: 13,
                        color: colors.onPrimary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildColorChoice(Color color) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool selected = _colorValue == color.toARGB32();
    final Color checkColor =
        color.computeLuminance() > 0.5 ? Colors.black : Colors.white;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Habit color',
      child: Material(
        color: color,
        shape: CircleBorder(
          side: BorderSide(
            color: selected ? colors.onSurface : Colors.transparent,
            width: 3,
          ),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => setState(() => _colorValue = color.toARGB32()),
          child: SizedBox(
            width: 48,
            height: 48,
            child: selected
                ? Icon(Icons.check_rounded, size: 22, color: checkColor)
                : null,
          ),
        ),
      ),
    );
  }

  void _save() {
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Give this habit a name');
      return;
    }

    if (_isEditing) {
      widget.store.updateHabit(
        widget.habit!.id,
        name: name,
        emoji: _emoji,
        colorValue: _colorValue,
      );
    } else {
      widget.store.addHabit(
        name: name,
        emoji: _emoji,
        colorValue: _colorValue,
      );
    }

    HapticFeedback.mediumImpact();
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(_isEditing ? 'Habit updated' : 'Habit added'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final Habit? habit = widget.habit;
    if (habit == null) {
      return;
    }
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete habit?'),
          content: Text(
            '“${habit.name}” and its check-in history will be removed.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: colors.onError,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);
    HapticFeedback.mediumImpact();
    widget.store.deleteHabit(habit.id);
    navigator.pop();
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Habit deleted'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}
