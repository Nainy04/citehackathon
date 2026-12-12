import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../core/constants/ai_constants.dart';
import '../core/constants/app_constants.dart';
import '../core/errors/app_exception.dart';
import '../data/models/session_result.dart';
import '../data/models/study_session.dart';
import '../data/models/timer_status.dart';
import '../data/repositories/study_repository.dart';
import '../views/widgets/ui_format.dart';
import 'fake_mode.dart';

/// Focus timer: choose a duration, start, pause, resume, complete.
///
/// Cheat protection on this side:
/// - Focus time is measured with a monotonic [Stopwatch], not the phone
///   clock, so changing the time or date does not speed it up.
/// - Leaving the app (switching to social media) pauses the timer and counts
///   an interruption, so time spent in other apps never counts.
/// - Progress is checkpointed to Firestore, so an app restart restores the
///   session (paused) instead of losing or duplicating it.
/// Points are awarded and verified server-side by [StudyRepository].
class TimerViewModel extends GetxController with WidgetsBindingObserver {
  TimerViewModel(this._studyRepository);

  final StudyRepository _studyRepository;

  final selectedMinutes = AppConstants.defaultDurationMinutes.obs;
  final status = TimerStatus.idle.obs;
  final remainingSeconds = (AppConstants.defaultDurationMinutes * 60).obs;

  /// Times the user left the app during this session.
  final interruptions = 0.obs;

  /// True while starting, saving or ending a session (disable buttons).
  final isBusy = false.obs;

  /// True while checking for an unfinished session on screen open.
  final isRestoring = false.obs;

  final error = RxnString();

  /// Non-error feedback, e.g. "Paused because you left the app".
  final info = RxnString();

  /// Points, streak and new badges after a completed session.
  final lastResult = Rxn<SessionResult>();

  /// The account has a session running on another device. Offer
  /// [endOtherDeviceSession] to take over.
  final hasSessionOnOtherDevice = false.obs;

  // ---- Pomodoro break (optional, not saved, no points) ----

  /// True right after a completed session: ask "Take a 5-minute break?"
  /// and call [startBreak] or [skipBreak].
  final breakOffered = false.obs;

  /// True while the break countdown runs.
  final isOnBreak = false.obs;
  final breakRemainingSeconds = 0.obs;

  Timer? _breakTicker;
  final Stopwatch _breakStopwatch = Stopwatch();

  StudySession? _session;
  final Stopwatch _stopwatch = Stopwatch();
  int _accumulatedMs = 0;
  int _lastCheckpointSeconds = 0;
  int _nextBreakAtSeconds = AppConstants.pomodoroIntervalMinutes * 60;
  Timer? _ticker;

  List<int> get durationOptions => AppConstants.durationOptions;
  int get totalSeconds => selectedMinutes.value * 60;
  int get focusedSeconds =>
      (_accumulatedMs + _stopwatch.elapsedMilliseconds) ~/ 1000;

  /// 0.0 at the start, 1.0 when time is up.
  double get progress {
    if (totalSeconds == 0) return 0.0;
    return (1 - remainingSeconds.value / totalSeconds)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  /// "24:59" or "1:30:00" when an hour or more remains.
  String get remainingLabel => UiFormat.clock(remainingSeconds.value);

  bool get canChangeDuration =>
      status.value == TimerStatus.idle && !isBusy.value;

  /// True while a session is running or paused (e.g. to confirm leaving).
  bool get isSessionInProgress =>
      status.value == TimerStatus.running ||
      status.value == TimerStatus.paused ||
      status.value == TimerStatus.finishing;

  int get pointsForSelected => AppConstants.pointsFor(selectedMinutes.value);
  int get bonusPointsForSelected =>
      AppConstants.bonusPointsFor(selectedMinutes.value);

  int get breakMinutes => AppConstants.breakMinutes;

  /// "04:59"
  String get breakRemainingLabel {
    final minutes = breakRemainingSeconds.value ~/ 60;
    final seconds = breakRemainingSeconds.value % 60;
    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  /// For a TextFormField(validator: ...) where the user types minutes.
  String? validateCustomMinutes(String? value) {
    final minutes = int.tryParse(value?.trim() ?? '');
    if (minutes == null) return 'Enter the number of minutes.';
    if (minutes < AppConstants.minSessionMinutes) {
      return 'Choose at least ${AppConstants.minSessionMinutes} minute.';
    }
    return null;
  }

  /// Sets a user-defined session length in minutes (e.g. 90 for 1.5 hours).
  /// Returns null on success, or an error message.
  String? selectCustomDuration(int minutes) {
    final problem = validateCustomMinutes('$minutes');
    if (problem != null) return problem;
    if (!canChangeDuration) return 'Finish or end the current session first.';
    selectedMinutes.value = minutes;
    remainingSeconds.value = minutes * 60;
    return null;
  }

  /// Starts the optional Pomodoro break countdown.
  void startBreak() {
    breakOffered.value = false;
    _stopBreak();
    isOnBreak.value = true;
    breakRemainingSeconds.value = AppConstants.breakMinutes * 60;
    _breakStopwatch
      ..reset()
      ..start();
    _breakTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      final left =
          AppConstants.breakMinutes * 60 - _breakStopwatch.elapsed.inSeconds;
      breakRemainingSeconds.value = left < 0 ? 0 : left;
      if (left <= 0) {
        endBreak();
        info.value = status.value == TimerStatus.paused
            ? 'Break is over. Tap Resume to continue your session!'
            : 'Break is over. Ready for the next focus session?';
      }
    });
  }

  /// The user chose not to take a break.
  void skipBreak() {
    breakOffered.value = false;
    if (status.value == TimerStatus.paused) {
      resume();
    }
  }

  /// Ends the break early (or when its time is up).
  void endBreak() {
    _stopBreak();
    isOnBreak.value = false;
    breakRemainingSeconds.value = 0;
  }

  void _stopBreak() {
    _breakTicker?.cancel();
    _breakTicker = null;
    _breakStopwatch.stop();
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_restoreActiveSession());
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopBreak();
    if (status.value == TimerStatus.running) {
      _stopTicking();
      unawaited(_saveCheckpoint());
    }
    _ticker?.cancel();
    super.onClose();
  }

  /// Leaving the app pauses a running session.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final leftApp =
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached;
    if (leftApp && status.value == TimerStatus.running) {
      pause(byLeavingApp: true);
    }
  }

  void selectDuration(int minutes) {
    if (!canChangeDuration || validateCustomMinutes('$minutes') != null) {
      return;
    }
    selectedMinutes.value = minutes;
    remainingSeconds.value = minutes * 60;
  }

  Future<void> start() async {
    if (status.value != TimerStatus.idle || isBusy.value) return;
    endBreak();
    breakOffered.value = false;
    isBusy.value = true;
    error.value = null;
    info.value = null;
    lastResult.value = null;
    try {
      final minutes = selectedMinutes.value;
      _session = AiConstants.useFakeData
          ? await fakeResult(() => StudySession.fake(plannedMinutes: minutes))
          : await _studyRepository.startSession(minutes);
      _accumulatedMs = 0;
      _lastCheckpointSeconds = 0;
      _nextBreakAtSeconds = AppConstants.pomodoroIntervalMinutes * 60;
      interruptions.value = 0;
      _stopwatch
        ..reset()
        ..start();
      status.value = TimerStatus.running;
      _updateRemaining();
      _startTicker();
    } catch (e) {
      error.value = describeError(e);
      if (errorTypeOf(e) == AppErrorType.sessionConflict) {
        hasSessionOnOtherDevice.value = true;
      }
    } finally {
      isBusy.value = false;
    }
  }

  void pause({bool byLeavingApp = false}) {
    if (status.value != TimerStatus.running) return;
    _stopTicking();
    status.value = TimerStatus.paused;
    if (byLeavingApp) {
      interruptions.value++;
      info.value =
          'Paused because you left the app. Scrolling time does not count '
          '- come back and resume!';
    }
    unawaited(_saveCheckpoint());
  }

  void resume() {
    if (status.value != TimerStatus.paused || hasSessionOnOtherDevice.value) {
      return;
    }
    endBreak();
    breakOffered.value = false;
    error.value = null;
    info.value = null;
    _stopwatch
      ..reset()
      ..start();
    status.value = TimerStatus.running;
    _startTicker();
  }

  /// Ends the session early without points.
  Future<void> giveUp() async {
    final session = _session;
    if (session == null || isBusy.value) return;
    if (status.value == TimerStatus.running) {
      _stopTicking();
      status.value = TimerStatus.paused;
    }
    isBusy.value = true;
    error.value = null;
    try {
      if (AiConstants.useFakeData) {
        await fakeResult(() => null);
      } else {
        await _studyRepository.abandonSession(
          sessionId: session.id,
          focusedSeconds: focusedSeconds,
          interruptions: interruptions.value,
        );
      }
      _resetToIdle();
      info.value =
          'Session ended. No points this time - you have got the next one!';
    } catch (e) {
      error.value = describeError(e);
    } finally {
      isBusy.value = false;
    }
  }

  /// Call when completion failed (e.g. no internet) to try saving again.
  Future<void> retryCompletion() async {
    if (status.value != TimerStatus.finishing || isBusy.value) return;
    await _complete();
  }

  /// Ends the session running on another device (no points) so this device
  /// can start one.
  Future<void> endOtherDeviceSession() async {
    if (isBusy.value) return;
    isBusy.value = true;
    error.value = null;
    try {
      if (AiConstants.useFakeData) {
        await fakeResult(() => null);
      } else {
        await _studyRepository.abandonActiveSession();
      }
      hasSessionOnOtherDevice.value = false;
      _resetToIdle();
      info.value = 'The other session was ended. You can start a new one here.';
    } catch (e) {
      error.value = describeError(e);
    } finally {
      isBusy.value = false;
    }
  }

  /// After a completed session, go back to choosing a duration.
  void startNewSession() {
    if (status.value != TimerStatus.completed) return;
    endBreak();
    breakOffered.value = false;
    _resetToIdle();
    lastResult.value = null;
  }

  Future<void> _restoreActiveSession() async {
    if (AiConstants.useFakeData) return;
    isRestoring.value = true;
    try {
      final active = await _studyRepository.fetchActiveSession();
      if (active == null) return;
      if (!active.isOnThisDevice) {
        hasSessionOnOtherDevice.value = true;
        info.value = 'A focus session is already running on another device.';
        return;
      }
      _session = active;
      selectedMinutes.value = active.plannedMinutes;
      _accumulatedMs = active.focusedSeconds * 1000;
      _lastCheckpointSeconds = active.focusedSeconds;
      final intervalSeconds = AppConstants.pomodoroIntervalMinutes * 60;
      _nextBreakAtSeconds =
          ((active.focusedSeconds ~/ intervalSeconds) + 1) * intervalSeconds;
      interruptions.value = active.interruptions;
      _stopwatch
        ..stop()
        ..reset();
      _updateRemaining();
      if (focusedSeconds >= totalSeconds) {
        status.value = TimerStatus.finishing;
        await _complete();
      } else {
        status.value = TimerStatus.paused;
        info.value =
            'Your unfinished session was restored. Tap Resume to continue.';
      }
    } catch (e) {
      error.value = describeError(e);
    } finally {
      isRestoring.value = false;
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
  }

  void _stopTicking() {
    _ticker?.cancel();
    _ticker = null;
    _stopwatch.stop();
    _accumulatedMs += _stopwatch.elapsedMilliseconds;
    _stopwatch.reset();
    _updateRemaining();
  }

  void _onTick() {
    _updateRemaining();
    if (focusedSeconds >= totalSeconds) {
      _stopTicking();
      status.value = TimerStatus.finishing;
      unawaited(_complete());
      return;
    }
    if (focusedSeconds >= _nextBreakAtSeconds) {
      _nextBreakAtSeconds += AppConstants.pomodoroIntervalMinutes * 60;
      pause();
      breakOffered.value = true;
      return;
    }
    if (focusedSeconds - _lastCheckpointSeconds >=
        AppConstants.checkpointEverySeconds) {
      unawaited(_saveCheckpoint());
    }
  }

  void _updateRemaining() {
    remainingSeconds.value = math.max(0, totalSeconds - focusedSeconds);
  }

  Future<void> _complete() async {
    final session = _session;
    if (session == null) return;
    isBusy.value = true;
    error.value = null;
    try {
      final result = AiConstants.useFakeData
          ? await fakeResult(
              () => SessionResult.fake(plannedMinutes: session.plannedMinutes),
            )
          : await _studyRepository.completeSession(
              sessionId: session.id,
              focusedSeconds: focusedSeconds,
              interruptions: interruptions.value,
            );
      lastResult.value = result;
      status.value = TimerStatus.completed;
      _session = null;
      breakOffered.value = true;
    } catch (e) {
      error.value = describeError(e);
      if (errorTypeOf(e) == AppErrorType.sessionConflict) {
        // Already completed or ended elsewhere: nothing left to save.
        _resetToIdle();
      }
    } finally {
      isBusy.value = false;
    }
  }

  Future<void> _saveCheckpoint() async {
    final session = _session;
    if (session == null || AiConstants.useFakeData) return;
    _lastCheckpointSeconds = focusedSeconds;
    try {
      await _studyRepository.saveCheckpoint(
        sessionId: session.id,
        focusedSeconds: focusedSeconds,
        interruptions: interruptions.value,
      );
    } catch (_) {
      // Not fatal: the next checkpoint or the completion saves progress.
    }
  }

  void _resetToIdle() {
    _ticker?.cancel();
    _ticker = null;
    _stopwatch
      ..stop()
      ..reset();
    _accumulatedMs = 0;
    _lastCheckpointSeconds = 0;
    _nextBreakAtSeconds = AppConstants.pomodoroIntervalMinutes * 60;
    _session = null;
    interruptions.value = 0;
    status.value = TimerStatus.idle;
    remainingSeconds.value = totalSeconds;
  }
}
