import '../../core/utils/day_key.dart';

/// Today's study progress, computed from completed sessions.
class DailyProgress {
  const DailyProgress({
    required this.dayKey,
    required this.focusMinutes,
    required this.completedSessions,
    required this.pointsEarned,
    required this.goalMinutes,
  });

  final int dayKey;
  final int focusMinutes;
  final int completedSessions;
  final int pointsEarned;
  final int goalMinutes;

  /// 0.0 to 1.0, for a progress bar or ring.
  double get goalProgress {
    if (goalMinutes <= 0) return 0.0;
    final value = focusMinutes / goalMinutes;
    return value > 1 ? 1.0 : value;
  }

  bool get isGoalReached => goalMinutes > 0 && focusMinutes >= goalMinutes;

  int get minutesLeft {
    final left = goalMinutes - focusMinutes;
    return left < 0 ? 0 : left;
  }

  factory DailyProgress.fake() => DailyProgress(
    dayKey: DayKey.today(),
    focusMinutes: 70,
    completedSessions: 2,
    pointsEarned: 140,
    goalMinutes: 120,
  );
}
