import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

/// A validated payload returned by the new habit sheet.
class HabitDraft {
  const HabitDraft({
    required this.name,
    required this.iconIndex,
    required this.colorIndex,
  });

  final String name;
  final int iconIndex;
  final int colorIndex;
}

/// Opens the single bottom sheet used to create a habit and persists it.
Future<void> showNewHabitSheet(BuildContext context, HabitStore store) async {
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final HabitDraft? draft = await showModalBottomSheet<HabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext context) => const NewHabitSheet(),
  );
  if (draft == null) {
    return;
  }
  store.addHabit(
    name: draft.name,
    iconIndex: draft.iconIndex,
    colorIndex: draft.colorIndex,
  );
  HapticFeedback.mediumImpact();
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text('${draft.name} added to your day')),
    );
}

class NewHabitSheet extends StatefulWidget {
  const NewHabitSheet({super.key});

  @override
  State<NewHabitSheet> createState() => _NewHabitSheetState();
}

class _NewHabitSheetState extends State<NewHabitSheet> {
  final TextEditingController _controller = TextEditingController();
  int _iconIndex = 0;
  int _colorIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTextChanged)
      ..dispose();
    super.dispose();
  }

  void _onTextChanged() => setState(() {});

  void _submit() {
    final String name = _controller.text.trim();
    if (name.isEmpty) {
      return;
    }
    Navigator.of(context).pop(
      HabitDraft(
        name: name,
        iconIndex: _iconIndex,
        colorIndex: _colorIndex,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool canSubmit = _controller.text.trim().isNotEmpty;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('New habit', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Pick a small action you can repeat every day.',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 28,
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Read 20 minutes',
                counterText: '',
              ),
            ),
            const SizedBox(height: 20),
            Text('Icon', style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: List<Widget>.generate(
                HabitPalette.icons.length,
                _buildIconChoice,
              ),
            ),
            const SizedBox(height: 24),
            Text('Color', style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: List<Widget>.generate(
                HabitPalette.colors.length,
                _buildColorChoice,
              ),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: canSubmit ? _submit : null,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add habit'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconChoice(int index) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool selected = index == _iconIndex;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Habit icon ${index + 1}',
      child: InkResponse(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _iconIndex = index);
        },
        radius: 28,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: selected
                ? scheme.secondaryContainer
                : scheme.surfaceContainerHighest,
            border: Border.all(
              color: selected ? scheme.primary : Colors.transparent,
              width: 2,
            ),
          ),
          child: Icon(
            HabitPalette.icons[index],
            size: 24,
            color: selected
                ? scheme.onSecondaryContainer
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _buildColorChoice(int index) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool selected = index == _colorIndex;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Habit color ${index + 1}',
      child: InkResponse(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _colorIndex = index);
        },
        radius: 26,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: HabitPalette.colors[index],
            border: Border.all(
              color: selected ? scheme.onSurface : Colors.transparent,
              width: 3,
            ),
          ),
          child: selected
              ? const Icon(Icons.check_rounded, color: Colors.white, size: 22)
              : null,
        ),
      ),
    );
  }
}
