import '../../core/constants/app_constants.dart';
import '../../core/utils/day_key.dart';

/// Lifetime totals stored on the user's document (`users/{uid}`).
class UserStats {
  const UserStats({
    required this.totalPoints,
    required this.totalSessions,
    required this.totalFocusMinutes,
    required this.currentStreak,
    required this.longestStreak,
    required this.dailyGoalMinutes,
    this.lastStudyDay,
    this.activeSessionId,
  });

  final int totalPoints;
  final int totalSessions;
  final int totalFocusMinutes;

  /// Streak as stored at the last completed session.
  /// Use [streakAsOf] to show the streak today.
  final int currentStreak;
  final int longestStreak;
  final int dailyGoalMinutes;

  /// Day key (e.g. 20261212) of the last completed session.
  final int? lastStudyDay;
  final String? activeSessionId;

  /// The streak still counts if the user studied today or yesterday.
  int streakAsOf(int todayKey) {
    final last = lastStudyDay;
    if (last == null) return 0;
    if (last == todayKey || last == DayKey.previous(todayKey)) {
      return currentStreak;
    }
    return 0;
  }

  int get currentStreakToday => streakAsOf(DayKey.today());

  factory UserStats.initial() => const UserStats(
    totalPoints: 0,
    totalSessions: 0,
    totalFocusMinutes: 0,
    currentStreak: 0,
    longestStreak: 0,
    dailyGoalMinutes: AppConstants.defaultDailyGoalMinutes,
  );

  factory UserStats.fromMap(Map<String, dynamic> map) {
    return UserStats(
      totalPoints: (map['totalPoints'] as num?)?.toInt() ?? 0,
      totalSessions: (map['totalSessions'] as num?)?.toInt() ?? 0,
      totalFocusMinutes: (map['totalFocusMinutes'] as num?)?.toInt() ?? 0,
      currentStreak: (map['currentStreak'] as num?)?.toInt() ?? 0,
      longestStreak: (map['longestStreak'] as num?)?.toInt() ?? 0,
      dailyGoalMinutes:
          (map['dailyGoalMinutes'] as num?)?.toInt() ??
          AppConstants.defaultDailyGoalMinutes,
      lastStudyDay: (map['lastStudyDay'] as num?)?.toInt(),
      activeSessionId: map['activeSessionId'] as String?,
    );
  }

  factory UserStats.fake() => UserStats(
    totalPoints: 640,
    totalSessions: 9,
    totalFocusMinutes: 320,
    currentStreak: 4,
    longestStreak: 6,
    dailyGoalMinutes: AppConstants.defaultDailyGoalMinutes,
    lastStudyDay: DayKey.today(),
  );
}
