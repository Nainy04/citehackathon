import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/routes/app_routes.dart';
import '../../view_models/progress_view_model.dart';
import '../widgets/progress_ring.dart';
import '../widgets/state_panels.dart';
import '../widgets/stat_tile.dart';
import '../widgets/ui_format.dart';
import 'widgets/badge_tile.dart';

/// Progress and rewards: daily goal, points, streak, badges and history.
class ProgressView extends GetView<ProgressViewModel> {
  const ProgressView({super.key});

  static const List<int> _goalOptions = [30, 60, 90, 120, 180, 240];

  Future<void> _pickGoal(BuildContext context) async {
    final current = controller.dailyGoalMinutes.value;
    final picked = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Daily study goal',
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              const Text('How much focused study do you want each day?'),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final minutes in _goalOptions)
                    ChoiceChip(
                      label: Text(UiFormat.minutes(minutes)),
                      selected: minutes == current,
                      onSelected: (_) =>
                          Navigator.of(sheetContext).pop(minutes),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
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
        final sessions = controller.recentSessions.toList();
        final badges = controller.badges.toList();

        if (controller.isLoading.value &&
            sessions.isEmpty &&
            controller.totalPoints.value == 0) {
          return const LoadingPanel(message: 'Loading your progress…');
        }
        if (error != null) {
          return ErrorPanel(
            title: "Couldn't load your progress",
            message: error,
            icon: Icons.cloud_off_outlined,
            onRetry: controller.loadProgress,
          );
        }

        final earnedCount = badges.where((badge) => badge.earned).length;

        return RefreshIndicator(
          onRefresh: controller.loadProgress,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _PointsHero(
                points: controller.totalPoints.value,
                streakDays: controller.streakDays.value,
              ),
              const SizedBox(height: 12),
              _GoalCard(
                minutes: controller.todayMinutes.value,
                goalMinutes: controller.dailyGoalMinutes.value,
                onChangeGoal: () => _pickGoal(context),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      icon: Icons.timer_outlined,
                      value: UiFormat.minutes(controller.todayMinutes.value),
                      label: 'Studied today',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatTile(
                      icon: Icons.check_circle_outline,
                      value: '${controller.todaySessions.value}',
                      label: 'Sessions today',
                      color: Colors.green.shade700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _SectionTitle(
                title: 'Badges',
                trailing: badges.isEmpty
                    ? null
                    : '$earnedCount of ${badges.length} earned',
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
                  itemBuilder: (context, index) {
                    final badge = badges[index];
                    return BadgeTile(
                      title: badge.title,
                      description: badge.description,
                      earned: badge.earned,
                    );
                  },
                ),
              const SizedBox(height: 24),
              const _SectionTitle(title: 'Recent sessions'),
              const SizedBox(height: 10),
              if (sessions.isEmpty)
                _InlineEmpty(
                  icon: Icons.history_toggle_off,
                  text: 'No sessions yet. Your first focus session starts here.',
                  actionLabel: 'Start focus',
                  onAction: () => Get.toNamed(AppRoutes.timer),
                )
              else
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < sessions.length; i++) ...[
                        if (i > 0) const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.task_alt_rounded),
                          title: Text(
                            '${UiFormat.minutes(sessions[i].durationMinutes)} focus',
                          ),
                          subtitle: Text(
                            UiFormat.dateTime(sessions[i].completedAt),
                          ),
                          trailing: Text(
                            '+${sessions[i].pointsEarned}',
                            style: textTheme.titleMedium?.copyWith(
                              color: Colors.amber.shade800,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        );
      }),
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
    required this.onChangeGoal,
  });

  final int minutes;
  final int goalMinutes;
  final VoidCallback onChangeGoal;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final progress = UiFormat.fraction(minutes, goalMinutes);
    final reached = goalMinutes > 0 && minutes >= goalMinutes;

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
                  Text('Daily goal', style: textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    reached
                        ? 'Reached! ${UiFormat.minutes(minutes)} studied 🎉'
                        : '${UiFormat.minutes(minutes)} of ${UiFormat.minutes(goalMinutes)}',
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
