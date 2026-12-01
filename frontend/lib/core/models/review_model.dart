/// Full database-ready model for user reviews (Driver <-> Passenger).
/// Note: In the test build there is no UI to submit reviews yet, so users with
/// `reviewsCount == 0` display "5,0 • нет отзывов" (5 stars, no reviews).
class UserReview {
  final String id;
  final String tripId;
  final String authorId;
  final String targetUserId;
  final int rating; // 1..5
  final String? comment;
  final DateTime createdAt;

  const UserReview({
    required this.id,
    required this.tripId,
    required this.authorId,
    required this.targetUserId,
    required this.rating,
    this.comment,
    required this.createdAt,
  }) : assert(rating >= 1 && rating <= 5);

  factory UserReview.fromJson(Map<String, dynamic> json) {
    return UserReview(
      id: json['id'] as String,
      tripId: json['trip_id'] as String,
      authorId: json['author_id'] as String,
      targetUserId: json['target_user_id'] as String,
      rating: (json['rating'] as num).toInt().clamp(1, 5),
      comment: json['comment'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'trip_id': tripId,
        'author_id': authorId,
        'target_user_id': targetUserId,
        'rating': rating,
        'comment': comment,
        'created_at': createdAt.toIso8601String(),
      };
}

/// Aggregated rating summary for a user profile.
/// Business rule: when `reviewsCount == 0`, displays 5 stars ("5,0 • нет отзывов").
class UserRatingSummary {
  final double? averageRating;
  final int reviewsCount;

  const UserRatingSummary({
    this.averageRating,
    this.reviewsCount = 0,
  });

  bool get hasReviews => reviewsCount > 0 && averageRating != null;

  double get effectiveRating => hasReviews ? averageRating! : 5.0;

  String get formattedRating =>
      effectiveRating.toStringAsFixed(1).replaceAll('.', ',');

  /// Short label for profile headers & cards:
  /// - No reviews: "5 звезд, нет отзывов" or "нет отзывов" alongside ★ 5,0
  String get reviewsLabel {
    if (!hasReviews) return 'нет отзывов';
    final mod10 = reviewsCount % 10;
    final mod100 = reviewsCount % 100;
    if (mod10 == 1 && mod100 != 11) return '$reviewsCount отзыв';
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
      return '$reviewsCount отзыва';
    }
    return '$reviewsCount отзывов';
  }

  factory UserRatingSummary.fromReviews(List<UserReview> reviews) {
    if (reviews.isEmpty) {
      return const UserRatingSummary(averageRating: null, reviewsCount: 0);
    }
    final total = reviews.fold<int>(0, (sum, r) => sum + r.rating);
    return UserRatingSummary(
      averageRating: total / reviews.length,
      reviewsCount: reviews.length,
    );
  }
}
