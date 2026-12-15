import 'package:url_launcher/url_launcher.dart';

import '../models/parking_spot.dart';

enum MapProvider { google, apple }

extension MapProviderDetails on MapProvider {
  String get label {
    return switch (this) {
      MapProvider.google => 'Google Maps',
      MapProvider.apple => 'Apple Maps',
    };
  }
}

Uri directionsUri(MapProvider provider, GeoPoint destination) {
  final coordinates =
      '${destination.latitude.toStringAsFixed(6)},${destination.longitude.toStringAsFixed(6)}';
  return switch (provider) {
    MapProvider.google => Uri.https(
        'www.google.com',
        '/maps/dir/',
        <String, String>{
          'api': '1',
          'destination': coordinates,
          'travelmode': 'walking',
        },
      ),
    MapProvider.apple => Uri.https(
        'maps.apple.com',
        '/',
        <String, String>{
          'daddr': coordinates,
          'dirflg': 'w',
        },
      ),
  };
}

Future<bool> openDirectionsInMaps(
  MapProvider provider,
  GeoPoint destination,
) {
  return launchUrl(
    directionsUri(provider, destination),
    mode: LaunchMode.externalApplication,
  );
}
