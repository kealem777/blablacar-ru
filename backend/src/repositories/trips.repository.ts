import { query } from '../db/pool';

export interface StopGeoRow {
  name: string;
  place_id?: string;
  lat: number;
  lng: number;
}

export interface TripWithDriverRow {
  id: string;
  driver_id: string;
  vehicle_type: 'car' | 'bus';
  vehicle_id: string | null;
  from_settlement: string;
  to_settlement: string;
  from_place_id: string | null;
  to_place_id: string | null;
  intermediate_stops: string[];
  stops_geo: StopGeoRow[];
  segment_prices: Record<string, number>;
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
  driver_car_color: string | null;
  driver_car_photo_url: string | null;
  driver_rating_avg: string | number;
  driver_reviews_count: number;
}

export const tripsRepository = {
  async create(input: {
    driverId: string;
    vehicleType: 'car' | 'bus';
    vehicleId?: string | null;
    fromSettlement: string;
    toSettlement: string;
    fromPlaceId?: string | null;
    toPlaceId?: string | null;
    intermediateStops: string[];
    stopsGeo: StopGeoRow[];
    segmentPrices: Record<string, number>;
    fromCoords: { lat: number; lng: number };
    toCoords: { lat: number; lng: number };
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
         driver_id, vehicle_type, vehicle_id, from_settlement, to_settlement,
         from_place_id, to_place_id, intermediate_stops, stops_geo, segment_prices,
         from_coords, to_coords, departure_at, arrival_at,
         price_rub, boarding_min_price_rub, seats_total, seats_available,
         allows_luggage, allows_pets, has_child_seat, allows_parcel,
         parcel_sizes, booking_mode, status
       )
       VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16,$17,$17,$18,$19,$20,$21,$22,$23,'scheduled')
       RETURNING id`,
      [
        input.driverId,
        input.vehicleType,
        input.vehicleId ?? null,
        input.fromSettlement,
        input.toSettlement,
        input.fromPlaceId ?? null,
        input.toPlaceId ?? null,
        JSON.stringify(input.intermediateStops),
        JSON.stringify(input.stopsGeo),
        JSON.stringify(input.segmentPrices),
        JSON.stringify(input.fromCoords),
        JSON.stringify(input.toCoords),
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
              COALESCE(NULLIF(TRIM(CONCAT_WS(' ', v.brand, v.model)), ''), u.car_model) AS driver_car_model,
              COALESCE(v.plate_number, u.car_plate) AS driver_car_plate,
              COALESCE(v.color, u.car_color) AS driver_car_color,
              v.photo_url AS driver_car_photo_url,
              u.rating_avg AS driver_rating_avg,
              u.reviews_count AS driver_reviews_count
       FROM trips t
       JOIN users u ON u.id = t.driver_id
       LEFT JOIN vehicles v ON v.id = t.vehicle_id
       WHERE t.id = $1
       LIMIT 1`,
      [id]
    );
    return rows[0] ?? null;
  },

  async search(params: {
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
  }): Promise<{ items: TripWithDriverRow[]; total: number }> {
    const conditions: string[] = [];
    const values: unknown[] = [];
    let idx = 1;

    if (params.status) {
      conditions.push(`t.status = $${idx++}`);
      values.push(params.status);
    } else if (!params.driverId) {
      conditions.push(`t.status IN ('scheduled', 'in_progress')`);
      conditions.push(`t.departure_at >= NOW() - INTERVAL '30 minutes'`);
    }

    const radiusKm = params.radiusKm ?? 25;

    // Geo-aware Origin filter (place_id + Haversine coords + intermediate stops)
    if (params.fromLat !== undefined && params.fromLng !== undefined) {
      const latIdx = idx++;
      const lngIdx = idx++;
      const radIdx = idx++;
      values.push(params.fromLat, params.fromLng, radiusKm);

      const orParts: string[] = [
        `(t.from_coords IS NOT NULL AND t.from_coords ? 'lat' AND t.from_coords ? 'lng' AND (6371.0 * ACOS(LEAST(1.0, GREATEST(-1.0, COS(RADIANS($${latIdx})) * COS(RADIANS((t.from_coords->>'lat')::double precision)) * COS(RADIANS((t.from_coords->>'lng')::double precision) - RADIANS($${lngIdx})) + SIN(RADIANS($${latIdx})) * SIN(RADIANS((t.from_coords->>'lat')::double precision)))))) <= $${radIdx})`,
        `EXISTS (SELECT 1 FROM jsonb_array_elements(COALESCE(t.stops_geo, '[]'::jsonb)) AS sg WHERE sg ? 'lat' AND sg ? 'lng' AND (6371.0 * ACOS(LEAST(1.0, GREATEST(-1.0, COS(RADIANS($${latIdx})) * COS(RADIANS((sg->>'lat')::double precision)) * COS(RADIANS((sg->>'lng')::double precision) - RADIANS($${lngIdx})) + SIN(RADIANS($${latIdx})) * SIN(RADIANS((sg->>'lat')::double precision)))))) <= $${radIdx})`,
      ];

      if (params.fromPlaceId && params.fromPlaceId.trim().length > 0) {
        const pidIdx = idx++;
        values.push(params.fromPlaceId.trim());
        orParts.push(`t.from_place_id = $${pidIdx}`);
        orParts.push(
          `EXISTS (SELECT 1 FROM jsonb_array_elements(COALESCE(t.stops_geo, '[]'::jsonb)) AS sg WHERE sg->>'place_id' = $${pidIdx})`
        );
      }

      conditions.push(`(${orParts.join(' OR ')})`);
    } else if (params.fromPlaceId && params.fromPlaceId.trim().length > 0) {
      const pidIdx = idx++;
      values.push(params.fromPlaceId.trim());
      conditions.push(
        `(t.from_place_id = $${pidIdx} OR EXISTS (SELECT 1 FROM jsonb_array_elements(COALESCE(t.stops_geo, '[]'::jsonb)) AS sg WHERE sg->>'place_id' = $${pidIdx}))`
      );
    } else if (params.from && params.from.trim().length > 0) {
      conditions.push(`t.from_settlement ILIKE $${idx++}`);
      values.push(`%${params.from.trim()}%`);
    }

    // Geo-aware Destination filter
    if (params.toLat !== undefined && params.toLng !== undefined) {
      const latIdx = idx++;
      const lngIdx = idx++;
      const radIdx = idx++;
      values.push(params.toLat, params.toLng, radiusKm);

      const orParts: string[] = [
        `(t.to_coords IS NOT NULL AND t.to_coords ? 'lat' AND t.to_coords ? 'lng' AND (6371.0 * ACOS(LEAST(1.0, GREATEST(-1.0, COS(RADIANS($${latIdx})) * COS(RADIANS((t.to_coords->>'lat')::double precision)) * COS(RADIANS((t.to_coords->>'lng')::double precision) - RADIANS($${lngIdx})) + SIN(RADIANS($${latIdx})) * SIN(RADIANS((t.to_coords->>'lat')::double precision)))))) <= $${radIdx})`,
        `EXISTS (SELECT 1 FROM jsonb_array_elements(COALESCE(t.stops_geo, '[]'::jsonb)) AS sg WHERE sg ? 'lat' AND sg ? 'lng' AND (6371.0 * ACOS(LEAST(1.0, GREATEST(-1.0, COS(RADIANS($${latIdx})) * COS(RADIANS((sg->>'lat')::double precision)) * COS(RADIANS((sg->>'lng')::double precision) - RADIANS($${lngIdx})) + SIN(RADIANS($${latIdx})) * SIN(RADIANS((sg->>'lat')::double precision)))))) <= $${radIdx})`,
      ];

      if (params.toPlaceId && params.toPlaceId.trim().length > 0) {
        const pidIdx = idx++;
        values.push(params.toPlaceId.trim());
        orParts.push(`t.to_place_id = $${pidIdx}`);
        orParts.push(
          `EXISTS (SELECT 1 FROM jsonb_array_elements(COALESCE(t.stops_geo, '[]'::jsonb)) AS sg WHERE sg->>'place_id' = $${pidIdx})`
        );
      }

      conditions.push(`(${orParts.join(' OR ')})`);
    } else if (params.toPlaceId && params.toPlaceId.trim().length > 0) {
      const pidIdx = idx++;
      values.push(params.toPlaceId.trim());
      conditions.push(
        `(t.to_place_id = $${pidIdx} OR EXISTS (SELECT 1 FROM jsonb_array_elements(COALESCE(t.stops_geo, '[]'::jsonb)) AS sg WHERE sg->>'place_id' = $${pidIdx}))`
      );
    } else if (params.to && params.to.trim().length > 0) {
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
              COALESCE(NULLIF(TRIM(CONCAT_WS(' ', v.brand, v.model)), ''), u.car_model) AS driver_car_model,
              COALESCE(v.plate_number, u.car_plate) AS driver_car_plate,
              COALESCE(v.color, u.car_color) AS driver_car_color,
              v.photo_url AS driver_car_photo_url,
              u.rating_avg AS driver_rating_avg,
              u.reviews_count AS driver_reviews_count
       FROM trips t
       JOIN users u ON u.id = t.driver_id
       LEFT JOIN vehicles v ON v.id = t.vehicle_id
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
