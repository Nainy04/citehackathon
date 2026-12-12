import '../constants/app_constants.dart';

/// A study day as an int like 20261212, counted in the app's fixed time zone
/// (UTC+5). Session days come from server timestamps, so the phone clock
/// cannot be used to fake streaks.
abstract final class DayKey {
  static int fromInstant(DateTime instant) {
    final local = instant.toUtc().add(
      const Duration(hours: AppConstants.dayKeyUtcOffsetHours),
    );
    return local.year * 10000 + local.month * 100 + local.day;
  }

  /// Today's key from the device clock. Used for display queries only.
  static int today() => fromInstant(DateTime.now());

  static DateTime toDate(int dayKey) =>
      DateTime.utc(dayKey ~/ 10000, (dayKey ~/ 100) % 100, dayKey % 100);

  static int previous(int dayKey) {
    final date = toDate(dayKey).subtract(const Duration(days: 1));
    return date.year * 10000 + date.month * 100 + date.day;
  }
}
