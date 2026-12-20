import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';

Future<HabitDraft?> showHabitEditor(BuildContext context, {Habit? habit}) {
  return showModalBottomSheet<HabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) => HabitEditorSheet(habit: habit),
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
  late HabitGlyph _glyph;
  late int _accentIndex;
  String? _nameError;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _glyph = habit?.glyph ?? HabitGlyph.water;
    _accentIndex = habit?.accentIndex ?? 0;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Give your habit a short name');
      return;
    }
    HapticFeedback.lightImpact();
    Navigator.of(context).pop(
      HabitDraft(name: name, glyph: _glyph, accentIndex: _accentIndex),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final media = MediaQuery.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: media.size.height * 0.88),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                _isEditing ? 'Edit habit' : 'New habit',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Small steps, checked off every day.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                key: const ValueKey<String>('editor-name-field'),
                controller: _nameController,
                autofocus: true,
                maxLength: 40,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                onChanged: (_) {
                  if (_nameError != null) {
                    setState(() => _nameError = null);
                  }
                },
                decoration: InputDecoration(
                  labelText: 'Habit name',
                  hintText: 'e.g. Stretch for 5 minutes',
                  errorText: _nameError,
                  counterText: '',
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Icon',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final glyph in HabitGlyph.values)
                    _GlyphChoice(
                      glyph: glyph,
                      selected: glyph == _glyph,
                      accentIndex: _accentIndex,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _glyph = glyph);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Color',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (var i = 0; i < habitAccents.length; i++)
                    _AccentChoice(
                      index: i,
                      selected: i == _accentIndex,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _accentIndex = i);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                key: const ValueKey<String>('editor-submit'),
                onPressed: _submit,
                icon: Icon(
                  _isEditing ? Icons.check_rounded : Icons.add_rounded,
                ),
                label: Text(_isEditing ? 'Save changes' : 'Add habit'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlyphChoice extends StatelessWidget {
  const _GlyphChoice({
    required this.glyph,
    required this.selected,
    required this.accentIndex,
    required this.onTap,
  });

  final HabitGlyph glyph;
  final bool selected;
  final int accentIndex;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;
    final accent =
        habitAccents[accentIndex % habitAccents.length].resolve(brightness);
    final radius = BorderRadius.circular(14);

    return Semantics(
      button: true,
      selected: selected,
      label: '${glyph.label} icon',
      excludeSemantics: true,
      child: Tooltip(
        message: glyph.label,
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: selected
                    ? accent.withValues(
                        alpha: brightness == Brightness.dark ? 0.24 : 0.14,
                      )
                    : scheme.surfaceContainerLowest,
                borderRadius: radius,
                border: Border.all(
                  color: selected ? accent : scheme.outlineVariant,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    glyph.icon,
                    size: 24,
                    color: selected ? accent : scheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    glyph.label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color:
                          selected ? scheme.onSurface : scheme.onSurfaceVariant,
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
    required this.index,
    required this.selected,
    required this.onTap,
  });

  final int index;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = habitAccents[index];
    final accentColor = accent.resolve(theme.brightness);
    final onAccent =
        ThemeData.estimateBrightnessForColor(accentColor) == Brightness.dark
            ? Colors.white
            : const Color(0xFF1A1320);

    return Semantics(
      button: true,
      selected: selected,
      label: '${accent.label} color',
      excludeSemantics: true,
      child: Tooltip(
        message: accent.label,
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 48,
              height: 48,
              padding: const EdgeInsets.all(4),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? scheme.onSurface : Colors.transparent,
                  width: 2.5,
                ),
              ),
              child: Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accentColor,
                ),
                child: selected
                    ? Icon(Icons.check_rounded, size: 20, color: onAccent)
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
