import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controller.dart';
import '../dates.dart';
import '../models.dart';
import 'common.dart';

class HabitEditorResult {
  const HabitEditorResult({required this.draft});

  final HabitDraft draft;
}

Future<void> openHabitEditor(
  BuildContext context,
  HabitTrackerController controller, {
  Habit? habit,
}) async {
  final HabitEditorResult? result =
      await showModalBottomSheet<HabitEditorResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (BuildContext sheetContext) => HabitEditorSheet(habit: habit),
  );
  if (result == null || !context.mounted) {
    return;
  }

  if (habit == null) {
    controller.addHabit(result.draft);
  } else {
    controller.updateHabit(habit.id, result.draft);
  }

  showAppSnackBar(
    context,
    habit == null
        ? '${result.draft.name} added to your routine.'
        : '${result.draft.name} updated.',
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({super.key, this.habit});

  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  late final TextEditingController _nameController;
  late int _iconIndex;
  late int _toneIndex;
  late Set<int> _weekdays;
  String? _nameError;
  String? _dayError;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final Habit? habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _iconIndex = habit?.iconIndex ?? 0;
    _toneIndex = habit?.toneIndex ?? 0;
    _weekdays =
        habit == null ? <int>{1, 2, 3, 4, 5, 6, 7} : habit.weekdays.toSet();
    if (_weekdays.isEmpty) {
      _weekdays = <int>{1, 2, 3, 4, 5, 6, 7};
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String get _repeatSummary {
    if (_weekdays.isEmpty) {
      return 'Pick at least one day.';
    }
    if (_weekdays.length == 7) {
      return 'Repeats every day';
    }
    if (_weekdays.length == 5 &&
        _weekdays.containsAll(const <int>[1, 2, 3, 4, 5])) {
      return 'Repeats on weekdays';
    }
    return 'Repeats on ${repeatLabel(_weekdays)}';
  }

  void _toggleDay(int day, bool selected) {
    HapticFeedback.selectionClick();
    setState(() {
      if (selected) {
        _weekdays.add(day);
      } else {
        _weekdays.remove(day);
      }
      if (_weekdays.isNotEmpty) {
        _dayError = null;
      }
    });
  }

  void _submit() {
    final String name = _nameController.text.trim();
    setState(() {
      _nameError = name.isEmpty ? 'Add a name for this habit.' : null;
      _dayError = _weekdays.isEmpty ? 'Pick at least one day.' : null;
    });
    if (_nameError != null || _dayError != null) {
      return;
    }

    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(
      HabitEditorResult(
        draft: HabitDraft(
          name: name,
          iconIndex: _iconIndex,
          toneIndex: _toneIndex,
          weekdays: Set<int>.from(_weekdays),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Brightness brightness = theme.brightness;
    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final String? formError = _nameError ?? _dayError;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.92,
        minChildSize: 0.55,
        maxChildSize: 0.96,
        snap: true,
        snapSizes: const <double>[0.92],
        builder: (BuildContext context, ScrollController scrollController) {
          return Material(
            color: scheme.surfaceContainerHigh,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            clipBehavior: Clip.antiAlias,
            child: SafeArea(
              top: false,
              child: CustomScrollView(
                controller: scrollController,
                slivers: <Widget>[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Center(
                            child: Container(
                              width: 32,
                              height: 4,
                              decoration: BoxDecoration(
                                color: scheme.onSurfaceVariant
                                    .withValues(alpha: 0.4),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Semantics(
                                      header: true,
                                      child: Text(
                                        _isEditing ? 'Edit habit' : 'New habit',
                                        style: theme.textTheme.headlineSmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _isEditing
                                          ? 'Adjust the details that make it easier to keep going.'
                                          : 'Make it small, clear and easy to check off.',
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                tooltip: 'Close',
                                onPressed: () => Navigator.of(context).pop(),
                                icon: const Icon(Icons.close_rounded),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          TextField(
                            controller: _nameController,
                            textCapitalization: TextCapitalization.sentences,
                            textInputAction: TextInputAction.done,
                            maxLength: 40,
                            onChanged: (_) {
                              if (_nameError != null) {
                                setState(() => _nameError = null);
                              }
                            },
                            onSubmitted: (_) => _submit(),
                            decoration: InputDecoration(
                              labelText: 'Habit name',
                              hintText: 'e.g. Walk for 10 minutes',
                              errorText: _nameError,
                              counterText: '',
                              prefixIcon: const Icon(Icons.edit_outlined),
                            ),
                          ),
                          const SizedBox(height: 24),
                          const _FieldLabel('Choose an icon'),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: <Widget>[
                              for (var i = 0;
                                  i < HabitIcons.options.length;
                                  i++)
                                _IconChoice(
                                  option: HabitIcons.options[i],
                                  selected: _iconIndex == i,
                                  tone: HabitTones.at(_toneIndex),
                                  brightness: brightness,
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    setState(() => _iconIndex = i);
                                  },
                                ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          const _FieldLabel('Pick a color'),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            children: <Widget>[
                              for (var i = 0; i < HabitTones.all.length; i++)
                                _ColorChoice(
                                  tone: HabitTones.all[i],
                                  selected: _toneIndex == i,
                                  brightness: brightness,
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    setState(() => _toneIndex = i);
                                  },
                                ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          const _FieldLabel('Repeat on'),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: <Widget>[
                              for (var day = 1; day <= 7; day++)
                                FilterChip(
                                  label: Text(weekdayShortNames[day - 1]),
                                  selected: _weekdays.contains(day),
                                  onSelected: (bool selected) =>
                                      _toggleDay(day, selected),
                                  selectedColor: scheme.secondaryContainer,
                                  checkmarkColor: scheme.onSecondaryContainer,
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _repeatSummary,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: _dayError != null
                                  ? scheme.error
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 24),
                          if (formError != null) ...<Widget>[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Icon(
                                  Icons.error_outline_rounded,
                                  size: 20,
                                  color: scheme.error,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    formError,
                                    style: theme.textTheme.bodySmall
                                        ?.copyWith(color: scheme.error),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                          ],
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: const Text('Cancel'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: FilledButton(
                                  onPressed: _submit,
                                  child: Text(
                                    _isEditing ? 'Save changes' : 'Add habit',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.option,
    required this.selected,
    required this.tone,
    required this.brightness,
    required this.onTap,
  });

  final HabitIconOption option;
  final bool selected;
  final HabitTone tone;
  final Brightness brightness;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: '${option.label} icon',
      child: ExcludeSemantics(
        child: Tooltip(
          message: option.label,
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: selected
                      ? tone.container(brightness)
                      : scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color:
                        selected ? tone.accent(brightness) : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Icon(
                  option.icon,
                  size: 24,
                  color: selected
                      ? tone.accent(brightness)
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
    required this.tone,
    required this.selected,
    required this.brightness,
    required this.onTap,
  });

  final HabitTone tone;
  final bool selected;
  final Brightness brightness;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: '${tone.name} color',
      child: ExcludeSemantics(
        child: Tooltip(
          message: tone.name,
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: SizedBox(
                width: 48,
                height: 48,
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    width: 44,
                    height: 44,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? scheme.onSurface : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: tone.accent(brightness),
                      ),
                      child: selected
                          ? Icon(
                              Icons.check_rounded,
                              size: 20,
                              color: tone.onAccent(brightness),
                            )
                          : null,
                    ),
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
