import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/parking_spot.dart';
import '../utils/route_geometry.dart';

class CarSpotController extends ChangeNotifier {
  CarSpotController({DateTime Function()? clock, bool seedDemoData = true})
      : _clock = clock ?? DateTime.now {
    if (seedDemoData) {
      _seedDemoData();
    }
  }

  static const int guideSteps = 24;
  static const Duration guideTick = Duration(seconds: 1);

  static const GeoPoint _fallbackUserLocation = GeoPoint(37.7892, -122.4020);

  static const List<GeoPoint> _originOffsets = <GeoPoint>[
    GeoPoint(-0.00151, -0.00068),
    GeoPoint(0.00118, 0.00102),
    GeoPoint(-0.00095, 0.00134),
    GeoPoint(0.00105, -0.00137),
  ];

  final DateTime Function() _clock;
  final List<ParkingSpot> _spots = <ParkingSpot>[];

  String? _activeSpotId;
  bool _isGuiding = false;
  bool _hasArrived = false;
  int _guideStep = 0;
  GeoPoint _userLocation = _fallbackUserLocation;
  Timer? _guideTimer;
  int _nextOriginSeed = 3;
  int _nextId = 1;

  DateTime get now => _clock();

  List<ParkingSpot> get spots => List<ParkingSpot>.unmodifiable(_spots);

  ParkingSpot? get activeSpot {
    final id = _activeSpotId;
    if (id == null) {
      return null;
    }
    return spotById(id);
  }

  ParkingSpot? spotById(String id) {
    for (final spot in _spots) {
      if (spot.id == id) {
        return spot;
      }
    }
    return null;
  }

  GeoPoint get userLocation => _userLocation;

  GeoPoint get walkOrigin {
    final spot = activeSpot;
    if (spot == null) {
      return _userLocation;
    }
    return _originFor(spot);
  }

  bool get isGuiding => _isGuiding;

  bool get hasArrived => _hasArrived;

  int get guideStep => _guideStep;

  double get progress => (_guideStep / guideSteps).clamp(0.0, 1.0);

  double get distanceToActiveMeters {
    final spot = activeSpot;
    if (spot == null) {
      return 0;
    }
    return distanceMeters(_userLocation, spot.location);
  }

  String get activeHeadingPhrase {
    final spot = activeSpot;
    if (spot == null) {
      return 'Head toward your spot';
    }
    final bearing = bearingDegrees(_userLocation, spot.location);
    return 'Head ${compassDirection(bearing)}';
  }

  void _seedDemoData() {
    final baseTime = _clock();
    final market = ParkingSpot(
      id: 'seed-market',
      label: 'Market Square Garage',
      detail: 'Level 2 · Bay 14 · By the east stairs',
      kind: SpotKind.garage,
      location: const GeoPoint(37.79035, -122.40186),
      savedAt: baseTime.subtract(const Duration(minutes: 18)),
      originSeed: 0,
    );
    final ferry = ParkingSpot(
      id: 'seed-ferry',
      label: 'Ferry Building Lot',
      detail: 'Open-air lot · Near the south entrance',
      kind: SpotKind.lot,
      location: const GeoPoint(37.79550, -122.39370),
      savedAt: baseTime.subtract(const Duration(days: 1, hours: 2)),
      originSeed: 1,
    );
    final elm = ParkingSpot(
      id: 'seed-elm',
      label: 'Elm Street curb',
      detail: 'North side · Between 4th and 5th',
      kind: SpotKind.street,
      location: const GeoPoint(37.78720, -122.40540),
      savedAt: baseTime.subtract(const Duration(days: 3, hours: 1)),
      originSeed: 2,
    );
    _spots.addAll(<ParkingSpot>[market, ferry, elm]);
    _activeSpotId = market.id;
    _userLocation = _originFor(market);
  }

  GeoPoint _originFor(ParkingSpot spot) {
    final offset = _originOffsets[spot.originSeed % _originOffsets.length];
    return GeoPoint(
      spot.location.latitude + offset.latitude,
      spot.location.longitude + offset.longitude,
    );
  }

  ParkingSpot saveSpotAtCurrentLocation() {
    _stopGuideTimer();
    final seed = _nextOriginSeed;
    _nextOriginSeed = seed >= _originOffsets.length - 1 ? 1 : seed + 1;
    final spot = ParkingSpot(
      id: 'spot-${_nextId++}',
      label: 'My parking spot',
      detail: '',
      kind: SpotKind.lot,
      location: _userLocation,
      savedAt: _clock(),
      originSeed: seed,
    );
    _spots.insert(0, spot);
    _activeSpotId = spot.id;
    _guideStep = 0;
    _hasArrived = false;
    _isGuiding = false;
    _userLocation = _originFor(spot);
    notifyListeners();
    return spot;
  }

  void updateSpotDetails(String id, SpotDraft draft) {
    final index = _spots.indexWhere((spot) => spot.id == id);
    if (index == -1) {
      return;
    }
    _spots[index] = _spots[index].copyWith(
      label: draft.label,
      detail: draft.detail,
      kind: draft.kind,
    );
    notifyListeners();
  }

  void setActiveSpot(String id) {
    final spot = spotById(id);
    if (spot == null) {
      return;
    }
    _stopGuideTimer();
    _activeSpotId = spot.id;
    _guideStep = 0;
    _hasArrived = false;
    _isGuiding = false;
    _userLocation = _originFor(spot);
    notifyListeners();
  }

  RemovedSpot? removeSpot(String id) {
    final index = _spots.indexWhere((spot) => spot.id == id);
    if (index == -1) {
      return null;
    }
    final wasActive = _activeSpotId == id;
    final removed = _spots.removeAt(index);
    if (wasActive) {
      _stopGuideTimer();
      _activeSpotId = null;
      _guideStep = 0;
      _hasArrived = false;
      _isGuiding = false;
      if (_spots.isNotEmpty) {
        final next = _spots.first;
        _activeSpotId = next.id;
        _userLocation = _originFor(next);
      } else {
        _userLocation = _fallbackUserLocation;
      }
    }
    notifyListeners();
    return RemovedSpot(spot: removed, index: index, wasActive: wasActive);
  }

  void restoreSpot(RemovedSpot removal) {
    if (_spots.any((spot) => spot.id == removal.spot.id)) {
      return;
    }
    final index = removal.index.clamp(0, _spots.length);
    _spots.insert(index, removal.spot);
    if (removal.wasActive) {
      _stopGuideTimer();
      _activeSpotId = removal.spot.id;
      _guideStep = 0;
      _hasArrived = false;
      _isGuiding = false;
      _userLocation = _originFor(removal.spot);
    }
    notifyListeners();
  }

  void toggleGuiding() {
    if (_isGuiding) {
      _stopGuideTimer();
      _isGuiding = false;
      notifyListeners();
      return;
    }
    final spot = activeSpot;
    if (spot == null) {
      return;
    }
    if (_hasArrived || _guideStep >= guideSteps) {
      _guideStep = 0;
      _hasArrived = false;
      _userLocation = _originFor(spot);
    } else if (_guideStep == 0) {
      _userLocation = _originFor(spot);
    }
    _isGuiding = true;
    _guideTimer?.cancel();
    _guideTimer = Timer.periodic(guideTick, (_) => _advanceGuide());
    notifyListeners();
  }

  void resetGuide() {
    final spot = activeSpot;
    if (spot == null) {
      return;
    }
    _stopGuideTimer();
    _isGuiding = false;
    _hasArrived = false;
    _guideStep = 0;
    _userLocation = _originFor(spot);
    notifyListeners();
  }

  void _advanceGuide() {
    final spot = activeSpot;
    if (spot == null) {
      _stopGuideTimer();
      _isGuiding = false;
      notifyListeners();
      return;
    }
    if (_guideStep < guideSteps) {
      _guideStep += 1;
    }
    if (_guideStep >= guideSteps) {
      _guideStep = guideSteps;
      _userLocation = spot.location;
      _isGuiding = false;
      _hasArrived = true;
      _stopGuideTimer();
    } else {
      _userLocation = routePointAt(
        _originFor(spot),
        spot.location,
        progress,
      );
    }
    notifyListeners();
  }

  void _stopGuideTimer() {
    _guideTimer?.cancel();
    _guideTimer = null;
  }

  @override
  void dispose() {
    _stopGuideTimer();
    super.dispose();
  }
}
