import 'package:flutter/material.dart';

import '../../theme/app_visual_tokens.dart';
import '../../widgets/rating_stars.dart';
import '../../widgets/ui_format.dart';

/// One student review.
class ReviewTile extends StatelessWidget {
  const ReviewTile({
    super.key,
    required this.userName,
    required this.rating,
    required this.comment,
    this.createdAt,
    this.isMine = false,
  });

  final String userName;
  final int rating;
  final String comment;
  final DateTime? createdAt;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSpatialTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final trimmed = userName.trim();
    final name = trimmed.isEmpty ? 'Student' : trimmed;
    final date = createdAt;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tokens.lavender.withValues(alpha: 0.16),
              border: Border.all(
                color: tokens.lavender.withValues(alpha: 0.35),
              ),
            ),
            child: Text(
              name.characters.first.toUpperCase(),
              style: textTheme.labelLarge?.copyWith(color: tokens.lavender),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        isMine ? '$name (you)' : name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          color: tokens.textPrimary,
                        ),
                      ),
                    ),
                    if (date != null)
                      Text(
                        UiFormat.dateTime(date),
                        style: textTheme.bodySmall?.copyWith(
                          color: tokens.textMuted,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxs),
                RatingStars(rating: rating.toDouble(), size: 16),
                const SizedBox(height: 6),
                Text(
                  comment,
                  style: textTheme.bodyMedium?.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
