import { reviewsRepository } from '../repositories/reviews.repository';
import { AppError } from '../utils/appError';
import { sanitizeText } from '../utils/sanitize';

export const reviewsService = {
  async createReview(
    authorId: string,
    payload: {
      trip_id: string;
      target_user_id: string;
      rating: number;
      comment?: string | null;
    }
  ) {
    if (authorId === payload.target_user_id) {
      throw new AppError(400, 'SELF_REVIEW', 'Нельзя оставить отзыв самому себе');
    }

    return reviewsRepository.create({
      tripId: payload.trip_id,
      authorId,
      targetUserId: payload.target_user_id,
      rating: payload.rating,
      comment: sanitizeText(payload.comment, 500),
    });
  },

  async listUserReviews(targetUserId: string, limit: number, offset: number) {
    const { items, total } = await reviewsRepository.listByTargetUser(
      targetUserId,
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
