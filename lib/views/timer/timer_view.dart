import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/timer_status.dart';
import '../../view_models/timer_view_model.dart';
import '../theme/app_visual_tokens.dart';
import '../widgets/spatial_glass.dart';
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
          extendBodyBehindAppBar: true,
          appBar: AppBar(title: const Text('Focus timer')),
          body: SpatialBackground(
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final dialSize = math.min(292.0, constraints.maxWidth * 0.74);
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.page,
                      AppSpacing.sm,
                      AppSpacing.page,
                      AppSpacing.section,
                    ),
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
      return const LoadingPanel(message: 'Checking for an unfinished session…');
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
    final tokens = AppSpatialTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isIdle = status == TimerStatus.idle;
    final isPaused = status == TimerStatus.paused;
    final busy = controller.isBusy.value;
    final error = controller.error.value;
    final info = controller.info.value;
    final interruptions = controller.interruptions.value;
    final breakOffered = controller.breakOffered.value;
    final isOnBreak = controller.isOnBreak.value;
    final breakLabel = controller.breakRemainingLabel;
    // Read so Obx rebuilds every tick.
    final label = controller.remainingLabel;
    final progress = isIdle ? 0.0 : controller.progress;

    final String statusText = switch (status) {
      TimerStatus.idle => 'Choose how long you want to focus',
      TimerStatus.running => 'Stay focused — put the phone down',
      TimerStatus.paused => 'Session paused',
      TimerStatus.finishing => 'Saving your session…',
      TimerStatus.completed => 'Completed',
    };

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: (isPaused ? tokens.gold : tokens.surface).withValues(
              alpha: isPaused ? 0.14 : 0.75,
            ),
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(
              color: (isPaused ? tokens.gold : tokens.border).withValues(
                alpha: 0.65,
              ),
            ),
          ),
          child: Text(
            statusText,
            textAlign: TextAlign.center,
            style: textTheme.labelLarge?.copyWith(
              color: isPaused ? tokens.gold : tokens.textSecondary,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.page),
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
              ChoiceChip(
                label: Text(
                  controller.durationOptions.contains(
                        controller.selectedMinutes.value,
                      )
                      ? 'Custom'
                      : 'Custom (${UiFormat.minutes(controller.selectedMinutes.value)})',
                ),
                selected: !controller.durationOptions.contains(
                  controller.selectedMinutes.value,
                ),
                onSelected: controller.canChangeDuration
                    ? (_) => _showCustomDurationDialog(context, controller)
                    : null,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.section),
        ],
        FocusTimerOrb(
          progress: progress,
          timeLabel: label,
          subtitle: isIdle
              ? '+${controller.pointsForSelected} points'
              : (isPaused ? 'paused' : 'remaining'),
          size: dialSize,
          isPaused: isPaused,
          isIdle: isIdle,
        ),
        if (!isIdle && interruptions > 0) ...[
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: tokens.gold.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppRadii.pill),
              border: Border.all(color: tokens.gold.withValues(alpha: 0.35)),
            ),
            child: Text(
              'Left the app $interruptions time${interruptions == 1 ? '' : 's'}',
              style: textTheme.bodySmall?.copyWith(color: tokens.gold),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.section),
        if (breakOffered) ...[
          _PomodoroBreakPromptCard(
            breakMinutes: controller.breakMinutes,
            onStartBreak: controller.startBreak,
            onSkipBreak: controller.skipBreak,
          ),
          const SizedBox(height: AppSpacing.md),
        ] else if (isOnBreak) ...[
          _PomodoroBreakActiveCard(
            remainingLabel: breakLabel,
            onEndBreak: controller.endBreak,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (info != null && info.trim().isNotEmpty) ...[
          InlineMessage(message: info, isError: false),
          const SizedBox(height: AppSpacing.md),
        ],
        if (error != null && error.trim().isNotEmpty) ...[
          InlineMessage(message: error),
          const SizedBox(height: AppSpacing.md),
        ],
        GlassSurface(
          useBlur: true,
          borderRadius: AppRadii.glass,
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: isIdle
              ? NeonGradientButton(
                  onPressed: controller.start,
                  isLoading: busy,
                  height: 54,
                  borderRadius: AppRadii.lg,
                  icon: Icons.play_arrow_rounded,
                  label: 'Start focus',
                )
              : Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 54,
                        child: OutlinedButton.icon(
                          onPressed: busy ? null : onGiveUp,
                          icon: const Icon(Icons.stop_rounded),
                          label: const Text('Give up'),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      flex: 2,
                      child: isPaused
                          ? NeonGradientButton(
                              onPressed: busy ? null : controller.resume,
                              height: 54,
                              borderRadius: AppRadii.lg,
                              icon: Icons.play_arrow_rounded,
                              label: 'Resume',
                            )
                          : NeonGradientButton(
                              onPressed: busy ? null : () => controller.pause(),
                              height: 54,
                              borderRadius: AppRadii.lg,
                              icon: Icons.pause_rounded,
                              label: 'Pause',
                            ),
                    ),
                  ],
                ),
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
    final tokens = AppSpatialTokens.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Obx(() {
      final busy = controller.isBusy.value;
      final info = controller.info.value;
      final error = controller.error.value;

      return Center(
        child: GlassSurface(
          padding: const EdgeInsets.all(AppSpacing.section),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: tokens.lavender.withValues(alpha: 0.14),
                  border: Border.all(
                    color: tokens.lavender.withValues(alpha: 0.35),
                  ),
                ),
                child: Icon(
                  Icons.devices_other_rounded,
                  size: 38,
                  color: tokens.lavender,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Session running on another device',
                textAlign: TextAlign.center,
                style: textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                info ??
                    'You can only run one focus session at a time. End the '
                        'other one to start here.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: tokens.textSecondary,
                ),
              ),
              if (error != null) ...[
                const SizedBox(height: AppSpacing.md),
                InlineMessage(message: error),
              ],
              const SizedBox(height: AppSpacing.section),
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
          ),
        ),
      );
    });
  }
}

class _CompletedPanel extends StatelessWidget {
  const _CompletedPanel({required this.controller});

  final TimerViewModel controller;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSpatialTokens.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Obx(() {
      final result = controller.lastResult.value;
      final minutes = controller.selectedMinutes.value;
      final breakOffered = controller.breakOffered.value;
      final isOnBreak = controller.isOnBreak.value;
      final breakLabel = controller.breakRemainingLabel;
      final info = controller.info.value;

      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  tokens.gold.withValues(alpha: 0.28),
                  tokens.gold.withValues(alpha: 0.08),
                ],
              ),
              border: Border.all(color: tokens.gold.withValues(alpha: 0.45)),
              boxShadow: [
                BoxShadow(
                  color: tokens.gold.withValues(alpha: 0.22),
                  blurRadius: 24,
                ),
              ],
            ),
            child: Icon(
              Icons.emoji_events_rounded,
              size: 50,
              color: tokens.gold,
            ),
          ),
          const SizedBox(height: AppSpacing.page),
          Text(
            'Session complete!',
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'You focused for ${UiFormat.minutes(minutes)}. '
            'Nice job beating the scroll.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(color: tokens.textSecondary),
          ),
          if (result != null) ...[
            const SizedBox(height: AppSpacing.page),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
              decoration: BoxDecoration(
                color: tokens.lavender.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(AppRadii.pill),
                border: Border.all(
                  color: tokens.lavender.withValues(alpha: 0.40),
                ),
              ),
              child: Text(
                '+${result.pointsEarned} points',
                style: textTheme.titleLarge?.copyWith(
                  color: tokens.lavender,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Today: ${UiFormat.minutes(result.today.focusMinutes)} of '
              '${UiFormat.minutes(result.today.goalMinutes)} · '
              '${result.stats.currentStreakToday}-day streak',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: tokens.textSecondary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (result.newBadges.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              Text('New badge unlocked!', style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final badge in result.newBadges)
                    Chip(
                      avatar: Icon(
                        Icons.military_tech_rounded,
                        color: tokens.gold,
                      ),
                      label: Text(badge.title),
                    ),
                ],
              ),
            ],
          ],
          const SizedBox(height: AppSpacing.section),
          if (breakOffered) ...[
            _PomodoroBreakPromptCard(
              breakMinutes: controller.breakMinutes,
              onStartBreak: controller.startBreak,
              onSkipBreak: controller.skipBreak,
            ),
            const SizedBox(height: AppSpacing.page),
          ] else if (isOnBreak) ...[
            _PomodoroBreakActiveCard(
              remainingLabel: breakLabel,
              onEndBreak: controller.endBreak,
            ),
            const SizedBox(height: AppSpacing.page),
          ] else if (info != null && info.trim().isNotEmpty) ...[
            InlineMessage(message: info, isError: false),
            const SizedBox(height: AppSpacing.page),
          ],
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              onPressed: controller.startNewSession,
              icon: const Icon(Icons.replay_rounded),
              label: const Text('Start another session'),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                controller.endBreak();
                Get.back<void>();
              },
              child: const Text('Back to home'),
            ),
          ),
        ],
      );
    });
  }
}

Future<void> _showCustomDurationDialog(
  BuildContext context,
  TimerViewModel controller,
) async {
  final chosenMinutes = await showDialog<int>(
    context: context,
    builder: (dialogContext) => _CustomDurationDialog(
      initialMinutes: controller.selectedMinutes.value,
      validator: controller.validateCustomMinutes,
    ),
  );

  if (chosenMinutes != null) {
    controller.selectCustomDuration(chosenMinutes);
  }
}

class _CustomDurationDialog extends StatefulWidget {
  const _CustomDurationDialog({
    required this.initialMinutes,
    required this.validator,
  });

  final int initialMinutes;
  final String? Function(String?) validator;

  @override
  State<_CustomDurationDialog> createState() => _CustomDurationDialogState();
}

class _CustomDurationDialogState extends State<_CustomDurationDialog> {
  late final TextEditingController _hoursController = TextEditingController(
    text: '${widget.initialMinutes ~/ 60}',
  );
  late final TextEditingController _minutesController = TextEditingController(
    text: '${widget.initialMinutes % 60}',
  );

  @override
  void dispose() {
    _hoursController.dispose();
    _minutesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hours = int.tryParse(_hoursController.text.trim()) ?? 0;
    final mins = int.tryParse(_minutesController.text.trim()) ?? 0;
    final totalMinutes = hours * 60 + mins;
    final errorText = widget.validator('$totalMinutes');
    final tokens = AppSpatialTokens.of(context);
    final textTheme = Theme.of(context).textTheme;

    final bonus = AppConstants.bonusPointsFor(totalMinutes);
    final totalPoints = AppConstants.pointsFor(totalMinutes);

    return AlertDialog(
      title: const Text('Custom focus duration'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _hoursController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Hours',
                    hintText: '0',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: TextField(
                  controller: _minutesController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Minutes',
                    hintText: '25',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            errorText ??
                'Total: ${UiFormat.minutes(totalMinutes)} '
                    '(+$totalPoints points'
                    '${bonus > 0 ? ' · incl. +$bonus bonus' : ''})',
            style: textTheme.bodySmall?.copyWith(
              color: errorText != null ? tokens.error : tokens.textSecondary,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: errorText == null
              ? () => Navigator.of(context).pop(totalMinutes)
              : null,
          child: const Text('Set'),
        ),
      ],
    );
  }
}

class _PomodoroBreakPromptCard extends StatelessWidget {
  const _PomodoroBreakPromptCard({
    required this.breakMinutes,
    required this.onStartBreak,
    required this.onSkipBreak,
  });

  final int breakMinutes;
  final VoidCallback onStartBreak;
  final VoidCallback onSkipBreak;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSpatialTokens.of(context);
    final textTheme = Theme.of(context).textTheme;

    return GlassSurface(
      useBlur: true,
      borderRadius: AppRadii.lg,
      borderColor: tokens.cyan.withValues(alpha: 0.35),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.coffee_rounded, color: tokens.cyan),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Take a $breakMinutes-minute break?',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Pomodoro tip: step away, stretch, or grab water before your '
            'next session.',
            style: textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onSkipBreak,
                  child: const Text('Skip break'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onStartBreak,
                  icon: const Icon(Icons.coffee_outlined),
                  label: Text('${breakMinutes}m break'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PomodoroBreakActiveCard extends StatelessWidget {
  const _PomodoroBreakActiveCard({
    required this.remainingLabel,
    required this.onEndBreak,
  });

  final String remainingLabel;
  final VoidCallback onEndBreak;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSpatialTokens.of(context);
    final textTheme = Theme.of(context).textTheme;

    return GlassSurface(
      useBlur: true,
      borderRadius: AppRadii.lg,
      borderColor: tokens.cyan.withValues(alpha: 0.40),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          Icon(Icons.coffee_rounded, color: tokens.cyan, size: 28),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Break time',
                  style: textTheme.labelLarge?.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
                Text(
                  remainingLabel,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton(onPressed: onEndBreak, child: const Text('End break')),
        ],
      ),
    );
  }
}
