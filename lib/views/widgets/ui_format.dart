/// Display-only formatting helpers shared by the screens.
abstract final class UiFormat {
  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// 0.35 -> "350 m", 2.345 -> "2.3 km".
  static String distance(double km) {
    if (km.isNaN || km.isInfinite || km < 0) return '—';
    if (km < 1) return '${(km * 1000).round()} m';
    return '${km.toStringAsFixed(1)} km';
  }

  /// 1500 -> "25:00", 3725 -> "1:02:05".
  static String clock(int totalSeconds) {
    final seconds = totalSeconds < 0 ? 0 : totalSeconds;
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    final mm = m.toString().padLeft(2, '0');
    final ss = s.toString().padLeft(2, '0');
    return h > 0 ? '$h:$mm:$ss' : '$mm:$ss';
  }

  /// 45 -> "45 min", 90 -> "1h 30m", 120 -> "2h".
  static String minutes(int totalMinutes) {
    final value = totalMinutes < 0 ? 0 : totalMinutes;
    if (value < 60) return '$value min';
    final h = value ~/ 60;
    final m = value % 60;
    return m == 0 ? '${h}h' : '${h}h ${m}m';
  }

  /// "12 Dec, 14:05" in the device's local time.
  static String dateTime(DateTime value) {
    final local = value.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '${local.day} ${_months[local.month - 1]}, $hh:$mm';
  }

  /// Safe 0..1 fraction for progress bars and rings.
  static double fraction(num value, num goal) {
    if (goal <= 0) return 0;
    final result = value / goal;
    if (result.isNaN) return 0;
    return result.clamp(0, 1).toDouble();
  }
}
