import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';

class HabitDraft {
  const HabitDraft({
    required this.name,
    required this.icon,
    required this.color,
  });

  final String name;
  final IconData icon;
  final Color color;
}

const List<({IconData icon, String label})> _defaultIconOptions = [
  (icon: Icons.water_drop_rounded, label: 'Water'),
  (icon: Icons.menu_book_rounded, label: 'Reading'),
  (icon: Icons.directions_walk_rounded, label: 'Walking'),
  (icon: Icons.self_improvement_rounded, label: 'Mindfulness'),
  (icon: Icons.fitness_center_rounded, label: 'Fitness'),
  (icon: Icons.bedtime_rounded, label: 'Sleep'),
  (icon: Icons.local_florist_rounded, label: 'Nature'),
  (icon: Icons.coffee_rounded, label: 'Coffee'),
];

const List<String> _colorNames = [
  'Evergreen',
  'Ocean',
  'Terracotta',
  'Violet',
  'Rose',
  'Lagoon',
];

Future<HabitDraft?> showHabitEditor(
  BuildContext context, {
  Habit? habit,
}) {
  final scheme = Theme.of(context).colorScheme;
  return showModalBottomSheet<HabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: scheme.surfaceContainerLow,
    barrierColor: Colors.black54,
    builder: (sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.88,
        minChildSize: 0.62,
        maxChildSize: 0.96,
        builder: (context, scrollController) {
          return HabitEditorSheet(
            habit: habit,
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
    required this.scrollController,
    this.habit,
  });

  final ScrollController scrollController;
  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  late final TextEditingController _nameController;
  late IconData _selectedIcon;
  late Color _selectedColor;

  bool get _isEditing => widget.habit != null;

  List<({IconData icon, String label})> get _iconOptions {
    final current = widget.habit?.icon;
    if (current == null ||
        _defaultIconOptions.any((option) => option.icon == current)) {
      return _defaultIconOptions;
    }
    return [(icon: current, label: 'Current symbol'), ..._defaultIconOptions];
  }

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.habit?.name ?? '');
    _selectedIcon = widget.habit?.icon ?? _defaultIconOptions.first.icon;
    _selectedColor = widget.habit?.color ?? HabitPalette.choices.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop(
      HabitDraft(name: name, icon: _selectedIcon, color: _selectedColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ListView(
        controller: widget.scrollController,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _isEditing ? 'Edit habit' : 'New habit',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurface,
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
          const SizedBox(height: 4),
          Text(
            _isEditing
                ? 'Adjust the name, symbol, or color.'
                : 'Choose one small action to repeat every day.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            maxLength: 40,
            onSubmitted: (_) => _save(),
            decoration: const InputDecoration(
              labelText: 'Habit name',
              hintText: 'e.g. Stretch for five minutes',
              prefixIcon: Icon(Icons.edit_rounded),
              counterText: '',
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Pick a symbol',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final option in _iconOptions)
                _IconChoice(
                  option: option,
                  selected: _selectedIcon == option.icon,
                  accent: HabitPalette.accentOn(
                    _selectedColor,
                    theme.brightness,
                  ),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedIcon = option.icon);
                  },
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Choose a color',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var i = 0; i < HabitPalette.choices.length; i++)
                _ColorChoice(
                  color: HabitPalette.choices[i],
                  name: _colorNames[i],
                  selected: _selectedColor == HabitPalette.choices[i],
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedColor = HabitPalette.choices[i]);
                  },
                ),
            ],
          ),
          const SizedBox(height: 24),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _nameController,
            builder: (context, value, _) {
              final canSave = value.text.trim().isNotEmpty;
              return SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: canSave ? _save : null,
                  style: AppButtonStyles.primary(context),
                  icon: Icon(
                    _isEditing ? Icons.check_rounded : Icons.add_rounded,
                  ),
                  label: Text(_isEditing ? 'Save changes' : 'Create habit'),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.event_repeat_rounded,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Repeats every day',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.option,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final ({IconData icon, String label}) option;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background = selected ? accent : scheme.surfaceContainerHighest;
    final foreground =
        selected ? HabitPalette.onAccent(accent) : scheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      label: option.label,
      child: ExcludeSemantics(
        child: Material(
          color: background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: selected ? accent : Colors.transparent,
              width: 2,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: 56,
              height: 56,
              child: Icon(option.icon, color: foreground, size: 26),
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = HabitPalette.accentOn(color, theme.brightness);
    final foreground = HabitPalette.onAccent(accent);

    return Semantics(
      button: true,
      selected: selected,
      label: name,
      child: ExcludeSemantics(
        child: Material(
          color: accent,
          shape: CircleBorder(
            side: BorderSide(
              color: selected ? scheme.onSurface : Colors.transparent,
              width: 3,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 52,
              height: 52,
              child: selected
                  ? Icon(Icons.check_rounded, color: foreground, size: 26)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
