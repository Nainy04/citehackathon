import 'package:cite_hackathon/data/models/achievement_badge.dart';
import 'package:cite_hackathon/data/models/daily_progress.dart';
import 'package:cite_hackathon/data/models/user_stats.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a brand-new user has no badges', () {
    final badges = AchievementBadge.evaluate(UserStats.initial());
    expect(badges.where((b) => b.isUnlocked), isEmpty);
  });

  test('first session unlocks exactly First Focus', () {
    final before = AchievementBadge.evaluate(UserStats.initial());
    final after = AchievementBadge.evaluate(
      UserStats.fromMap({
        'totalPoints': 50,
        'totalSessions': 1,
        'totalFocusMinutes': 25,
        'currentStreak': 1,
        'longestStreak': 1,
      }),
    );
    final unlocked = AchievementBadge.newlyUnlocked(before, after);
    expect(unlocked.map((b) => b.id), ['first_focus']);
  });

  test('daily goal progress is capped at 100%', () {
    const today = DailyProgress(
      dayKey: 20261212,
      focusMinutes: 150,
      completedSessions: 4,
      pointsEarned: 300,
      goalMinutes: 120,
    );
    expect(today.goalProgress, 1.0);
    expect(today.isGoalReached, isTrue);
    expect(today.minutesLeft, 0);
  });

  test('streak resets when the last study day is older than yesterday', () {
    final stats = UserStats.fromMap({
      'currentStreak': 5,
      'longestStreak': 5,
      'lastStudyDay': 20261210,
    });
    expect(stats.streakAsOf(20261211), 5);
    expect(stats.streakAsOf(20261212), 0);
  });
}
