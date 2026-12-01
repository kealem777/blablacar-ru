import '../../../core/models/booking_model.dart';
import '../../../core/network/api_client.dart';

class BookingsRepository {
  final ApiClient _api;

  const BookingsRepository(this._api);

  Future<List<BookingItem>> listMyBookings({
    int limit = 50,
    int offset = 0,
  }) async {
    final data = await _api.get<Map<String, dynamic>>(
      '/bookings',
      query: {'limit': limit, 'offset': offset},
    );
    final rawItems = data['items'] as List<dynamic>? ?? const [];
    return rawItems
        .whereType<Map<String, dynamic>>()
        .map(BookingItem.fromJson)
        .toList();
  }

  Future<BookingItem> createBooking({
    required String tripId,
    int seatsCount = 1,
    bool isParcelOnly = false,
    String? parcelSize,
    String? comment,
  }) async {
    final data = await _api.post<Map<String, dynamic>>(
      '/bookings',
      data: {
        'trip_id': tripId,
        'seats_count': seatsCount,
        'is_parcel_only': isParcelOnly,
        'parcel_size': ?parcelSize,
        if (comment != null && comment.trim().isNotEmpty)
          'comment': comment.trim(),
        'website': '',
      },
    );
    return BookingItem.fromJson(data);
  }

  /// Заглушка оплаты в 1 клик (`POST /api/v1/bookings/:id/pay` -> `payment_status = 'paid'`).
  Future<BookingItem> payBooking(String bookingId) async {
    final data =
        await _api.post<Map<String, dynamic>>('/bookings/$bookingId/pay');
    return BookingItem.fromJson(data);
  }

  /// Водитель подтверждает пассажира (в транзакции БД уменьшается `seats_available`).
  Future<BookingItem> confirmBooking(String bookingId) async {
    final data =
        await _api.post<Map<String, dynamic>>('/bookings/$bookingId/confirm');
    return BookingItem.fromJson(data);
  }

  /// Водитель отклоняет заявку пассажира.
  Future<BookingItem> rejectBooking(String bookingId) async {
    final data =
        await _api.post<Map<String, dynamic>>('/bookings/$bookingId/reject');
    return BookingItem.fromJson(data);
  }

  /// Пассажир отменяет свою бронь.
  Future<BookingItem> cancelBooking(String bookingId) async {
    final data =
        await _api.post<Map<String, dynamic>>('/bookings/$bookingId/cancel');
    return BookingItem.fromJson(data);
  }
}
