import 'achievement_badge.dart';
import 'daily_progress.dart';
import 'user_stats.dart';

/// What the user earned when a focus session was completed.
class SessionResult {
  const SessionResult({
    required this.pointsEarned,
    required this.stats,
    required this.today,
    required this.newBadges,
  });

  final int pointsEarned;

  /// Totals after this session (points, streak, ...).
  final UserStats stats;

  /// Today's progress after this session.
  final DailyProgress today;

  /// Badges unlocked by this session (often empty).
  final List<AchievementBadge> newBadges;

  factory SessionResult.fake({int plannedMinutes = 25}) {
    final stats = UserStats.fake();
    return SessionResult(
      pointsEarned: plannedMinutes * 2,
      stats: stats,
      today: DailyProgress.fake(),
      newBadges: AchievementBadge.fakeList().take(1).toList(),
    );
  }
}
