import 'dart:async';

import '../../core/constants/ai_constants.dart';
import '../../core/errors/app_exception.dart';
import '../models/daily_progress.dart';
import '../models/user_stats.dart';
import '../services/firebase_ai_service.dart';

/// A one-line study tip from Gemini (Firebase AI Logic), based on progress.
class CoachRepository {
  CoachRepository(this._aiService);

  final FirebaseAiService _aiService;

  Future<String> fetchTip({
    required UserStats stats,
    required DailyProgress today,
  }) async {
    final prompt =
        'You are a friendly study coach in the app "Beat the Scroll", which '
        'helps students avoid social media and study in focused sessions. '
        'Today the student focused ${today.focusMinutes} of a '
        '${today.goalMinutes}-minute goal in ${today.completedSessions} '
        'session(s). Study streak: ${stats.currentStreakToday} day(s). '
        'Total points: ${stats.totalPoints}. Write ONE short, specific, '
        'encouraging tip for the rest of today (max 2 sentences, no emojis, '
        'no greeting).';
    try {
      _aiService.resetChat();
      final text = await _aiService
          .sendMessageStream(prompt: prompt)
          .join()
          .timeout(AiConstants.coachTipTimeout);
      _aiService.resetChat();
      if (text.trim().isEmpty) {
        throw const AppException(
          AppErrorType.apiFailure,
          'The study coach had no tip right now. Try again.',
        );
      }
      return text.trim();
    } on AppException {
      rethrow;
    } on TimeoutException {
      throw const AppException(
        AppErrorType.timeout,
        'The study coach took too long to answer. Try again.',
      );
    } catch (_) {
      throw const AppException(
        AppErrorType.apiFailure,
        'The study coach is unavailable right now.',
      );
    }
  }
}
