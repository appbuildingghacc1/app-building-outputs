import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';

Future<void> showHabitEditor(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) {
      final insets = MediaQuery.viewInsetsOf(sheetContext);
      return Padding(
        padding: EdgeInsets.only(bottom: insets.bottom),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.86,
          minChildSize: 0.55,
          maxChildSize: 0.95,
          snap: true,
          snapSizes: const [0.86],
          builder: (context, scrollController) {
            return HabitEditorSheet(
              store: store,
              habit: habit,
              scrollController: scrollController,
            );
          },
        ),
      );
    },
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({
    super.key,
    required this.store,
    required this.scrollController,
    this.habit,
  });

  final HabitStore store;
  final ScrollController scrollController;
  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  late final TextEditingController _nameController;
  late String _emoji;
  late int _colorIndex;

  bool get _isEditing => widget.habit != null;

  bool get _canSave => _nameController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _emoji = habit != null && habitEmojiChoices.contains(habit.emoji)
        ? habit.emoji
        : habitEmojiChoices.first;
    final existingColor =
        habit == null ? -1 : habitColorValues.indexOf(habit.colorValue);
    _colorIndex = existingColor < 0 ? 0 : existingColor;
    _nameController.addListener(_handleNameChanged);
  }

  @override
  void dispose() {
    _nameController
      ..removeListener(_handleNameChanged)
      ..dispose();
    super.dispose();
  }

  void _handleNameChanged() {
    setState(() {});
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    HapticFeedback.mediumImpact();
    if (widget.habit == null) {
      widget.store.addHabit(
        name: name,
        emoji: _emoji,
        colorValue: habitColorValues[_colorIndex],
      );
    } else {
      widget.store.updateHabit(
        widget.habit!.id,
        name: name,
        emoji: _emoji,
        colorValue: habitColorValues[_colorIndex],
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final texts = context.texts;
    final bottomPadding = 24 + MediaQuery.viewInsetsOf(context).bottom;

    return ListView(
      controller: widget.scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(24, 0, 24, bottomPadding),
      children: [
        Text(
          _isEditing ? 'Edit habit' : 'New habit',
          style: texts.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          'Pick one small daily action you can check off each day.',
          style: texts.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        TextField(
          key: const Key('habit-name-field'),
          controller: _nameController,
          autofocus: !_isEditing,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          maxLength: 40,
          onSubmitted: (_) {
            if (_canSave) _save();
          },
          decoration: const InputDecoration(
            labelText: 'Habit name',
            hintText: 'e.g. Drink 6 glasses of water',
            counterText: '',
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Icon',
          style: texts.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final emoji in habitEmojiChoices)
              ChoiceChip(
                label: MediaQuery.withNoTextScaling(
                  child: Text(
                    emoji,
                    style: const TextStyle(fontSize: 22),
                  ),
                ),
                selected: _emoji == emoji,
                showCheckmark: false,
                onSelected: (_) {
                  HapticFeedback.selectionClick();
                  setState(() => _emoji = emoji);
                },
              ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'Accent color',
          style: texts.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 4,
          runSpacing: 4,
          children: [
            for (var i = 0; i < habitColorValues.length; i++)
              _ColorSwatch(
                color: Color(habitColorValues[i]),
                label: habitColorNames[i],
                selected: _colorIndex == i,
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _colorIndex = i);
                },
              ),
          ],
        ),
        const SizedBox(height: 28),
        FilledButton.icon(
          key: const Key('habit-save-button'),
          onPressed: _canSave ? _save : null,
          icon: Icon(_isEditing ? Icons.check_rounded : Icons.add_rounded),
          label: Text(_isEditing ? 'Save changes' : 'Add habit'),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
          ),
        ),
      ],
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: '$label accent',
      child: InkResponse(
        onTap: onTap,
        radius: 24,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 36,
              height: 36,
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
                      size: 20,
                      color: Colors.white,
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
