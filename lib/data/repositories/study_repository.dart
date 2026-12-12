import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exception.dart';
import '../../core/utils/day_key.dart';
import '../models/achievement_badge.dart';
import '../models/daily_progress.dart';
import '../models/model_utils.dart';
import '../models/session_result.dart';
import '../models/study_session.dart';
import '../models/user_stats.dart';
import '../services/device_id_service.dart';
import 'auth_repository.dart';
import 'firestore_errors.dart';

/// Focus sessions, points, streaks and daily goal in Cloud Firestore.
///
/// Anti-cheat design (also enforced server-side in firestore.rules):
/// - Start and completion times are Firestore server timestamps, so changing
///   the phone clock does nothing. The rules reject a completion that arrives
///   before `startedAt + plannedMinutes` in server time.
/// - Completion runs in a transaction that only accepts an `active` session,
///   so points can never be awarded twice for the same session.
/// - The user document holds one `activeSessionId` + `activeDeviceId`, so a
///   second device cannot run a parallel session on the same account.
/// - Study days (streaks, daily totals) come from the server start time.
class StudyRepository {
  StudyRepository(
    this._authRepository,
    this._deviceIdService, {
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  final AuthRepository _authRepository;
  final DeviceIdService _deviceIdService;
  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _userRef(String uid) =>
      _firestore.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> _sessions(String uid) =>
      _userRef(uid).collection('sessions');

  Future<UserStats> fetchStats() async {
    try {
      final uid = _authRepository.requireUid;
      final snapshot = await _userRef(
        uid,
      ).get().timeout(AppConstants.networkTimeout);
      final data = snapshot.data();
      return data == null ? UserStats.initial() : UserStats.fromMap(data);
    } catch (e) {
      throw toAppException(e);
    }
  }

  Future<DailyProgress> fetchTodayProgress({int? goalMinutes}) async {
    try {
      final uid = _authRepository.requireUid;
      final todayKey = DayKey.today();
      final goal = goalMinutes ?? (await fetchStats()).dailyGoalMinutes;
      final query = await _sessions(uid)
          .where('dayKey', isEqualTo: todayKey)
          .where('status', isEqualTo: SessionStatus.completed.name)
          .get()
          .timeout(AppConstants.networkTimeout);
      var minutes = 0;
      var points = 0;
      for (final doc in query.docs) {
        minutes += parseInt(doc.data()['plannedMinutes']);
        points += parseInt(doc.data()['pointsAwarded']);
      }
      return DailyProgress(
        dayKey: todayKey,
        focusMinutes: minutes,
        completedSessions: query.docs.length,
        pointsEarned: points,
        goalMinutes: goal,
      );
    } catch (e) {
      throw toAppException(e);
    }
  }

  Future<List<StudySession>> fetchRecentSessions({int limit = 20}) async {
    try {
      final uid = _authRepository.requireUid;
      final query = await _sessions(uid)
          .orderBy('startedAt', descending: true)
          .limit(limit)
          .get()
          .timeout(AppConstants.networkTimeout);
      return query.docs
          .map((doc) => StudySession.fromMap(doc.id, doc.data()))
          .toList();
    } catch (e) {
      throw toAppException(e);
    }
  }

  Future<void> setDailyGoal(int minutes) async {
    if (!AppConstants.dailyGoalOptions.contains(minutes)) {
      throw const AppException(
        AppErrorType.invalidInput,
        'Please choose one of the listed daily goals.',
      );
    }
    try {
      final uid = _authRepository.requireUid;
      await _userRef(uid)
          .update(<String, dynamic>{'dailyGoalMinutes': minutes})
          .timeout(AppConstants.networkTimeout);
    } catch (e) {
      throw toAppException(e);
    }
  }

  /// The account's unfinished session, if any. `isOnThisDevice` is false
  /// when it is running on another device.
  Future<StudySession?> fetchActiveSession() async {
    try {
      final uid = _authRepository.requireUid;
      final deviceId = await _deviceIdService.getDeviceId();
      final user = await _userRef(
        uid,
      ).get().timeout(AppConstants.networkTimeout);
      final activeId = user.data()?['activeSessionId'] as String?;
      if (activeId == null) return null;
      final session = await _sessions(
        uid,
      ).doc(activeId).get().timeout(AppConstants.networkTimeout);
      final data = session.data();
      if (data == null || data['status'] != SessionStatus.active.name) {
        return null;
      }
      return StudySession.fromMap(
        session.id,
        data,
        currentDeviceId: deviceId,
      );
    } catch (e) {
      throw toAppException(e);
    }
  }

  Future<StudySession> startSession(int plannedMinutes) async {
    if (plannedMinutes < AppConstants.minSessionMinutes ||
        plannedMinutes > AppConstants.maxSessionMinutes) {
      throw const AppException(
        AppErrorType.invalidInput,
        'Choose a session between ${AppConstants.minSessionMinutes} and '
        '${AppConstants.maxSessionMinutes} minutes.',
      );
    }
    try {
      final uid = _authRepository.requireUid;
      final deviceId = await _deviceIdService.getDeviceId();
      final userRef = _userRef(uid);
      final newRef = _sessions(uid).doc();

      await _firestore
          .runTransaction<void>((tx) async {
            final user = await tx.get(userRef);
            final activeId = user.data()?['activeSessionId'] as String?;
            DocumentSnapshot<Map<String, dynamic>>? active;
            if (activeId != null) {
              active = await tx.get(_sessions(uid).doc(activeId));
            }
            final activeData = active?.data();
            if (active != null &&
                activeData != null &&
                activeData['status'] == SessionStatus.active.name) {
              if (activeData['deviceId'] != deviceId) {
                throw const AppException(
                  AppErrorType.sessionConflict,
                  'A focus session is already running on another device. '
                  'Finish it there, or end it from here to start a new one.',
                );
              }
              // Same device: close the old unfinished session without points.
              tx.update(active.reference, <String, dynamic>{
                'status': SessionStatus.abandoned.name,
                'endedAt': FieldValue.serverTimestamp(),
              });
            }
            tx.set(newRef, <String, dynamic>{
              'status': SessionStatus.active.name,
              'plannedMinutes': plannedMinutes,
              'focusedSeconds': 0,
              'interruptions': 0,
              'pointsAwarded': 0,
              'deviceId': deviceId,
              'startedAt': FieldValue.serverTimestamp(),
            });
            tx.update(userRef, <String, dynamic>{
              'activeSessionId': newRef.id,
              'activeDeviceId': deviceId,
            });
          })
          .timeout(AppConstants.networkTimeout);

      return StudySession(
        id: newRef.id,
        plannedMinutes: plannedMinutes,
        focusedSeconds: 0,
        status: SessionStatus.active,
        deviceId: deviceId,
        startedAt: DateTime.now(),
      );
    } catch (e) {
      throw toAppException(e);
    }
  }

  /// Saves progress so the session can resume after an app restart.
  Future<void> saveCheckpoint({
    required String sessionId,
    required int focusedSeconds,
    required int interruptions,
  }) async {
    try {
      final uid = _authRepository.requireUid;
      await _sessions(uid)
          .doc(sessionId)
          .update(<String, dynamic>{
            'focusedSeconds': focusedSeconds,
            'interruptions': interruptions,
            'lastCheckpointAt': FieldValue.serverTimestamp(),
          })
          .timeout(AppConstants.networkTimeout);
    } catch (e) {
      throw toAppException(e);
    }
  }

  /// Ends a session without points ("give up", or ending another device's
  /// session so this device can start one).
  Future<void> abandonSession({
    required String sessionId,
    int? focusedSeconds,
    int? interruptions,
  }) async {
    try {
      final uid = _authRepository.requireUid;
      final userRef = _userRef(uid);
      final sessionRef = _sessions(uid).doc(sessionId);
      await _firestore
          .runTransaction<void>((tx) async {
            final user = await tx.get(userRef);
            final session = await tx.get(sessionRef);
            if (session.data()?['status'] == SessionStatus.active.name) {
              tx.update(sessionRef, <String, dynamic>{
                'status': SessionStatus.abandoned.name,
                'endedAt': FieldValue.serverTimestamp(),
                'focusedSeconds': ?focusedSeconds,
                'interruptions': ?interruptions,
              });
            }
            if (user.data()?['activeSessionId'] == sessionId) {
              tx.update(userRef, <String, dynamic>{
                'activeSessionId': null,
                'activeDeviceId': null,
              });
            }
          })
          .timeout(AppConstants.networkTimeout);
    } catch (e) {
      throw toAppException(e);
    }
  }

  /// Ends whatever session is active on the account (any device), no points.
  Future<void> abandonActiveSession() async {
    final active = await fetchActiveSession();
    if (active == null) return;
    await abandonSession(sessionId: active.id);
  }

  /// Awards points exactly once for a finished session and updates streaks.
  Future<SessionResult> completeSession({
    required String sessionId,
    required int focusedSeconds,
    required int interruptions,
  }) async {
    try {
      final uid = _authRepository.requireUid;
      final userRef = _userRef(uid);
      final sessionRef = _sessions(uid).doc(sessionId);

      final statsBefore = await fetchStats();
      final todayBefore = await fetchTodayProgress(
        goalMinutes: statsBefore.dailyGoalMinutes,
      );
      final badgesBefore = AchievementBadge.evaluate(
        statsBefore,
        today: todayBefore,
      );

      var points = 0;
      await _firestore
          .runTransaction<void>((tx) async {
            final session = await tx.get(sessionRef);
            final user = await tx.get(userRef);
            final s = session.data();
            if (s == null) {
              throw const AppException(
                AppErrorType.notFound,
                'This session could not be found.',
              );
            }
            if (s['status'] != SessionStatus.active.name) {
              throw const AppException(
                AppErrorType.sessionConflict,
                'This session was already completed or ended. '
                'Points are only awarded once.',
              );
            }
            final planned = parseInt(s['plannedMinutes']);
            final startedAt = parseDate(s['startedAt']);
            if (startedAt == null) {
              throw const AppException(
                AppErrorType.unknown,
                'The session start time is missing. Please try again.',
              );
            }
            if (focusedSeconds < planned * 60) {
              throw const AppException(
                AppErrorType.invalidInput,
                'This session is not finished yet.',
              );
            }

            final dayKey = DayKey.fromInstant(startedAt);
            final u = user.data() ?? <String, dynamic>{};
            final lastDay = (u['lastStudyDay'] as num?)?.toInt();
            final streak = parseInt(u['currentStreak']);
            final newStreak = lastDay == dayKey
                ? math.max(streak, 1)
                : (lastDay == DayKey.previous(dayKey) ? streak + 1 : 1);
            points = AppConstants.pointsFor(planned);

            tx.update(sessionRef, <String, dynamic>{
              'status': SessionStatus.completed.name,
              'completedAt': FieldValue.serverTimestamp(),
              'focusedSeconds': focusedSeconds,
              'interruptions': interruptions,
              'pointsAwarded': points,
              'dayKey': dayKey,
            });
            tx.update(userRef, <String, dynamic>{
              'totalPoints': parseInt(u['totalPoints']) + points,
              'totalSessions': parseInt(u['totalSessions']) + 1,
              'totalFocusMinutes': parseInt(u['totalFocusMinutes']) + planned,
              'currentStreak': newStreak,
              'longestStreak': math.max(
                parseInt(u['longestStreak']),
                newStreak,
              ),
              'lastStudyDay': dayKey,
              'lastCompletedSessionId': sessionId,
              'activeSessionId': null,
              'activeDeviceId': null,
            });
          })
          .timeout(AppConstants.networkTimeout);

      final statsAfter = await fetchStats();
      final todayAfter = await fetchTodayProgress(
        goalMinutes: statsAfter.dailyGoalMinutes,
      );
      return SessionResult(
        pointsEarned: points,
        stats: statsAfter,
        today: todayAfter,
        newBadges: AchievementBadge.newlyUnlocked(
          badgesBefore,
          AchievementBadge.evaluate(statsAfter, today: todayAfter),
        ),
      );
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw const AppException(
          AppErrorType.permissionDenied,
          'The server could not verify the full study time yet. '
          'Wait a few seconds and tap "Try again".',
        );
      }
      throw toAppException(e);
    } catch (e) {
      throw toAppException(e);
    }
  }
}
