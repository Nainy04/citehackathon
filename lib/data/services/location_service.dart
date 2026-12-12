import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exception.dart';

/// Wraps geolocator: permission checks and the device's current coordinates.
class LocationService {
  Future<({double latitude, double longitude})> getCurrentCoordinates() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const AppException(
        AppErrorType.locationDisabled,
        'Location (GPS) is turned off. Turn it on to find study places near you.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const AppException(
        AppErrorType.locationDenied,
        'Location permission was denied. Allow it to see nearby study places.',
      );
    }
    if (permission == LocationPermission.deniedForever) {
      throw const AppException(
        AppErrorType.locationDeniedForever,
        'Location permission is blocked. Open app settings and allow location.',
      );
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: AppConstants.locationTimeout,
        ),
      );
      return (latitude: position.latitude, longitude: position.longitude);
    } on LocationServiceDisabledException {
      throw const AppException(
        AppErrorType.locationDisabled,
        'Location (GPS) is turned off. Turn it on to find study places near you.',
      );
    } on PermissionDeniedException {
      final currentPermission = await Geolocator.checkPermission();
      if (currentPermission == LocationPermission.deniedForever) {
        throw const AppException(
          AppErrorType.locationDeniedForever,
          'Location permission is blocked. Open app settings and allow location.',
        );
      }
      throw const AppException(
        AppErrorType.locationDenied,
        'Android denied the location request. Check the app location permission and try again.',
      );
    } on TimeoutException {
      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) {
        return (latitude: lastKnown.latitude, longitude: lastKnown.longitude);
      }
      throw const AppException(
        AppErrorType.timeout,
        'Getting your location took too long. Move near a window or try again.',
      );
    }
  }

  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  Future<bool> openAppSettings() => Geolocator.openAppSettings();
}
