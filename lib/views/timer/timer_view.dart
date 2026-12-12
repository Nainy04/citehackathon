import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/timer_status.dart';
import '../../view_models/timer_view_model.dart';
import '../widgets/progress_ring.dart';
import '../widgets/state_panels.dart';
import '../widgets/ui_format.dart';

/// Focus timer: choose a duration, start, pause, resume, give up, complete.
/// Leaving the app pauses the session (handled by [TimerViewModel]).
class TimerView extends GetView<TimerViewModel> {
  const TimerView({super.key});

  Future<void> _confirmGiveUp(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Give up this session?'),
        content: const Text(
          'The time you have focused so far will not earn points.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep going'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Give up'),
          ),
        ],
      ),
    );
    if (confirmed == true) await controller.giveUp();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final status = controller.status.value;
      // Read here (not inside LayoutBuilder) so Obx tracks them.
      final restoring = controller.isRestoring.value;
      final otherDevice = controller.hasSessionOnOtherDevice.value;
      final blockBack =
          status == TimerStatus.running || status == TimerStatus.finishing;

      return PopScope(
        canPop: !blockBack,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text('Pause the timer before leaving this screen.'),
              ),
            );
        },
        child: Scaffold(
          appBar: AppBar(title: const Text('Focus timer')),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final dialSize = math.min(280.0, constraints.maxWidth * 0.72);
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: math.max(0.0, constraints.maxHeight - 32),
                    ),
                    child: _buildBody(
                      context,
                      status: status,
                      restoring: restoring,
                      otherDevice: otherDevice,
                      dialSize: dialSize,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
    });
  }

  Widget _buildBody(
    BuildContext context, {
    required TimerStatus status,
    required bool restoring,
    required bool otherDevice,
    required double dialSize,
  }) {
    if (restoring) {
      return const LoadingPanel(
        message: 'Checking for an unfinished session…',
      );
    }
    if (otherDevice) {
      return _OtherDevicePanel(controller: controller);
    }
    if (status == TimerStatus.completed) {
      return _CompletedPanel(controller: controller);
    }
    if (status == TimerStatus.finishing) {
      return _FinishingPanel(controller: controller);
    }
    return _TimerPanel(
      controller: controller,
      status: status,
      dialSize: dialSize,
      onGiveUp: () => _confirmGiveUp(context),
    );
  }
}

class _TimerPanel extends StatelessWidget {
  const _TimerPanel({
    required this.controller,
    required this.status,
    required this.dialSize,
    required this.onGiveUp,
  });

  final TimerViewModel controller;
  final TimerStatus status;
  final double dialSize;
  final VoidCallback onGiveUp;

  @override
  Widget build(BuildContext context) => Obx(() => _buildPanel(context));

  Widget _buildPanel(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isIdle = status == TimerStatus.idle;
    final isPaused = status == TimerStatus.paused;
    final busy = controller.isBusy.value;
    final error = controller.error.value;
    final info = controller.info.value;
    final interruptions = controller.interruptions.value;
    // Read so Obx rebuilds every tick.
    final label = controller.remainingLabel;
    final progress = isIdle ? 0.0 : controller.progress;

    final String statusText = switch (status) {
      TimerStatus.idle => 'Choose how long you want to focus',
      TimerStatus.running => 'Stay focused — put the phone down 📵',
      TimerStatus.paused => 'Paused',
      TimerStatus.finishing => 'Saving your session…',
      TimerStatus.completed => 'Completed',
    };

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          statusText,
          textAlign: TextAlign.center,
          style: textTheme.titleMedium?.copyWith(
            color: isPaused ? scheme.tertiary : scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        if (isIdle) ...[
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final minutes in controller.durationOptions)
                ChoiceChip(
                  label: Text('$minutes min'),
                  selected: controller.selectedMinutes.value == minutes,
                  onSelected: controller.canChangeDuration
                      ? (_) => controller.selectDuration(minutes)
                      : null,
                ),
            ],
          ),
          const SizedBox(height: 28),
        ],
        ProgressRing(
          progress: progress,
          size: dialSize,
          strokeWidth: 14,
          color: isPaused ? scheme.tertiary : scheme.primary,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: textTheme.displayMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                isIdle
                    ? '+${controller.pointsForSelected} points'
                    : 'remaining',
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (!isIdle && interruptions > 0) ...[
          const SizedBox(height: 12),
          Text(
            'Left the app $interruptions time${interruptions == 1 ? '' : 's'}',
            style: textTheme.bodySmall?.copyWith(color: scheme.tertiary),
          ),
        ],
        const SizedBox(height: 28),
        if (info != null && info.trim().isNotEmpty) ...[
          InlineMessage(message: info, isError: false),
          const SizedBox(height: 12),
        ],
        if (error != null && error.trim().isNotEmpty) ...[
          InlineMessage(message: error),
          const SizedBox(height: 12),
        ],
        if (isIdle)
          SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton.icon(
              onPressed: busy ? null : controller.start,
              icon: busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.play_arrow_rounded),
              label: const Text('Start focus'),
            ),
          )
        else
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: busy ? null : onGiveUp,
                  icon: const Icon(Icons.stop_rounded),
                  label: const Text('Give up'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 56,
                  child: isPaused
                      ? FilledButton.icon(
                          onPressed: busy ? null : controller.resume,
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text('Resume'),
                        )
                      : FilledButton.icon(
                          onPressed: busy ? null : () => controller.pause(),
                          icon: const Icon(Icons.pause_rounded),
                          label: const Text('Pause'),
                        ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _FinishingPanel extends StatelessWidget {
  const _FinishingPanel({required this.controller});

  final TimerViewModel controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final error = controller.error.value;
      if (error == null || controller.isBusy.value) {
        return const LoadingPanel(
          message: 'Session complete! Saving your points…',
        );
      }
      return ErrorPanel(
        title: "Couldn't save your session",
        message: error,
        icon: Icons.cloud_off_outlined,
        retryLabel: 'Try saving again',
        onRetry: controller.retryCompletion,
      );
    });
  }
}

class _OtherDevicePanel extends StatelessWidget {
  const _OtherDevicePanel({required this.controller});

  final TimerViewModel controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Obx(() {
      final busy = controller.isBusy.value;
      final info = controller.info.value;
      final error = controller.error.value;
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: scheme.tertiaryContainer,
            child: Icon(
              Icons.devices_other_rounded,
              size: 40,
              color: scheme.onTertiaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Session running on another device',
            textAlign: TextAlign.center,
            style: textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            info ??
                'You can only run one focus session at a time. End the other '
                    'one to start here.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          if (error != null) ...[
            const SizedBox(height: 12),
            InlineMessage(message: error),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: busy ? null : controller.endOtherDeviceSession,
              child: busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('End it and start here'),
            ),
          ),
        ],
      );
    });
  }
}

class _CompletedPanel extends StatelessWidget {
  const _CompletedPanel({required this.controller});

  final TimerViewModel controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Obx(() {
      final result = controller.lastResult.value;
      final minutes = controller.selectedMinutes.value;

      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 52,
            backgroundColor: Colors.amber.shade100,
            child: Icon(
              Icons.emoji_events_rounded,
              size: 56,
              color: Colors.amber.shade800,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Session complete!',
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You focused for ${UiFormat.minutes(minutes)}. '
            'Nice job beating the scroll.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          if (result != null) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(40),
              ),
              child: Text(
                '+${result.pointsEarned} points',
                style: textTheme.titleLarge?.copyWith(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Today: ${UiFormat.minutes(result.today.focusMinutes)} of '
              '${UiFormat.minutes(result.today.goalMinutes)} · '
              '${result.stats.currentStreakToday}-day streak',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium,
            ),
            if (result.newBadges.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('New badge unlocked!', style: textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final badge in result.newBadges)
                    Chip(
                      avatar: Icon(
                        Icons.military_tech_rounded,
                        color: Colors.amber.shade800,
                      ),
                      label: Text(badge.title),
                    ),
                ],
              ),
            ],
          ],
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              onPressed: controller.startNewSession,
              icon: const Icon(Icons.replay_rounded),
              label: const Text('Start another session'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Get.back<void>(),
              child: const Text('Back to home'),
            ),
          ),
        ],
      );
    });
  }
}
