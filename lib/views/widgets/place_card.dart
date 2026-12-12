import 'package:flutter/material.dart';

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
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final placeRating = rating;
    final open = isOpenNow;
    final action = trailing;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: scheme.primaryContainer,
                child: Icon(categoryIcon, color: scheme.onPrimaryContainer),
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
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      address.trim().isEmpty ? 'Address not available' : address,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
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
                            iconColor: Colors.amber.shade700,
                          ),
                        if (open != null)
                          InfoPill(
                            icon: open
                                ? Icons.schedule
                                : Icons.do_not_disturb_on_outlined,
                            label: open ? 'Open now' : 'Closed',
                            iconColor: open ? Colors.green.shade700 : scheme.error,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              if (action != null) ...[const SizedBox(width: 4), action],
            ],
          ),
        ),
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
    final scheme = Theme.of(context).colorScheme;
    final background = emphasised
        ? scheme.primaryContainer
        : scheme.surfaceContainerHighest;
    final foreground = emphasised
        ? scheme.onPrimaryContainer
        : scheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor ?? foreground),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}
