import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/parking_spot.dart';
import '../state/car_spot_scope.dart';
import '../utils/formatters.dart';
import '../widgets/sheets.dart';

Future<ParkingSpot?> saveSpotOneTap(BuildContext context) async {
  final controller = CarSpotScope.read(context);
  final messenger = ScaffoldMessenger.of(context);
  HapticFeedback.mediumImpact();
  final spot = controller.saveSpotAtCurrentLocation();
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text('Spot saved at ${formatClock(spot.savedAt)}.'),
      duration: const Duration(seconds: 5),
      action: SnackBarAction(
        label: 'Add details',
        onPressed: () {
          if (context.mounted) {
            editSpotDetails(context, spot.id);
          }
        },
      ),
    ),
  );
  return spot;
}

Future<void> editSpotDetails(BuildContext context, String spotId) async {
  final controller = CarSpotScope.read(context);
  final spot = controller.spotById(spotId);
  if (spot == null) {
    return;
  }
  final SpotDraft? draft = await showSpotEditor(context, spot);
  if (draft == null || !context.mounted) {
    return;
  }
  controller.updateSpotDetails(spotId, draft);
  HapticFeedback.lightImpact();
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      const SnackBar(content: Text('Spot details updated.')),
    );
}
