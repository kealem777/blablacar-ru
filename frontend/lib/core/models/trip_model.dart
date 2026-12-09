import 'user_model.dart';

class GeoCoords {
  final double lat;
  final double lng;

  const GeoCoords({required this.lat, required this.lng});

  factory GeoCoords.fromJson(Map<String, dynamic> json) {
    return GeoCoords(
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {'lat': lat, 'lng': lng};
}

class TripDriverSummary {
  final String id;
  final String fullName;
  final String? avatarUrl;
  final String? carModel;
  final String? carPlate;
  final String? carColor;
  final String? carPhotoUrl;
  final double ratingAvg;
  final int reviewsCount;
  final String ratingDisplay;

  const TripDriverSummary({
    required this.id,
    required this.fullName,
    this.avatarUrl,
    this.carModel,
    this.carPlate,
    this.carColor,
    this.carPhotoUrl,
    this.ratingAvg = 5.0,
    this.reviewsCount = 0,
    this.ratingDisplay = '5 звезд, нет отзывов',
  });

  factory TripDriverSummary.fromJson(Map<String, dynamic> json) {
    final reviews = (json['reviews_count'] as num?)?.toInt() ?? 0;
    final rating = (json['rating_avg'] as num?)?.toDouble() ?? 5.0;
    final rawName = json['full_name'] as String?;
    return TripDriverSummary(
      id: (json['id'] ?? '').toString(),
      fullName: (rawName != null && rawName.trim().isNotEmpty)
          ? rawName.trim()
          : 'Водитель',
      avatarUrl: json['avatar_url'] as String?,
      carModel: json['car_model'] as String?,
      carPlate: json['car_plate'] as String?,
      carColor: json['car_color'] as String?,
      carPhotoUrl: json['car_photo_url'] as String?,
      ratingAvg: reviews == 0 ? 5.0 : rating,
      reviewsCount: reviews,
      ratingDisplay: AppUser.formatRatingDisplay(
        rating,
        reviews,
        json['rating_display'] as String?,
      ),
    );
  }
}

class TripItem {
  final String id;
  final String driverId;
  final String vehicleType; // 'car' | 'bus'
  final String? vehicleId;
  final String fromSettlement;
  final String toSettlement;
  final String? fromPlaceId;
  final String? toPlaceId;
  final List<String> intermediateStops;
  final Map<String, double> segmentPrices;
  final GeoCoords? fromCoords;
  final GeoCoords? toCoords;
  final DateTime departureAt;
  final DateTime? arrivalAt;
  final int priceRub;
  final int boardingMinPriceRub;
  final int seatsTotal;
  final int seatsAvailable;
  final bool allowsLuggage;
  final bool allowsPets;
  final bool hasChildSeat;
  final bool allowsParcel;
  final List<String> parcelSizes;
  final String bookingMode; // 'standard' | 'instant'
  final String status; // 'scheduled' | 'in_progress' | 'completed' | 'cancelled'
  final TripDriverSummary? driver;

  const TripItem({
    required this.id,
    required this.driverId,
    this.vehicleType = 'car',
    this.vehicleId,
    required this.fromSettlement,
    required this.toSettlement,
    this.fromPlaceId,
    this.toPlaceId,
    this.intermediateStops = const [],
    this.segmentPrices = const {},
    this.fromCoords,
    this.toCoords,
    required this.departureAt,
    this.arrivalAt,
    required this.priceRub,
    this.boardingMinPriceRub = 0,
    required this.seatsTotal,
    required this.seatsAvailable,
    this.allowsLuggage = false,
    this.allowsPets = false,
    this.hasChildSeat = false,
    this.allowsParcel = false,
    this.parcelSizes = const [],
    this.bookingMode = 'standard',
    this.status = 'scheduled',
    this.driver,
  });

  bool get isBus => vehicleType == 'bus';
  bool get isInstantBooking => bookingMode == 'instant';

  Duration get estimatedDuration {
    if (arrivalAt != null && arrivalAt!.isAfter(departureAt)) {
      return arrivalAt!.difference(departureAt);
    }
    return const Duration(hours: 1, minutes: 30);
  }

  String get durationLabel {
    final d = estimatedDuration;
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    if (h > 0 && m > 0) return '$h ч $m мин';
    if (h > 0) return '$h ч';
    return '$m мин';
  }

  String get departureTimeLabel {
    final local = departureAt.toLocal();
    return '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }

  String get arrivalTimeLabel {
    final arr = (arrivalAt ?? departureAt.add(estimatedDuration)).toLocal();
    return '${arr.hour.toString().padLeft(2, '0')}:${arr.minute.toString().padLeft(2, '0')}';
  }

  String get dateLabel {
    final local = departureAt.toLocal();
    const months = [
      'янв', 'фев', 'мар', 'апр', 'мая', 'июн',
      'июл', 'авг', 'сен', 'окт', 'ноя', 'дек'
    ];
    return '${local.day} ${months[local.month - 1]}';
  }

  factory TripItem.fromJson(Map<String, dynamic> json) {
    final rawStops = json['intermediate_stops'];
    final stops = rawStops is List
        ? rawStops.map((e) => e.toString()).toList()
        : const <String>[];

    final rawSizes = json['parcel_sizes'];
    final sizes = rawSizes is List
        ? rawSizes.map((e) => e.toString()).toList()
        : const <String>[];

    final rawSeg = json['segment_prices'];
    final segPrices = <String, double>{};
    if (rawSeg is Map) {
      rawSeg.forEach((k, v) {
        if (v is num) segPrices[k.toString()] = v.toDouble();
      });
    }

    return TripItem(
      id: (json['id'] ?? '').toString(),
      driverId: (json['driver_id'] ?? '').toString(),
      vehicleType: (json['vehicle_type'] as String?) ?? 'car',
      vehicleId: json['vehicle_id'] as String?,
      fromSettlement: (json['from_settlement'] ?? '').toString(),
      toSettlement: (json['to_settlement'] ?? '').toString(),
      fromPlaceId: json['from_place_id'] as String?,
      toPlaceId: json['to_place_id'] as String?,
      intermediateStops: stops,
      segmentPrices: segPrices,
      fromCoords: json['from_coords'] is Map<String, dynamic>
          ? GeoCoords.fromJson(json['from_coords'] as Map<String, dynamic>)
          : null,
      toCoords: json['to_coords'] is Map<String, dynamic>
          ? GeoCoords.fromJson(json['to_coords'] as Map<String, dynamic>)
          : null,
      departureAt: DateTime.parse(json['departure_at'] as String),
      arrivalAt: json['arrival_at'] != null
          ? DateTime.tryParse(json['arrival_at'].toString())
          : null,
      priceRub: (json['price_rub'] as num?)?.toInt() ?? 0,
      boardingMinPriceRub:
          (json['boarding_min_price_rub'] as num?)?.toInt() ?? 0,
      seatsTotal: (json['seats_total'] as num?)?.toInt() ?? 4,
      seatsAvailable: (json['seats_available'] as num?)?.toInt() ?? 0,
      allowsLuggage: json['allows_luggage'] == true,
      allowsPets: json['allows_pets'] == true,
      hasChildSeat: json['has_child_seat'] == true,
      allowsParcel: json['allows_parcel'] == true,
      parcelSizes: sizes,
      bookingMode: (json['booking_mode'] as String?) ?? 'standard',
      status: (json['status'] as String?) ?? 'scheduled',
      driver: json['driver'] is Map<String, dynamic>
          ? TripDriverSummary.fromJson(json['driver'] as Map<String, dynamic>)
          : null,
    );
  }
}
