import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_controller.dart';
import '../theme.dart';
import '../utils/dates.dart';

class HabitIconChoice {
  const HabitIconChoice(this.label, this.icon);

  final String label;
  final IconData icon;
}

const List<HabitIconChoice> habitIconChoices = [
  HabitIconChoice('Water', Icons.water_drop_rounded),
  HabitIconChoice('Move', Icons.directions_run_rounded),
  HabitIconChoice('Read', Icons.menu_book_rounded),
  HabitIconChoice('Breathe', Icons.self_improvement_rounded),
  HabitIconChoice('Sleep', Icons.bedtime_rounded),
  HabitIconChoice('Meals', Icons.restaurant_rounded),
  HabitIconChoice('Journal', Icons.edit_note_rounded),
  HabitIconChoice('Tidy', Icons.cleaning_services_rounded),
  HabitIconChoice('Health', Icons.favorite_rounded),
  HabitIconChoice('Savings', Icons.savings_rounded),
  HabitIconChoice('Music', Icons.music_note_rounded),
  HabitIconChoice('Focus', Icons.center_focus_strong_rounded),
];

Future<void> showHabitEditor(
  BuildContext context,
  HabitController controller, {
  Habit? habit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.48),
    builder: (sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.94,
        minChildSize: 0.6,
        maxChildSize: 0.94,
        snap: true,
        snapSizes: const [0.94],
        builder: (context, scrollController) {
          return HabitEditorSheet(
            controller: controller,
            existing: habit,
            scrollController: scrollController,
          );
        },
      );
    },
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({
    super.key,
    required this.controller,
    required this.scrollController,
    this.existing,
  });

  final HabitController controller;
  final ScrollController scrollController;
  final Habit? existing;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late IconData _icon;
  late Color _color;
  late HabitTime _time;
  late bool _everyDay;
  late Set<int> _weekdays;
  bool _showDayError = false;
  bool _submitted = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _icon = existing?.icon ?? habitIconChoices.first.icon;
    _color = existing?.color ?? habitAccents.first.color;
    _time = existing?.time ?? HabitTime.anytime;
    _everyDay = existing?.isEveryDay ?? true;
    _weekdays = existing == null ? {...allWeekdays} : {...existing.weekdays};
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _pickIcon(IconData icon) {
    HapticFeedback.selectionClick();
    setState(() => _icon = icon);
  }

  void _pickColor(Color color) {
    HapticFeedback.selectionClick();
    setState(() => _color = color);
  }

  void _pickTime(HabitTime time) {
    HapticFeedback.selectionClick();
    setState(() => _time = time);
  }

  void _setEveryDay(bool everyDay) {
    if (_everyDay == everyDay) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _everyDay = everyDay;
      _showDayError = false;
      if (everyDay) {
        _weekdays = {...allWeekdays};
      }
    });
  }

  void _toggleWeekday(int day, bool selected) {
    HapticFeedback.selectionClick();
    setState(() {
      if (selected) {
        _weekdays.add(day);
      } else {
        _weekdays.remove(day);
      }
      if (_weekdays.isNotEmpty) {
        _showDayError = false;
      }
    });
  }

  void _save() {
    FocusScope.of(context).unfocus();
    setState(() {
      _submitted = true;
      _showDayError = !_everyDay && _weekdays.isEmpty;
    });
    final formIsValid = _formKey.currentState?.validate() ?? false;
    if (!formIsValid || (!_everyDay && _weekdays.isEmpty)) {
      return;
    }

    final weekdays = _everyDay ? {...allWeekdays} : {..._weekdays};
    final name = _nameController.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    final messenger = ScaffoldMessenger.of(context);
    final existing = widget.existing;
    if (existing == null) {
      widget.controller.addHabit(
        name: name,
        icon: _icon,
        color: _color,
        time: _time,
        weekdays: weekdays,
      );
    } else {
      widget.controller.updateHabit(
        existing.copyWith(
          name: name,
          icon: _icon,
          color: _color,
          time: _time,
          weekdays: weekdays,
        ),
      );
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            _isEditing ? 'Habit updated.' : 'Habit added to your checklist.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.paddingOf(context).bottom;

    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: Form(
        key: _formKey,
        child: ListView(
          controller: widget.scrollController,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(
            20,
            10,
            20,
            24 + safeBottom + bottomInset,
          ),
          children: [
            Center(
              child: ExcludeSemantics(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.onSurfaceVariant.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _isEditing ? 'Edit habit' : 'New habit',
                    style: texts.headlineSmall?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: 'Close',
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 36,
              onFieldSubmitted: (_) => _save(),
              autovalidateMode: _submitted
                  ? AutovalidateMode.onUserInteraction
                  : AutovalidateMode.disabled,
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Stretch for 5 minutes',
                prefixIcon: Icon(Icons.edit_rounded),
              ),
              validator: (value) {
                final name = value?.trim() ?? '';
                if (name.isEmpty) {
                  return 'Give this habit a name.';
                }
                if (name.length < 2) {
                  return 'Use at least 2 characters.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _FieldLabel(title: 'Icon', helper: 'Pick a simple visual cue.'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final choice in habitIconChoices)
                  _IconChoice(
                    choice: choice,
                    selected: _icon == choice.icon,
                    onTap: () => _pickIcon(choice.icon),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            const _FieldLabel(title: 'Color'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 8,
              children: [
                for (final accent in habitAccents)
                  _AccentChoice(
                    accent: accent,
                    selected: _color == accent.color,
                    onTap: () => _pickColor(accent.color),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            const _FieldLabel(title: 'When'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final time in HabitTime.values)
                  _ChoiceChip(
                    label: time.label,
                    icon: time.icon,
                    selected: _time == time,
                    onSelected: (_) => _pickTime(time),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            const _FieldLabel(title: 'Repeat'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _ChoiceChip(
                  label: 'Every day',
                  icon: Icons.event_available_rounded,
                  selected: _everyDay,
                  onSelected: (_) => _setEveryDay(true),
                ),
                _ChoiceChip(
                  label: 'Specific days',
                  icon: Icons.date_range_rounded,
                  selected: !_everyDay,
                  onSelected: (_) => _setEveryDay(false),
                ),
              ],
            ),
            if (!_everyDay) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final day in const [1, 2, 3, 4, 5, 6, 7])
                    FilterChip(
                      label: Text(weekdayShort(day)),
                      selected: _weekdays.contains(day),
                      onSelected: (selected) => _toggleWeekday(day, selected),
                      selectedColor: colors.secondaryContainer,
                      backgroundColor: colors.surfaceContainerHighest
                          .withValues(alpha: 0.45),
                      checkmarkColor: colors.onSecondaryContainer,
                      side: BorderSide(
                        color: _weekdays.contains(day)
                            ? Colors.transparent
                            : colors.outlineVariant,
                      ),
                      labelStyle: texts.labelLarge?.copyWith(
                        color: _weekdays.contains(day)
                            ? colors.onSecondaryContainer
                            : colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
              if (_showDayError) ...[
                const SizedBox(height: 8),
                Text(
                  'Choose at least one day.',
                  style: texts.bodyMedium?.copyWith(
                    color: colors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
            const SizedBox(height: 28),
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
            const SizedBox(height: 12),
            Text(
              _isEditing
                  ? 'Changes shape your checklist from today onward.'
                  : 'You can edit the icon, days and timing any time.',
              textAlign: TextAlign.center,
              style: texts.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.title, this.helper});

  final String title;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: texts.titleSmall?.copyWith(
            color: colors.onSurface,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (helper != null) ...[
          const SizedBox(height: 2),
          Text(
            helper!,
            style: texts.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    return ChoiceChip(
      label: Text(label),
      avatar: Icon(
        icon,
        size: 18,
        color: selected ? colors.onSecondaryContainer : colors.onSurfaceVariant,
      ),
      selected: selected,
      onSelected: onSelected,
      showCheckmark: false,
      selectedColor: colors.secondaryContainer,
      backgroundColor: colors.surfaceContainerHighest.withValues(alpha: 0.45),
      side: BorderSide(
        color: selected ? Colors.transparent : colors.outlineVariant,
      ),
      labelStyle: texts.labelLarge?.copyWith(
        color: selected ? colors.onSecondaryContainer : colors.onSurfaceVariant,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.choice,
    required this.selected,
    required this.onTap,
  });

  final HabitIconChoice choice;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: '${choice.label} icon',
      child: ExcludeSemantics(
        child: Tooltip(
          message: choice.label,
          child: InkResponse(
            onTap: onTap,
            radius: 26,
            child: SizedBox(
              width: 52,
              height: 52,
              child: Stack(
                children: [
                  Positioned(
                    left: 4,
                    top: 4,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: selected
                            ? colors.primaryContainer
                            : colors.surfaceContainerHighest.withValues(
                                alpha: 0.55,
                              ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected
                              ? colors.primary
                              : colors.outlineVariant.withValues(alpha: 0.6),
                          width: selected ? 2 : 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        choice.icon,
                        size: 24,
                        color: selected
                            ? colors.onPrimaryContainer
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (selected)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: colors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: colors.surfaceContainerLow,
                            width: 2,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.check_rounded,
                          size: 12,
                          color: colors.onPrimary,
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

class _AccentChoice extends StatelessWidget {
  const _AccentChoice({
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  final HabitAccent accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final checkColor =
        ThemeData.estimateBrightnessForColor(accent.color) == Brightness.dark
        ? Colors.white
        : Colors.black;
    return Semantics(
      button: true,
      selected: selected,
      label: '${accent.label} color',
      child: ExcludeSemantics(
        child: Tooltip(
          message: accent.label,
          child: InkResponse(
            onTap: onTap,
            radius: 24,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: accent.color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? colors.onSurface : Colors.transparent,
                      width: 2,
                    ),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: accent.color.withValues(alpha: 0.32),
                              spreadRadius: 4,
                              blurRadius: 0,
                            ),
                          ]
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: selected
                      ? Icon(Icons.check_rounded, size: 20, color: checkColor)
                      : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
