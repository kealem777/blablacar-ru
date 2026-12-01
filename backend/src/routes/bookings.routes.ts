import { Router } from 'express';
import { z } from 'zod';
import { bookingsService } from '../services/bookings.service';
import {
  AuthenticatedRequest,
  requireAuth,
} from '../middleware/auth.middleware';
import { antiBotGuard } from '../middleware/antibot.middleware';

const router = Router();

const createBookingSchema = z.object({
  trip_id: z.string().uuid(),
  seats_count: z.number().int().min(1).max(10).default(1),
  is_parcel_only: z.boolean().default(false),
  parcel_size: z.enum(['S', 'M', 'L']).nullable().optional(),
  comment: z.string().max(250).nullable().optional(),
  website: z.string().optional(),
  _hp: z.string().optional(),
  honeypot: z.string().optional(),
});

const listQuerySchema = z.object({
  limit: z.coerce.number().int().min(1).max(100).default(20),
  offset: z.coerce.number().int().min(0).default(0),
});

const decisionSchema = z.object({
  decision: z.enum(['confirmed', 'rejected']),
});

// List current passenger's bookings
router.get('/', requireAuth, async (req: AuthenticatedRequest, res, next) => {
  try {
    const q = listQuerySchema.parse(req.query);
    const result = await bookingsService.listMyBookings(
      req.user!.id,
      q.limit,
      q.offset
    );
    res.status(200).json({ ok: true, data: result });
  } catch (err) {
    next(err);
  }
});

// Create booking (seat or parcel)
router.post(
  '/',
  requireAuth,
  antiBotGuard,
  async (req: AuthenticatedRequest, res, next) => {
    try {
      const body = createBookingSchema.parse(req.body);
      const booking = await bookingsService.createBooking(req.user!.id, body);
      res.status(201).json({ ok: true, data: booking });
    } catch (err) {
      next(err);
    }
  }
);

// 1-click stub payment: unpaid -> paid
router.post(
  '/:id/pay',
  requireAuth,
  async (req: AuthenticatedRequest, res, next) => {
    try {
      const booking = await bookingsService.payBooking(
        String(req.params.id),
        req.user!.id
      );
      res.status(200).json({ ok: true, data: booking });
    } catch (err) {
      next(err);
    }
  }
);

// Driver confirms or rejects booking inside DB transaction (updates seats_available)
router.patch(
  '/:id/decision',
  requireAuth,
  async (req: AuthenticatedRequest, res, next) => {
    try {
      const body = decisionSchema.parse(req.body);
      const booking = await bookingsService.driverDecide({
        bookingId: String(req.params.id),
        driverId: req.user!.id,
        decision: body.decision,
      });
      res.status(200).json({ ok: true, data: booking });
    } catch (err) {
      next(err);
    }
  }
);

// Convenience endpoints for confirm / reject
router.post(
  '/:id/confirm',
  requireAuth,
  async (req: AuthenticatedRequest, res, next) => {
    try {
      const booking = await bookingsService.driverDecide({
        bookingId: String(req.params.id),
        driverId: req.user!.id,
        decision: 'confirmed',
      });
      res.status(200).json({ ok: true, data: booking });
    } catch (err) {
      next(err);
    }
  }
);

router.post(
  '/:id/reject',
  requireAuth,
  async (req: AuthenticatedRequest, res, next) => {
    try {
      const booking = await bookingsService.driverDecide({
        bookingId: String(req.params.id),
        driverId: req.user!.id,
        decision: 'rejected',
      });
      res.status(200).json({ ok: true, data: booking });
    } catch (err) {
      next(err);
    }
  }
);

// Passenger cancels booking (restores seats_available & increments 30d counter)
router.post(
  '/:id/cancel',
  requireAuth,
  async (req: AuthenticatedRequest, res, next) => {
    try {
      const booking = await bookingsService.cancelBooking(
        String(req.params.id),
        req.user!.id
      );
      res.status(200).json({ ok: true, data: booking });
    } catch (err) {
      next(err);
    }
  }
);

export default router;
