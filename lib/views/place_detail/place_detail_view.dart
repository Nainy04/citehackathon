import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../view_models/place_detail_view_model.dart';
import '../widgets/place_card.dart';
import '../widgets/place_category_icon.dart';
import '../widgets/rating_stars.dart';
import '../widgets/state_panels.dart';
import '../widgets/ui_format.dart';
import 'widgets/review_form.dart';
import 'widgets/review_tile.dart';

/// Place details: distance, favourite toggle, student ratings and reviews.
class PlaceDetailView extends GetView<PlaceDetailViewModel> {
  const PlaceDetailView({super.key});

  Future<void> _toggleFavourite(BuildContext context) async {
    final wasFavourite = controller.isFavourite.value;
    await controller.toggleFavourite();
    if (!context.mounted) return;
    final nowFavourite = controller.isFavourite.value;
    if (nowFavourite == wasFavourite) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            nowFavourite ? 'Saved to favourites' : 'Removed from favourites',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Place details'),
        actions: [
          Obx(() {
            final favourite = controller.isFavourite.value;
            final hasPlace = controller.place.value != null;
            return IconButton(
              tooltip: favourite ? 'Remove from favourites' : 'Save to favourites',
              onPressed: hasPlace ? () => _toggleFavourite(context) : null,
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
            message: 'This place could not be opened. Please go back and try '
                'another one.',
            retryLabel: 'Go back',
            onRetry: () => Get.back<void>(),
          );
        }

        final favourite = controller.isFavourite.value;
        final average = controller.averageRating.value;
        final reviews = controller.reviews.toList();
        final reviewsError = controller.reviewsError.value;
        final rating = place.rating;
        final open = place.isOpenNow;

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
                            placeCategoryIcon(place.category),
                            size: 28,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            place.name.trim().isEmpty
                                ? 'Unnamed place'
                                : place.name,
                            style: textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 20,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            place.address.trim().isEmpty
                                ? 'Address not available'
                                : place.address,
                            style: textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        InfoPill(
                          icon: Icons.near_me_outlined,
                          label: '${UiFormat.distance(place.distanceKm)} away',
                          emphasised: true,
                        ),
                        InfoPill(
                          icon: placeCategoryIcon(place.category),
                          label: placeCategoryLabel(place.category),
                        ),
                        if (rating != null)
                          InfoPill(
                            icon: Icons.star_rounded,
                            label: '${rating.toStringAsFixed(1)} on Maps',
                            iconColor: Colors.amber.shade700,
                          ),
                        if (open != null)
                          InfoPill(
                            icon: open
                                ? Icons.schedule
                                : Icons.do_not_disturb_on_outlined,
                            label: open ? 'Open now' : 'Closed now',
                            iconColor: open ? Colors.green.shade700 : scheme.error,
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: favourite
                          ? OutlinedButton.icon(
                              onPressed: () => _toggleFavourite(context),
                              icon: const Icon(
                                Icons.favorite,
                                color: Colors.redAccent,
                              ),
                              label: const Text('Saved — tap to remove'),
                            )
                          : FilledButton.tonalIcon(
                              onPressed: () => _toggleFavourite(context),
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
                            reviews.isEmpty
                                ? 'No student ratings yet'
                                : 'From ${reviews.length} student review'
                                      '${reviews.length == 1 ? '' : 's'}',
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
            ReviewForm(
              isSubmitting: controller.isSubmitting.value,
              submitError: controller.submitError.value,
              onSubmit: (rating, comment) =>
                  controller.submitReview(rating: rating, comment: comment),
            ),
            const SizedBox(height: 24),
            Text('Student reviews', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            if (controller.isLoadingReviews.value)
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
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }
}
