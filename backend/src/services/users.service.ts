import { usersRepository, UserRecord } from '../repositories/users.repository';
import { AppError } from '../utils/appError';
import { formatRatingDisplay, sanitizeText } from '../utils/sanitize';

const CANONICAL_SEED_USER_IDS = new Set([
  '11111111-1111-1111-1111-111111111101', // Виктор Орлов
  '11111111-1111-1111-1111-111111111102', // Алексей Морозов
  '11111111-1111-1111-1111-111111111103', // Анастасия Смирнова
]);

function serializeUser(user: UserRecord, includePrivate = false, completedTripsCount?: number) {
  const ratingInfo = formatRatingDisplay(
    Number(user.rating_avg),
    user.reviews_count
  );

  return {
    id: user.id,
    ...(includePrivate ? { phone: user.phone } : {}),
    full_name: user.full_name,
    avatar_url: user.avatar_url,
    role: user.role,
    status: user.status,
    car_model: user.car_model,
    car_plate: user.car_plate,
    car_color: user.car_color,
    ...ratingInfo,
    ...(completedTripsCount !== undefined
      ? { completed_trips_count: completedTripsCount }
      : {}),
    ...(includePrivate
      ? {
          cancellations_30d: user.cancellations_30d,
          created_at: user.created_at,
          last_active_at: user.last_active_at,
        }
      : { created_at: user.created_at }),
  };
}

export const usersService = {
  async getMe(userId: string) {
    const user = await usersRepository.findById(userId);
    if (!user) {
      throw new AppError(404, 'USER_NOT_FOUND', 'Пользователь не найден');
    }
    const completedTrips = await usersRepository.countCompletedTrips(userId);
    return serializeUser(user, true, completedTrips);
  },

  async updateMe(
    userId: string,
    payload: {
      full_name?: string;
      avatar_url?: string | null;
      role?: 'passenger' | 'driver' | 'both';
      car_model?: string | null;
      car_plate?: string | null;
      car_color?: string | null;
    }
  ) {
    const isCanonicalSeed = CANONICAL_SEED_USER_IDS.has(userId);
    const updated = await usersRepository.updateProfile(userId, {
      full_name:
        !isCanonicalSeed && payload.full_name !== undefined
          ? sanitizeText(payload.full_name, 120)
          : undefined,
      avatar_url:
        payload.avatar_url !== undefined
          ? sanitizeText(payload.avatar_url, 500)
          : undefined,
      role: payload.role,
      car_model:
        payload.car_model !== undefined
          ? sanitizeText(payload.car_model, 100)
          : undefined,
      car_plate:
        payload.car_plate !== undefined
          ? sanitizeText(payload.car_plate, 20)
          : undefined,
      car_color:
        payload.car_color !== undefined
          ? sanitizeText(payload.car_color, 40)
          : undefined,
    });

    if (!updated) {
      throw new AppError(404, 'USER_NOT_FOUND', 'Пользователь не найден');
    }
    const completedTrips = await usersRepository.countCompletedTrips(userId);
    return serializeUser(updated, true, completedTrips);
  },

  async getPublicProfile(userId: string) {
    const user = await usersRepository.findById(userId);
    if (!user) {
      throw new AppError(404, 'USER_NOT_FOUND', 'Пользователь не найден');
    }
    const completedTrips = await usersRepository.countCompletedTrips(userId);
    return serializeUser(user, false, completedTrips);
  },

  async listUsers(params: {
    search?: string;
    role?: string;
    status?: string;
    limit: number;
    offset: number;
  }) {
    const { items, total } = await usersRepository.listUsers(params);
    return {
      items: items.map((u) => serializeUser(u, true)),
      pagination: {
        total,
        limit: params.limit,
        offset: params.offset,
        has_more: params.offset + items.length < total,
      },
    };
  },

  async setUserStatus(userId: string, status: 'active' | 'blocked') {
    const updated = await usersRepository.updateStatus(userId, status);
    if (!updated) {
      throw new AppError(404, 'USER_NOT_FOUND', 'Пользователь не найден');
    }
    return serializeUser(updated, true);
  },
};
