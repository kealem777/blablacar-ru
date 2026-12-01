import { Router } from 'express';
import { z } from 'zod';
import { reviewsService } from '../services/reviews.service';
import {
  AuthenticatedRequest,
  requireAuth,
} from '../middleware/auth.middleware';

const router = Router();

const createReviewSchema = z.object({
  trip_id: z.string().uuid(),
  target_user_id: z.string().uuid(),
  rating: z.number().int().min(1).max(5),
  comment: z.string().max(500).nullable().optional(),
});

const listReviewsQuerySchema = z.object({
  limit: z.coerce.number().int().min(1).max(100).default(20),
  offset: z.coerce.number().int().min(0).default(0),
});

router.post('/', requireAuth, async (req: AuthenticatedRequest, res, next) => {
  try {
    const body = createReviewSchema.parse(req.body);
    const review = await reviewsService.createReview(req.user!.id, body);
    res.status(201).json({ ok: true, data: review });
  } catch (err) {
    next(err);
  }
});

router.get('/user/:userId', async (req, res, next) => {
  try {
    const q = listReviewsQuerySchema.parse(req.query);
    const result = await reviewsService.listUserReviews(
      req.params.userId,
      q.limit,
      q.offset
    );
    res.status(200).json({ ok: true, data: result });
  } catch (err) {
    next(err);
  }
});

export default router;
