import 'package:flutter/foundation.dart';

@immutable
class GeoPoint {
  const GeoPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is GeoPoint &&
            other.latitude == latitude &&
            other.longitude == longitude;
  }

  @override
  int get hashCode => Object.hash(latitude, longitude);
}

enum SpotKind { garage, street, lot, driveway, campus }

@immutable
class ParkingSpot {
  const ParkingSpot({
    required this.id,
    required this.label,
    required this.detail,
    required this.kind,
    required this.location,
    required this.savedAt,
    required this.originSeed,
  });

  final String id;
  final String label;
  final String detail;
  final SpotKind kind;
  final GeoPoint location;
  final DateTime savedAt;
  final int originSeed;

  ParkingSpot copyWith({
    String? label,
    String? detail,
    SpotKind? kind,
  }) {
    return ParkingSpot(
      id: id,
      label: label ?? this.label,
      detail: detail ?? this.detail,
      kind: kind ?? this.kind,
      location: location,
      savedAt: savedAt,
      originSeed: originSeed,
    );
  }
}

@immutable
class SpotDraft {
  const SpotDraft({
    required this.label,
    required this.detail,
    required this.kind,
  });

  final String label;
  final String detail;
  final SpotKind kind;
}

@immutable
class RemovedSpot {
  const RemovedSpot({
    required this.spot,
    required this.index,
    required this.wasActive,
  });

  final ParkingSpot spot;
  final int index;
  final bool wasActive;
}
