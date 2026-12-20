import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';

class HabitIconOption {
  const HabitIconOption(this.label, this.icon);

  final String label;
  final IconData icon;
}

const List<HabitIconOption> habitIconOptions = <HabitIconOption>[
  HabitIconOption('Water', Icons.water_drop),
  HabitIconOption('Read', Icons.menu_book),
  HabitIconOption('Move', Icons.directions_walk),
  HabitIconOption('Calm', Icons.self_improvement),
  HabitIconOption('Fitness', Icons.fitness_center),
  HabitIconOption('Sleep', Icons.bedtime),
  HabitIconOption('Food', Icons.restaurant),
  HabitIconOption('Create', Icons.brush),
  HabitIconOption('Music', Icons.music_note),
  HabitIconOption('Focus', Icons.code),
  HabitIconOption('Save', Icons.savings),
  HabitIconOption('Kindness', Icons.favorite),
  HabitIconOption('Self care', Icons.spa),
  HabitIconOption('Mindset', Icons.psychology),
];

Future<bool?> showAddHabitSheet(BuildContext context, HabitStore store) {
  final ColorScheme scheme = Theme.of(context).colorScheme;

  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: scheme.surfaceContainerLow,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (BuildContext context) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.64,
        minChildSize: 0.45,
        maxChildSize: 0.92,
        snap: true,
        snapSizes: const <double>[0.64, 0.92],
        builder: (BuildContext context, ScrollController controller) {
          return _AddHabitForm(store: store, scrollController: controller);
        },
      );
    },
  );
}

class _AddHabitForm extends StatefulWidget {
  const _AddHabitForm({
    required this.store,
    required this.scrollController,
  });

  final HabitStore store;
  final ScrollController scrollController;

  @override
  State<_AddHabitForm> createState() => _AddHabitFormState();
}

class _AddHabitFormState extends State<_AddHabitForm> {
  final TextEditingController _controller = TextEditingController();
  HabitIconOption _selected = habitIconOptions.first;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final String name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() {
        _error = 'Give your habit a name first.';
      });
      return;
    }

    HapticFeedback.mediumImpact();
    widget.store.addHabit(name, _selected.icon);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return ListView(
      controller: widget.scrollController,
      padding: EdgeInsets.fromLTRB(24, 8, 24, 24 + bottomInset),
      children: <Widget>[
        Text(
          'New habit',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Pick a name and a symbol. You can check it off each day.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          maxLength: 60,
          onChanged: (_) {
            if (_error != null) {
              setState(() {
                _error = null;
              });
            }
          },
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            labelText: 'Habit name',
            hintText: 'e.g. Stretch for 5 minutes',
            counterText: '',
            errorText: _error,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Choose a symbol',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final HabitIconOption option in habitIconOptions)
              ChoiceChip(
                avatar: Icon(
                  option.icon,
                  size: 18,
                  color: _selected == option
                      ? scheme.onSecondaryContainer
                      : scheme.onSurfaceVariant,
                ),
                label: Text(option.label),
                selected: _selected == option,
                showCheckmark: false,
                onSelected: (_) {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _selected = option;
                  });
                },
              ),
          ],
        ),
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.check),
            label: const Text('Add habit'),
          ),
        ),
      ],
    );
  }
}
