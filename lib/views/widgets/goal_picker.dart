import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_visual_tokens.dart';
import 'ui_format.dart';

/// Bottom sheet to choose the daily study goal. Returns the picked minutes,
/// or null when dismissed.
Future<int?> showGoalPicker(
  BuildContext context, {
  required List<int> options,
  required int current,
}) {
  return showModalBottomSheet<int>(
    context: context,
    backgroundColor: Colors.transparent,
    showDragHandle: false,
    builder: (sheetContext) {
      final tokens = AppSpatialTokens.of(sheetContext);
      final textTheme = Theme.of(sheetContext).textTheme;

      return ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadii.glass),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            decoration: BoxDecoration(
              color: tokens.glassSurface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadii.glass),
              ),
              border: Border(
                top: BorderSide(color: tokens.glassBorder, width: 1),
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.md,
                  AppSpacing.page,
                  AppSpacing.section,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 38,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: tokens.textMuted.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                      ),
                    ),
                    Text('Daily study goal', style: textTheme.titleLarge),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      'How much focused study do you want each day?',
                      style: textTheme.bodyMedium?.copyWith(
                        color: tokens.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final minutes in options)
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
          ),
        ),
      );
    },
  );
}
