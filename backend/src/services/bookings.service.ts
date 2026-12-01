import { bookingsRepository } from '../repositories/bookings.repository';
import { AppError } from '../utils/appError';
import { sanitizeText } from '../utils/sanitize';

const MAX_ACTIVE_UNPAID_BOOKINGS = 3;

export const bookingsService = {
  async createBooking(
    passengerId: string,
    payload: {
      trip_id: string;
      seats_count?: number;
      is_parcel_only?: boolean;
      parcel_size?: 'S' | 'M' | 'L' | null;
      comment?: string | null;
    }
  ) {
    // Anti-spam limit per TZ v1.1: max 3 concurrent active unpaid bookings per passenger
    const unpaidCount =
      await bookingsRepository.countActiveUnpaidByPassenger(passengerId);
    if (unpaidCount >= MAX_ACTIVE_UNPAID_BOOKINGS) {
      throw new AppError(
        429,
        'MAX_UNPAID_BOOKINGS_REACHED',
        `Достигнут лимит активных неоплаченных броней (максимум ${MAX_ACTIVE_UNPAID_BOOKINGS}). Оплатите или отмените существующие брони.`
      );
    }

    return bookingsRepository.createBooking({
      tripId: payload.trip_id,
      passengerId,
      seatsCount: payload.seats_count ?? 1,
      isParcelOnly: payload.is_parcel_only ?? false,
      parcelSize: payload.parcel_size ?? null,
      comment: sanitizeText(payload.comment, 250),
    });
  },

  async payBooking(bookingId: string, passengerId: string) {
    // Stub 1-click payment per TZ v1.1: immediately transitions unpaid -> paid
    return bookingsRepository.markPaid(bookingId, passengerId);
  },

  async driverDecide(params: {
    bookingId: string;
    driverId: string;
    decision: 'confirmed' | 'rejected';
  }) {
    return bookingsRepository.driverDecide(params);
  },

  async cancelBooking(bookingId: string, passengerId: string) {
    return bookingsRepository.cancelByPassenger(bookingId, passengerId);
  },

  async listTripBookingsForDriver(tripId: string, driverId: string) {
    const items = await bookingsRepository.listByTripForDriver(tripId, driverId);
    return { items };
  },

  async listMyBookings(passengerId: string, limit: number, offset: number) {
    const { items, total } = await bookingsRepository.listByPassenger(
      passengerId,
      limit,
      offset
    );
    return {
      items,
      pagination: {
        total,
        limit,
        offset,
        has_more: offset + items.length < total,
      },
    };
  },
};
