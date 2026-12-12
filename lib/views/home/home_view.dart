import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../view_models/home_view_model.dart';
import '../widgets/goal_picker.dart';
import '../widgets/progress_ring.dart';
import '../widgets/state_panels.dart';
import '../widgets/stat_tile.dart';
import '../widgets/ui_format.dart';

/// Dashboard: today's goal, points, streak, AI coach tip and shortcuts.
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beat the Scroll'),
        actions: [
          IconButton(
            tooltip: 'Log out',
            onPressed: () => _confirmLogout(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: controller.openTimer,
        icon: const Icon(Icons.play_arrow_rounded),
        label: const Text('Start focus'),
      ),
      body: Obx(() {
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
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              _Greeting(firstName: user?.firstName),
              const SizedBox(height: 16),
              if (error != null) ...[
                InlineMessage(message: error),
                const SizedBox(height: 12),
              ],
              _TodayCard(
                focusMinutes: today.focusMinutes,
                goalMinutes: today.goalMinutes,
                progress: today.goalProgress,
                reached: today.isGoalReached,
                minutesLeft: today.minutesLeft,
                onChangeGoal: () => _changeGoal(context, today.goalMinutes),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      icon: Icons.stars_rounded,
                      value: '${controller.totalPoints}',
                      label: 'Points',
                      color: Colors.amber.shade800,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatTile(
                      icon: Icons.local_fire_department_rounded,
                      value: '${controller.streak}',
                      label: 'Day streak',
                      color: Colors.deepOrange,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatTile(
                      icon: Icons.check_circle_outline,
                      value: '${today.completedSessions}',
                      label: 'Sessions today',
                      color: Colors.green.shade700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _CoachCard(
                tip: controller.coachTip.value,
                isLoading: controller.isCoachLoading.value,
                error: controller.coachError.value,
                onRefresh: controller.refreshCoachTip,
              ),
              const SizedBox(height: 24),
              Text('Explore', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),
              _ActionTile(
                icon: Icons.place_outlined,
                title: 'Nearby study places',
                subtitle: 'Libraries, study centres and cafés near you',
                onTap: controller.openPlaces,
              ),
              const SizedBox(height: 10),
              _ActionTile(
                icon: Icons.favorite_outline,
                title: 'My favourites',
                subtitle: 'Places you saved for later',
                onTap: controller.openFavourites,
              ),
              const SizedBox(height: 10),
              _ActionTile(
                icon: Icons.emoji_events_outlined,
                title: 'Progress & rewards',
                subtitle: 'Badges, streak and session history',
                onTap: controller.openProgress,
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.firstName});

  final String? firstName;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final name = (firstName ?? '').trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hi, ${name.isEmpty ? 'there' : name} 👋',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'Ready to beat the scroll today?',
          style: textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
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
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final onCard = scheme.onPrimaryContainer;

    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            ProgressRing(
              progress: progress,
              size: 104,
              color: reached ? Colors.green.shade600 : scheme.primary,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${(progress * 100).round()}%',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: onCard,
                    ),
                  ),
                  Text(
                    'of goal',
                    style: textTheme.labelSmall?.copyWith(color: onCard),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Today's focus",
                    style: textTheme.titleMedium?.copyWith(
                      color: onCard,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${UiFormat.minutes(focusMinutes)} of '
                    '${UiFormat.minutes(goalMinutes)}',
                    style: textTheme.bodyMedium?.copyWith(color: onCard),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    reached
                        ? 'Goal reached — great work! 🎉'
                        : '${UiFormat.minutes(minutesLeft)} to go',
                    style: textTheme.bodySmall?.copyWith(color: onCard),
                  ),
                  TextButton.icon(
                    onPressed: onChangeGoal,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      foregroundColor: onCard,
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Change goal'),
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

class _CoachCard extends StatelessWidget {
  const _CoachCard({
    required this.tip,
    required this.isLoading,
    required this.error,
    required this.onRefresh,
  });

  final String? tip;
  final bool isLoading;
  final String? error;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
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
          Expanded(child: Text('Your study coach is thinking…')),
        ],
      );
    } else if (errorText != null) {
      body = Text(
        "Couldn't get a tip right now. $errorText",
        style: textTheme.bodyMedium?.copyWith(color: scheme.error),
      );
    } else if (tipText != null && tipText.trim().isNotEmpty) {
      body = Text(tipText, style: textTheme.bodyMedium);
    } else {
      body = Text(
        'Complete a session to get a personal study tip.',
        style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome, color: scheme.tertiary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('AI study coach', style: textTheme.titleSmall),
                ),
                IconButton(
                  tooltip: 'New tip',
                  onPressed: isLoading ? null : onRefresh,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            Padding(padding: const EdgeInsets.only(right: 8), child: body),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: scheme.secondaryContainer,
          child: Icon(icon, color: scheme.onSecondaryContainer),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
