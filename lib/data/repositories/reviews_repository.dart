import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exception.dart';
import '../models/place_review.dart';
import '../models/study_place.dart';
import 'auth_repository.dart';
import 'firestore_errors.dart';

/// Reviews at `places/{placeId}/reviews/{userId}`: readable by every signed-in
/// student, one review per student per place (submitting again updates it).
class ReviewsRepository {
  ReviewsRepository(this._authRepository, {FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final AuthRepository _authRepository;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _reviews(String placeId) =>
      _firestore.collection('places').doc(placeId).collection('reviews');

  /// Null when valid, otherwise a message for the rating field.
  static String? validateRating(int rating) {
    if (rating < 1 || rating > 5) return 'Please choose a rating from 1 to 5 stars.';
    return null;
  }

  /// Null when valid, otherwise a message for the comment field.
  static String? validateComment(String? comment) {
    final text = comment?.trim() ?? '';
    if (text.isEmpty) return 'Please write a short review.';
    if (text.length < AppConstants.reviewMinLength) {
      return 'Review must be at least ${AppConstants.reviewMinLength} characters.';
    }
    if (text.length > AppConstants.reviewMaxLength) {
      return 'Review must be at most ${AppConstants.reviewMaxLength} characters.';
    }
    return null;
  }

  Future<List<PlaceReview>> fetchReviews(String placeId) async {
    try {
      final query = await _reviews(placeId)
          .orderBy('createdAt', descending: true)
          .limit(50)
          .get()
          .timeout(AppConstants.networkTimeout);
      return query.docs.map((doc) => PlaceReview.fromMap(doc.data())).toList();
    } catch (e) {
      throw toAppException(e);
    }
  }

  Future<PlaceReview> submitReview({
    required StudyPlace place,
    required int rating,
    required String comment,
  }) async {
    final ratingError = validateRating(rating);
    final commentError = validateComment(comment);
    if (ratingError != null || commentError != null) {
      throw AppException(
        AppErrorType.invalidInput,
        ratingError ?? commentError!,
      );
    }

    try {
      final user = _authRepository.currentUser;
      final uid = _authRepository.requireUid;
      final userName = (user == null || user.firstName.isEmpty)
          ? 'Student'
          : user.firstName;
      final text = comment.trim();
      await _reviews(place.id)
          .doc(uid)
          .set(<String, dynamic>{
            'placeId': place.id,
            'placeName': place.name,
            'userId': uid,
            'userName': userName,
            'rating': rating,
            'comment': text,
            'createdAt': FieldValue.serverTimestamp(),
          })
          .timeout(AppConstants.networkTimeout);
      return PlaceReview(
        placeId: place.id,
        userId: uid,
        userName: userName,
        rating: rating,
        comment: text,
        createdAt: DateTime.now(),
      );
    } catch (e) {
      throw toAppException(e);
    }
  }
}
