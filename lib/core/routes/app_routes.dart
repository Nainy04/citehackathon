abstract final class AppRoutes {
  static const String auth = '/auth';
  static const String home = '/home';
  static const String timer = '/timer';
  static const String progress = '/progress';
  static const String places = '/places';

  /// Pass the selected `StudyPlace` as `arguments`.
  static const String placeDetails = '/place-details';
  static const String favourites = '/favourites';

  /// Starter-project AI chat. Kept but no longer routed to from the app.
  static const String chat = '/chat';
}
