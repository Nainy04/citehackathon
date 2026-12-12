import 'dart:math';

import '../models/daily_progress.dart';
import '../models/user_stats.dart';

/// "Today's motivation": a short study quote, picked locally (works offline).
class CoachRepository {
  CoachRepository({Random? random}) : _random = random ?? Random();

  final Random _random;
  int _lastIndex = -1;

  static const List<String> quotes = <String>[
    'Small steps every day add up to big results.',
    'Focus on progress, not perfection.',
    'The scroll can wait. Your future cannot.',
    'One focused hour beats a distracted afternoon.',
    'Discipline is choosing what you want most over what you want now.',
    'Start where you are. Use what you have. Do what you can.',
    'You do not have to be great to start, but you have to start to be great.',
    'Success is the sum of small efforts, repeated day in and day out.',
    'Put the phone down, pick the goal up.',
    'Every session you finish is a vote for the person you want to become.',
    'Study now, scroll later.',
    'The secret of getting ahead is getting started.',
  ];

  /// Returns a quote, never the same one twice in a row.
  /// [stats] and [today] are kept for a future personalised version.
  Future<String> fetchTip({
    required UserStats stats,
    required DailyProgress today,
  }) async {
    var index = _random.nextInt(quotes.length);
    if (index == _lastIndex) index = (index + 1) % quotes.length;
    _lastIndex = index;
    return quotes[index];
  }
}
