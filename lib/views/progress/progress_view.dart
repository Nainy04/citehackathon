import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/routes/app_routes.dart';
import '../../data/models/study_session.dart';
import '../../view_models/progress_view_model.dart';
import '../widgets/goal_picker.dart';
import '../widgets/icon_names.dart';
import '../widgets/progress_ring.dart';
import '../widgets/state_panels.dart';
import '../widgets/stat_tile.dart';
import '../widgets/ui_format.dart';
import 'widgets/badge_tile.dart';

/// Progress and rewards: points, streak, daily goal, badges and history.
class ProgressView extends GetView<ProgressViewModel> {
  const ProgressView({super.key});

  Future<void> _changeGoal(BuildContext context, int current) async {
    final picked = await showGoalPicker(
      context,
      options: controller.goalOptions,
      current: current,
    );
    if (picked != null && picked != current) {
      await controller.setDailyGoal(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Progress & rewards')),
      body: Obx(() {
        final error = controller.error.value;
        final stats = controller.stats.value;
        final today = controller.today.value;
        final sessions = controller.recentSessions.toList();
        final badges = controller.badges.toList();

        if (stats == null) {
          if (error != null) {
            return ErrorPanel(
              title: "Couldn't load your progress",
              message: error,
              icon: Icons.cloud_off_outlined,
              onRetry: controller.load,
            );
          }
          return const LoadingPanel(message: 'Loading your progress…');
        }

        final goalMinutes = today?.goalMinutes ?? stats.dailyGoalMinutes;

        return RefreshIndicator(
          onRefresh: controller.load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              if (error != null) ...[
                InlineMessage(message: error),
                const SizedBox(height: 12),
              ],
              _PointsHero(
                points: stats.totalPoints,
                streakDays: controller.streak,
              ),
              const SizedBox(height: 12),
              _GoalCard(
                minutes: today?.focusMinutes ?? 0,
                goalMinutes: goalMinutes,
                progress: today?.goalProgress ?? 0.0,
                reached: today?.isGoalReached ?? false,
                onChangeGoal: () => _changeGoal(context, goalMinutes),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      icon: Icons.check_circle_outline,
                      value: '${stats.totalSessions}',
                      label: 'Sessions',
                      color: Colors.green.shade700,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatTile(
                      icon: Icons.timer_outlined,
                      value: UiFormat.minutes(stats.totalFocusMinutes),
                      label: 'Focused',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatTile(
                      icon: Icons.whatshot_rounded,
                      value: '${stats.longestStreak}',
                      label: 'Best streak',
                      color: Colors.deepOrange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _SectionTitle(
                title: 'Badges',
                trailing: badges.isEmpty
                    ? null
                    : '${controller.unlockedBadgeCount} of ${badges.length} '
                          'unlocked',
              ),
              const SizedBox(height: 10),
              if (badges.isEmpty)
                const _InlineEmpty(
                  icon: Icons.military_tech_outlined,
                  text: 'Complete focus sessions to unlock badges.',
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: badges.length,
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 180,
                    mainAxisExtent: 164,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemBuilder: (_, index) {
                    final badge = badges[index];
                    return BadgeTile(
                      title: badge.title,
                      description: badge.description,
                      icon: iconFromName(badge.iconName),
                      unlocked: badge.isUnlocked,
                    );
                  },
                ),
              const SizedBox(height: 24),
              const _SectionTitle(title: 'Recent sessions'),
              const SizedBox(height: 10),
              if (sessions.isEmpty)
                _InlineEmpty(
                  icon: Icons.history_toggle_off,
                  text: 'No sessions yet. Your first focus session starts '
                      'here.',
                  actionLabel: 'Start focus',
                  onAction: () => Get.toNamed<dynamic>(AppRoutes.timer),
                )
              else
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < sessions.length; i++) ...[
                        if (i > 0) const Divider(height: 1),
                        _SessionTile(session: sessions[i]),
                      ],
                    ],
                  ),
                ),
              if (sessions.isNotEmpty) const SizedBox(height: 8),
              if (sessions.isNotEmpty)
                Text(
                  'Pull down to refresh.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall,
                ),
            ],
          ),
        );
      }),
    );
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({required this.session});

  final StudySession session;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final when = session.completedAt ?? session.startedAt;
    final IconData icon = switch (session.status) {
      SessionStatus.completed => Icons.task_alt_rounded,
      SessionStatus.active => Icons.timelapse_rounded,
      SessionStatus.abandoned => Icons.cancel_outlined,
    };
    final Color iconColor = switch (session.status) {
      SessionStatus.completed => Colors.green.shade700,
      SessionStatus.active => scheme.primary,
      SessionStatus.abandoned => scheme.outline,
    };
    final details = [
      session.status.label,
      if (when != null) UiFormat.dateTime(when),
    ].join(' · ');

    return ListTile(
      leading: Icon(icon, color: iconColor),
      title: Text('${UiFormat.minutes(session.plannedMinutes)} focus'),
      subtitle: Text(details),
      trailing: session.pointsAwarded > 0
          ? Text(
              '+${session.pointsAwarded}',
              style: textTheme.titleMedium?.copyWith(
                color: Colors.amber.shade800,
                fontWeight: FontWeight.w700,
              ),
            )
          : null,
    );
  }
}

class _PointsHero extends StatelessWidget {
  const _PointsHero({required this.points, required this.streakDays});

  final int points;
  final int streakDays;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      color: scheme.primary,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(Icons.stars_rounded, size: 48, color: Colors.amber.shade300),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '$points',
                      style: textTheme.displaySmall?.copyWith(
                        color: scheme.onPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    'total points',
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onPrimary,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                const Icon(
                  Icons.local_fire_department_rounded,
                  color: Colors.orangeAccent,
                  size: 32,
                ),
                Text(
                  '$streakDays day${streakDays == 1 ? '' : 's'}',
                  style: textTheme.labelLarge?.copyWith(
                    color: scheme.onPrimary,
                  ),
                ),
                Text(
                  'streak',
                  style: textTheme.labelSmall?.copyWith(
                    color: scheme.onPrimary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.minutes,
    required this.goalMinutes,
    required this.progress,
    required this.reached,
    required this.onChangeGoal,
  });

  final int minutes;
  final int goalMinutes;
  final double progress;
  final bool reached;
  final VoidCallback onChangeGoal;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            ProgressRing(
              progress: progress,
              size: 88,
              strokeWidth: 9,
              color: reached ? Colors.green.shade600 : null,
              child: Text(
                '${(progress * 100).round()}%',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Today's goal", style: textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    reached
                        ? 'Reached! ${UiFormat.minutes(minutes)} studied 🎉'
                        : '${UiFormat.minutes(minutes)} of '
                              '${UiFormat.minutes(goalMinutes)}',
                    style: textTheme.bodyMedium,
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: onChangeGoal,
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Change goal'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final extra = trailing;
    return Row(
      children: [
        Expanded(child: Text(title, style: textTheme.titleMedium)),
        if (extra != null)
          Text(
            extra,
            style: textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

class _InlineEmpty extends StatelessWidget {
  const _InlineEmpty({
    required this.icon,
    required this.text,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final label = actionLabel;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 36, color: scheme.outline),
            const SizedBox(height: 8),
            Text(
              text,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (label != null && onAction != null) ...[
              const SizedBox(height: 12),
              FilledButton.tonal(onPressed: onAction, child: Text(label)),
            ],
          ],
        ),
      ),
    );
  }
}
