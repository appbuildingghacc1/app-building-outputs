import 'package:flutter/material.dart';

import '../models/parking_spot.dart';
import 'spot_badge.dart';

Future<T?> showCarSpotSheet<T>({
  required BuildContext context,
  required Widget Function(
          BuildContext context, ScrollController scrollController)
      builder,
  double initialChildSize = 0.82,
  double minChildSize = 0.55,
  double maxChildSize = 0.94,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: Colors.black.withValues(alpha: 0.48),
    builder: (BuildContext sheetContext) {
      final reduceMotion = MediaQuery.disableAnimationsOf(sheetContext);
      final scheme = Theme.of(sheetContext).colorScheme;
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: initialChildSize,
        minChildSize: minChildSize,
        maxChildSize: maxChildSize,
        snap: true,
        snapSizes: <double>[initialChildSize, maxChildSize],
        snapAnimationDuration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 220),
        builder: (BuildContext context, ScrollController scrollController) {
          return Material(
            color: scheme.surfaceContainerLow,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            clipBehavior: Clip.antiAlias,
            child: builder(context, scrollController),
          );
        },
      );
    },
  );
}

class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Center(
        child: Container(
          width: 40,
          height: 5,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.outlineVariant,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }
}

Future<void> showHowItWorksSheet(BuildContext context) {
  return showCarSpotSheet<void>(
    context: context,
    initialChildSize: 0.86,
    minChildSize: 0.62,
    maxChildSize: 0.95,
    builder: (BuildContext context, ScrollController scrollController) {
      return _HowItWorksSheet(scrollController: scrollController);
    },
  );
}

class _HowItWorksSheet extends StatelessWidget {
  const _HowItWorksSheet({required this.scrollController});

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return ListView(
      controller: scrollController,
      padding: EdgeInsets.fromLTRB(24, 12, 24, 24 + keyboardInset),
      children: <Widget>[
        const _DragHandle(),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'How CarSpot works',
                  style: theme.textTheme.titleLarge,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Close',
              icon: const Icon(Icons.close_rounded),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const _HowItWorksStep(
          number: '1',
          title: 'Save in one tap',
          body:
              "Park, open CarSpot, and tap Save parking spot. Your car's pin is kept in Saved.",
        ),
        const SizedBox(height: 10),
        const _HowItWorksStep(
          number: '2',
          title: 'Add the detail that matters',
          body:
              'Name the spot and note the level, bay, or nearest landmark so tired you can find it fast.',
        ),
        const SizedBox(height: 10),
        const _HowItWorksStep(
          number: '3',
          title: 'Walk back with confidence',
          body:
              'Start the walking preview or open your pin in Google Maps or Apple Maps for turn-by-turn directions.',
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.secondaryContainer.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                Icons.auto_awesome_rounded,
                size: 22,
                color: scheme.onSecondaryContainer,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Preview mode',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Location and walking progress are simulated in this demo so every step works without permissions. Map handoffs pass your saved pin to the app you choose.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it'),
          ),
        ),
      ],
    );
  }
}

class _HowItWorksStep extends StatelessWidget {
  const _HowItWorksStep({
    required this.number,
    required this.title,
    required this.body,
  });

  final String number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Text(
              number,
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Future<SpotDraft?> showSpotEditor(BuildContext context, ParkingSpot spot) {
  return showCarSpotSheet<SpotDraft>(
    context: context,
    initialChildSize: 0.9,
    minChildSize: 0.64,
    maxChildSize: 0.97,
    builder: (BuildContext context, ScrollController scrollController) {
      return _SpotEditorSheet(spot: spot, scrollController: scrollController);
    },
  );
}

class _SpotEditorSheet extends StatefulWidget {
  const _SpotEditorSheet({
    required this.spot,
    required this.scrollController,
  });

  final ParkingSpot spot;
  final ScrollController scrollController;

  @override
  State<_SpotEditorSheet> createState() => _SpotEditorSheetState();
}

class _SpotEditorSheetState extends State<_SpotEditorSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _detailController;
  late SpotKind _kind;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.spot.label);
    _detailController = TextEditingController(text: widget.spot.detail);
    _kind = widget.spot.kind;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _detailController.dispose();
    super.dispose();
  }

  void _submit() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    Navigator.of(context).pop(
      SpotDraft(
        label: _nameController.text.trim(),
        detail: _detailController.text.trim(),
        kind: _kind,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return Form(
      key: _formKey,
      child: ListView(
        controller: widget.scrollController,
        padding: EdgeInsets.fromLTRB(24, 12, 24, 24 + keyboardInset),
        children: <Widget>[
          const _DragHandle(),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Edit spot details',
                        style: theme.textTheme.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      "A little context goes a long way when you're tired.",
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Close',
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            maxLength: 40,
            decoration: const InputDecoration(
              labelText: 'Spot name',
              hintText: 'e.g. Market Square Garage',
              prefixIcon: Icon(Icons.local_parking_rounded),
            ),
            validator: (String? value) {
              if (value == null || value.trim().isEmpty) {
                return 'Give this spot a short name.';
              }
              return null;
            },
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _detailController,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            maxLength: 120,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Details (optional)',
              hintText: 'Level, bay, landmark, or a reminder',
              alignLabelWithHint: true,
            ),
            onFieldSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 8),
          Text('Parking type', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final kind in SpotKind.values)
                ChoiceChip(
                  label: Text(spotKindLabel(kind)),
                  avatar: Icon(
                    _kind == kind
                        ? Icons.check_circle_rounded
                        : spotKindIcon(kind),
                    size: 18,
                  ),
                  selected: _kind == kind,
                  showCheckmark: false,
                  onSelected: (bool selected) {
                    if (selected) {
                      setState(() => _kind = kind);
                    }
                  },
                ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.check_rounded),
              label: const Text('Save details'),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
          ),
        ],
      ),
    );
  }
}
