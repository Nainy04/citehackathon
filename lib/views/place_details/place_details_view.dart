import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/constants/app_constants.dart';
import '../../data/services/map_launcher.dart';
import '../../view_models/place_details_view_model.dart';
import '../theme/app_visual_tokens.dart';
import '../widgets/icon_names.dart';
import '../widgets/place_card.dart';
import '../widgets/rating_stars.dart';
import '../widgets/snack_listener.dart';
import '../widgets/spatial_glass.dart';
import '../widgets/state_panels.dart';
import 'widgets/review_tile.dart';

/// Place details: distance, favourite toggle, ratings and student reviews.
class PlaceDetailsView extends GetView<PlaceDetailsViewModel> {
  const PlaceDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = AppSpatialTokens.of(context);
    final textTheme = Theme.of(context).textTheme;

    return SnackListener(
      messages: [controller.message],
      child: Scaffold(
        extendBodyBehindAppBar: true,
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
                  color: favourite ? tokens.error : null,
                ),
              );
            }),
          ],
        ),
        body: SpatialBackground(
          child: SafeArea(
            child: Obx(() {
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
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.sm,
                  AppSpacing.page,
                  AppSpacing.xl,
                ),
                children: [
                  SpatialCard(
                    padding: const EdgeInsets.all(AppSpacing.page),
                    borderColor: tokens.cyan.withValues(alpha: 0.25),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    tokens.cyan.withValues(alpha: 0.22),
                                    tokens.mint.withValues(alpha: 0.10),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppRadii.md,
                                ),
                                border: Border.all(
                                  color: tokens.cyan.withValues(alpha: 0.38),
                                ),
                              ),
                              child: Icon(
                                iconFromName(place.category.iconName),
                                size: 28,
                                color: tokens.cyan,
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
                                      color: tokens.cyan,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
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
                        const SizedBox(height: AppSpacing.md),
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
                                iconColor: tokens.gold,
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final opened = await MapLauncher.openInMaps(
                                latitude: place.latitude,
                                longitude: place.longitude,
                                label: place.name,
                              );
                              if (!opened && context.mounted) {
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Could not open Maps on this device.',
                                      ),
                                    ),
                                  );
                              }
                            },
                            icon: Icon(
                              Icons.directions_outlined,
                              color: tokens.cyan,
                            ),
                            label: const Text('Open in Maps'),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        SizedBox(
                          width: double.infinity,
                          child: favourite
                              ? OutlinedButton.icon(
                                  onPressed: favouriteBusy
                                      ? null
                                      : controller.toggleFavourite,
                                  icon: Icon(
                                    Icons.favorite,
                                    color: tokens.error,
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
                  const SizedBox(height: AppSpacing.lg),
                  SpatialCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Row(
                      children: [
                        Text(
                          average == null ? '–' : average.toStringAsFixed(1),
                          style: textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: tokens.gold,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              RatingStars(rating: average ?? 0.0, size: 22),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                controller.reviewCount == 0
                                    ? 'No student ratings yet'
                                    : 'From ${controller.reviewCount} student '
                                          'review'
                                          '${controller.reviewCount == 1 ? '' : 's'}',
                                style: textTheme.bodySmall?.copyWith(
                                  color: tokens.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SpatialCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          myReview == null
                              ? 'Rate this place'
                              : 'Update your review',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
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
                                color: tokens.error,
                              ),
                            ),
                          ),
                        const SizedBox(height: AppSpacing.sm),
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
                          const SizedBox(height: AppSpacing.sm),
                          InlineMessage(message: submitError),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: submitting
                                ? null
                                : controller.submitReview,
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
                  const SizedBox(height: AppSpacing.section),
                  Text('Student reviews', style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.md),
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
                        const SizedBox(height: AppSpacing.sm),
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
                      message:
                          'No reviews yet. Be the first to review this place!',
                    )
                  else
                    SpatialCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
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
                ],
              );
            }),
          ),
        ),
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
    final tokens = AppSpatialTokens.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: tokens.textSecondary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: tokens.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
