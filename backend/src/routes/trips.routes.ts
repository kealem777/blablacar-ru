import { Router } from 'express';
import { z } from 'zod';
import { tripsService } from '../services/trips.service';
import { bookingsService } from '../services/bookings.service';
import {
  AuthenticatedRequest,
  requireAuth,
} from '../middleware/auth.middleware';
import { antiBotGuard } from '../middleware/antibot.middleware';

const router = Router();

const coordsSchema = z.object({
  lat: z.number().min(-90).max(90),
  lng: z.number().min(-180).max(180),
});

const stopGeoSchema = z.object({
  name: z.string().trim().min(1).max(150),
  place_id: z.string().trim().max(200).optional(),
  lat: z.number().min(-90).max(90),
  lng: z.number().min(-180).max(180),
});

const createTripSchema = z.object({
  vehicle_type: z.enum(['car', 'bus']).default('car'),
  vehicle_id: z.string().uuid().nullable().optional(),
  from_settlement: z.string().trim().min(2).max(150),
  to_settlement: z.string().trim().min(2).max(150),
  from_place_id: z.string().trim().min(2).max(200).optional(),
  to_place_id: z.string().trim().min(2).max(200).optional(),
  intermediate_stops: z.array(z.string().max(150)).max(15).optional(),
  stops_geo: z.array(stopGeoSchema).max(15).optional(),
  from_coords: coordsSchema,
  to_coords: coordsSchema,
  segment_prices: z.record(z.string(), z.number().min(0).max(100000)).optional(),
  departure_at: z.string().datetime({ offset: true }),
  arrival_at: z.string().datetime({ offset: true }).nullable().optional(),
  price_rub: z.number().int().min(0).max(100000),
  boarding_min_price_rub: z.number().int().min(0).max(100000).optional(),
  seats_total: z.number().int().min(1).max(60),
  allows_luggage: z.boolean().optional(),
  allows_pets: z.boolean().optional(),
  has_child_seat: z.boolean().optional(),
  allows_parcel: z.boolean().optional(),
  parcel_sizes: z.array(z.enum(['S', 'M', 'L'])).optional(),
  booking_mode: z.enum(['standard', 'instant']).default('standard'),
  website: z.string().optional(),
  _hp: z.string().optional(),
});

const searchTripsQuerySchema = z.object({
  from: z.string().max(150).optional(),
  to: z.string().max(150).optional(),
  from_place_id: z.string().max(200).optional(),
  from_lat: z.coerce.number().min(-90).max(90).optional(),
  from_lng: z.coerce.number().min(-180).max(180).optional(),
  to_place_id: z.string().max(200).optional(),
  to_lat: z.coerce.number().min(-90).max(90).optional(),
  to_lng: z.coerce.number().min(-180).max(180).optional(),
  radius_km: z.coerce.number().min(1).max(200).default(25),
  date: z.string().regex(/^\d{4}-\d{2}-\d{2}$/).optional(),
  seats: z.coerce.number().int().min(1).max(60).optional(),
  vehicle_type: z.enum(['car', 'bus']).optional(),
  driver_id: z.string().uuid().optional(),
  status: z.enum(['scheduled', 'in_progress', 'completed', 'cancelled']).optional(),
  limit: z.coerce.number().int().min(1).max(100).default(20),
  offset: z.coerce.number().int().min(0).default(0),
});

router.get('/', async (req, res, next) => {
  try {
    const q = searchTripsQuerySchema.parse(req.query);
    const result = await tripsService.searchTrips({
      from: q.from,
      to: q.to,
      fromPlaceId: q.from_place_id,
      fromLat: q.from_lat,
      fromLng: q.from_lng,
      toPlaceId: q.to_place_id,
      toLat: q.to_lat,
      toLng: q.to_lng,
      radiusKm: q.radius_km,
      date: q.date,
      seats: q.seats,
      vehicleType: q.vehicle_type,
      driverId: q.driver_id,
      status: q.status,
      limit: q.limit,
      offset: q.offset,
    });
    res.status(200).json({ ok: true, data: result });
  } catch (err) {
    next(err);
  }
});

router.get('/:id', async (req, res, next) => {
  try {
    const trip = await tripsService.getTripById(req.params.id);
    res.status(200).json({ ok: true, data: trip });
  } catch (err) {
    next(err);
  }
});

// Driver: incoming passenger requests for own trip
router.get(
  '/:id/bookings',
  requireAuth,
  async (req: AuthenticatedRequest, res, next) => {
    try {
      const result = await bookingsService.listTripBookingsForDriver(
        String(req.params.id),
        req.user!.id
      );
      res.status(200).json({ ok: true, data: result });
    } catch (err) {
      next(err);
    }
  }
);

router.post(
  '/',
  requireAuth,
  antiBotGuard,
  async (req: AuthenticatedRequest, res, next) => {
    try {
      const body = createTripSchema.parse(req.body);
      const created = await tripsService.createTrip(req.user!.id, body);
      res.status(201).json({ ok: true, data: created });
    } catch (err) {
      next(err);
    }
  }
);

router.patch(
  '/:id/cancel',
  requireAuth,
  async (req: AuthenticatedRequest, res, next) => {
    try {
      const updated = await tripsService.cancelTrip(
        String(req.params.id),
        req.user!.id
      );
      res.status(200).json({ ok: true, data: updated });
    } catch (err) {
      next(err);
    }
  }
);

export default router;
