import { tripsRepository, TripWithDriverRow } from '../repositories/trips.repository';
import { AppError } from '../utils/appError';
import { formatRatingDisplay, sanitizeText } from '../utils/sanitize';

function serializeTrip(row: TripWithDriverRow) {
  const driverRating = formatRatingDisplay(
    Number(row.driver_rating_avg),
    row.driver_reviews_count
  );

  return {
    id: row.id,
    driver_id: row.driver_id,
    vehicle_type: row.vehicle_type,
    from_settlement: row.from_settlement,
    to_settlement: row.to_settlement,
    intermediate_stops: row.intermediate_stops ?? [],
    from_coords: row.from_coords,
    to_coords: row.to_coords,
    departure_at: row.departure_at,
    arrival_at: row.arrival_at,
    price_rub: row.price_rub,
    boarding_min_price_rub: row.boarding_min_price_rub,
    seats_total: row.seats_total,
    seats_available: row.seats_available,
    allows_luggage: row.allows_luggage,
    allows_pets: row.allows_pets,
    has_child_seat: row.has_child_seat,
    allows_parcel: row.allows_parcel,
    parcel_sizes: row.parcel_sizes ?? [],
    booking_mode: row.booking_mode,
    status: row.status,
    created_at: row.created_at,
    driver: {
      id: row.driver_id,
      full_name: row.driver_name,
      avatar_url: row.driver_avatar_url,
      car_model: row.driver_car_model,
      car_plate: row.driver_car_plate,
      ...driverRating,
    },
  };
}

export const tripsService = {
  async createTrip(
    driverId: string,
    payload: {
      vehicle_type?: 'car' | 'bus';
      from_settlement: string;
      to_settlement: string;
      intermediate_stops?: string[];
      from_coords?: { lat: number; lng: number } | null;
      to_coords?: { lat: number; lng: number } | null;
      departure_at: string;
      arrival_at?: string | null;
      price_rub: number;
      boarding_min_price_rub?: number;
      seats_total: number;
      allows_luggage?: boolean;
      allows_pets?: boolean;
      has_child_seat?: boolean;
      allows_parcel?: boolean;
      parcel_sizes?: string[];
      booking_mode?: 'standard' | 'instant';
    }
  ) {
    const fromSettlement = sanitizeText(payload.from_settlement, 150);
    const toSettlement = sanitizeText(payload.to_settlement, 150);
    if (!fromSettlement || !toSettlement) {
      throw new AppError(400, 'INVALID_ROUTE', 'Укажите пункты отправления и прибытия');
    }

    const created = await tripsRepository.create({
      driverId,
      vehicleType: payload.vehicle_type ?? 'car',
      fromSettlement,
      toSettlement,
      intermediateStops: (payload.intermediate_stops ?? [])
        .map((s) => sanitizeText(s, 150))
        .filter((s): s is string => Boolean(s)),
      fromCoords: payload.from_coords ?? null,
      toCoords: payload.to_coords ?? null,
      departureAt: payload.departure_at,
      arrivalAt: payload.arrival_at ?? null,
      priceRub: payload.price_rub,
      boardingMinPriceRub: payload.boarding_min_price_rub ?? 0,
      seatsTotal: payload.seats_total,
      allowsLuggage: payload.allows_luggage ?? false,
      allowsPets: payload.allows_pets ?? false,
      hasChildSeat: payload.has_child_seat ?? false,
      allowsParcel: payload.allows_parcel ?? false,
      parcelSizes: payload.parcel_sizes ?? [],
      bookingMode: payload.booking_mode ?? 'standard',
    });

    return serializeTrip(created);
  },

  async getTripById(id: string) {
    const trip = await tripsRepository.findById(id);
    if (!trip) {
      throw new AppError(404, 'TRIP_NOT_FOUND', 'Рейс не найден');
    }
    return serializeTrip(trip);
  },

  async cancelTrip(tripId: string, driverId: string) {
    const trip = await tripsRepository.findById(tripId);
    if (!trip) {
      throw new AppError(404, 'TRIP_NOT_FOUND', 'Поездка не найдена');
    }
    if (trip.driver_id !== driverId) {
      throw new AppError(403, 'FORBIDDEN', 'Вы можете отменять только свои поездки');
    }
    if (trip.status === 'cancelled') {
      return serializeTrip(trip);
    }
    const updated = await tripsRepository.cancelByDriver(tripId, driverId);
    if (!updated) {
      throw new AppError(400, 'CANCEL_FAILED', 'Не удалось отменить поездку');
    }
    return serializeTrip(updated);
  },

  async searchTrips(params: {
    from?: string;
    to?: string;
    date?: string;
    seats?: number;
    vehicleType?: 'car' | 'bus';
    driverId?: string;
    status?: string;
    limit: number;
    offset: number;
  }) {
    const { items, total } = await tripsRepository.search(params);
    return {
      items: items.map(serializeTrip),
      pagination: {
        total,
        limit: params.limit,
        offset: params.offset,
        has_more: params.offset + items.length < total,
      },
    };
  },
};
