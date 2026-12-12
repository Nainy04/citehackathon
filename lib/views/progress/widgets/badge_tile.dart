import 'package:flutter/material.dart';

/// One badge: coloured when earned, greyed out with a lock when not.
class BadgeTile extends StatelessWidget {
  const BadgeTile({
    super.key,
    required this.title,
    required this.description,
    required this.earned,
  });

  final String title;
  final String description;
  final bool earned;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final iconBackground = earned
        ? Colors.amber.shade100
        : scheme.surfaceContainerHighest;
    final iconColor = earned ? Colors.amber.shade800 : scheme.outline;

    return Card(
      color: earned ? null : scheme.surfaceContainerLowest,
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
                  earned ? Icons.military_tech_rounded : Icons.lock_outline,
                  color: iconColor,
                  size: 28,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: textTheme.labelLarge?.copyWith(
                  color: earned ? null : scheme.onSurfaceVariant,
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
