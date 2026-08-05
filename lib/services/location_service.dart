import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationService {
  static Timer? _timer;

  static Future<bool> requestPermission() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) return false;
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied)
      p = await Geolocator.requestPermission();
    return p == LocationPermission.whileInUse || p == LocationPermission.always;
  }

  static Future<String> getCurrentLocationString() async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      final places = await placemarkFromCoordinates(
        pos.latitude,
        pos.longitude,
      );
      if (places.isNotEmpty) {
        final p = places.first;
        return [
          p.name,
          p.street,
          p.subLocality,
          p.locality,
        ].where((e) => e != null && e.isNotEmpty).join('');
      }
    } catch (_) {}
    return '';
  }

  static void startPeriodicCheck({
    required Future<void> Function(String title, String location, int memoId)
    onMatch,
    required Future<List<Map<String, dynamic>>> Function() getPending,
    required Future<void> Function(int memoId) markTriggered,
  }) {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) async {
      final cur = await getCurrentLocationString();
      if (cur.isEmpty) return;
      final list = await getPending();
      for (final m in list) {
        final kw = (m['location'] as String?) ?? '';
        if (kw.isEmpty) continue;
        if (cur.contains(kw)) {
          await onMatch(m['title'], kw, m['memo_id']);
          await markTriggered(m['memo_id']);
        }
      }
    });
  }

  static void stop() {
    _timer?.cancel();
    _timer = null;
  }
}
