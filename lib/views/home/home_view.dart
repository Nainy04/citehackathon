import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/routes/app_routes.dart';
import '../../view_models/auth_view_model.dart';
import '../../view_models/progress_view_model.dart';
import '../widgets/progress_ring.dart';
import '../widgets/state_panels.dart';
import '../widgets/stat_tile.dart';
import '../widgets/ui_format.dart';

/// Dashboard: today's goal, points, streak and shortcuts to every feature.
class HomeView extends GetView<ProgressViewModel> {
  const HomeView({super.key});

  AuthViewModel get _auth => Get.find<AuthViewModel>();

  Future<void> _open(String route) async {
    await Get.toNamed(route);
    // Sessions or rewards may have changed on the other screen.
    await controller.loadProgress();
  }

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
    if (confirmed != true) return;
    await _auth.logout();
    Get.offAllNamed(AppRoutes.login);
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
        onPressed: () => _open(AppRoutes.timer),
        icon: const Icon(Icons.play_arrow_rounded),
        label: const Text('Start focus'),
      ),
      body: Obx(() {
        final error = controller.error.value;
        if (controller.isLoading.value &&
            controller.todaySessions.value == 0 &&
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
        return RefreshIndicator(
          onRefresh: controller.loadProgress,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              _Greeting(name: _auth.userName.value),
              const SizedBox(height: 16),
              _TodayCard(
                minutes: controller.todayMinutes.value,
                goalMinutes: controller.dailyGoalMinutes.value,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      icon: Icons.stars_rounded,
                      value: '${controller.totalPoints.value}',
                      label: 'Points',
                      color: Colors.amber.shade800,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatTile(
                      icon: Icons.local_fire_department_rounded,
                      value: '${controller.streakDays.value}',
                      label: 'Day streak',
                      color: Colors.deepOrange,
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
              Text('Explore', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),
              _ActionTile(
                icon: Icons.place_outlined,
                title: 'Nearby study places',
                subtitle: 'Libraries, study centres and cafés near you',
                onTap: () => _open(AppRoutes.places),
              ),
              const SizedBox(height: 10),
              _ActionTile(
                icon: Icons.favorite_outline,
                title: 'My favourites',
                subtitle: 'Places you saved for later',
                onTap: () => _open(AppRoutes.favourites),
              ),
              const SizedBox(height: 10),
              _ActionTile(
                icon: Icons.emoji_events_outlined,
                title: 'Progress & rewards',
                subtitle: 'Badges, streak and session history',
                onTap: () => _open(AppRoutes.progress),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.name});

  final String? name;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final displayName = (name ?? '').trim();
    final firstName = displayName.isEmpty
        ? 'there'
        : displayName.split(RegExp(r'\s+')).first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hi, $firstName 👋',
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
  const _TodayCard({required this.minutes, required this.goalMinutes});

  final int minutes;
  final int goalMinutes;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final progress = UiFormat.fraction(minutes, goalMinutes);
    final reached = goalMinutes > 0 && minutes >= goalMinutes;
    final remaining = goalMinutes - minutes;

    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            ProgressRing(
              progress: progress,
              size: 104,
              color: scheme.primary,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${(progress * 100).round()}%',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  Text(
                    'of goal',
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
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
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${UiFormat.minutes(minutes)} of ${UiFormat.minutes(goalMinutes)}',
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    reached
                        ? 'Goal reached — great work! 🎉'
                        : '${UiFormat.minutes(remaining)} to go',
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onPrimaryContainer,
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
