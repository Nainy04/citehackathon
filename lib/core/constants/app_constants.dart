abstract final class AppConstants {
  static const String appName = 'Beat the Scroll';

  // ---------------------------------------------------------------------------
  // Focus timer and rewards
  // ---------------------------------------------------------------------------

  /// Adds a 1-minute session for live demos: `--dart-define=DEMO_MODE=true`.
  static const bool demoMode = bool.fromEnvironment('DEMO_MODE');
  static const int pomodoroIntervalMinutes = 25;

  /// Study durations the user can pick, in minutes.
  /// Must match `plannedMinutes in [...]` in firestore.rules.
  static const List<int> durationOptions = <int>[if (demoMode) 1, 25, 45, 60];

  static const int defaultDurationMinutes = 25;

  /// Minimum custom session length typed by the user (no upper limit).
  /// Must match the plannedMinutes check in firestore.rules.
  static const int minSessionMinutes = 1;

  /// Pomodoro: after a completed session the user is offered this break.
  static const int breakMinutes = 5;

  /// Base points per focused minute. Must match `pointsFor()` in firestore.rules.
  static const int pointsPerMinute = 2;

  /// Tiered milestone bonus for longer uninterrupted focus sessions.
  /// Must match `pointsFor()` in firestore.rules.
  static int bonusPointsFor(int plannedMinutes) {
    if (plannedMinutes < minSessionMinutes) return 0;
    var bonus = 0;
    if (plannedMinutes >= 60) bonus += 20;
    if (plannedMinutes >= 120) bonus += 40;
    if (plannedMinutes >= 240) bonus += 80;
    if (plannedMinutes >= 360) bonus += 120;
    if (plannedMinutes >= 480) bonus += 160;
    return bonus;
  }

  /// Total points awarded for a completed session: base (2/min) + tier bonus.
  static int pointsFor(int plannedMinutes) {
    if (plannedMinutes < minSessionMinutes) return 0;
    return plannedMinutes * pointsPerMinute + bonusPointsFor(plannedMinutes);
  }

  static const int defaultDailyGoalMinutes = 120;
  static const List<int> dailyGoalOptions = <int>[60, 90, 120, 180, 240];

  /// How often a running session saves its progress so a restart can resume.
  static const int checkpointEverySeconds = 15;

  /// Study days are counted in Pakistan time (UTC+5), using server time,
  /// so changing the phone's clock cannot fake a streak.
  /// Must match `dayKeyOf()` in firestore.rules.
  static const int dayKeyUtcOffsetHours = 5;

  // ---------------------------------------------------------------------------
  // Nearby places (Geoapify)
  // ---------------------------------------------------------------------------

  /// Injected with `--dart-define-from-file=dart_defines.json`. Never hardcode.
  static const String geoapifyApiKey = String.fromEnvironment(
    'GEOAPIFY_API_KEY',
  );

  static const int placesSearchRadiusMeters = 5000;
  static const int placesResultLimit = 40;

  /// Map tiles for flutter_map's TileLayer(urlTemplate: ...).
  static String get mapTileUrlTemplate =>
      'https://maps.geoapify.com/v1/tile/osm-bright/{z}/{x}/{y}.png'
      '?apiKey=$geoapifyApiKey';

  /// For flutter_map's TileLayer(userAgentPackageName: ...).
  static const String mapUserAgentPackageName = 'com.example.cite_hackathon';

  static const double mapInitialZoom = 14;

  // ---------------------------------------------------------------------------
  // Reviews
  // ---------------------------------------------------------------------------

  static const int reviewMinLength = 3;
  static const int reviewMaxLength = 500;

  // ---------------------------------------------------------------------------
  // Network
  // ---------------------------------------------------------------------------

  static const Duration networkTimeout = Duration(seconds: 20);
  static const Duration locationTimeout = Duration(seconds: 15);
}
