import { query, withTransaction } from '../db/pool';
import { AppError } from '../utils/appError';

export interface BookingRecord {
  id: string;
  trip_id: string;
  passenger_id: string;
  seats_count: number;
  is_parcel_only: boolean;
  parcel_size: string | null;
  comment: string | null;
  status: 'pending' | 'confirmed' | 'rejected' | 'cancelled';
  payment_status: 'unpaid' | 'paid' | 'refunded';
  paid_at: string | null;
  created_at: string;
}

export const bookingsRepository = {
  async countActiveUnpaidByPassenger(passengerId: string): Promise<number> {
    const { rows } = await query<{ cnt: string }>(
      `SELECT COUNT(*)::text AS cnt
       FROM bookings
       WHERE passenger_id = $1
         AND status IN ('pending', 'confirmed')
         AND payment_status = 'unpaid'`,
      [passengerId]
    );
    return Number(rows[0]?.cnt ?? 0);
  },

  async createBooking(input: {
    tripId: string;
    passengerId: string;
    seatsCount: number;
    isParcelOnly: boolean;
    parcelSize?: string | null;
    comment?: string | null;
  }): Promise<BookingRecord> {
    return withTransaction(async (client) => {
      // Lock trip row to avoid race conditions
      const tripRes = await client.query<{
        id: string;
        driver_id: string;
        seats_available: number;
        allows_parcel: boolean;
        booking_mode: 'standard' | 'instant';
        status: string;
      }>(
        `SELECT id, driver_id, seats_available, allows_parcel, booking_mode, status
         FROM trips WHERE id = $1 FOR UPDATE`,
        [input.tripId]
      );

      const trip = tripRes.rows[0];
      if (!trip) {
        throw new AppError(404, 'TRIP_NOT_FOUND', 'Рейс не найден');
      }
      if (trip.status !== 'scheduled') {
        throw new AppError(400, 'TRIP_NOT_AVAILABLE', 'Бронирование на этот рейс закрыто');
      }
      if (trip.driver_id === input.passengerId) {
        throw new AppError(400, 'SELF_BOOKING', 'Водитель не может бронировать собственный рейс');
      }

      if (input.isParcelOnly) {
        if (!trip.allows_parcel) {
          throw new AppError(400, 'PARCEL_NOT_ALLOWED', 'Водитель не принимает посылки на этот рейс');
        }
      } else if (trip.seats_available < input.seatsCount) {
        throw new AppError(
          409,
          'NOT_ENOUGH_SEATS',
          `Недостаточно свободных мест (доступно: ${trip.seats_available})`
        );
      }

      const initialStatus = trip.booking_mode === 'instant' ? 'confirmed' : 'pending';

      // Instant booking reserves seats immediately inside the same transaction
      if (initialStatus === 'confirmed' && !input.isParcelOnly) {
        await client.query(
          `UPDATE trips SET seats_available = seats_available - $1 WHERE id = $2`,
          [input.seatsCount, trip.id]
        );
      }

      const { rows } = await client.query<BookingRecord>(
        `INSERT INTO bookings (
           trip_id, passenger_id, seats_count, is_parcel_only,
           parcel_size, comment, status, payment_status
         )
         VALUES ($1, $2, $3, $4, $5, $6, $7, 'unpaid')
         RETURNING *`,
        [
          input.tripId,
          input.passengerId,
          input.isParcelOnly ? 1 : input.seatsCount,
          input.isParcelOnly,
          input.parcelSize ?? null,
          input.comment ?? null,
          initialStatus,
        ]
      );

      return rows[0];
    });
  },

  async markPaid(bookingId: string, passengerId: string): Promise<BookingRecord> {
    const { rows } = await query<BookingRecord>(
      `UPDATE bookings
       SET payment_status = 'paid', paid_at = now()
       WHERE id = $1
         AND passenger_id = $2
         AND status IN ('pending', 'confirmed')
       RETURNING *`,
      [bookingId, passengerId]
    );

    if (!rows[0]) {
      throw new AppError(
        404,
        'BOOKING_NOT_FOUND',
        'Активное бронирование для оплаты не найдено'
      );
    }
    return rows[0];
  },

  async driverDecide(params: {
    bookingId: string;
    driverId: string;
    decision: 'confirmed' | 'rejected';
  }): Promise<BookingRecord> {
    return withTransaction(async (client) => {
      const bRes = await client.query<
        BookingRecord & { driver_id: string; seats_available: number }
      >(
        `SELECT b.*, t.driver_id, t.seats_available
         FROM bookings b
         JOIN trips t ON t.id = b.trip_id
         WHERE b.id = $1
         FOR UPDATE OF b, t`,
        [params.bookingId]
      );

      const booking = bRes.rows[0];
      if (!booking) {
        throw new AppError(404, 'BOOKING_NOT_FOUND', 'Заявка на бронирование не найдена');
      }
      if (booking.driver_id !== params.driverId) {
        throw new AppError(403, 'FORBIDDEN', 'Только водитель этого рейса может управлять заявками');
      }
      if (booking.status !== 'pending') {
        throw new AppError(
          409,
          'BOOKING_ALREADY_PROCESSED',
          `Заявка уже обработана (статус: ${booking.status})`
        );
      }

      if (params.decision === 'confirmed' && !booking.is_parcel_only) {
        if (booking.seats_available < booking.seats_count) {
          throw new AppError(
            409,
            'NOT_ENOUGH_SEATS',
            `Недостаточно свободных мест (доступно: ${booking.seats_available})`
          );
        }
        await client.query(
          `UPDATE trips SET seats_available = seats_available - $1 WHERE id = $2`,
          [booking.seats_count, booking.trip_id]
        );
      }

      const updated = await client.query<BookingRecord>(
        `UPDATE bookings SET status = $1 WHERE id = $2 RETURNING *`,
        [params.decision, params.bookingId]
      );
      return updated.rows[0];
    });
  },

  async cancelByPassenger(bookingId: string, passengerId: string): Promise<BookingRecord> {
    return withTransaction(async (client) => {
      const bRes = await client.query<BookingRecord>(
        `SELECT * FROM bookings WHERE id = $1 AND passenger_id = $2 FOR UPDATE`,
        [bookingId, passengerId]
      );
      const booking = bRes.rows[0];
      if (!booking) {
        throw new AppError(404, 'BOOKING_NOT_FOUND', 'Бронирование не найдено');
      }
      if (booking.status === 'cancelled' || booking.status === 'rejected') {
        throw new AppError(409, 'ALREADY_CANCELLED', 'Бронирование уже отменено');
      }

      // Restore seats if previously confirmed
      if (booking.status === 'confirmed' && !booking.is_parcel_only) {
        await client.query(
          `UPDATE trips
           SET seats_available = LEAST(seats_total, seats_available + $1)
           WHERE id = $2`,
          [booking.seats_count, booking.trip_id]
        );
      }

      const newPaymentStatus =
        booking.payment_status === 'paid' ? 'refunded' : booking.payment_status;

      const updated = await client.query<BookingRecord>(
        `UPDATE bookings
         SET status = 'cancelled', payment_status = $1
         WHERE id = $2
         RETURNING *`,
        [newPaymentStatus, bookingId]
      );

      // Increment 30-day cancellation counter
      await client.query(
        `UPDATE users
         SET cancellations_30d = cancellations_30d + 1
         WHERE id = $1`,
        [passengerId]
      );

      return updated.rows[0];
    });
  },

  async listByPassenger(
    passengerId: string,
    limit: number,
    offset: number
  ): Promise<{ items: Record<string, unknown>[]; total: number }> {
    const countRes = await query<{ total: string }>(
      `SELECT COUNT(*)::text AS total FROM bookings WHERE passenger_id = $1`,
      [passengerId]
    );
    const listRes = await query<Record<string, unknown>>(
      `SELECT b.*,
              t.from_settlement, t.to_settlement, t.departure_at, t.arrival_at,
              t.price_rub, t.vehicle_type, t.status AS trip_status,
              u.full_name AS driver_name,
              COALESCE(NULLIF(TRIM(CONCAT_WS(' ', v.brand, v.model)), ''), u.car_model) AS car_model,
              COALESCE(v.plate_number, u.car_plate) AS car_plate,
              u.rating_avg AS driver_rating_avg, u.reviews_count AS driver_reviews_count
       FROM bookings b
       JOIN trips t ON t.id = b.trip_id
       JOIN users u ON u.id = t.driver_id
       LEFT JOIN vehicles v ON v.id = t.vehicle_id
       WHERE b.passenger_id = $1
       ORDER BY b.created_at DESC
       LIMIT $2 OFFSET $3`,
      [passengerId, limit, offset]
    );

    return {
      items: listRes.rows,
      total: Number(countRes.rows[0]?.total ?? 0),
    };
  },

  /** Incoming passenger requests for a trip — only visible to the trip's driver. */
  async listByTripForDriver(
    tripId: string,
    driverId: string
  ): Promise<Record<string, unknown>[]> {
    const tripRes = await query<{ driver_id: string }>(
      `SELECT driver_id FROM trips WHERE id = $1`,
      [tripId]
    );
    const trip = tripRes.rows[0];
    if (!trip) {
      throw new AppError(404, 'TRIP_NOT_FOUND', 'Рейс не найден');
    }
    if (trip.driver_id !== driverId) {
      throw new AppError(403, 'FORBIDDEN', 'Заявки доступны только водителю рейса');
    }
    const { rows } = await query<Record<string, unknown>>(
      `SELECT b.*,
              u.full_name AS passenger_name, u.phone AS passenger_phone,
              u.avatar_url AS passenger_avatar_url,
              u.rating_avg AS passenger_rating_avg,
              u.reviews_count AS passenger_reviews_count
       FROM bookings b
       JOIN users u ON u.id = b.passenger_id
       WHERE b.trip_id = $1
       ORDER BY b.created_at DESC`,
      [tripId]
    );
    return rows;
  },
};
