import 'package:flutter/material.dart';

import '../../theme/app_visual_tokens.dart';
import '../../widgets/spatial_glass.dart';

/// One badge: metallic champagne-gold medallion when unlocked, muted when locked.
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
    final tokens = AppSpatialTokens.of(context);
    final textTheme = Theme.of(context).textTheme;

    return SpatialCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      color: unlocked ? tokens.surface : tokens.surface.withValues(alpha: 0.55),
      borderColor: unlocked
          ? tokens.gold.withValues(alpha: 0.35)
          : tokens.border.withValues(alpha: 0.45),
      child: Tooltip(
        message: description,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: unlocked
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          tokens.gold.withValues(alpha: 0.30),
                          tokens.lavender.withValues(alpha: 0.14),
                        ],
                      )
                    : null,
                color: unlocked ? null : tokens.elevatedSurface,
                border: Border.all(
                  color: unlocked
                      ? tokens.gold.withValues(alpha: 0.55)
                      : tokens.border.withValues(alpha: 0.5),
                ),
              ),
              child: Icon(
                unlocked ? icon : Icons.lock_outline,
                color: unlocked ? tokens.gold : tokens.textMuted,
                size: 24,
              ),
            ),
            const SizedBox(height: AppSpacing.sm + 2),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: textTheme.labelLarge?.copyWith(
                color: unlocked ? tokens.textPrimary : tokens.textMuted,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                color: unlocked ? tokens.textSecondary : tokens.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
