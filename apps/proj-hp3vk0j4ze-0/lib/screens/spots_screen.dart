import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../actions/spot_actions.dart';
import '../models/parking_spot.dart';
import '../state/car_spot_scope.dart';
import '../utils/formatters.dart';
import '../utils/route_geometry.dart';
import '../widgets/calm_empty_state.dart';
import '../widgets/spot_badge.dart';

enum _SpotMenuAction { edit, makeActive, remove }

class SpotsScreen extends StatelessWidget {
  const SpotsScreen({
    super.key,
    required this.onOpenGuide,
  });

  final VoidCallback onOpenGuide;

  void _guideTo(BuildContext context, ParkingSpot spot) {
    final controller = CarSpotScope.read(context);
    final isActive = controller.activeSpot?.id == spot.id;
    HapticFeedback.mediumImpact();
    if (!isActive) {
      controller.setActiveSpot(spot.id);
    }
    onOpenGuide();
  }

  void _setActive(BuildContext context, ParkingSpot spot) {
    final controller = CarSpotScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    HapticFeedback.selectionClick();
    controller.setActiveSpot(spot.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${spot.label} is now your parked spot.'),
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'Walk there',
            onPressed: onOpenGuide,
          ),
        ),
      );
  }

  void _remove(BuildContext context, ParkingSpot spot) {
    final controller = CarSpotScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final removal = controller.removeSpot(spot.id);
    if (removal == null) {
      return;
    }
    HapticFeedback.selectionClick();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed ${spot.label}.'),
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              controller.restoreSpot(removal);
              HapticFeedback.lightImpact();
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final controller = CarSpotScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final spots = controller.spots;

    return CustomScrollView(
      slivers: <Widget>[
        SliverAppBar.medium(
          title: const Text('Saved spots'),
          actions: <Widget>[
            if (spots.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: IconButton.filledTonal(
                  tooltip: 'Save current spot',
                  onPressed: () => saveSpotOneTap(context),
                  icon: const Icon(Icons.add_location_alt_rounded),
                ),
              ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate(<Widget>[
              if (spots.isEmpty)
                Container(
                  key: const Key('empty-spots-card'),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: scheme.outlineVariant.withValues(alpha: 0.65),
                    ),
                  ),
                  child: CalmEmptyState(
                    icon: Icons.bookmarks_rounded,
                    title: 'No saved spots yet',
                    message:
                        'Save where you parked and it will wait here whenever you need to walk back.',
                    action: FilledButton.icon(
                      key: const Key('save-spot-button'),
                      onPressed: () => saveSpotOneTap(context),
                      icon: const Icon(Icons.add_location_alt_rounded),
                      label: const Text('Save parking spot'),
                    ),
                  ),
                )
              else ...<Widget>[
                Text(
                  '${spots.length} ${spots.length == 1 ? 'spot' : 'spots'} saved',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Set any spot as parked to start a walk back.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const Key('save-spot-button'),
                    onPressed: () => saveSpotOneTap(context),
                    icon: const Icon(Icons.add_location_alt_rounded),
                    label: const Text('Save current spot'),
                  ),
                ),
                const SizedBox(height: 20),
                for (var index = 0; index < spots.length; index++) ...<Widget>[
                  if (index > 0) const SizedBox(height: 12),
                  _SpotCard(
                    key: ValueKey<String>('spot-card-${spots[index].id}'),
                    spot: spots[index],
                    isActive: spots[index].id == controller.activeSpot?.id,
                    now: controller.now,
                    distance: distanceMeters(
                      controller.userLocation,
                      spots[index].location,
                    ),
                    onGuide: () => _guideTo(context, spots[index]),
                    onEdit: () => editSpotDetails(context, spots[index].id),
                    onSetActive: () => _setActive(context, spots[index]),
                    onRemove: () => _remove(context, spots[index]),
                  ),
                ],
              ],
            ]),
          ),
        ),
      ],
    );
  }
}

class _SpotCard extends StatelessWidget {
  const _SpotCard({
    super.key,
    required this.spot,
    required this.isActive,
    required this.now,
    required this.distance,
    required this.onGuide,
    required this.onEdit,
    required this.onSetActive,
    required this.onRemove,
  });

  final ParkingSpot spot;
  final bool isActive;
  final DateTime now;
  final double distance;
  final VoidCallback onGuide;
  final VoidCallback onEdit;
  final VoidCallback onSetActive;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isActive
              ? scheme.primary.withValues(alpha: 0.55)
              : scheme.outlineVariant.withValues(alpha: 0.65),
          width: isActive ? 1.5 : 1,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SpotKindBadge(kind: spot.kind, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      spot.label,
                      style: theme.textTheme.titleMedium?.copyWith(height: 1.2),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      spot.detail.isNotEmpty
                          ? spot.detail
                          : formatSavedLabel(spot.savedAt, now),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              PopupMenuButton<_SpotMenuAction>(
                tooltip: 'Options for ${spot.label}',
                icon: const Icon(Icons.more_vert_rounded),
                onSelected: (_SpotMenuAction action) {
                  switch (action) {
                    case _SpotMenuAction.edit:
                      onEdit();
                      break;
                    case _SpotMenuAction.makeActive:
                      onSetActive();
                      break;
                    case _SpotMenuAction.remove:
                      onRemove();
                      break;
                  }
                },
                itemBuilder: (BuildContext context) {
                  return <PopupMenuEntry<_SpotMenuAction>>[
                    const PopupMenuItem<_SpotMenuAction>(
                      value: _SpotMenuAction.edit,
                      child: _MenuRow(
                        icon: Icons.edit_outlined,
                        label: 'Edit details',
                      ),
                    ),
                    if (!isActive)
                      const PopupMenuItem<_SpotMenuAction>(
                        value: _SpotMenuAction.makeActive,
                        child: _MenuRow(
                          icon: Icons.local_parking_rounded,
                          label: 'Set as parked',
                        ),
                      ),
                    PopupMenuItem<_SpotMenuAction>(
                      value: _SpotMenuAction.remove,
                      child: _MenuRow(
                        icon: Icons.delete_outline_rounded,
                        label: 'Remove spot',
                        color: scheme.error,
                      ),
                    ),
                  ];
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              if (isActive)
                InfoPill(
                  icon: Icons.check_circle_rounded,
                  label: 'Parked now',
                  background: scheme.primaryContainer,
                  foreground: scheme.onPrimaryContainer,
                ),
              InfoPill(
                icon: Icons.schedule_rounded,
                label: formatRelativeTime(spot.savedAt, now),
                background: scheme.surfaceContainerHighest,
                foreground: scheme.onSurfaceVariant,
              ),
              InfoPill(
                icon: Icons.straighten_rounded,
                label: '${formatDistance(distance)} away',
                background: scheme.surfaceContainerHighest,
                foreground: scheme.onSurfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onGuide,
              icon: Icon(
                isActive
                    ? Icons.near_me_rounded
                    : Icons.directions_walk_rounded,
              ),
              label: Text(isActive ? 'Guide me back' : 'Walk here'),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    this.color,
  });

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final foreground = color ?? Theme.of(context).colorScheme.onSurface;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 20, color: foreground),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: foreground),
          ),
        ),
      ],
    );
  }
}
