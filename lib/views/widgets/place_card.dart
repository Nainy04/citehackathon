import 'package:flutter/material.dart';

import '../theme/app_visual_tokens.dart';
import 'spatial_glass.dart';

/// One study place in a list (Nearby places and My favourites).
class PlaceCard extends StatelessWidget {
  const PlaceCard({
    super.key,
    required this.name,
    required this.address,
    required this.categoryLabel,
    required this.categoryIcon,
    required this.distanceText,
    this.rating,
    this.isOpenNow,
    this.onTap,
    this.onOpenMaps,
    this.trailing,
  });

  final String name;
  final String address;
  final String categoryLabel;
  final IconData categoryIcon;
  final String distanceText;
  final double? rating;
  final bool? isOpenNow;
  final VoidCallback? onTap;
  final VoidCallback? onOpenMaps;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSpatialTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final placeRating = rating;
    final open = isOpenNow;
    final openMaps = onOpenMaps;
    final action = trailing;

    return SpatialCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      borderRadius: AppRadii.lg,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  tokens.cyan.withValues(alpha: 0.22),
                  tokens.mint.withValues(alpha: 0.12),
                ],
              ),
              borderRadius: BorderRadius.circular(AppRadii.md),
              border: Border.all(
                color: tokens.cyan.withValues(alpha: 0.35),
                width: 0.9,
              ),
            ),
            child: Icon(categoryIcon, color: tokens.cyan, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.trim().isEmpty ? 'Unnamed place' : name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: tokens.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  address.trim().isEmpty ? 'Address not available' : address,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    InfoPill(
                      icon: Icons.near_me_outlined,
                      label: distanceText,
                      emphasised: true,
                    ),
                    InfoPill(icon: categoryIcon, label: categoryLabel),
                    if (placeRating != null)
                      InfoPill(
                        icon: Icons.star_rounded,
                        label: placeRating.toStringAsFixed(1),
                        iconColor: tokens.gold,
                      ),
                    if (open != null)
                      InfoPill(
                        icon: open
                            ? Icons.schedule
                            : Icons.do_not_disturb_on_outlined,
                        label: open ? 'Open now' : 'Closed',
                        iconColor: open ? tokens.success : tokens.error,
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (openMaps != null) ...[
            const SizedBox(width: 4),
            IconButton(
              tooltip: 'Open in Maps',
              onPressed: openMaps,
              icon: Icon(Icons.directions_outlined, color: tokens.cyan),
            ),
          ],
          if (action != null) ...[const SizedBox(width: 4), action],
        ],
      ),
    );
  }
}

/// Small icon + text chip used for distance, category, rating and opening.
class InfoPill extends StatelessWidget {
  const InfoPill({
    super.key,
    required this.icon,
    required this.label,
    this.iconColor,
    this.emphasised = false,
  });

  final IconData icon;
  final String label;
  final Color? iconColor;
  final bool emphasised;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSpatialTokens.of(context);
    final background = emphasised
        ? tokens.cyan.withValues(alpha: 0.14)
        : tokens.elevatedSurface.withValues(alpha: 0.85);
    final foreground = emphasised ? tokens.cyan : tokens.textSecondary;
    final border = emphasised
        ? tokens.cyan.withValues(alpha: 0.35)
        : tokens.border.withValues(alpha: 0.55);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        border: Border.all(color: border, width: 0.75),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: iconColor ?? foreground),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: foreground,
                fontWeight: emphasised ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
