import { query } from '../db/pool';

export interface ReviewRecord {
  id: string;
  trip_id: string;
  author_id: string;
  target_user_id: string;
  rating: number;
  comment: string | null;
  created_at: string;
}

export const reviewsRepository = {
  async create(input: {
    tripId: string;
    authorId: string;
    targetUserId: string;
    rating: number;
    comment: string | null;
  }): Promise<ReviewRecord> {
    // DB trigger `trg_reviews_recalc_rating` automatically recalculates
    // `users.rating_avg` and `users.reviews_count` on insert!
    const { rows } = await query<ReviewRecord>(
      `INSERT INTO reviews (trip_id, author_id, target_user_id, rating, comment)
       VALUES ($1, $2, $3, $4, $5)
       RETURNING *`,
      [
        input.tripId,
        input.authorId,
        input.targetUserId,
        input.rating,
        input.comment,
      ]
    );
    return rows[0];
  },

  async listByTargetUser(
    targetUserId: string,
    limit: number,
    offset: number
  ): Promise<{ items: Record<string, unknown>[]; total: number }> {
    const countRes = await query<{ total: string }>(
      `SELECT COUNT(*)::text AS total FROM reviews WHERE target_user_id = $1`,
      [targetUserId]
    );
    const listRes = await query<Record<string, unknown>>(
      `SELECT r.*, u.full_name AS author_name, u.avatar_url AS author_avatar_url
       FROM reviews r
       JOIN users u ON u.id = r.author_id
       WHERE r.target_user_id = $1
       ORDER BY r.created_at DESC
       LIMIT $2 OFFSET $3`,
      [targetUserId, limit, offset]
    );
    return {
      items: listRes.rows,
      total: Number(countRes.rows[0]?.total ?? 0),
    };
  },
};
