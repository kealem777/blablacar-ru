import { query } from '../db/pool';

export interface TripWithDriverRow {
  id: string;
  driver_id: string;
  vehicle_type: 'car' | 'bus';
  from_settlement: string;
  to_settlement: string;
  intermediate_stops: string[];
  from_coords: { lat: number; lng: number } | null;
  to_coords: { lat: number; lng: number } | null;
  departure_at: string;
  arrival_at: string | null;
  price_rub: number;
  boarding_min_price_rub: number;
  seats_total: number;
  seats_available: number;
  allows_luggage: boolean;
  allows_pets: boolean;
  has_child_seat: boolean;
  allows_parcel: boolean;
  parcel_sizes: string[];
  booking_mode: 'standard' | 'instant';
  status: string;
  created_at: string;
  driver_name: string | null;
  driver_avatar_url: string | null;
  driver_car_model: string | null;
  driver_car_plate: string | null;
  driver_rating_avg: string | number;
  driver_reviews_count: number;
}

export const tripsRepository = {
  async create(input: {
    driverId: string;
    vehicleType: 'car' | 'bus';
    fromSettlement: string;
    toSettlement: string;
    intermediateStops: string[];
    fromCoords?: { lat: number; lng: number } | null;
    toCoords?: { lat: number; lng: number } | null;
    departureAt: string;
    arrivalAt?: string | null;
    priceRub: number;
    boardingMinPriceRub?: number;
    seatsTotal: number;
    allowsLuggage: boolean;
    allowsPets: boolean;
    hasChildSeat: boolean;
    allowsParcel: boolean;
    parcelSizes: string[];
    bookingMode: 'standard' | 'instant';
  }): Promise<TripWithDriverRow> {
    const { rows } = await query<{ id: string }>(
      `INSERT INTO trips (
         driver_id, vehicle_type, from_settlement, to_settlement,
         intermediate_stops, from_coords, to_coords, departure_at, arrival_at,
         price_rub, boarding_min_price_rub, seats_total, seats_available,
         allows_luggage, allows_pets, has_child_seat, allows_parcel,
         parcel_sizes, booking_mode, status
       )
       VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$12,$13,$14,$15,$16,$17,$18,'scheduled')
       RETURNING id`,
      [
        input.driverId,
        input.vehicleType,
        input.fromSettlement,
        input.toSettlement,
        JSON.stringify(input.intermediateStops),
        input.fromCoords ? JSON.stringify(input.fromCoords) : null,
        input.toCoords ? JSON.stringify(input.toCoords) : null,
        input.departureAt,
        input.arrivalAt ?? null,
        input.priceRub,
        input.boardingMinPriceRub ?? 0,
        input.seatsTotal,
        input.allowsLuggage,
        input.allowsPets,
        input.hasChildSeat,
        input.allowsParcel,
        JSON.stringify(input.parcelSizes),
        input.bookingMode,
      ]
    );

    const created = await this.findById(rows[0].id);
    return created!;
  },

  async findById(id: string): Promise<TripWithDriverRow | null> {
    const { rows } = await query<TripWithDriverRow>(
      `SELECT t.*,
              u.full_name AS driver_name,
              u.avatar_url AS driver_avatar_url,
              u.car_model AS driver_car_model,
              u.car_plate AS driver_car_plate,
              u.rating_avg AS driver_rating_avg,
              u.reviews_count AS driver_reviews_count
       FROM trips t
       JOIN users u ON u.id = t.driver_id
       WHERE t.id = $1
       LIMIT 1`,
      [id]
    );
    return rows[0] ?? null;
  },

  async search(params: {
    from?: string;
    to?: string;
    date?: string;
    seats?: number;
    vehicleType?: 'car' | 'bus';
    driverId?: string;
    status?: string;
    limit: number;
    offset: number;
  }): Promise<{ items: TripWithDriverRow[]; total: number }> {
    const conditions: string[] = [];
    const values: unknown[] = [];
    let idx = 1;

    if (params.status) {
      conditions.push(`t.status = $${idx++}`);
      values.push(params.status);
    } else if (!params.driverId) {
      conditions.push(`t.status IN ('scheduled', 'in_progress')`);
    }

    if (params.from && params.from.trim().length > 0) {
      conditions.push(`t.from_settlement ILIKE $${idx++}`);
      values.push(`%${params.from.trim()}%`);
    }
    if (params.to && params.to.trim().length > 0) {
      conditions.push(`t.to_settlement ILIKE $${idx++}`);
      values.push(`%${params.to.trim()}%`);
    }
    if (params.date) {
      conditions.push(`DATE(t.departure_at AT TIME ZONE 'UTC') = $${idx++}::date`);
      values.push(params.date);
    }
    if (params.seats && params.seats > 0) {
      conditions.push(`t.seats_available >= $${idx++}`);
      values.push(params.seats);
    }
    if (params.vehicleType) {
      conditions.push(`t.vehicle_type = $${idx++}`);
      values.push(params.vehicleType);
    }
    if (params.driverId) {
      conditions.push(`t.driver_id = $${idx++}`);
      values.push(params.driverId);
    }

    const where = conditions.length > 0 ? `WHERE ${conditions.join(' AND ')}` : '';

    const countRes = await query<{ total: string }>(
      `SELECT COUNT(*)::text AS total FROM trips t ${where}`,
      values
    );

    // Ranked per Spec 3: highest driver rating first, then earliest departure
    const listRes = await query<TripWithDriverRow>(
      `SELECT t.*,
              u.full_name AS driver_name,
              u.avatar_url AS driver_avatar_url,
              u.car_model AS driver_car_model,
              u.car_plate AS driver_car_plate,
              u.rating_avg AS driver_rating_avg,
              u.reviews_count AS driver_reviews_count
       FROM trips t
       JOIN users u ON u.id = t.driver_id
       ${where}
       ORDER BY u.rating_avg DESC, t.departure_at ASC
       LIMIT $${idx++} OFFSET $${idx++}`,
      [...values, params.limit, params.offset]
    );

    return {
      items: listRes.rows,
      total: Number(countRes.rows[0]?.total ?? 0),
    };
  },

  async cancelByDriver(
    id: string,
    driverId: string
  ): Promise<TripWithDriverRow | null> {
    const { rows } = await query<{ id: string }>(
      `UPDATE trips
       SET status = 'cancelled'
       WHERE id = $1 AND driver_id = $2
       RETURNING id`,
      [id, driverId]
    );
    if (!rows[0]) return null;

    await query(
      `UPDATE bookings
       SET status = 'cancelled'
       WHERE trip_id = $1 AND status IN ('pending', 'confirmed')`,
      [id]
    );
    return this.findById(id);
  },
};
