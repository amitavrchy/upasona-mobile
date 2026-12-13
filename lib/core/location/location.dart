import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

typedef LatLng2 = ({double lat, double lng});

/// One-off device position for "near me" searches; null when off, denied or unavailable.
abstract class DeviceLocation {
  Future<LatLng2?> current();
}

class GeolocatorLocation implements DeviceLocation {
  @override
  Future<LatLng2?> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
      if (p == LocationPermission.denied || p == LocationPermission.deniedForever) return null;
      final pos = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 15)));
      // ~1 km precision is enough and kinder to privacy.
      double r(double v) => (v * 100).roundToDouble() / 100;
      return (lat: r(pos.latitude), lng: r(pos.longitude));
    } catch (_) {
      return null;
    }
  }
}

class FakeLocation implements DeviceLocation {
  FakeLocation([this.value]);
  LatLng2? value;
  @override
  Future<LatLng2?> current() async => value;
}

final deviceLocationProvider = Provider<DeviceLocation>((ref) => GeolocatorLocation());
