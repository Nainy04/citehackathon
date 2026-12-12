import 'package:flutter/services.dart';

/// Opens a study place's exact coordinates in an installed maps app.
abstract final class MapLauncher {
  static const MethodChannel _channel = MethodChannel(
    'com.example.cite_hackathon/maps',
  );

  static Future<bool> openInMaps({
    required double latitude,
    required double longitude,
    String? label,
  }) async {
    try {
      final launched = await _channel.invokeMethod<bool>('openMaps', {
        'latitude': latitude,
        'longitude': longitude,
        'label': label ?? '',
      });
      return launched ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
