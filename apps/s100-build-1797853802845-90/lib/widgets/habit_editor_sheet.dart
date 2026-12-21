import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';

Future<void> showHabitEditorSheet(
  BuildContext context,
  AppState state, {
  Habit? habit,
}) {
  final scheme = Theme.of(context).colorScheme;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: scheme.surfaceContainerHigh,
    barrierColor: scheme.scrim.withValues(alpha: 0.45),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    clipBehavior: Clip.antiAlias,
    builder: (sheetContext) {
      final bottomInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.9,
          minChildSize: 0.55,
          maxChildSize: 0.96,
          snap: true,
          snapSizes: const [0.9],
          builder: (context, scrollController) {
            return HabitEditorSheet(
              state: state,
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
    required this.state,
    required this.habit,
    required this.scrollController,
  });

  final AppState state;
  final Habit? habit;
  final ScrollController scrollController;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleKey = GlobalKey();
  late final TextEditingController _titleController;
  late final TextEditingController _noteController;
  late HabitIcon _icon;
  late HabitSlot _slot;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _titleController = TextEditingController(text: habit?.title ?? '');
    _noteController = TextEditingController(text: habit?.note ?? '');
    _icon = habit?.icon ?? HabitIcon.breathe;
    _slot = habit?.slot ?? HabitSlot.anytime;
    _isActive = habit?.isActive ?? true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _selectIcon(HabitIcon icon) {
    if (_icon == icon) return;
    HapticFeedback.selectionClick();
    setState(() => _icon = icon);
  }

  void _selectSlot(HabitSlot slot) {
    if (_slot == slot) return;
    HapticFeedback.selectionClick();
    setState(() => _slot = slot);
  }

  void _handleSave() {
    FocusManager.instance.primaryFocus?.unfocus();
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      final titleContext = _titleKey.currentContext;
      if (titleContext != null) {
        Scrollable.ensureVisible(
          titleContext,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: 0.15,
        );
      }
      return;
    }

    final title = _titleController.text.trim();
    final note = _noteController.text.trim();
    final existing = widget.habit;

    if (existing == null) {
      widget.state.addHabit(
        title: title,
        note: note,
        icon: _icon,
        slot: _slot,
      );
    } else {
      widget.state.updateHabit(
        existing.copyWith(
          title: title,
          note: note,
          icon: _icon,
          slot: _slot,
          isActive: _isActive,
        ),
      );
    }

    HapticFeedback.lightImpact();
    Navigator.of(context).pop();
  }

  Future<void> _confirmDelete() async {
    final habit = widget.habit;
    if (habit == null) return;
    final scheme = Theme.of(context).colorScheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: scheme.surfaceContainerHigh,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          icon: Icon(
            Icons.delete_outline_rounded,
            color: scheme.error,
            size: 28,
          ),
          title: const Text('Delete this habit?'),
          content: Text(
            '"${habit.title}" will leave your daily checklist. Your past check-ins stay in your journey.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep it'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;
    widget.state.deleteHabit(habit.id);
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isEditing = widget.habit != null;

    return SingleChildScrollView(
      controller: widget.scrollController,
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      isEditing ? 'Edit habit' : 'New habit',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              isEditing
                  ? 'Small adjustments are allowed. Make it fit the day you have.'
                  : 'Keep it small enough to do on a busy day.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              key: _titleKey,
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              maxLength: 32,
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g., Stretch for two minutes',
                prefixIcon: Icon(Icons.edit_outlined),
              ),
              validator: (value) {
                final trimmed = value?.trim() ?? '';
                if (trimmed.isEmpty) {
                  return 'Give this habit a short name.';
                }
                if (trimmed.length < 2) {
                  return 'Use at least two characters.';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _noteController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 90,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Gentle reminder',
                hintText: 'A short cue for how or why',
                prefixIcon: Icon(Icons.notes_rounded),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 12),
            const _FieldLabel(text: 'Choose a symbol'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final option in HabitIcon.values)
                  _buildIconChoice(context, option),
              ],
            ),
            const SizedBox(height: 22),
            const _FieldLabel(text: 'When it fits'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in HabitSlot.values)
                  _buildSlotChoice(context, option),
              ],
            ),
            if (isEditing) ...[
              const SizedBox(height: 14),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: _isActive,
                onChanged: (value) {
                  HapticFeedback.selectionClick();
                  setState(() => _isActive = value);
                },
                title: Text(
                  "Show in today's checklist",
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  'Paused habits stay in your history and can come back anytime.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _handleSave,
                icon: Icon(
                  isEditing ? Icons.check_rounded : Icons.add_rounded,
                ),
                label: Text(isEditing ? 'Save changes' : 'Add habit'),
              ),
            ),
            const SizedBox(height: 6),
            OverflowBar(
              alignment: MainAxisAlignment.center,
              spacing: 4,
              overflowSpacing: 4,
              overflowAlignment: OverflowBarAlignment.center,
              children: [
                if (isEditing)
                  TextButton.icon(
                    onPressed: _confirmDelete,
                    style: TextButton.styleFrom(
                      foregroundColor: scheme.error,
                    ),
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Delete habit'),
                  ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconChoice(BuildContext context, HabitIcon option) {
    final scheme = Theme.of(context).colorScheme;
    final selected = _icon == option;

    return Semantics(
      selected: selected,
      child: IconButton(
        tooltip: option.label,
        onPressed: () => _selectIcon(option),
        icon: Icon(option.icon),
        iconSize: 26,
        style: IconButton.styleFrom(
          minimumSize: const Size(52, 52),
          padding: EdgeInsets.zero,
          backgroundColor:
              selected ? scheme.primary : scheme.surfaceContainerLow,
          foregroundColor:
              selected ? scheme.onPrimary : scheme.onSurfaceVariant,
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _buildSlotChoice(BuildContext context, HabitSlot option) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selected = _slot == option;

    return ChoiceChip(
      label: Text(option.label),
      selected: selected,
      onSelected: (_) => _selectSlot(option),
      showCheckmark: true,
      checkmarkColor: scheme.onPrimaryContainer,
      selectedColor: scheme.primaryContainer,
      backgroundColor: scheme.surfaceContainerLow,
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        fontSize: 14,
        color: selected ? scheme.onPrimaryContainer : scheme.onSurface,
        fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
      ),
      side: BorderSide(
        color: selected ? scheme.primary : scheme.outlineVariant,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
    );
  }
}
