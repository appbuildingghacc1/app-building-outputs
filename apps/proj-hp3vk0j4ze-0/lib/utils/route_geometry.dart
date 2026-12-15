import 'dart:math' as math;

import '../models/parking_spot.dart';

double distanceMeters(GeoPoint from, GeoPoint to) {
  const earthRadiusMeters = 6371000.0;
  final lat1 = from.latitude * math.pi / 180;
  final lat2 = to.latitude * math.pi / 180;
  final dLat = (to.latitude - from.latitude) * math.pi / 180;
  final dLng = (to.longitude - from.longitude) * math.pi / 180;
  final sinLat = math.sin(dLat / 2);
  final sinLng = math.sin(dLng / 2);
  final a = sinLat * sinLat + math.cos(lat1) * math.cos(lat2) * sinLng * sinLng;
  final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  return earthRadiusMeters * c;
}

double bearingDegrees(GeoPoint from, GeoPoint to) {
  final lat1 = from.latitude * math.pi / 180;
  final lat2 = to.latitude * math.pi / 180;
  final dLng = (to.longitude - from.longitude) * math.pi / 180;
  final y = math.sin(dLng) * math.cos(lat2);
  final x = math.cos(lat1) * math.sin(lat2) -
      math.sin(lat1) * math.cos(lat2) * math.cos(dLng);
  final bearing = math.atan2(y, x) * 180 / math.pi;
  return (bearing + 360) % 360;
}

String compassDirection(double bearing) {
  const directions = <String>[
    'north',
    'north-east',
    'east',
    'south-east',
    'south',
    'south-west',
    'west',
    'north-west',
  ];
  final index = ((bearing % 360) / 45).round() % directions.length;
  return directions[index];
}

GeoPoint routeControlPoint(GeoPoint start, GeoPoint end) {
  final midLat = (start.latitude + end.latitude) / 2;
  final midLng = (start.longitude + end.longitude) / 2;
  final dLat = end.latitude - start.latitude;
  final dLng = end.longitude - start.longitude;
  return GeoPoint(midLat - dLng * 0.28, midLng + dLat * 0.28);
}

GeoPoint routePointAt(GeoPoint start, GeoPoint end, double t) {
  final clamped = t.clamp(0.0, 1.0);
  final control = routeControlPoint(start, end);
  final u = 1 - clamped;
  return GeoPoint(
    u * u * start.latitude +
        2 * u * clamped * control.latitude +
        clamped * clamped * end.latitude,
    u * u * start.longitude +
        2 * u * clamped * control.longitude +
        clamped * clamped * end.longitude,
  );
}
