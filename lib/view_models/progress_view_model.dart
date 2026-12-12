import 'dart:async';

import 'package:get/get.dart';

import '../core/constants/ai_constants.dart';
import '../core/constants/app_constants.dart';
import '../core/errors/app_exception.dart';
import '../data/models/achievement_badge.dart';
import '../data/models/daily_progress.dart';
import '../data/models/study_session.dart';
import '../data/models/user_stats.dart';
import '../data/repositories/study_repository.dart';
import 'fake_mode.dart';

/// Progress and rewards: totals, streak, badges, recent sessions, daily goal.
class ProgressViewModel extends GetxController {
  ProgressViewModel(this._studyRepository);

  final StudyRepository _studyRepository;

  final isLoading = false.obs;
  final error = RxnString();

  final stats = Rxn<UserStats>();
  final today = Rxn<DailyProgress>();
  final recentSessions = <StudySession>[].obs;
  final badges = <AchievementBadge>[].obs;

  List<int> get goalOptions => AppConstants.dailyGoalOptions;
  int get streak => stats.value?.currentStreakToday ?? 0;
  int get unlockedBadgeCount => badges.where((b) => b.isUnlocked).length;

  @override
  void onInit() {
    super.onInit();
    unawaited(load());
  }

  Future<void> load() async {
    isLoading.value = true;
    error.value = null;
    try {
      if (AiConstants.useFakeData) {
        stats.value = await fakeResult(UserStats.fake);
        today.value = DailyProgress.fake();
        recentSessions.assignAll(StudySession.fakeList());
      } else {
        final loadedStats = await _studyRepository.fetchStats();
        stats.value = loadedStats;
        today.value = await _studyRepository.fetchTodayProgress(
          goalMinutes: loadedStats.dailyGoalMinutes,
        );
        recentSessions.assignAll(await _studyRepository.fetchRecentSessions());
      }
      final currentStats = stats.value;
      if (currentStats != null) {
        badges.assignAll(
          AchievementBadge.evaluate(currentStats, today: today.value),
        );
      }
    } catch (e) {
      error.value = describeError(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> setDailyGoal(int minutes) async {
    error.value = null;
    try {
      if (AiConstants.useFakeData) {
        await fakeResult(() => null);
      } else {
        await _studyRepository.setDailyGoal(minutes);
      }
      await load();
    } catch (e) {
      error.value = describeError(e);
    }
  }
}
