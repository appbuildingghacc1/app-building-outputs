import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

enum HabitEditorAction { created, updated, deleted }

class HabitEditorResult {
  const HabitEditorResult._({
    required this.action,
    this.habit,
    this.removal,
  });

  factory HabitEditorResult.created(Habit habit) =>
      HabitEditorResult._(action: HabitEditorAction.created, habit: habit);

  factory HabitEditorResult.updated(Habit habit) =>
      HabitEditorResult._(action: HabitEditorAction.updated, habit: habit);

  factory HabitEditorResult.deleted(HabitRemoval removal) => HabitEditorResult._(
        action: HabitEditorAction.deleted,
        removal: removal,
      );

  final HabitEditorAction action;
  final Habit? habit;
  final HabitRemoval? removal;
}

Future<void> showHabitEditor(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) async {
  final scheme = Theme.of(context).colorScheme;
  final result = await showModalBottomSheet<HabitEditorResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: false,
    backgroundColor: Colors.transparent,
    barrierColor: scheme.scrim.withValues(alpha: 0.45),
    sheetAnimationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 320),
      reverseDuration: Duration(milliseconds: 220),
    ),
    builder: (sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.88,
        minChildSize: 0.55,
        maxChildSize: 0.95,
        snap: true,
        snapSizes: const [0.62, 0.94],
        builder: (context, scrollController) {
          return _HabitEditorSheet(
            store: store,
            habit: habit,
            scrollController: scrollController,
          );
        },
      );
    },
  );

  if (!context.mounted) {
    return;
  }
  if (result == null) {
    return;
  }

  final messenger = ScaffoldMessenger.of(context);
  switch (result.action) {
    case HabitEditorAction.created:
      final added = result.habit;
      if (added == null) {
        return;
      }
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(content: Text('"${added.name}" added to your daily checklist.')),
      );
    case HabitEditorAction.updated:
      final updated = result.habit;
      if (updated == null) {
        return;
      }
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(content: Text('"${updated.name}" updated.')),
      );
    case HabitEditorAction.deleted:
      final removal = result.removal;
      if (removal == null) {
        return;
      }
      _showDeletedSnackBar(messenger, store, removal);
  }
}

void showHabitDeletedFeedback(
  BuildContext context,
  HabitStore store,
  HabitRemoval removal,
) {
  _showDeletedSnackBar(ScaffoldMessenger.of(context), store, removal);
}

void _showDeletedSnackBar(
  ScaffoldMessengerState messenger,
  HabitStore store,
  HabitRemoval removal,
) {
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text('"${removal.habit.name}" deleted.'),
      duration: const Duration(seconds: 5),
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () => store.restoreHabit(removal),
      ),
    ),
  );
}

class _HabitEditorSheet extends StatefulWidget {
  const _HabitEditorSheet({
    required this.store,
    required this.habit,
    required this.scrollController,
  });

  final HabitStore store;
  final Habit? habit;
  final ScrollController scrollController;

  @override
  State<_HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<_HabitEditorSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late IconData _icon;
  late HabitPeriod _period;

  bool get _isEditing => widget.habit != null;

  List<HabitIconOption> get _iconOptions {
    final current = widget.habit?.icon;
    if (current == null || habitIconOptions.any((option) => option.icon == current)) {
      return habitIconOptions;
    }
    return [HabitIconOption(current, 'Current icon'), ...habitIconOptions];
  }

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _icon = habit?.icon ?? habitIconOptions.first.icon;
    _period = habit?.period ?? _suggestedPeriod();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  HabitPeriod _suggestedPeriod() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return HabitPeriod.morning;
    }
    if (hour < 17) {
      return HabitPeriod.afternoon;
    }
    return HabitPeriod.evening;
  }

  void _save() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    final name = _nameController.text;
    final existing = widget.habit;

    if (existing == null) {
      final created = widget.store.addHabit(
        name: name,
        icon: _icon,
        period: _period,
      );
      HapticFeedback.lightImpact();
      Navigator.of(context).pop(HabitEditorResult.created(created));
      return;
    }

    final updated = widget.store.updateHabit(
      existing.id,
      name: name,
      icon: _icon,
      period: _period,
    );
    if (updated == null) {
      Navigator.of(context).pop();
      return;
    }
    HapticFeedback.lightImpact();
    Navigator.of(context).pop(HabitEditorResult.updated(updated));
  }

  void _delete() {
    final existing = widget.habit;
    if (existing == null) {
      return;
    }
    final removal = widget.store.removeHabit(existing.id);
    if (removal == null) {
      Navigator.of(context).pop();
      return;
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(HabitEditorResult.deleted(removal));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Material(
      color: scheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Form(
        key: _formKey,
        child: ListView(
          controller: widget.scrollController,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(24, 10, 24, 24 + bottomInset),
          children: [
            Center(
              child: Container(
                width: 32,
                height: 4,
                decoration: BoxDecoration(
                  color: scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _isEditing ? 'Edit habit' : 'New habit',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  tooltip: 'Close',
                  icon: Icon(Icons.close_rounded, color: scheme.onSurfaceVariant),
                ),
              ],
            ),
            Text(
              _isEditing
                  ? 'Adjust the details of your daily habit.'
                  : 'What is one small thing you want to repeat each day?',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              key: const Key('habit-name-field'),
              controller: _nameController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 40,
              onFieldSubmitted: (_) => _save(),
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Drink a glass of water',
                prefixIcon: Icon(Icons.edit_note_rounded),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Give this habit a short name.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            const _SectionLabel('Choose an icon'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in _iconOptions)
                  _IconChoice(
                    option: option,
                    selected: _icon == option.icon,
                    onTap: () {
                      setState(() => _icon = option.icon);
                      HapticFeedback.selectionClick();
                    },
                  ),
              ],
            ),
            const SizedBox(height: 22),
            const _SectionLabel('When will you do it?'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final period in HabitPeriod.values)
                  ChoiceChip(
                    avatar: Icon(
                      period.icon,
                      size: 18,
                      color: _period == period
                          ? scheme.onSecondaryContainer
                          : scheme.onSurfaceVariant,
                    ),
                    label: Text(period.label),
                    selected: _period == period,
                    showCheckmark: false,
                    side: BorderSide(
                      color: _period == period ? scheme.primary : scheme.outlineVariant,
                      width: _period == period ? 1.6 : 1,
                    ),
                    onSelected: (_) {
                      setState(() => _period = period);
                      HapticFeedback.selectionClick();
                    },
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Repeats every day on your checklist.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('save-habit-button'),
                onPressed: _save,
                icon: Icon(_isEditing ? Icons.check_rounded : Icons.add_rounded),
                label: Text(_isEditing ? 'Save changes' : 'Add habit'),
              ),
            ),
            if (_isEditing) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  key: const Key('delete-habit-button'),
                  onPressed: _delete,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: scheme.error,
                    side: BorderSide(color: scheme.error.withValues(alpha: 0.6)),
                  ),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Delete habit'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.onSurface,
        ),
      ),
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
      label: '${option.label} icon',
      child: ExcludeSemantics(
        child: Material(
          color: selected ? scheme.secondaryContainer : scheme.surfaceContainerHigh,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: 56,
              height: 56,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    option.icon,
                    size: 24,
                    color: selected
                        ? scheme.onSecondaryContainer
                        : scheme.onSurfaceVariant,
                  ),
                  if (selected)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Container(
                        width: 17,
                        height: 17,
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.check_rounded,
                          size: 13,
                          color: scheme.onPrimary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
