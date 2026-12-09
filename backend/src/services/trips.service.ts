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
    vehicle_id: row.vehicle_id ?? null,
    from_settlement: row.from_settlement,
    to_settlement: row.to_settlement,
    from_place_id: row.from_place_id ?? null,
    to_place_id: row.to_place_id ?? null,
    intermediate_stops: row.intermediate_stops ?? [],
    stops_geo: row.stops_geo ?? [],
    segment_prices: row.segment_prices ?? {},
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
      car_color: row.driver_car_color ?? null,
      car_photo_url: row.driver_car_photo_url ?? null,
      ...driverRating,
    },
  };
}

export const tripsService = {
  async createTrip(
    driverId: string,
    payload: {
      vehicle_type?: 'car' | 'bus';
      vehicle_id?: string | null;
      from_settlement: string;
      to_settlement: string;
      from_place_id?: string | null;
      to_place_id?: string | null;
      intermediate_stops?: string[];
      stops_geo?: Array<{ name: string; place_id?: string; lat: number; lng: number }>;
      segment_prices?: Record<string, number>;
      from_coords: { lat: number; lng: number };
      to_coords: { lat: number; lng: number };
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

    const depMs = new Date(payload.departure_at).getTime();
    if (!Number.isFinite(depMs) || depMs < Date.now() - 5 * 60 * 1000) {
      throw new AppError(
        400,
        'PAST_DEPARTURE',
        'Нельзя создать поездку на прошедшую дату или время'
      );
    }

    if (payload.arrival_at) {
      const arrMs = new Date(payload.arrival_at).getTime();
      if (!Number.isFinite(arrMs) || arrMs <= depMs) {
        throw new AppError(
          400,
          'INVALID_ARRIVAL_TIME',
          'Время прибытия должно быть позже времени отправления'
        );
      }
    }

    const cleanStopsGeo = (payload.stops_geo ?? []).map((s) => ({
      name: sanitizeText(s.name, 150) ?? s.name,
      place_id: s.place_id ? sanitizeText(s.place_id, 200) ?? undefined : undefined,
      lat: s.lat,
      lng: s.lng,
    }));

    const cleanStops =
      cleanStopsGeo.length > 0
        ? cleanStopsGeo.map((s) => s.name)
        : (payload.intermediate_stops ?? [])
            .map((s) => sanitizeText(s, 150))
            .filter((s): s is string => Boolean(s));

    const created = await tripsRepository.create({
      driverId,
      vehicleType: payload.vehicle_type ?? 'car',
      vehicleId: payload.vehicle_id ?? null,
      fromSettlement,
      toSettlement,
      fromPlaceId: payload.from_place_id ?? null,
      toPlaceId: payload.to_place_id ?? null,
      intermediateStops: cleanStops,
      stopsGeo: cleanStopsGeo,
      segmentPrices: payload.segment_prices ?? {},
      fromCoords: payload.from_coords,
      toCoords: payload.to_coords,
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
    fromPlaceId?: string;
    fromLat?: number;
    fromLng?: number;
    toPlaceId?: string;
    toLat?: number;
    toLng?: number;
    radiusKm?: number;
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
