import '../../core/utils/day_key.dart';
import 'model_utils.dart';

enum SessionStatus {
  active,
  completed,
  abandoned;

  static SessionStatus fromName(String? name) => SessionStatus.values
      .firstWhere((s) => s.name == name, orElse: () => SessionStatus.abandoned);

  String get label => switch (this) {
    SessionStatus.active => 'In progress',
    SessionStatus.completed => 'Completed',
    SessionStatus.abandoned => 'Given up',
  };
}

/// One focus session, stored at `users/{uid}/sessions/{id}`.
class StudySession {
  const StudySession({
    required this.id,
    required this.plannedMinutes,
    required this.focusedSeconds,
    required this.status,
    required this.deviceId,
    this.startedAt,
    this.completedAt,
    this.dayKey,
    this.pointsAwarded = 0,
    this.interruptions = 0,
    this.isOnThisDevice = true,
  });

  final String id;
  final int plannedMinutes;
  final int focusedSeconds;
  final SessionStatus status;
  final String deviceId;

  /// Server time when the session started.
  final DateTime? startedAt;

  /// Server time when the session was completed.
  final DateTime? completedAt;

  /// Study day (e.g. 20261212), set from server time on completion.
  final int? dayKey;
  final int pointsAwarded;

  /// How many times the user left the app during the session.
  final int interruptions;

  /// Not stored. False when an active session belongs to another device.
  final bool isOnThisDevice;

  int get plannedSeconds => plannedMinutes * 60;
  bool get isActive => status == SessionStatus.active;
  bool get isCompleted => status == SessionStatus.completed;

  factory StudySession.fromMap(
    String id,
    Map<String, dynamic> map, {
    String? currentDeviceId,
  }) {
    final deviceId = map['deviceId'] as String? ?? '';
    return StudySession(
      id: id,
      plannedMinutes: parseInt(map['plannedMinutes']),
      focusedSeconds: parseInt(map['focusedSeconds']),
      status: SessionStatus.fromName(map['status'] as String?),
      deviceId: deviceId,
      startedAt: parseDate(map['startedAt']),
      completedAt: parseDate(map['completedAt']),
      dayKey: (map['dayKey'] as num?)?.toInt(),
      pointsAwarded: parseInt(map['pointsAwarded']),
      interruptions: parseInt(map['interruptions']),
      isOnThisDevice: currentDeviceId == null || currentDeviceId == deviceId,
    );
  }

  factory StudySession.fake({int plannedMinutes = 25}) => StudySession(
    id: 'fake-session-${DateTime.now().millisecondsSinceEpoch}',
    plannedMinutes: plannedMinutes,
    focusedSeconds: 0,
    status: SessionStatus.active,
    deviceId: 'fake-device',
    startedAt: DateTime.now(),
  );

  static List<StudySession> fakeList() {
    final now = DateTime.now();
    StudySession done(int hoursAgo, int minutes, {int interruptions = 0}) {
      final start = now.subtract(Duration(hours: hoursAgo));
      return StudySession(
        id: 'fake-$hoursAgo',
        plannedMinutes: minutes,
        focusedSeconds: minutes * 60,
        status: SessionStatus.completed,
        deviceId: 'fake-device',
        startedAt: start,
        completedAt: start.add(Duration(minutes: minutes + 3)),
        dayKey: DayKey.fromInstant(start),
        pointsAwarded: minutes * 2,
        interruptions: interruptions,
      );
    }

    return <StudySession>[
      done(1, 45, interruptions: 1),
      done(3, 25),
      StudySession(
        id: 'fake-abandoned',
        plannedMinutes: 60,
        focusedSeconds: 900,
        status: SessionStatus.abandoned,
        deviceId: 'fake-device',
        startedAt: now.subtract(const Duration(hours: 20)),
      ),
      done(26, 60, interruptions: 2),
      done(50, 25),
    ];
  }
}
