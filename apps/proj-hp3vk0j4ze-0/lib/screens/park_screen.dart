import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../actions/spot_actions.dart';
import '../models/parking_spot.dart';
import '../state/car_spot_controller.dart';
import '../state/car_spot_scope.dart';
import '../theme/carspot_theme.dart';
import '../utils/formatters.dart';
import '../widgets/calm_empty_state.dart';
import '../widgets/route_map.dart';
import '../widgets/sheets.dart';
import '../widgets/spot_badge.dart';

class ParkScreen extends StatelessWidget {
  const ParkScreen({
    super.key,
    required this.onOpenGuide,
    required this.onOpenSpots,
  });

  final VoidCallback onOpenGuide;
  final VoidCallback onOpenSpots;

  void _openSpot(BuildContext context, ParkingSpot spot) {
    final controller = CarSpotScope.read(context);
    HapticFeedback.selectionClick();
    if (controller.activeSpot?.id != spot.id) {
      controller.setActiveSpot(spot.id);
    }
    onOpenGuide();
  }

  @override
  Widget build(BuildContext context) {
    final controller = CarSpotScope.of(context);
    final active = controller.activeSpot;
    final recent = controller.spots
        .where((ParkingSpot spot) => spot.id != active?.id)
        .take(2)
        .toList(growable: false);

    return CustomScrollView(
      slivers: <Widget>[
        SliverAppBar.large(
          title: const Text('CarSpot'),
          actions: <Widget>[
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IconButton(
                tooltip: 'How CarSpot works',
                icon: const Icon(Icons.info_outline_rounded),
                onPressed: () => showHowItWorksSheet(context),
              ),
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate(<Widget>[
              if (active != null) ...<Widget>[
                _ActiveSpotCard(
                  spot: active,
                  controller: controller,
                  onGuide: () {
                    HapticFeedback.mediumImpact();
                    onOpenGuide();
                  },
                  onSaveNew: () => saveSpotOneTap(context),
                  onEdit: () => editSpotDetails(context, active.id),
                ),
                if (recent.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 24),
                  _SectionHeader(
                    title: 'More saved spots',
                    actionLabel: 'View all',
                    onAction: onOpenSpots,
                  ),
                  const SizedBox(height: 8),
                  for (var index = 0;
                      index < recent.length;
                      index++) ...<Widget>[
                    if (index > 0) const SizedBox(height: 8),
                    _RecentSpotTile(
                      spot: recent[index],
                      now: controller.now,
                      onTap: () => _openSpot(context, recent[index]),
                    ),
                  ],
                ],
                if (active.detail.trim().isEmpty) ...<Widget>[
                  const SizedBox(height: 16),
                  _DetailTip(
                      onAddDetails: () => editSpotDetails(context, active.id)),
                ],
              ],
              if (active == null)
                _EmptyParkCard(onSave: () => saveSpotOneTap(context)),
            ]),
          ),
        ),
      ],
    );
  }
}

class _EmptyParkCard extends StatelessWidget {
  const _EmptyParkCard({required this.onSave});

  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      key: const Key('empty-park-card'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: scheme.outlineVariant.withValues(alpha: 0.65)),
      ),
      child: CalmEmptyState(
        icon: Icons.local_parking_rounded,
        title: 'Park. Tap. Done.',
        message:
            "Save where you parked right now. CarSpot keeps the pin and walks you back when you're ready.",
        action: FilledButton.icon(
          key: const Key('save-spot-button'),
          onPressed: onSave,
          icon: const Icon(Icons.add_location_alt_rounded),
          label: const Text('Save parking spot'),
        ),
        footnote:
            'One tap saves your demo location. You can add details afterward.',
      ),
    );
  }
}

class _ActiveSpotCard extends StatelessWidget {
  const _ActiveSpotCard({
    required this.spot,
    required this.controller,
    required this.onGuide,
    required this.onSaveNew,
    required this.onEdit,
  });

  final ParkingSpot spot;
  final CarSpotController controller;
  final VoidCallback onGuide;
  final VoidCallback onSaveNew;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = CarSpotColors.of(context);
    final distance = controller.distanceToActiveMeters;
    final arrived = controller.hasArrived;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: scheme.outlineVariant.withValues(alpha: 0.65)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              InfoPill(
                icon: Icons.check_circle_rounded,
                label: 'Parked',
                background: colors.successContainer,
                foreground: colors.onSuccessContainer,
              ),
              InfoPill(
                icon: Icons.schedule_rounded,
                label: formatRelativeTime(spot.savedAt, controller.now),
                background: scheme.surfaceContainerHighest,
                foreground: scheme.onSurfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SpotKindBadge(kind: spot.kind, size: 52),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      spot.label,
                      style: theme.textTheme.titleLarge?.copyWith(height: 1.15),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (spot.detail.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 4),
                      Text(
                        spot.detail,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Icon(Icons.route_rounded, size: 16, color: scheme.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  controller.isGuiding
                      ? 'Walking route'
                      : arrived
                          ? 'Walked route'
                          : 'Route preview',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              Icon(
                Icons.my_location_rounded,
                size: 14,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
              Text(
                'Demo GPS',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          RouteMap(
            origin: controller.walkOrigin,
            destination: spot.location,
            progress: controller.progress,
            height: 168,
            semanticLabel:
                'Route preview from your demo location to ${spot.label}.',
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: _MetricBlock(
                  icon: Icons.straighten_rounded,
                  value: formatDistance(distance),
                  label: arrived ? 'at your car' : 'to your car',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MetricBlock(
                  icon: Icons.directions_walk_rounded,
                  value: formatWalkMinutes(distance),
                  label: arrived ? 'journey complete' : 'on foot',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: const Key('guide-me-back-button'),
              onPressed: onGuide,
              icon: const Icon(Icons.near_me_rounded),
              label: const Text('Guide me back'),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('save-new-spot-button'),
                  onPressed: onSaveNew,
                  icon: const Icon(Icons.add_location_alt_outlined),
                  label: const Text('Save new spot'),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Edit spot details',
                onPressed: onEdit,
                style: IconButton.styleFrom(
                  minimumSize: const Size(52, 52),
                  fixedSize: const Size(52, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricBlock extends StatelessWidget {
  const _MetricBlock({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(icon, size: 16, color: scheme.primary),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.05,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: <Widget>[
        Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
        TextButton(
          onPressed: onAction,
          child: Text(actionLabel),
        ),
      ],
    );
  }
}

class _RecentSpotTile extends StatelessWidget {
  const _RecentSpotTile({
    required this.spot,
    required this.now,
    required this.onTap,
  });

  final ParkingSpot spot;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subtitle = spot.detail.isNotEmpty
        ? spot.detail
        : formatSavedLabel(spot.savedAt, now);
    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: <Widget>[
              SpotKindBadge(kind: spot.kind, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      spot.label,
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.near_me_rounded, color: scheme.primary, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailTip extends StatelessWidget {
  const _DetailTip({required this.onAddDetails});

  final VoidCallback onAddDetails;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: scheme.outlineVariant.withValues(alpha: 0.65)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.lightbulb_outline_rounded,
                  size: 22,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Make it easier to find',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Add the level, bay, or a nearby landmark while it is fresh.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onAddDetails,
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Add details'),
            ),
          ),
        ],
      ),
    );
  }
}
