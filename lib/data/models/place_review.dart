import 'model_utils.dart';

/// A rating and review, stored at `places/{placeId}/reviews/{userId}`
/// (one review per user per place; submitting again updates it).
class PlaceReview {
  const PlaceReview({
    required this.placeId,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    this.createdAt,
  });

  final String placeId;
  final String userId;
  final String userName;

  /// 1 to 5 stars.
  final int rating;
  final String comment;
  final DateTime? createdAt;

  factory PlaceReview.fromMap(Map<String, dynamic> map) => PlaceReview(
    placeId: map['placeId'] as String? ?? '',
    userId: map['userId'] as String? ?? '',
    userName: map['userName'] as String? ?? 'Student',
    rating: parseInt(map['rating']),
    comment: map['comment'] as String? ?? '',
    createdAt: parseDate(map['createdAt']),
  );

  /// Average of [reviews] ratings, or null when there are none.
  static double? averageRating(List<PlaceReview> reviews) {
    if (reviews.isEmpty) return null;
    final total = reviews.fold<int>(0, (sum, r) => sum + r.rating);
    return total / reviews.length;
  }

  static List<PlaceReview> fakeList() {
    final now = DateTime.now();
    return <PlaceReview>[
      PlaceReview(
        placeId: 'fake-library-1',
        userId: 'u1',
        userName: 'Hamza',
        rating: 5,
        comment: 'Very quiet, good Wi-Fi and plenty of desks.',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      PlaceReview(
        placeId: 'fake-library-1',
        userId: 'u2',
        userName: 'Sana',
        rating: 4,
        comment: 'Great for exam prep, but it closes early.',
        createdAt: now.subtract(const Duration(days: 4)),
      ),
    ];
  }
}
