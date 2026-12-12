import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/constants/app_constants.dart';
import '../../view_models/place_details_view_model.dart';
import '../widgets/icon_names.dart';
import '../widgets/place_card.dart';
import '../widgets/rating_stars.dart';
import '../widgets/snack_listener.dart';
import '../widgets/state_panels.dart';
import 'widgets/review_tile.dart';

/// Place details: distance, favourite toggle, ratings and student reviews.
class PlaceDetailsView extends GetView<PlaceDetailsViewModel> {
  const PlaceDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SnackListener(
      messages: [controller.message],
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Place details'),
          actions: [
            Obx(() {
              final favourite = controller.isFavourite.value;
              final busy = controller.isFavouriteBusy.value;
              final hasPlace = controller.place.value != null;
              return IconButton(
                tooltip: favourite
                    ? 'Remove from favourites'
                    : 'Save to favourites',
                onPressed: hasPlace && !busy
                    ? controller.toggleFavourite
                    : null,
                icon: Icon(
                  favourite ? Icons.favorite : Icons.favorite_border,
                  color: favourite ? Colors.redAccent : null,
                ),
              );
            }),
          ],
        ),
        body: Obx(() {
          final place = controller.place.value;
          if (place == null) {
            return ErrorPanel(
              icon: Icons.location_searching,
              title: 'Place not found',
              message:
                  controller.error.value ??
                  'This place could not be opened. Please go back.',
              retryLabel: 'Go back',
              onRetry: () => Get.back<void>(),
            );
          }

          final favourite = controller.isFavourite.value;
          final favouriteBusy = controller.isFavouriteBusy.value;
          final average = controller.averageRating;
          final reviews = controller.reviews.toList();
          final reviewsError = controller.reviewsError.value;
          final myReview = controller.myReview;
          final rating = controller.selectedRating.value;
          final submitting = controller.isSubmitting.value;
          final ratingError = controller.ratingError.value;
          final commentError = controller.commentError.value;
          final submitError = controller.submitError.value;
          final distance = place.distanceLabel;
          final hours = place.openingHours;
          final phone = place.phone;
          final website = place.website;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: scheme.primaryContainer,
                            child: Icon(
                              iconFromName(place.category.iconName),
                              size: 28,
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  place.name,
                                  style: textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  place.category.singularLabel,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _DetailRow(
                        icon: Icons.location_on_outlined,
                        text: place.address.trim().isEmpty
                            ? 'Address not available'
                            : place.address,
                      ),
                      if (hours != null && hours.trim().isNotEmpty)
                        _DetailRow(icon: Icons.schedule, text: hours),
                      if (phone != null && phone.trim().isNotEmpty)
                        _DetailRow(icon: Icons.call_outlined, text: phone),
                      if (website != null && website.trim().isNotEmpty)
                        _DetailRow(icon: Icons.language, text: website),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (distance != null)
                            InfoPill(
                              icon: Icons.near_me_outlined,
                              label: '$distance away',
                              emphasised: true,
                            ),
                          if (average != null)
                            InfoPill(
                              icon: Icons.star_rounded,
                              label:
                                  '${average.toStringAsFixed(1)} from students',
                              iconColor: Colors.amber.shade700,
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: favourite
                            ? OutlinedButton.icon(
                                onPressed: favouriteBusy
                                    ? null
                                    : controller.toggleFavourite,
                                icon: const Icon(
                                  Icons.favorite,
                                  color: Colors.redAccent,
                                ),
                                label: const Text('Saved — tap to remove'),
                              )
                            : FilledButton.tonalIcon(
                                onPressed: favouriteBusy
                                    ? null
                                    : controller.toggleFavourite,
                                icon: const Icon(Icons.favorite_border),
                                label: const Text('Save to favourites'),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Text(
                        average == null ? '–' : average.toStringAsFixed(1),
                        style: textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RatingStars(rating: average ?? 0.0, size: 22),
                            const SizedBox(height: 4),
                            Text(
                              controller.reviewCount == 0
                                  ? 'No student ratings yet'
                                  : 'From ${controller.reviewCount} student '
                                        'review'
                                        '${controller.reviewCount == 1 ? '' : 's'}',
                              style: textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        myReview == null
                            ? 'Rate this place'
                            : 'Update your review',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      StarRatingInput(
                        value: rating,
                        enabled: !submitting,
                        onChanged: controller.setRating,
                      ),
                      if (ratingError != null)
                        Padding(
                          padding: const EdgeInsets.only(left: 8, bottom: 4),
                          child: Text(
                            ratingError,
                            style: textTheme.bodySmall?.copyWith(
                              color: scheme.error,
                            ),
                          ),
                        ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: controller.commentController,
                        enabled: !submitting,
                        minLines: 3,
                        maxLines: 6,
                        maxLength: AppConstants.reviewMaxLength,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          labelText: 'Your review',
                          hintText:
                              'Is it quiet? Wi-Fi? Plugs? Good for groups?',
                          alignLabelWithHint: true,
                          errorText: commentError,
                        ),
                      ),
                      if (submitError != null) ...[
                        const SizedBox(height: 8),
                        InlineMessage(message: submitError),
                      ],
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: submitting ? null : controller.submitReview,
                          icon: submitting
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.send_rounded),
                          label: Text(
                            submitting
                                ? 'Saving…'
                                : myReview == null
                                ? 'Post review'
                                : 'Update review',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text('Student reviews', style: textTheme.titleMedium),
              const SizedBox(height: 8),
              if (controller.isReviewsLoading.value)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (reviewsError != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InlineMessage(message: reviewsError),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: controller.loadReviews,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try again'),
                    ),
                  ],
                )
              else if (reviews.isEmpty)
                const InlineMessage(
                  isError: false,
                  icon: Icons.rate_review_outlined,
                  message: 'No reviews yet. Be the first to review this place!',
                )
              else
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        for (var i = 0; i < reviews.length; i++) ...[
                          if (i > 0) const Divider(height: 1),
                          ReviewTile(
                            userName: reviews[i].userName,
                            rating: reviews[i].rating,
                            comment: reviews[i].comment,
                            createdAt: reviews[i].createdAt,
                            isMine: identical(reviews[i], myReview),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: scheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
