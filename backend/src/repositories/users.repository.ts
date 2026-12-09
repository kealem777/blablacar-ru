import { query } from '../db/pool';

export interface UserRecord {
  id: string;
  phone: string;
  full_name: string | null;
  avatar_url: string | null;
  city: string | null;
  role: 'passenger' | 'driver' | 'both';
  status: 'active' | 'blocked' | 'pending_verification';
  car_model: string | null;
  car_plate: string | null;
  car_color: string | null;
  rating_avg: string | number;
  reviews_count: number;
  cancellations_30d: number;
  blocked_until: string | null;
  last_active_at: string | null;
  created_at: string;
  updated_at: string;
}

export interface LatestVehicleRow {
  brand: string;
  model: string;
  plate_number: string;
  color: string | null;
  photo_url: string | null;
}

export const usersRepository = {
  async findById(id: string): Promise<UserRecord | null> {
    const { rows } = await query<UserRecord>(
      `SELECT * FROM users WHERE id = $1 LIMIT 1`,
      [id]
    );
    return rows[0] ?? null;
  },

  async findByPhone(phone: string): Promise<UserRecord | null> {
    const { rows } = await query<UserRecord>(
      `SELECT * FROM users WHERE phone = $1 LIMIT 1`,
      [phone]
    );
    return rows[0] ?? null;
  },

  async upsertByPhone(phone: string): Promise<{ user: UserRecord; isNew: boolean }> {
    const existing = await this.findByPhone(phone);
    if (existing) {
      const { rows } = await query<UserRecord>(
        `UPDATE users SET last_active_at = now() WHERE id = $1 RETURNING *`,
        [existing.id]
      );
      return { user: rows[0], isNew: false };
    }

    const { rows } = await query<UserRecord>(
      `INSERT INTO users (phone, role, status, rating_avg, reviews_count)
       VALUES ($1, 'passenger', 'active', 5.0, 0)
       RETURNING *`,
      [phone]
    );
    return { user: rows[0], isNew: true };
  },

  async updateProfile(
    userId: string,
    fields: {
      full_name?: string | null;
      avatar_url?: string | null;
      city?: string | null;
      role?: 'passenger' | 'driver' | 'both';
      car_model?: string | null;
      car_plate?: string | null;
      car_color?: string | null;
    }
  ): Promise<UserRecord | null> {
    const sets: string[] = [];
    const values: unknown[] = [];
    let idx = 1;

    for (const [key, val] of Object.entries(fields)) {
      if (val !== undefined) {
        sets.push(`${key} = $${idx++}`);
        values.push(val);
      }
    }

    if (sets.length === 0) {
      return this.findById(userId);
    }

    values.push(userId);
    const { rows } = await query<UserRecord>(
      `UPDATE users SET ${sets.join(', ')}, last_active_at = now()
       WHERE id = $${idx}
       RETURNING *`,
      values
    );
    return rows[0] ?? null;
  },

  async updateStatus(
    userId: string,
    status: 'active' | 'blocked'
  ): Promise<UserRecord | null> {
    const { rows } = await query<UserRecord>(
      `UPDATE users SET status = $1 WHERE id = $2 RETURNING *`,
      [status, userId]
    );
    return rows[0] ?? null;
  },

  async listUsers(params: {
    search?: string;
    role?: string;
    status?: string;
    limit: number;
    offset: number;
  }): Promise<{ items: UserRecord[]; total: number }> {
    const conditions: string[] = [];
    const values: unknown[] = [];
    let idx = 1;

    if (params.search && params.search.trim().length > 0) {
      conditions.push(`(full_name ILIKE $${idx} OR phone ILIKE $${idx})`);
      values.push(`%${params.search.trim()}%`);
      idx++;
    }
    if (params.role) {
      conditions.push(`role = $${idx++}`);
      values.push(params.role);
    }
    if (params.status) {
      conditions.push(`status = $${idx++}`);
      values.push(params.status);
    }

    const where = conditions.length > 0 ? `WHERE ${conditions.join(' AND ')}` : '';

    const countRes = await query<{ total: string }>(
      `SELECT COUNT(*)::text AS total FROM users ${where}`,
      values
    );

    const listRes = await query<UserRecord>(
      `SELECT * FROM users ${where}
       ORDER BY created_at DESC
       LIMIT $${idx++} OFFSET $${idx++}`,
      [...values, params.limit, params.offset]
    );

    return {
      items: listRes.rows,
      total: Number(countRes.rows[0]?.total ?? 0),
    };
  },

  async findLatestVehicleByUserId(userId: string): Promise<LatestVehicleRow | null> {
    const { rows } = await query<LatestVehicleRow>(
      `SELECT brand, model, plate_number, color, photo_url
       FROM vehicles
       WHERE user_id = $1
       ORDER BY created_at DESC
       LIMIT 1`,
      [userId]
    );
    return rows[0] ?? null;
  },

  async countCompletedTrips(userId: string): Promise<number> {
    const { rows } = await query<{ cnt: string }>(
      `SELECT (
         (SELECT COUNT(*) FROM trips WHERE driver_id = $1 AND status = 'completed') +
         (SELECT COUNT(*) FROM bookings b
          JOIN trips t ON t.id = b.trip_id
          WHERE b.passenger_id = $1 AND b.status = 'confirmed' AND t.status = 'completed')
       )::text AS cnt`,
      [userId]
    );
    return Number(rows[0]?.cnt ?? 0);
  },
};
