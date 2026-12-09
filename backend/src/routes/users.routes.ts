import { Router } from 'express';
import { z } from 'zod';
import { usersService } from '../services/users.service';
import {
  AuthenticatedRequest,
  requireAuth,
} from '../middleware/auth.middleware';

const router = Router();

const updateMeSchema = z.object({
  full_name: z.string().min(1).max(120).optional(),
  avatar_url: z
    .string()
    .trim()
    .max(500)
    .refine(
      (val) => val.startsWith('/api/v1/media/') || /^https?:\/\/.+/i.test(val),
      'Некорректная ссылка на фото'
    )
    .nullable()
    .optional(),
  city: z.string().trim().max(120).nullable().optional(),
  role: z.enum(['passenger', 'driver', 'both']).optional(),
  car_model: z.string().max(100).nullable().optional(),
  car_plate: z.string().max(20).nullable().optional(),
  car_color: z.string().max(40).nullable().optional(),
});

const listUsersQuerySchema = z.object({
  search: z.string().max(120).optional(),
  role: z.enum(['passenger', 'driver', 'both']).optional(),
  status: z.enum(['active', 'blocked', 'pending_verification']).optional(),
  limit: z.coerce.number().int().min(1).max(100).default(20),
  offset: z.coerce.number().int().min(0).default(0),
});

const updateStatusSchema = z.object({
  status: z.enum(['active', 'blocked']),
});

// Own profile
router.get('/me', requireAuth, async (req: AuthenticatedRequest, res, next) => {
  try {
    const profile = await usersService.getMe(req.user!.id);
    res.status(200).json({ ok: true, data: profile });
  } catch (err) {
    next(err);
  }
});

router.patch('/me', requireAuth, async (req: AuthenticatedRequest, res, next) => {
  try {
    const body = updateMeSchema.parse(req.body);
    const updated = await usersService.updateMe(req.user!.id, body);
    res.status(200).json({ ok: true, data: updated });
  } catch (err) {
    next(err);
  }
});

// User registry / search (paginated)
router.get('/', requireAuth, async (req, res, next) => {
  try {
    const q = listUsersQuerySchema.parse(req.query);
    const result = await usersService.listUsers(q);
    res.status(200).json({ ok: true, data: result });
  } catch (err) {
    next(err);
  }
});

// Public user card (includes "5 звезд, нет отзывов" when reviews_count == 0)
router.get('/:id', async (req, res, next) => {
  try {
    const profile = await usersService.getPublicProfile(req.params.id);
    res.status(200).json({ ok: true, data: profile });
  } catch (err) {
    next(err);
  }
});

// Moderation: block / unblock spam account
router.patch('/:id/status', requireAuth, async (req, res, next) => {
  try {
    const body = updateStatusSchema.parse(req.body);
    const updated = await usersService.setUserStatus(
      String(req.params.id),
      body.status
    );
    res.status(200).json({ ok: true, data: updated });
  } catch (err) {
    next(err);
  }
});

export default router;
