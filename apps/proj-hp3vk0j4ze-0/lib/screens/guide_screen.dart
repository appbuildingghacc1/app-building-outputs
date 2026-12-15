import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../actions/spot_actions.dart';
import '../models/parking_spot.dart';
import '../services/map_handoff.dart';
import '../state/car_spot_controller.dart';
import '../state/car_spot_scope.dart';
import '../theme/carspot_theme.dart';
import '../utils/formatters.dart';
import '../widgets/calm_empty_state.dart';
import '../widgets/route_map.dart';
import '../widgets/spot_badge.dart';

class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key});

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  MapProvider? _launching;
  CarSpotController? _controller;
  bool _wasGuiding = false;
  bool _wasArrived = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = CarSpotScope.of(context);
    if (!identical(controller, _controller)) {
      _controller?.removeListener(_handleControllerChange);
      _controller = controller;
      _wasGuiding = controller.isGuiding;
      _wasArrived = controller.hasArrived;
      controller.addListener(_handleControllerChange);
    }
  }

  void _handleControllerChange() {
    final controller = _controller;
    if (controller == null) {
      return;
    }
    if (controller.hasArrived && !_wasArrived) {
      HapticFeedback.heavyImpact();
    } else if (controller.isGuiding && !_wasGuiding) {
      HapticFeedback.mediumImpact();
    } else if (!controller.isGuiding && _wasGuiding) {
      HapticFeedback.selectionClick();
    }
    _wasGuiding = controller.isGuiding;
    _wasArrived = controller.hasArrived;
  }

  @override
  void dispose() {
    _controller?.removeListener(_handleControllerChange);
    super.dispose();
  }

  Future<void> _openMaps(ParkingSpot spot, MapProvider provider) async {
    if (_launching != null) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _launching = provider);
    var opened = false;
    try {
      opened = await openDirectionsInMaps(provider, spot.location);
    } catch (_) {
      opened = false;
    }
    if (!mounted) {
      return;
    }
    setState(() => _launching = null);
    if (!opened) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Could not open ${provider.label}. Check that a maps app or browser is available.',
            ),
            duration: const Duration(seconds: 6),
            action: SnackBarAction(
              label: 'Try again',
              onPressed: () {
                if (mounted) {
                  _openMaps(spot, provider);
                }
              },
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = CarSpotScope.of(context);
    final spot = controller.activeSpot;

    return CustomScrollView(
      slivers: <Widget>[
        SliverAppBar.medium(
          title: const Text('Walk back'),
          actions: <Widget>[
            if (spot != null)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: IconButton(
                  tooltip: 'Reset route',
                  onPressed: controller.progress == 0 && !controller.hasArrived
                      ? null
                      : () {
                          HapticFeedback.selectionClick();
                          controller.resetGuide();
                        },
                  icon: const Icon(Icons.restart_alt_rounded),
                ),
              ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate(<Widget>[
              if (spot == null)
                _buildNoRoute(context)
              else
                ..._buildGuide(context, controller, spot),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildNoRoute(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: scheme.outlineVariant.withValues(alpha: 0.65)),
      ),
      child: CalmEmptyState(
        icon: Icons.explore_rounded,
        title: 'No walk in progress',
        message:
            'Save where you parked and CarSpot will draw a simple route straight back to it.',
        action: FilledButton.icon(
          key: const Key('save-spot-button'),
          onPressed: () => saveSpotOneTap(context),
          icon: const Icon(Icons.add_location_alt_rounded),
          label: const Text('Save parking spot'),
        ),
        footnote: 'One tap uses your demo location and gets a route ready.',
      ),
    );
  }

  List<Widget> _buildGuide(
    BuildContext context,
    CarSpotController controller,
    ParkingSpot spot,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = CarSpotColors.of(context);
    final walking = controller.isGuiding;
    final arrived = controller.hasArrived;
    final progress = controller.progress;
    final paused = !walking && !arrived && progress > 0;
    final distance = controller.distanceToActiveMeters;
    final percent = (progress * 100).round();

    final String statusLabel;
    final IconData statusIcon;
    final Color statusBackground;
    final Color statusForeground;
    if (arrived) {
      statusLabel = 'Arrived';
      statusIcon = Icons.check_circle_rounded;
      statusBackground = colors.successContainer;
      statusForeground = colors.onSuccessContainer;
    } else if (walking) {
      statusLabel = 'Walking';
      statusIcon = Icons.directions_walk_rounded;
      statusBackground = scheme.primaryContainer;
      statusForeground = scheme.onPrimaryContainer;
    } else if (paused) {
      statusLabel = 'Paused';
      statusIcon = Icons.pause_circle_rounded;
      statusBackground = scheme.secondaryContainer;
      statusForeground = scheme.onSecondaryContainer;
    } else {
      statusLabel = 'Ready';
      statusIcon = Icons.near_me_rounded;
      statusBackground = scheme.primaryContainer;
      statusForeground = scheme.onPrimaryContainer;
    }

    final String eyebrow;
    final String headline;
    final String subtext;
    if (arrived) {
      eyebrow = 'ARRIVED';
      headline = "You're back at ${spot.label}";
      subtext =
          'Your car is right here. Walk it again anytime to replay the preview.';
    } else if (walking) {
      eyebrow = 'ON YOUR WAY';
      headline = '${formatDistance(distance)} to ${spot.label}';
      subtext = distance < 25
          ? "You're almost there. Keep an eye out for your car."
          : '${controller.activeHeadingPhrase} and keep going. About ${formatWalkMinutes(distance)} on foot.';
    } else if (paused) {
      eyebrow = 'PAUSED';
      headline = '${formatDistance(distance)} to ${spot.label}';
      subtext =
          "Paused at $percent%. Resume when you're ready to keep walking.";
    } else {
      eyebrow = 'READY WHEN YOU ARE';
      headline = '${formatDistance(distance)} to ${spot.label}';
      subtext =
          '${controller.activeHeadingPhrase} for about ${formatWalkMinutes(distance)} on foot. Open a maps app for turn-by-turn help.';
    }

    final String primaryLabel;
    final IconData primaryIcon;
    if (walking) {
      primaryLabel = 'Pause walk';
      primaryIcon = Icons.pause_rounded;
    } else if (arrived) {
      primaryLabel = 'Walk it again';
      primaryIcon = Icons.replay_rounded;
    } else if (paused) {
      primaryLabel = 'Resume walk';
      primaryIcon = Icons.play_arrow_rounded;
    } else {
      primaryLabel = 'Start walking';
      primaryIcon = Icons.directions_walk_rounded;
    }

    return <Widget>[
      _buildRouteMapCard(
        context,
        controller: controller,
        spot: spot,
        statusLabel: statusLabel,
        statusIcon: statusIcon,
        statusBackground: statusBackground,
        statusForeground: statusForeground,
      ),
      const SizedBox(height: 16),
      SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          key: const Key('walk-toggle-button'),
          onPressed: controller.toggleGuiding,
          icon: Icon(primaryIcon),
          label: Text(primaryLabel),
        ),
      ),
      if (progress > 0 && !arrived) ...<Widget>[
        const SizedBox(height: 4),
        Center(
          child: TextButton.icon(
            onPressed: () {
              HapticFeedback.selectionClick();
              controller.resetGuide();
            },
            icon: const Icon(Icons.restart_alt_rounded, size: 18),
            label: const Text('Start over'),
          ),
        ),
      ],
      const SizedBox(height: 16),
      Container(
        key: const Key('journey-status-card'),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: arrived
                ? colors.success.withValues(alpha: 0.55)
                : scheme.outlineVariant.withValues(alpha: 0.65),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              eyebrow,
              style: theme.textTheme.labelMedium?.copyWith(
                color: arrived ? colors.success : scheme.primary,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 4),
            Semantics(
              liveRegion: true,
              child: Text(
                headline,
                style: theme.textTheme.titleLarge?.copyWith(height: 1.2),
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              label: 'Walk progress',
              value: '$percent%',
              child: ExcludeSemantics(
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(8),
                  backgroundColor: scheme.surfaceContainerHighest,
                  color: arrived ? colors.success : scheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Text(
                    subtext,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '$percent%',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: arrived ? colors.success : scheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SpotKindBadge(kind: spot.kind, size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(spot.label, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        spot.detail.isNotEmpty
                            ? spot.detail
                            : formatSavedLabel(spot.savedAt, controller.now),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      _buildMapsCard(context, spot),
    ];
  }

  Widget _buildRouteMapCard(
    BuildContext context, {
    required CarSpotController controller,
    required ParkingSpot spot,
    required String statusLabel,
    required IconData statusIcon,
    required Color statusBackground,
    required Color statusForeground,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: scheme.outlineVariant.withValues(alpha: 0.65)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 2, 4, 10),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: InfoPill(
                      icon: statusIcon,
                      label: statusLabel,
                      background: statusBackground,
                      foreground: statusForeground,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.my_location_rounded,
                  size: 15,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Text(
                  'Demo GPS',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          RouteMap(
            origin: controller.walkOrigin,
            destination: spot.location,
            progress: controller.progress,
            height: 248,
            semanticLabel:
                'Map showing your route to ${spot.label}. Current status: $statusLabel.',
          ),
        ],
      ),
    );
  }

  Widget _buildMapsCard(BuildContext context, ParkingSpot spot) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final launching = _launching;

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
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.alt_route_rounded,
                  size: 24,
                  color: scheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Turn-by-turn directions',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Your saved pin opens as the destination. Pick the maps app you prefer.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (launching != null) ...<Widget>[
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                minHeight: 6,
                backgroundColor: scheme.surfaceContainerHighest,
                semanticsLabel: 'Opening ${launching.label}',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Opening ${launching.label}...',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('open-google-maps'),
              onPressed: launching == null
                  ? () => _openMaps(spot, MapProvider.google)
                  : null,
              icon: const Icon(Icons.map_outlined),
              label: const Text('Open in Google Maps'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('open-apple-maps'),
              onPressed: launching == null
                  ? () => _openMaps(spot, MapProvider.apple)
                  : null,
              icon: const Icon(Icons.explore_outlined),
              label: const Text('Open in Apple Maps'),
            ),
          ),
        ],
      ),
    );
  }
}
