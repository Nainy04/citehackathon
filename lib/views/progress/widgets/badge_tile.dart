import 'package:flutter/material.dart';

/// One badge: coloured when unlocked, greyed out with a lock when not.
class BadgeTile extends StatelessWidget {
  const BadgeTile({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.unlocked,
  });

  final String title;
  final String description;
  final IconData icon;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final iconBackground = unlocked
        ? Colors.amber.shade100
        : scheme.surfaceContainerHighest;
    final iconColor = unlocked ? Colors.amber.shade800 : scheme.outline;

    return Card(
      color: unlocked ? null : scheme.surfaceContainerLowest,
      child: Tooltip(
        message: description,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: iconBackground,
                child: Icon(
                  unlocked ? icon : Icons.lock_outline,
                  color: iconColor,
                  size: 26,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: textTheme.labelLarge?.copyWith(
                  color: unlocked ? null : scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
