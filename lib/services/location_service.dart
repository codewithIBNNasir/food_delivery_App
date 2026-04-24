import 'package:geolocator/geolocator.dart';

class LocationService {
  Future<String> getCurrentLocationLabel() async {
    try {
      final permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return 'San Francisco, CA';
      }
      final position = await Geolocator.getCurrentPosition();
      return '${position.latitude.toStringAsFixed(3)}, '
          '${position.longitude.toStringAsFixed(3)}';
    } catch (_) {
      return 'San Francisco, CA';
    }
  }
}
