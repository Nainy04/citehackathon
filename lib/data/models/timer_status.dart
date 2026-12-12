enum TimerStatus {
  /// Choosing a duration; nothing started.
  idle,

  /// Counting down.
  running,

  /// Paused by the user, by leaving the app, or restored after a restart.
  paused,

  /// Time is up and the session is being saved and verified.
  /// If saving fails, `error` is set and `retryCompletion()` can be called.
  finishing,

  /// Saved; points awarded. See `lastResult`.
  completed,
}
