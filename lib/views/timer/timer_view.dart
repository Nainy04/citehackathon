import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/timer_status.dart';
import '../../view_models/timer_view_model.dart';
import '../widgets/progress_ring.dart';
import '../widgets/state_panels.dart';
import '../widgets/ui_format.dart';

/// Focus timer: choose 25/45/60 min, start, pause, resume, complete.
class TimerView extends GetView<TimerViewModel> {
  const TimerView({super.key});

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('End this session?'),
        content: const Text(
          'The time you have focused so far will not be saved or earn points.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep going'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('End session'),
          ),
        ],
      ),
    );
    if (confirmed == true) controller.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final status = controller.status.value;
      final isActive =
          status == TimerStatus.running || status == TimerStatus.paused;

      return PopScope(
        canPop: !isActive,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text('End the session before leaving this screen.'),
              ),
            );
        },
        child: Scaffold(
          appBar: AppBar(title: const Text('Focus timer')),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final dialSize = math.min(
                  280.0,
                  math.min(constraints.maxWidth * 0.72, 320.0),
                );
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: math.max(0.0, constraints.maxHeight - 32),
                    ),
                    child: status == TimerStatus.completed
                        ? _CompletedPanel(controller: controller)
                        : _TimerPanel(
                            controller: controller,
                            status: status,
                            dialSize: dialSize,
                            onReset: () => _confirmReset(context),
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
}

class _TimerPanel extends StatelessWidget {
  const _TimerPanel({
    required this.controller,
    required this.status,
    required this.dialSize,
    required this.onReset,
  });

  final TimerViewModel controller;
  final TimerStatus status;
  final double dialSize;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) => Obx(() => _buildPanel(context));

  Widget _buildPanel(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final totalSeconds = controller.selectedMinutes.value * 60;
    final isIdle = status == TimerStatus.idle;
    final remaining = isIdle ? totalSeconds : controller.remainingSeconds.value;
    final elapsedFraction = isIdle
        ? 0.0
        : UiFormat.fraction(totalSeconds - remaining, totalSeconds);
    final error = controller.error.value;

    final String statusText = switch (status) {
      TimerStatus.idle => 'Choose how long you want to focus',
      TimerStatus.running => 'Stay focused — put the phone down 📵',
      TimerStatus.paused => 'Paused',
      TimerStatus.completed => 'Completed',
    };

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          statusText,
          textAlign: TextAlign.center,
          style: textTheme.titleMedium?.copyWith(
            color: status == TimerStatus.paused
                ? scheme.tertiary
                : scheme.onSurfaceVariant,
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
                  onSelected: (_) => controller.selectDuration(minutes),
                ),
            ],
          ),
          const SizedBox(height: 28),
        ],
        ProgressRing(
          progress: elapsedFraction,
          size: dialSize,
          strokeWidth: 14,
          color: status == TimerStatus.paused ? scheme.tertiary : scheme.primary,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                UiFormat.clock(remaining),
                style: textTheme.displayMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                isIdle
                    ? '${controller.selectedMinutes.value} minute session'
                    : 'remaining',
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        if (error != null) ...[
          InlineMessage(message: error),
          const SizedBox(height: 16),
        ],
        switch (status) {
          TimerStatus.idle => SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton.icon(
              onPressed: controller.start,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Start focus'),
            ),
          ),
          TimerStatus.running => Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onReset,
                  icon: const Icon(Icons.stop_rounded),
                  label: const Text('End'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 56,
                  child: FilledButton.icon(
                    onPressed: controller.pause,
                    icon: const Icon(Icons.pause_rounded),
                    label: const Text('Pause'),
                  ),
                ),
              ),
            ],
          ),
          TimerStatus.paused => Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onReset,
                  icon: const Icon(Icons.stop_rounded),
                  label: const Text('End'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 56,
                  child: FilledButton.icon(
                    onPressed: controller.resume,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Resume'),
                  ),
                ),
              ),
            ],
          ),
          TimerStatus.completed => const SizedBox.shrink(),
        },
      ],
    );
  }
}

class _CompletedPanel extends StatelessWidget {
  const _CompletedPanel({required this.controller});

  final TimerViewModel controller;

  @override
  Widget build(BuildContext context) => Obx(() => _buildPanel(context));

  Widget _buildPanel(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final points = controller.lastPointsEarned.value;
    final error = controller.error.value;
    final saving = controller.isSaving.value;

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
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          'You focused for ${UiFormat.minutes(controller.selectedMinutes.value)}. '
          'Nice job beating the scroll.',
          textAlign: TextAlign.center,
          style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        if (saving)
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 10),
              Text('Saving your session…'),
            ],
          )
        else if (error != null)
          InlineMessage(message: error)
        else if (points != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(40),
            ),
            child: Text(
              '+$points points',
              style: textTheme.titleLarge?.copyWith(
                color: scheme.onPrimaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton.icon(
            onPressed: saving ? null : controller.reset,
            icon: const Icon(Icons.replay_rounded),
            label: const Text('Start another session'),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: saving ? null : () => Get.back<void>(),
            child: const Text('Back to home'),
          ),
        ),
      ],
    );
  }
}
