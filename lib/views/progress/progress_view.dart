import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/routes/app_routes.dart';
import '../../data/models/study_session.dart';
import '../../view_models/progress_view_model.dart';
import '../theme/app_visual_tokens.dart';
import '../widgets/goal_picker.dart';
import '../widgets/icon_names.dart';
import '../widgets/progress_ring.dart';
import '../widgets/spatial_glass.dart';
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
    final tokens = AppSpatialTokens.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Progress & rewards')),
      body: SpatialBackground(
        child: SafeArea(
          child: Obx(() {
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
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.sm,
                  AppSpacing.page,
                  AppSpacing.xl,
                ),
                children: [
                  if (error != null) ...[
                    InlineMessage(message: error),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  _PointsHero(
                    points: stats.totalPoints,
                    streakDays: controller.streak,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _GoalCard(
                    minutes: today?.focusMinutes ?? 0,
                    goalMinutes: goalMinutes,
                    progress: today?.goalProgress ?? 0.0,
                    reached: today?.isGoalReached ?? false,
                    onChangeGoal: () => _changeGoal(context, goalMinutes),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: StatTile(
                          icon: Icons.check_circle_outline,
                          value: '${stats.totalSessions}',
                          label: 'Sessions',
                          color: tokens.mint,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: StatTile(
                          icon: Icons.timer_outlined,
                          value: UiFormat.minutes(stats.totalFocusMinutes),
                          label: 'Focused',
                          color: tokens.cyan,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: StatTile(
                          icon: Icons.whatshot_rounded,
                          value: '${stats.longestStreak}',
                          label: 'Best streak',
                          color: tokens.gold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.section),
                  _SectionTitle(
                    title: 'Badges',
                    trailing: badges.isEmpty
                        ? null
                        : '${controller.unlockedBadgeCount} of '
                              '${badges.length} unlocked',
                  ),
                  const SizedBox(height: AppSpacing.md),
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
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 185,
                            mainAxisExtent: 168,
                            crossAxisSpacing: AppSpacing.md,
                            mainAxisSpacing: AppSpacing.md,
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
                  const SizedBox(height: AppSpacing.section),
                  const _SectionTitle(title: 'Recent sessions'),
                  const SizedBox(height: AppSpacing.md),
                  if (sessions.isEmpty)
                    _InlineEmpty(
                      icon: Icons.history_toggle_off,
                      text:
                          'No sessions yet. Your first focus session starts '
                          'here.',
                      actionLabel: 'Start focus',
                      onAction: () => Get.toNamed<dynamic>(AppRoutes.timer),
                    )
                  else
                    SpatialCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          for (var i = 0; i < sessions.length; i++) ...[
                            if (i > 0) const Divider(height: 1),
                            _SessionTile(session: sessions[i]),
                          ],
                        ],
                      ),
                    ),
                  if (sessions.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Pull down to refresh.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(
                        color: tokens.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({required this.session});

  final StudySession session;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSpatialTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final when = session.completedAt ?? session.startedAt;
    final IconData icon = switch (session.status) {
      SessionStatus.completed => Icons.task_alt_rounded,
      SessionStatus.active => Icons.timelapse_rounded,
      SessionStatus.abandoned => Icons.cancel_outlined,
    };
    final Color iconColor = switch (session.status) {
      SessionStatus.completed => tokens.mint,
      SessionStatus.active => tokens.cyan,
      SessionStatus.abandoned => tokens.textMuted,
    };
    final details = [
      session.status.label,
      if (when != null) UiFormat.dateTime(when),
    ].join(' · ');

    return ListTile(
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text('${UiFormat.minutes(session.plannedMinutes)} focus'),
      subtitle: Text(details, style: TextStyle(color: tokens.textSecondary)),
      trailing: session.pointsAwarded > 0
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: tokens.lavender.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
              child: Text(
                '+${session.pointsAwarded}',
                style: textTheme.labelLarge?.copyWith(
                  color: tokens.lavender,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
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
    final tokens = AppSpatialTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    const onHero = MidnightPalette.primaryText;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.page),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.glass),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [tokens.heroStart, tokens.heroEnd],
        ),
        border: Border.all(
          color: MidnightPalette.mutedLavender.withValues(alpha: 0.30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.24),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: MidnightPalette.mutedLavender.withValues(alpha: 0.16),
              border: Border.all(
                color: MidnightPalette.mutedLavender.withValues(alpha: 0.45),
              ),
            ),
            child: const Icon(
              Icons.stars_rounded,
              size: 30,
              color: MidnightPalette.mutedLavender,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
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
                      color: onHero,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                Text(
                  'total points',
                  style: textTheme.bodyMedium?.copyWith(
                    color: MidnightPalette.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: MidnightPalette.champagneGold.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppRadii.md),
              border: Border.all(
                color: MidnightPalette.champagneGold.withValues(alpha: 0.35),
              ),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.local_fire_department_rounded,
                  color: MidnightPalette.champagneGold,
                  size: 24,
                ),
                const SizedBox(height: 2),
                Text(
                  '$streakDays day${streakDays == 1 ? '' : 's'}',
                  style: textTheme.labelLarge?.copyWith(
                    color: onHero,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  'streak',
                  style: textTheme.labelSmall?.copyWith(
                    color: MidnightPalette.secondaryText,
                  ),
                ),
              ],
            ),
          ),
        ],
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
    final tokens = AppSpatialTokens.of(context);
    final textTheme = Theme.of(context).textTheme;

    return SpatialCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          ProgressRing(
            progress: progress,
            size: 88,
            strokeWidth: 9,
            color: reached ? tokens.success : tokens.mint,
            child: Text(
              '${(progress * 100).round()}%',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Today's goal", style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  reached
                      ? 'Reached! ${UiFormat.minutes(minutes)} studied'
                      : '${UiFormat.minutes(minutes)} of '
                            '${UiFormat.minutes(goalMinutes)}',
                  style: textTheme.bodyMedium?.copyWith(
                    color: tokens.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: onChangeGoal,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 36),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Change goal'),
                  ),
                ),
              ],
            ),
          ),
        ],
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
    final tokens = AppSpatialTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final extra = trailing;
    return Row(
      children: [
        Expanded(child: Text(title, style: textTheme.titleMedium)),
        if (extra != null)
          Text(
            extra,
            style: textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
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
    final tokens = AppSpatialTokens.of(context);
    final label = actionLabel;
    return SpatialCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          Icon(icon, size: 36, color: tokens.textMuted),
          const SizedBox(height: AppSpacing.sm),
          Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: tokens.textSecondary),
          ),
          if (label != null && onAction != null) ...[
            const SizedBox(height: AppSpacing.md),
            FilledButton.tonal(onPressed: onAction, child: Text(label)),
          ],
        ],
      ),
    );
  }
}
