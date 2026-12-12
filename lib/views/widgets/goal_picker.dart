import 'package:flutter/material.dart';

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
                for (final minutes in options)
                  ChoiceChip(
                    label: Text(UiFormat.minutes(minutes)),
                    selected: minutes == current,
                    onSelected: (_) => Navigator.of(sheetContext).pop(minutes),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
