import 'package:flutter/material.dart';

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
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final trimmed = userName.trim();
    final name = trimmed.isEmpty ? 'Student' : trimmed;
    final date = createdAt;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: scheme.tertiaryContainer,
            child: Text(
              name.characters.first.toUpperCase(),
              style: TextStyle(color: scheme.onTertiaryContainer),
            ),
          ),
          const SizedBox(width: 12),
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
                        style: textTheme.titleSmall,
                      ),
                    ),
                    if (date != null)
                      Text(
                        UiFormat.dateTime(date),
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                RatingStars(rating: rating.toDouble(), size: 16),
                const SizedBox(height: 6),
                Text(comment, style: textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
