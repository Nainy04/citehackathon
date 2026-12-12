import 'daily_progress.dart';
import 'user_stats.dart';

/// A badge earned from study totals. Badges are computed from [UserStats],
/// so they cannot be awarded twice or out of sync with the real totals.
class AchievementBadge {
  const AchievementBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
    required this.isUnlocked,
  });

  final String id;
  final String title;
  final String description;

  /// Suggested Material icon name: 'bolt', 'school', 'local_fire_department',
  /// 'whatshot', 'timer', 'emoji_events', 'flag'. Map it to an Icon in the UI.
  final String iconName;
  final bool isUnlocked;

  /// All badges with their unlocked state for the given stats.
  static List<AchievementBadge> evaluate(
    UserStats stats, {
    DailyProgress? today,
  }) {
    AchievementBadge badge(
      String id,
      String title,
      String description,
      String iconName,
      bool unlocked,
    ) => AchievementBadge(
      id: id,
      title: title,
      description: description,
      iconName: iconName,
      isUnlocked: unlocked,
    );

    return <AchievementBadge>[
      badge(
        'first_focus',
        'First Focus',
        'Complete your first focus session',
        'bolt',
        stats.totalSessions >= 1,
      ),
      badge(
        'five_sessions',
        'Getting Serious',
        'Complete 5 focus sessions',
        'school',
        stats.totalSessions >= 5,
      ),
      badge(
        'streak_3',
        '3-Day Streak',
        'Study 3 days in a row',
        'local_fire_department',
        stats.longestStreak >= 3,
      ),
      badge(
        'streak_7',
        'Week Warrior',
        'Study 7 days in a row',
        'whatshot',
        stats.longestStreak >= 7,
      ),
      badge(
        'hours_5',
        'Five Hours Deep',
        'Focus for 5 hours in total',
        'timer',
        stats.totalFocusMinutes >= 300,
      ),
      badge(
        'points_500',
        '500 Club',
        'Earn 500 points',
        'emoji_events',
        stats.totalPoints >= 500,
      ),
      badge(
        'daily_goal',
        'Goal Crusher',
        "Reach today's study goal",
        'flag',
        today?.isGoalReached ?? false,
      ),
    ];
  }

  /// Badges unlocked in [after] that were locked in [before].
  static List<AchievementBadge> newlyUnlocked(
    List<AchievementBadge> before,
    List<AchievementBadge> after,
  ) {
    final unlockedBefore = before
        .where((b) => b.isUnlocked)
        .map((b) => b.id)
        .toSet();
    return after
        .where((b) => b.isUnlocked && !unlockedBefore.contains(b.id))
        .toList();
  }

  static List<AchievementBadge> fakeList() =>
      evaluate(UserStats.fake(), today: DailyProgress.fake());
}
