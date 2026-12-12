import 'dart:io';
import 'dart:math';

import 'package:path_provider/path_provider.dart';

/// A random id for this app install, kept in app-private storage.
/// Used to stop the same account running focus sessions on two devices.
class DeviceIdService {
  static const String _fileName = 'device_id.txt';
  String? _cached;

  Future<String> getDeviceId() async {
    final cached = _cached;
    if (cached != null) return cached;

    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}${Platform.pathSeparator}$_fileName');
    if (await file.exists()) {
      final saved = (await file.readAsString()).trim();
      if (saved.isNotEmpty) return _cached = saved;
    }

    final random = Random.secure();
    final id = List<String>.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    await file.writeAsString(id, flush: true);
    return _cached = id;
  }
}
