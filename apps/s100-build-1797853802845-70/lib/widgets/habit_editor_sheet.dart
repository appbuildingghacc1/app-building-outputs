import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../habit_catalog.dart';
import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';

enum HabitEditorAction { save, delete }

@immutable
class HabitEditorResult {
  const HabitEditorResult.save(HabitDraft draft)
      : action = HabitEditorAction.save,
        draft = draft;

  const HabitEditorResult.delete()
      : action = HabitEditorAction.delete,
        draft = null;

  final HabitEditorAction action;
  final HabitDraft? draft;
}

Future<HabitEditorResult?> showHabitEditorSheet(
  BuildContext context, {
  Habit? initial,
}) {
  final scheme = Theme.of(context).colorScheme;
  return showModalBottomSheet<HabitEditorResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: false,
    showDragHandle: true,
    backgroundColor: scheme.surfaceContainerHigh,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.9,
        minChildSize: 0.55,
        maxChildSize: 0.96,
        snap: true,
        snapSizes: const [0.9, 0.96],
        shouldCloseOnMinExtent: false,
        builder: (context, scrollController) {
          return HabitEditorSheet(
            initial: initial,
            scrollController: scrollController,
          );
        },
      );
    },
  );
}

Future<void> addHabitFlow(BuildContext context, HabitStore store) async {
  final result = await showHabitEditorSheet(context);
  if (result == null ||
      result.action != HabitEditorAction.save ||
      result.draft == null) {
    return;
  }
  if (!context.mounted) {
    return;
  }
  store.addHabit(result.draft!);
  unawaited(HapticFeedback.lightImpact());
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      const SnackBar(content: Text('Habit added to your checklist')),
    );
}

Future<void> editHabitFlow(
  BuildContext context,
  HabitStore store,
  Habit habit,
) async {
  final result = await showHabitEditorSheet(context, initial: habit);
  if (result == null || !context.mounted) {
    return;
  }

  if (result.action == HabitEditorAction.delete) {
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          scrollable: true,
          icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          title: Text('Delete ${habit.name}?'),
          content: const Text(
            'This removes its check-ins and streak. You can undo right after.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep it'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    final removed = store.removeHabit(habit.id);
    if (removed == null) {
      return;
    }
    unawaited(HapticFeedback.mediumImpact());
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${habit.name} deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.restoreHabit(removed),
          ),
        ),
      );
    return;
  }

  final draft = result.draft;
  if (draft == null) {
    return;
  }
  store.updateHabit(habit.id, draft);
  unawaited(HapticFeedback.lightImpact());
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(const SnackBar(content: Text('Habit updated')));
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({
    super.key,
    required this.scrollController,
    this.initial,
  });

  final ScrollController scrollController;
  final Habit? initial;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _noteController;
  late final FocusNode _noteFocus;
  late IconData _icon;
  late Color _color;
  String? _nameError;

  bool get _isEditing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _noteController = TextEditingController(text: initial?.note ?? '');
    _noteFocus = FocusNode();
    _icon = initial?.icon ?? habitIconOptions.first.icon;
    _color = initial?.color ?? habitColorOptions.first.color;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    _noteFocus.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() {
        _nameError = 'Add a short name first.';
      });
      return;
    }
    FocusScope.of(context).unfocus();
    unawaited(HapticFeedback.lightImpact());
    Navigator.of(context).pop(
      HabitEditorResult.save(
        HabitDraft(
          name: name,
          note: _noteController.text.trim(),
          icon: _icon,
          color: _color,
        ),
      ),
    );
  }

  void _requestDelete() {
    FocusScope.of(context).unfocus();
    unawaited(HapticFeedback.selectionClick());
    Navigator.of(context).pop(const HabitEditorResult.delete());
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return ListView(
      controller: widget.scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(24, 8, 24, 24 + bottomInset),
      children: [
        Text(
          _isEditing ? 'Edit habit' : 'New habit',
          style: textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          'Keep it small enough to repeat on a busy day.',
          style: textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        TextField(
          controller: _nameController,
          maxLength: 36,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) => _noteFocus.requestFocus(),
          onChanged: (value) {
            if (_nameError != null && value.trim().isNotEmpty) {
              setState(() {
                _nameError = null;
              });
            }
          },
          decoration: InputDecoration(
            labelText: 'Habit name',
            hintText: 'e.g. Ten slow breaths',
            errorText: _nameError,
            counterText: '',
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _noteController,
          focusNode: _noteFocus,
          maxLength: 60,
          minLines: 1,
          maxLines: 2,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _save(),
          decoration: const InputDecoration(
            labelText: 'Gentle reminder (optional)',
            hintText: 'e.g. After morning coffee',
            counterText: '',
          ),
        ),
        const SizedBox(height: 24),
        Text('Choose a symbol', style: textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in habitIconOptions)
              _IconChoice(
                option: option,
                selected: _icon == option.icon,
                onTap: () {
                  setState(() {
                    _icon = option.icon;
                  });
                  unawaited(HapticFeedback.selectionClick());
                },
              ),
          ],
        ),
        const SizedBox(height: 24),
        Text('Pick a color', style: textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 4,
          runSpacing: 4,
          children: [
            for (final option in habitColorOptions)
              _ColorChoice(
                option: option,
                selected: _color == option.color,
                onTap: () {
                  setState(() {
                    _color = option.color;
                  });
                  unawaited(HapticFeedback.selectionClick());
                },
              ),
          ],
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _save,
            icon: Icon(
              _isEditing ? Icons.check_rounded : Icons.add_rounded,
            ),
            label: Text(_isEditing ? 'Save changes' : 'Add habit'),
          ),
        ),
        if (_isEditing) ...[
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: _requestDelete,
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('Delete habit'),
            ),
          ),
        ],
      ],
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final HabitIconOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: '${option.label} symbol',
      onTap: onTap,
      child: ExcludeSemantics(
        child: Tooltip(
          message: option.label,
          child: Material(
            color: selected ? scheme.primary : scheme.surfaceContainerHighest,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: selected
                    ? scheme.primary
                    : scheme.outlineVariant.withValues(alpha: 0.6),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: SizedBox(
                width: 48,
                height: 48,
                child: Icon(
                  option.icon,
                  size: 24,
                  color: selected
                      ? scheme.onPrimary
                      : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final HabitColorOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final display = accentOn(context, option.color);
    final checkColor =
        display.computeLuminance() > 0.36 ? Colors.black : Colors.white;
    return Semantics(
      button: true,
      selected: selected,
      label: '${option.label} color',
      onTap: onTap,
      child: ExcludeSemantics(
        child: Tooltip(
          message: option.label,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: Container(
                  width: 42,
                  height: 42,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? scheme.onSurface : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: display,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: scheme.outlineVariant.withValues(alpha: 0.7),
                      ),
                    ),
                    child: selected
                        ? Icon(Icons.check_rounded, size: 18, color: checkColor)
                        : null,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
