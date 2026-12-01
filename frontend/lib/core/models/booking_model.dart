import 'user_model.dart';

/// Бронь пассажира (ответ `/api/v1/bookings` и `/api/v1/bookings/:id/pay`).
class BookingItem {
  final String id;
  final String tripId;
  final String passengerId;
  final int seatsCount;
  final bool isParcelOnly;
  final String? parcelSize;
  final String? comment;
  final String status; // 'pending' | 'confirmed' | 'rejected' | 'cancelled'
  final String paymentStatus; // 'unpaid' | 'paid' | 'refunded'
  final DateTime? paidAt;
  final DateTime createdAt;

  // Опциональные поля из JOIN с trips + users (в списке моих броней)
  final String? fromSettlement;
  final String? toSettlement;
  final DateTime? departureAt;
  final DateTime? arrivalAt;
  final int? priceRub;
  final String? vehicleType;
  final String? tripStatus;
  final String? driverName;
  final String? carModel;
  final String? carPlate;
  final double driverRatingAvg;
  final int driverReviewsCount;

  const BookingItem({
    required this.id,
    required this.tripId,
    required this.passengerId,
    this.seatsCount = 1,
    this.isParcelOnly = false,
    this.parcelSize,
    this.comment,
    this.status = 'pending',
    this.paymentStatus = 'unpaid',
    this.paidAt,
    required this.createdAt,
    this.fromSettlement,
    this.toSettlement,
    this.departureAt,
    this.arrivalAt,
    this.priceRub,
    this.vehicleType,
    this.tripStatus,
    this.driverName,
    this.carModel,
    this.carPlate,
    this.driverRatingAvg = 5.0,
    this.driverReviewsCount = 0,
  });

  bool get isPaid => paymentStatus == 'paid';
  bool get isCancelled => status == 'cancelled' || status == 'rejected';
  bool get canPay =>
      !isPaid && (status == 'pending' || status == 'confirmed');

  String get statusLabel {
    switch (status) {
      case 'confirmed':
        return 'Подтверждено';
      case 'rejected':
        return 'Отклонено';
      case 'cancelled':
        return 'Отменено';
      case 'pending':
      default:
        return 'Ожидает подтверждения';
    }
  }

  String get paymentStatusLabel {
    switch (paymentStatus) {
      case 'paid':
        return 'Оплачено';
      case 'refunded':
        return 'Возврат оформлен';
      default:
        return 'Не оплачено';
    }
  }

  String get driverRatingDisplay =>
      AppUser.formatRatingDisplay(driverRatingAvg, driverReviewsCount);

  int get totalPriceRub => (priceRub ?? 0) * (isParcelOnly ? 1 : seatsCount);

  factory BookingItem.fromJson(Map<String, dynamic> json) {
    final ratingRaw = json['driver_rating_avg'];
    final parsedRating = ratingRaw is num
        ? ratingRaw.toDouble()
        : double.tryParse(ratingRaw?.toString() ?? '') ?? 5.0;
    final parsedReviews =
        (json['driver_reviews_count'] as num?)?.toInt() ?? 0;

    return BookingItem(
      id: (json['id'] ?? '').toString(),
      tripId: (json['trip_id'] ?? '').toString(),
      passengerId: (json['passenger_id'] ?? '').toString(),
      seatsCount: (json['seats_count'] as num?)?.toInt() ?? 1,
      isParcelOnly: json['is_parcel_only'] == true,
      parcelSize: json['parcel_size'] as String?,
      comment: json['comment'] as String?,
      status: (json['status'] as String?) ?? 'pending',
      paymentStatus: (json['payment_status'] as String?) ?? 'unpaid',
      paidAt: json['paid_at'] != null
          ? DateTime.tryParse(json['paid_at'].toString())
          : null,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
      fromSettlement: json['from_settlement'] as String?,
      toSettlement: json['to_settlement'] as String?,
      departureAt: json['departure_at'] != null
          ? DateTime.tryParse(json['departure_at'].toString())
          : null,
      arrivalAt: json['arrival_at'] != null
          ? DateTime.tryParse(json['arrival_at'].toString())
          : null,
      priceRub: (json['price_rub'] as num?)?.toInt(),
      vehicleType: json['vehicle_type'] as String?,
      tripStatus: json['trip_status'] as String?,
      driverName: json['driver_name'] as String?,
      carModel: json['car_model'] as String?,
      carPlate: json['car_plate'] as String?,
      driverRatingAvg: parsedReviews == 0 ? 5.0 : parsedRating,
      driverReviewsCount: parsedReviews,
    );
  }
}

/// Заявка пассажира во входящем списке водителя (`/api/v1/trips/:id/bookings`).
class DriverTripBookingItem {
  final String id;
  final String tripId;
  final String passengerId;
  final String passengerName;
  final String passengerPhone;
  final String? passengerAvatarUrl;
  final double passengerRatingAvg;
  final int passengerReviewsCount;
  final int seatsCount;
  final bool isParcelOnly;
  final String? parcelSize;
  final String? comment;
  final String status; // 'pending' | 'confirmed' | 'rejected' | 'cancelled'
  final String paymentStatus; // 'unpaid' | 'paid' | 'refunded'
  final DateTime createdAt;

  const DriverTripBookingItem({
    required this.id,
    required this.tripId,
    required this.passengerId,
    required this.passengerName,
    required this.passengerPhone,
    this.passengerAvatarUrl,
    this.passengerRatingAvg = 5.0,
    this.passengerReviewsCount = 0,
    this.seatsCount = 1,
    this.isParcelOnly = false,
    this.parcelSize,
    this.comment,
    this.status = 'pending',
    this.paymentStatus = 'unpaid',
    required this.createdAt,
  });

  bool get isPending => status == 'pending';
  bool get isConfirmed => status == 'confirmed';
  bool get isRejected => status == 'rejected';
  bool get isPaid => paymentStatus == 'paid';

  String get passengerRatingDisplay => AppUser.formatRatingDisplay(
        passengerRatingAvg,
        passengerReviewsCount,
      );

  String get statusLabel {
    switch (status) {
      case 'confirmed':
        return 'Подтверждено';
      case 'rejected':
        return 'Отклонено';
      case 'cancelled':
        return 'Отменено пассажиром';
      default:
        return 'Ожидает подтверждения';
    }
  }

  factory DriverTripBookingItem.fromJson(Map<String, dynamic> json) {
    final rawName = json['passenger_name'] as String?;
    final ratingRaw = json['passenger_rating_avg'];
    final parsedRating = ratingRaw is num
        ? ratingRaw.toDouble()
        : double.tryParse(ratingRaw?.toString() ?? '') ?? 5.0;
    final parsedReviews =
        (json['passenger_reviews_count'] as num?)?.toInt() ?? 0;

    return DriverTripBookingItem(
      id: (json['id'] ?? '').toString(),
      tripId: (json['trip_id'] ?? '').toString(),
      passengerId: (json['passenger_id'] ?? '').toString(),
      passengerName: (rawName != null && rawName.trim().isNotEmpty)
          ? rawName.trim()
          : 'Пассажир',
      passengerPhone: (json['passenger_phone'] ?? '').toString(),
      passengerAvatarUrl: json['passenger_avatar_url'] as String?,
      passengerRatingAvg: parsedReviews == 0 ? 5.0 : parsedRating,
      passengerReviewsCount: parsedReviews,
      seatsCount: (json['seats_count'] as num?)?.toInt() ?? 1,
      isParcelOnly: json['is_parcel_only'] == true,
      parcelSize: json['parcel_size'] as String?,
      comment: json['comment'] as String?,
      status: (json['status'] as String?) ?? 'pending',
      paymentStatus: (json['payment_status'] as String?) ?? 'unpaid',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
