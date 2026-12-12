import 'dart:async';

import 'package:get/get.dart';

import '../core/constants/ai_constants.dart';
import '../core/constants/app_constants.dart';
import '../core/errors/app_exception.dart';
import '../core/routes/app_routes.dart';
import '../data/models/app_user.dart';
import '../data/models/daily_progress.dart';
import '../data/models/user_stats.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/coach_repository.dart';
import '../data/repositories/study_repository.dart';
import 'fake_mode.dart';

/// Home dashboard: today's progress, points, streak, AI coach tip, navigation.
class HomeViewModel extends GetxController {
  HomeViewModel(
    this._authRepository,
    this._studyRepository,
    this._coachRepository,
  );

  final AuthRepository _authRepository;
  final StudyRepository _studyRepository;
  final CoachRepository _coachRepository;

  final isLoading = false.obs;
  final error = RxnString();

  final user = Rxn<AppUser>();
  final stats = Rxn<UserStats>();
  final today = Rxn<DailyProgress>();

  /// Title for the motivation card.
  String get coachTitle => "Today's motivation";

  final coachTip = RxnString();
  final isCoachLoading = false.obs;
  final coachError = RxnString();

  /// Choices for the daily study goal, in minutes.
  List<int> get goalOptions => AppConstants.dailyGoalOptions;

  /// Streak that still counts today (0 if the user missed yesterday).
  int get streak => stats.value?.currentStreakToday ?? 0;
  int get totalPoints => stats.value?.totalPoints ?? 0;

  @override
  void onInit() {
    super.onInit();
    unawaited(loadDashboard(refreshTip: true));
  }

  Future<void> loadDashboard({bool refreshTip = false}) async {
    isLoading.value = true;
    error.value = null;
    try {
      if (AiConstants.useFakeData) {
        user.value = await fakeResult(AppUser.fake);
        stats.value = UserStats.fake();
        today.value = DailyProgress.fake();
      } else {
        user.value = _authRepository.currentUser;
        final loadedStats = await _studyRepository.fetchStats();
        stats.value = loadedStats;
        today.value = await _studyRepository.fetchTodayProgress(
          goalMinutes: loadedStats.dailyGoalMinutes,
        );
      }
    } catch (e) {
      error.value = describeError(e);
    } finally {
      isLoading.value = false;
    }
    if (refreshTip && error.value == null) {
      unawaited(refreshCoachTip());
    }
  }

  /// Asks Gemini for one short study tip based on today's progress.
  Future<void> refreshCoachTip() async {
    final currentStats = stats.value;
    final currentToday = today.value;
    if (currentStats == null || currentToday == null || isCoachLoading.value) {
      return;
    }
    isCoachLoading.value = true;
    coachError.value = null;
    try {
      coachTip.value = AiConstants.useFakeData
          ? await fakeResult(
              () =>
                  'You are 50 minutes from your goal: two 25-minute sessions '
                  'before dinner will get you there.',
            )
          : await _coachRepository.fetchTip(
              stats: currentStats,
              today: currentToday,
            );
    } catch (e) {
      coachError.value = describeError(e);
    } finally {
      isCoachLoading.value = false;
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
      await loadDashboard();
    } catch (e) {
      error.value = describeError(e);
    }
  }

  Future<void> openTimer() async {
    await Get.toNamed<dynamic>(AppRoutes.timer);
    await loadDashboard(refreshTip: true);
  }

  Future<void> openProgress() async {
    await Get.toNamed<dynamic>(AppRoutes.progress);
    await loadDashboard();
  }

  Future<void> openPlaces() async {
    await Get.toNamed<dynamic>(AppRoutes.places);
  }

  Future<void> openFavourites() async {
    await Get.toNamed<dynamic>(AppRoutes.favourites);
  }

  Future<void> logout() async {
    try {
      if (!AiConstants.useFakeData) await _authRepository.logout();
      Get.offAllNamed<dynamic>(AppRoutes.auth);
    } catch (e) {
      error.value = describeError(e);
    }
  }
}
