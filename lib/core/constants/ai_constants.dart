abstract final class AiConstants {
  /// Ordered list of Gemini models (ultra-fast primary -> complex fallback).
  /// The service only fails over for non-timeout errors before text is emitted.
  static const List<String> modelPriority = <String>[
    'gemini-3.8-flash',
    'gemini-4-hydrogen',
  ];

  static const String selectedModelLabel = 'Selected model';
  static const String failoverModelLabel = 'Failover model';

  /// Keeps responses concise and fast by capping output tokens.
  static const int defaultMaxOutputTokens = 200;

  /// Maximum conversation turns (user + model pairs) retained in history.
  static const int maxHistoryTurns = 12;

  /// Older turns added only when the user asks to recall prior conversation.
  static const int maxRecallContextTurns = 3;

  /// Maximum time to wait for the first streamed token before reporting timeout.
  static const Duration firstTokenTimeout = Duration(minutes: 2);

  /// Maximum time to wait between streamed chunks.
  static const Duration chunkTimeout = Duration(minutes: 2);

  /// Maximum time to wait for a complete image or voice response.
  static const Duration multimodalResponseTimeout = Duration(minutes: 2);

  /// Optional shared App Check debug token injected via:
  /// `flutter run --dart-define-from-file=dart_defines.json`
  static const String appCheckDebugToken = String.fromEnvironment(
    'APP_CHECK_DEBUG_TOKEN',
  );

  /// Opt-in fake data for UI work: `--dart-define=FAKE_DATA=true`.
  /// Never switched on automatically when a real call fails.
  static const bool useFakeData = bool.fromEnvironment('FAKE_DATA');

  /// With FAKE_DATA, makes every fake call fail: `--dart-define=FAKE_ERROR=true`.
  static const bool fakeError = bool.fromEnvironment('FAKE_ERROR');

  /// Simulated network delay used in fake mode.
  static const Duration fakeDelay = Duration(milliseconds: 800);

  /// Maximum wait for the dashboard study-coach tip.
  static const Duration coachTipTimeout = Duration(seconds: 30);
}
