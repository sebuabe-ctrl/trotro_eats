import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../core/result.dart';

class LocationService {
  Future<Position> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const AppException('Turn on location in Settings.');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const AppException('Location permission was refused.');
    }
    if (permission == LocationPermission.deniedForever) {
      throw const AppException(
        'Location is blocked. Allow it in Settings, Apps, TroTro Eats.',
      );
    }
    try {
      return await Geolocator.getCurrentPosition(
        // The plain Android location manager reads the emulator's GPS
        // and does not need Google's "Location Accuracy" setting.
        locationSettings: AndroidSettings(
          accuracy: LocationAccuracy.high,
          forceLocationManager: true,
          timeLimit: const Duration(seconds: 20),
        ),
      );
    } on LocationServiceDisabledException {
      throw const AppException('Turn on location in Settings.');
    } on TimeoutException {
      throw const AppException('Could not find your position. Try again.');
    }
  }
}

final locationServiceProvider = Provider((ref) => LocationService());
