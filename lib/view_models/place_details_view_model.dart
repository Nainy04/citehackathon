import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../core/constants/ai_constants.dart';
import '../core/errors/app_exception.dart';
import '../data/models/place_review.dart';
import '../data/models/study_place.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/favourites_repository.dart';
import '../data/repositories/reviews_repository.dart';
import 'fake_mode.dart';

/// Place details: distance, favourite toggle, ratings and reviews.
/// Open with `Get.toNamed(AppRoutes.placeDetails, arguments: place)`.
class PlaceDetailsViewModel extends GetxController {
  PlaceDetailsViewModel(
    this._favouritesRepository,
    this._reviewsRepository,
    this._authRepository,
  );

  final FavouritesRepository _favouritesRepository;
  final ReviewsRepository _reviewsRepository;
  final AuthRepository _authRepository;

  final place = Rxn<StudyPlace>();

  /// Set if the screen was opened without a place.
  final error = RxnString();

  final isFavourite = false.obs;
  final isFavouriteBusy = false.obs;

  final reviews = <PlaceReview>[].obs;
  final isReviewsLoading = false.obs;
  final reviewsError = RxnString();

  // Review form
  final selectedRating = 0.obs;
  final commentController = TextEditingController();
  final isSubmitting = false.obs;
  final ratingError = RxnString();
  final commentError = RxnString();
  final submitError = RxnString();

  /// One-off feedback for a SnackBar, e.g. "Added to favourites".
  final message = RxnString();

  double? get averageRating => PlaceReview.averageRating(reviews);
  int get reviewCount => reviews.length;

  String get _currentUserId => AiConstants.useFakeData
      ? 'fake-user'
      : (_authRepository.currentUser?.uid ?? '');

  /// The signed-in user's own review of this place, if any.
  PlaceReview? get myReview {
    for (final review in reviews) {
      if (review.userId == _currentUserId) return review;
    }
    return null;
  }

  @override
  void onInit() {
    super.onInit();
    final argument = Get.arguments;
    if (argument is StudyPlace) {
      place.value = argument;
      unawaited(_loadFavourite());
      unawaited(loadReviews());
    } else {
      error.value = 'No place was selected. Go back and pick a place.';
    }
  }

  Future<void> toggleFavourite() async {
    final current = place.value;
    if (current == null || isFavouriteBusy.value) return;
    isFavouriteBusy.value = true;
    final wasFavourite = isFavourite.value;
    isFavourite.value = !wasFavourite;
    try {
      if (AiConstants.useFakeData) {
        await fakeResult(() => null);
      } else if (wasFavourite) {
        await _favouritesRepository.removeFavourite(current.id);
      } else {
        await _favouritesRepository.addFavourite(current);
      }
      message.value = wasFavourite
          ? 'Removed from favourites'
          : 'Added to favourites';
    } catch (e) {
      isFavourite.value = wasFavourite;
      message.value = describeError(e);
    } finally {
      isFavouriteBusy.value = false;
    }
  }

  Future<void> loadReviews() async {
    final current = place.value;
    if (current == null) return;
    isReviewsLoading.value = true;
    reviewsError.value = null;
    try {
      final loaded = AiConstants.useFakeData
          ? await fakeResult(PlaceReview.fakeList)
          : await _reviewsRepository.fetchReviews(current.id);
      reviews.assignAll(loaded);
      final mine = myReview;
      if (mine != null &&
          selectedRating.value == 0 &&
          commentController.text.isEmpty) {
        selectedRating.value = mine.rating;
        commentController.text = mine.comment;
      }
    } catch (e) {
      reviewsError.value = describeError(e);
    } finally {
      isReviewsLoading.value = false;
    }
  }

  void setRating(int rating) {
    selectedRating.value = rating;
    ratingError.value = null;
  }

  /// For TextFormField(validator: ...) on the comment field.
  String? validateComment(String? value) =>
      ReviewsRepository.validateComment(value);

  /// Validates rating + comment; shows field errors, or saves the review.
  Future<void> submitReview() async {
    final current = place.value;
    if (current == null || isSubmitting.value) return;
    ratingError.value = ReviewsRepository.validateRating(selectedRating.value);
    commentError.value = ReviewsRepository.validateComment(
      commentController.text,
    );
    submitError.value = null;
    if (ratingError.value != null || commentError.value != null) return;

    isSubmitting.value = true;
    try {
      final saved = AiConstants.useFakeData
          ? await fakeResult(
              () => PlaceReview(
                placeId: current.id,
                userId: 'fake-user',
                userName: 'Ayesha',
                rating: selectedRating.value,
                comment: commentController.text.trim(),
                createdAt: DateTime.now(),
              ),
            )
          : await _reviewsRepository.submitReview(
              place: current,
              rating: selectedRating.value,
              comment: commentController.text,
            );
      reviews
        ..removeWhere((r) => r.userId == saved.userId)
        ..insert(0, saved);
      message.value = 'Thanks! Your review was saved.';
    } catch (e) {
      submitError.value = describeError(e);
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> _loadFavourite() async {
    final current = place.value;
    if (current == null) return;
    try {
      isFavourite.value = AiConstants.useFakeData
          ? await fakeResult(() => false)
          : await _favouritesRepository.isFavourite(current.id);
    } catch (_) {
      // The heart stays empty; toggling still works and reports errors.
    }
  }

  @override
  void onClose() {
    commentController.dispose();
    super.onClose();
  }
}
