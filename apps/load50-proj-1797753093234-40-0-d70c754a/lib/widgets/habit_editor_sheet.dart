import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_tracker.dart';

Future<bool?> showHabitEditorSheet(
  BuildContext context, {
  required HabitTracker tracker,
  Habit? habit,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (BuildContext sheetContext) {
      final double keyboardInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: keyboardInset),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.92,
          minChildSize: 0.6,
          maxChildSize: 0.95,
          snap: true,
          snapSizes: const <double>[0.62, 0.92],
          builder: (
            BuildContext context,
            ScrollController scrollController,
          ) {
            return HabitEditorSheet(
              tracker: tracker,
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
    required this.tracker,
    required this.scrollController,
    this.habit,
  });

  final HabitTracker tracker;
  final ScrollController scrollController;
  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _cueController;
  late IconData _icon;
  late HabitAccent _accent;
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final Habit? habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _cueController = TextEditingController(text: habit?.cue ?? '');
    _icon = habit?.icon ?? habitIconOptions.first.icon;
    _accent = habit?.accent ?? HabitAccent.emerald;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cueController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusManager.instance.primaryFocus?.unfocus();
    final bool valid = _formKey.currentState?.validate() ?? false;
    if (!valid) {
      setState(() {
        _autovalidateMode = AutovalidateMode.onUserInteraction;
      });
      return;
    }
    HapticFeedback.lightImpact();
    final String name = _nameController.text.trim();
    final String cue = _cueController.text.trim();
    final Habit? existing = widget.habit;
    if (existing == null) {
      widget.tracker.addHabit(
        name: name,
        cue: cue,
        icon: _icon,
        accent: _accent,
      );
    } else {
      widget.tracker.updateHabit(
        existing.copyWith(name: name, cue: cue, icon: _icon, accent: _accent),
      );
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return SingleChildScrollView(
      controller: widget.scrollController,
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Form(
        key: _formKey,
        autovalidateMode: _autovalidateMode,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              _isEditing ? 'Edit habit' : 'New habit',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _isEditing
                  ? 'Adjust the name, cue, icon or accent color.'
                  : 'Keep it small and specific so it is easy to repeat.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              maxLength: 40,
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Drink a glass of water',
                counterText: '',
              ),
              validator: (String? value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Give your habit a name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _cueController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 60,
              decoration: const InputDecoration(
                labelText: 'Tiny cue (optional)',
                hintText: 'e.g. After breakfast',
                helperText: 'When or where will you do it?',
                counterText: '',
              ),
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 24),
            _SheetSectionHeader(
              label: 'Choose an icon',
              value: habitIconLabel(_icon),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: <Widget>[
                for (final HabitIconOption option in habitIconOptions)
                  _IconChoice(
                    option: option,
                    selected: _icon == option.icon,
                    onTap: () {
                      setState(() {
                        _icon = option.icon;
                      });
                      HapticFeedback.selectionClick();
                    },
                  ),
              ],
            ),
            const SizedBox(height: 24),
            _SheetSectionHeader(
              label: 'Accent color',
              value: _accent.label,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 10,
              children: <Widget>[
                for (final HabitAccent accent in HabitAccent.values)
                  _AccentChoice(
                    accent: accent,
                    selected: _accent == accent,
                    onTap: () {
                      setState(() {
                        _accent = accent;
                      });
                      HapticFeedback.selectionClick();
                    },
                  ),
              ],
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: _submit,
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: <Widget>[
                  Icon(
                    _isEditing ? Icons.check_rounded : Icons.add_rounded,
                    size: 20,
                  ),
                  Text(
                    _isEditing ? 'Save changes' : 'Add habit',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetSectionHeader extends StatelessWidget {
  const _SheetSectionHeader({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.titleMedium?.copyWith(
              color: scheme.onSurface,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.primary,
            ),
          ),
        ),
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
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: option.label,
      onTap: onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: option.label,
        child: Material(
          color: selected ? scheme.primary : scheme.surfaceContainerHighest,
          animationDuration: const Duration(milliseconds: 180),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: selected ? scheme.primary : scheme.outlineVariant,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: 52,
              height: 52,
              child: Icon(
                option.icon,
                size: 26,
                color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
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
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Brightness brightness = theme.brightness;
    return Semantics(
      button: true,
      selected: selected,
      label: '${accent.label} accent',
      onTap: onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: accent.label,
        child: Material(
          color: accent.container(brightness),
          animationDuration: const Duration(milliseconds: 180),
          shape: CircleBorder(
            side: BorderSide(
              color: selected ? scheme.onSurface : scheme.outlineVariant,
              width: selected ? 3 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 48,
              height: 48,
              child: selected
                  ? Icon(
                      Icons.check_rounded,
                      size: 24,
                      color: accent.onContainer(brightness),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
