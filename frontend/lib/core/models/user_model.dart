/// Модель пользователя (синхронизирована с таблицей `public.users` и `/api/v1/users`).
///
/// Бизнес-правило ТЗ v1.1 (раздел 3.3):
/// Если `reviewsCount == 0`, всегда отображается точная строка: «5 звезд, нет отзывов».
class AppUser {
  final String id;
  final String phone;
  final String? fullName;
  final String? avatarUrl;
  final String? city;
  final String role; // 'passenger' | 'driver' | 'both'
  final String status; // 'active' | 'blocked' | 'pending_verification'
  final String? carModel;
  final String? carPlate;
  final String? carColor;
  final String? carPhotoUrl;
  final double ratingAvg;
  final int reviewsCount;
  final String ratingDisplay;
  final int completedTripsCount;

  const AppUser({
    required this.id,
    required this.phone,
    this.fullName,
    this.avatarUrl,
    this.city,
    this.role = 'passenger',
    this.status = 'active',
    this.carModel,
    this.carPlate,
    this.carColor,
    this.carPhotoUrl,
    this.ratingAvg = 5.0,
    this.reviewsCount = 0,
    this.ratingDisplay = '5 звезд, нет отзывов',
    this.completedTripsCount = 0,
  });

  String get displayName =>
      (fullName != null && fullName!.trim().isNotEmpty)
          ? fullName!.trim()
          : 'Пользователь';

  bool get isDriver => role == 'driver' || role == 'both';
  bool get isBlocked => status == 'blocked';
  bool get hasVehicle =>
      carModel != null && carModel!.trim().isNotEmpty;

  static String formatRatingDisplay(double ratingAvg, int reviewsCount, [String? serverLabel]) {
    if (reviewsCount <= 0) {
      return '5 звезд, нет отзывов';
    }
    if (serverLabel != null && serverLabel.trim().isNotEmpty) {
      return serverLabel;
    }
    return '${ratingAvg.toStringAsFixed(1)} ($reviewsCount отз.)';
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final reviews = (json['reviews_count'] as num?)?.toInt() ?? 0;
    final rating = (json['rating_avg'] as num?)?.toDouble() ?? 5.0;
    return AppUser(
      id: (json['id'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      fullName: json['full_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      city: json['city'] as String?,
      role: (json['role'] as String?) ?? 'passenger',
      status: (json['status'] as String?) ?? 'active',
      carModel: json['car_model'] as String?,
      carPlate: json['car_plate'] as String?,
      carColor: json['car_color'] as String?,
      carPhotoUrl: json['car_photo_url'] as String?,
      ratingAvg: reviews == 0 ? 5.0 : rating,
      reviewsCount: reviews,
      ratingDisplay: formatRatingDisplay(
        rating,
        reviews,
        json['rating_display'] as String?,
      ),
      completedTripsCount:
          (json['completed_trips_count'] as num?)?.toInt() ?? 0,
    );
  }

  AppUser copyWith({
    String? fullName,
    String? avatarUrl,
    String? city,
    String? role,
    String? status,
    String? carModel,
    String? carPlate,
    String? carColor,
    String? carPhotoUrl,
    double? ratingAvg,
    int? reviewsCount,
  }) {
    final nextReviews = reviewsCount ?? this.reviewsCount;
    final nextRating = ratingAvg ?? this.ratingAvg;
    return AppUser(
      id: id,
      phone: phone,
      fullName: fullName ?? this.fullName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      city: city ?? this.city,
      role: role ?? this.role,
      status: status ?? this.status,
      carModel: carModel ?? this.carModel,
      carPlate: carPlate ?? this.carPlate,
      carColor: carColor ?? this.carColor,
      carPhotoUrl: carPhotoUrl ?? this.carPhotoUrl,
      ratingAvg: nextRating,
      reviewsCount: nextReviews,
      ratingDisplay: formatRatingDisplay(nextRating, nextReviews),
      completedTripsCount: completedTripsCount,
    );
  }
}
