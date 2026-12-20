import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../habit_store.dart';
import '../models.dart';

Future<void> showHabitEditorSheet(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) => HabitEditorSheet(store: store, habit: habit),
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({super.key, required this.store, this.habit});

  final HabitStore store;
  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  static const List<IconData> _iconChoices = <IconData>[
    Icons.water_drop_outlined,
    Icons.self_improvement_outlined,
    Icons.menu_book_outlined,
    Icons.directions_walk_rounded,
    Icons.edit_note_rounded,
    Icons.fitness_center_rounded,
    Icons.bedtime_outlined,
    Icons.brush_outlined,
    Icons.music_note_rounded,
    Icons.restaurant_outlined,
    Icons.spa_outlined,
    Icons.savings_outlined,
  ];

  late final TextEditingController _nameController;
  late HabitPeriod _period;
  late IconData _icon;
  String? _errorText;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _period = habit?.period ?? HabitPeriod.anytime;
    _icon = habit?.icon ?? _iconChoices.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _handleNameChanged(String value) {
    if (_errorText != null && value.trim().isNotEmpty) {
      setState(() => _errorText = null);
    }
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorText = 'Give your habit a short name.');
      HapticFeedback.selectionClick();
      return;
    }

    if (_isEditing) {
      widget.store.updateHabit(
        id: widget.habit!.id,
        name: name,
        icon: _icon,
        period: _period,
      );
    } else {
      widget.store.addHabit(name: name, icon: _icon, period: _period);
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final media = MediaQuery.of(context);

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: media.size.height * 0.9),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        _isEditing ? 'Edit habit' : 'New habit',
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Small, specific actions are easiest to repeat each day.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        key: const ValueKey('habit-name-field'),
                        controller: _nameController,
                        autofocus: !_isEditing,
                        maxLength: 48,
                        maxLines: 1,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.done,
                        onChanged: _handleNameChanged,
                        onSubmitted: (_) => _save(),
                        decoration: InputDecoration(
                          labelText: 'Habit name',
                          hintText: 'Read ten pages',
                          errorText: _errorText,
                          counterText: '',
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text('When will you do it?',
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: HabitPeriod.values.map((period) {
                          final selected = period == _period;
                          final foreground = selected
                              ? scheme.onSecondaryContainer
                              : scheme.onSurfaceVariant;
                          return ChoiceChip(
                            key: ValueKey('period-${period.name}'),
                            selected: selected,
                            showCheckmark: false,
                            selectedColor: scheme.secondaryContainer,
                            backgroundColor: scheme.surfaceContainerHigh,
                            side: BorderSide(
                              color: selected
                                  ? Colors.transparent
                                  : scheme.outlineVariant,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            onSelected: (_) {
                              HapticFeedback.selectionClick();
                              setState(() => _period = period);
                            },
                            label: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Icon(
                                  selected
                                      ? Icons.check_circle_rounded
                                      : period.icon,
                                  size: 18,
                                  color: foreground,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  period.label,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: foreground,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 24),
                      Text('Pick an icon',
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: <Widget>[
                          for (var index = 0;
                              index < _iconChoices.length;
                              index++)
                            _IconChoice(
                              icon: _iconChoices[index],
                              index: index,
                              selected: _icon == _iconChoices[index],
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _icon = _iconChoices[index]);
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const ValueKey('save-habit-button'),
                    onPressed: _save,
                    icon: Icon(
                      _isEditing ? Icons.check_rounded : Icons.add_rounded,
                    ),
                    label: Text(_isEditing ? 'Save changes' : 'Add habit'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.icon,
    required this.index,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final int index;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Icon option ${index + 1}',
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: selected ? scheme.primary : scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? scheme.primary : scheme.outlineVariant,
                width: selected ? 2 : 1,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: onTap,
                child: Center(
                  child: Icon(
                    icon,
                    size: 24,
                    color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
          if (selected)
            Positioned(
              top: -4,
              right: -4,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: scheme.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: scheme.primary, width: 1.5),
                ),
                child: Icon(Icons.check_rounded, size: 14, color: scheme.primary),
              ),
            ),
        ],
      ),
    );
  }
}
