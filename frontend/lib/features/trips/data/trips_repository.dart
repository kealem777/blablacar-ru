import '../../../core/models/booking_model.dart';
import '../../../core/models/geo_place.dart';
import '../../../core/models/trip_model.dart';
import '../../../core/network/api_client.dart';

class TripsRepository {
  final ApiClient _api;

  const TripsRepository(this._api);

  Future<List<TripItem>> searchTrips({
    String? from,
    String? to,
    String? fromPlaceId,
    double? fromLat,
    double? fromLng,
    String? toPlaceId,
    double? toLat,
    double? toLng,
    double radiusKm = 25,
    String? date, // YYYY-MM-DD
    int? seats,
    String? vehicleType, // 'car' | 'bus'
    String? driverId,
    String? status,
    int limit = 50,
    int offset = 0,
  }) async {
    final data = await _api.get<Map<String, dynamic>>(
      '/trips',
      query: {
        'from': from,
        'to': to,
        'from_place_id': fromPlaceId,
        'from_lat': fromLat,
        'from_lng': fromLng,
        'to_place_id': toPlaceId,
        'to_lat': toLat,
        'to_lng': toLng,
        if (fromLat != null || toLat != null) 'radius_km': radiusKm,
        'date': date,
        'seats': seats,
        'vehicle_type': vehicleType,
        'driver_id': driverId,
        'status': status,
        'limit': limit,
        'offset': offset,
      },
    );
    final rawItems = data['items'] as List<dynamic>? ?? const [];
    return rawItems
        .whereType<Map<String, dynamic>>()
        .map(TripItem.fromJson)
        .toList();
  }

  Future<TripItem> getTripById(String tripId) async {
    final data = await _api.get<Map<String, dynamic>>('/trips/$tripId');
    return TripItem.fromJson(data);
  }

  Future<TripItem> createTrip({
    required String fromSettlement,
    required String toSettlement,
    required DateTime departureAt,
    DateTime? arrivalAt,
    required int priceRub,
    int boardingMinPriceRub = 0,
    required int seatsTotal,
    String vehicleType = 'car',
    String? vehicleId,
    String? fromPlaceId,
    String? toPlaceId,
    List<String> intermediateStops = const [],
    List<GeoPlace> stopsGeo = const [],
    Map<String, double> segmentPrices = const {},
    required GeoCoords fromCoords,
    required GeoCoords toCoords,
    bool allowsLuggage = true,
    bool allowsPets = false,
    bool hasChildSeat = false,
    bool allowsParcel = false,
    List<String> parcelSizes = const [],
    String bookingMode = 'standard',
  }) async {
    final data = await _api.post<Map<String, dynamic>>(
      '/trips',
      data: {
        'vehicle_type': vehicleType,
        if (vehicleId != null && vehicleId.isNotEmpty) 'vehicle_id': vehicleId,
        'from_settlement': fromSettlement.trim(),
        'to_settlement': toSettlement.trim(),
        if (fromPlaceId != null && fromPlaceId.isNotEmpty)
          'from_place_id': fromPlaceId,
        if (toPlaceId != null && toPlaceId.isNotEmpty) 'to_place_id': toPlaceId,
        'intermediate_stops': intermediateStops,
        if (stopsGeo.isNotEmpty)
          'stops_geo': stopsGeo.map((s) => s.toJson()).toList(),
        if (segmentPrices.isNotEmpty) 'segment_prices': segmentPrices,
        'from_coords': fromCoords.toJson(),
        'to_coords': toCoords.toJson(),
        'departure_at': departureAt.toUtc().toIso8601String(),
        if (arrivalAt != null)
          'arrival_at': arrivalAt.toUtc().toIso8601String(),
        'price_rub': priceRub,
        'boarding_min_price_rub': boardingMinPriceRub,
        'seats_total': seatsTotal,
        'allows_luggage': allowsLuggage,
        'allows_pets': allowsPets,
        'has_child_seat': hasChildSeat,
        'allows_parcel': allowsParcel,
        'parcel_sizes': parcelSizes,
        'booking_mode': bookingMode,
        'website': '',
      },
    );
    return TripItem.fromJson(data);
  }

  Future<List<DriverTripBookingItem>> getTripBookingsForDriver(
    String tripId,
  ) async {
    final data =
        await _api.get<Map<String, dynamic>>('/trips/$tripId/bookings');
    final rawItems = data['items'] as List<dynamic>? ?? const [];
    return rawItems
        .whereType<Map<String, dynamic>>()
        .map(DriverTripBookingItem.fromJson)
        .toList();
  }

  Future<TripItem> cancelTrip(String tripId) async {
    final data =
        await _api.patch<Map<String, dynamic>>('/trips/$tripId/cancel');
    return TripItem.fromJson(data);
  }
}
