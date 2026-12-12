import 'package:flutter/material.dart';

import '../theme/app_visual_tokens.dart';

/// Read-only 0..5 star display with half stars.
class RatingStars extends StatelessWidget {
  const RatingStars({super.key, required this.rating, this.size = 18});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = AppSpatialTokens.of(context).gold;
    final value = rating.isNaN ? 0.0 : rating.clamp(0.0, 5.0);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final position = index + 1;
        final IconData icon;
        if (value >= position) {
          icon = Icons.star_rounded;
        } else if (value >= position - 0.5) {
          icon = Icons.star_half_rounded;
        } else {
          icon = Icons.star_outline_rounded;
        }
        return Icon(icon, size: size, color: color);
      }),
    );
  }
}

/// Tappable 1..5 star picker for the review form.
class StarRatingInput extends StatelessWidget {
  const StarRatingInput({
    super.key,
    required this.value,
    required this.onChanged,
    this.size = 36,
    this.enabled = true,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final double size;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSpatialTokens.of(context);
    return Wrap(
      children: List.generate(5, (index) {
        final star = index + 1;
        final selected = star <= value;
        return IconButton(
          tooltip: '$star star${star == 1 ? '' : 's'}',
          onPressed: enabled ? () => onChanged(star) : null,
          iconSize: size,
          visualDensity: VisualDensity.compact,
          icon: Icon(
            selected ? Icons.star_rounded : Icons.star_outline_rounded,
            color: selected ? tokens.gold : tokens.textMuted,
          ),
        );
      }),
    );
  }
}
