import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../view_models/home_view_model.dart';
import '../theme/app_visual_tokens.dart';
import '../widgets/goal_picker.dart';
import '../widgets/progress_ring.dart';
import '../widgets/spatial_glass.dart';
import '../widgets/state_panels.dart';
import '../widgets/stat_tile.dart';
import '../widgets/ui_format.dart';

/// Dashboard: today's goal, points, streak, motivation quote and shortcuts.
class HomeView extends GetView<HomeViewModel> {
  const HomeView({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text(
          'Your progress and favourites stay saved to your account.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirmed == true) await controller.logout();
  }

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

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Beat the Scroll'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: IconButton(
              tooltip: 'Log out',
              onPressed: () => _confirmLogout(context),
              icon: const Icon(Icons.logout_rounded),
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
        child: GlassSurface(
          useBlur: true,
          borderRadius: AppRadii.pill,
          borderColor: tokens.mint.withValues(alpha: 0.40),
          padding: const EdgeInsets.all(6),
          child: SizedBox(
            height: 50,
            child: FilledButton.icon(
              onPressed: controller.openTimer,
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 28),
              ),
              icon: const Icon(Icons.play_arrow_rounded, size: 22),
              label: const Text('Start focus'),
            ),
          ),
        ),
      ),
      body: SpatialBackground(
        child: SafeArea(
          bottom: false,
          child: Obx(() {
            final error = controller.error.value;
            final stats = controller.stats.value;
            final today = controller.today.value;
            final user = controller.user.value;

            if (stats == null || today == null) {
              if (error != null) {
                return ErrorPanel(
                  title: "Couldn't load your progress",
                  message: error,
                  icon: Icons.cloud_off_outlined,
                  onRetry: () => controller.loadDashboard(refreshTip: true),
                );
              }
              return const LoadingPanel(message: 'Loading your progress…');
            }

            return RefreshIndicator(
              onRefresh: () => controller.loadDashboard(refreshTip: true),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.sm,
                  AppSpacing.page,
                  108,
                ),
                children: [
                  _Greeting(firstName: user?.firstName),
                  const SizedBox(height: AppSpacing.page),
                  if (error != null) ...[
                    InlineMessage(message: error),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  _TodayCard(
                    focusMinutes: today.focusMinutes,
                    goalMinutes: today.goalMinutes,
                    progress: today.goalProgress,
                    reached: today.isGoalReached,
                    minutesLeft: today.minutesLeft,
                    onChangeGoal: () => _changeGoal(context, today.goalMinutes),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: StatTile(
                          icon: Icons.stars_rounded,
                          value: '${controller.totalPoints}',
                          label: 'Points',
                          color: tokens.lavender,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: StatTile(
                          icon: Icons.local_fire_department_rounded,
                          value: '${controller.streak}',
                          label: 'Day streak',
                          color: tokens.gold,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: StatTile(
                          icon: Icons.check_circle_outline,
                          value: '${today.completedSessions}',
                          label: 'Sessions today',
                          color: tokens.mint,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _CoachCard(
                    title: controller.coachTitle,
                    tip: controller.coachTip.value,
                    isLoading: controller.isCoachLoading.value,
                    error: controller.coachError.value,
                    onRefresh: controller.refreshCoachTip,
                  ),
                  const SizedBox(height: AppSpacing.section),
                  Text(
                    'Explore',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(color: tokens.textPrimary),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _ActionTile(
                    icon: Icons.place_outlined,
                    accent: tokens.cyan,
                    title: 'Nearby study places',
                    subtitle: 'Libraries, study centres and cafés near you',
                    onTap: controller.openPlaces,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _ActionTile(
                    icon: Icons.favorite_outline,
                    accent: tokens.error,
                    title: 'My favourites',
                    subtitle: 'Places you saved for later',
                    onTap: controller.openFavourites,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _ActionTile(
                    icon: Icons.emoji_events_outlined,
                    accent: tokens.gold,
                    title: 'Progress & rewards',
                    subtitle: 'Badges, streak and session history',
                    onTap: controller.openProgress,
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.firstName});

  final String? firstName;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSpatialTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final name = (firstName ?? '').trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hi, ${name.isEmpty ? 'there' : name}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: tokens.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          'Ready to beat the scroll today?',
          style: textTheme.bodyMedium?.copyWith(color: tokens.textSecondary),
        ),
      ],
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.focusMinutes,
    required this.goalMinutes,
    required this.progress,
    required this.reached,
    required this.minutesLeft,
    required this.onChangeGoal,
  });

  final int focusMinutes;
  final int goalMinutes;
  final double progress;
  final bool reached;
  final int minutesLeft;
  final VoidCallback onChangeGoal;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSpatialTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    const onHero = MidnightPalette.primaryText;
    const onHeroMuted = MidnightPalette.secondaryText;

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
          color: MidnightPalette.electricMint.withValues(alpha: 0.25),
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
          ProgressRing(
            progress: progress,
            size: 106,
            strokeWidth: 10,
            color: reached
                ? MidnightPalette.success
                : MidnightPalette.electricMint,
            trackColor: Colors.white.withValues(alpha: 0.14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${(progress * 100).round()}%',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: onHero,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  'of goal',
                  style: textTheme.labelSmall?.copyWith(color: onHeroMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Today's focus",
                  style: textTheme.titleMedium?.copyWith(
                    color: onHero,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  '${UiFormat.minutes(focusMinutes)} of '
                  '${UiFormat.minutes(goalMinutes)}',
                  style: textTheme.bodyMedium?.copyWith(
                    color: onHero,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  reached
                      ? 'Goal reached — great work!'
                      : '${UiFormat.minutes(minutesLeft)} to go',
                  style: textTheme.bodySmall?.copyWith(
                    color: reached ? MidnightPalette.electricMint : onHeroMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                InkWell(
                  onTap: onChangeGoal,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.edit_outlined,
                          size: 14,
                          color: MidnightPalette.electricMint,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Change goal',
                          style: textTheme.labelMedium?.copyWith(
                            color: onHero,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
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

class _CoachCard extends StatelessWidget {
  const _CoachCard({
    required this.title,
    required this.tip,
    required this.isLoading,
    required this.error,
    required this.onRefresh,
  });

  final String title;
  final String? tip;
  final bool isLoading;
  final String? error;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSpatialTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final tipText = tip;
    final errorText = error;

    final Widget body;
    if (isLoading) {
      body = const Row(
        children: [
          SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 10),
          Expanded(child: Text("Loading today's quote…")),
        ],
      );
    } else if (errorText != null) {
      body = Text(
        "Couldn't load a quote right now. $errorText",
        style: textTheme.bodyMedium?.copyWith(color: tokens.error),
      );
    } else if (tipText != null && tipText.trim().isNotEmpty) {
      body = Text(
        tipText,
        style: textTheme.bodyMedium?.copyWith(
          color: tokens.textPrimary,
          height: 1.45,
        ),
      );
    } else {
      body = Text(
        'Tap refresh for a fresh study quote.',
        style: textTheme.bodyMedium?.copyWith(color: tokens.textSecondary),
      );
    }

    return SpatialCard(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.lg,
      ),
      borderColor: tokens.lavender.withValues(alpha: 0.30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: tokens.lavender.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                ),
                child: Icon(
                  Icons.auto_awesome,
                  color: tokens.lavender,
                  size: 16,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: textTheme.titleSmall?.copyWith(
                    color: tokens.textPrimary,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'New quote',
                onPressed: isLoading ? null : onRefresh,
                icon: Icon(Icons.refresh, color: tokens.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: body,
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSpatialTokens.of(context);
    final textTheme = Theme.of(context).textTheme;

    return SpatialCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: 14,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppRadii.md),
              border: Border.all(
                color: accent.withValues(alpha: 0.30),
                width: 0.8,
              ),
            ),
            child: Icon(icon, color: accent, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleMedium?.copyWith(
                    color: tokens.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Icon(Icons.chevron_right_rounded, color: tokens.textMuted),
        ],
      ),
    );
  }
}
