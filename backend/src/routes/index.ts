import { Router } from 'express';
import { query } from '../db/pool';
import authRoutes from './auth.routes';
import usersRoutes from './users.routes';
import tripsRoutes from './trips.routes';
import geoRoutes from './geo.routes';
import mediaRoutes from './media.routes';
import bookingsRoutes from './bookings.routes';
import reviewsRoutes from './reviews.routes';
import {
  chatsRouter,
  complaintsRouter,
  notificationsRouter,
  paymentMethodsRouter,
  savedRoutesRouter,
  vehiclesRouter,
} from './profile_extras.routes';

const router = Router();

router.get('/health', async (_req, res) => {
  let dbStatus: 'connected' | 'not_configured' | 'error' = 'not_configured';
  if (process.env.DATABASE_URL) {
    try {
      await query('SELECT 1');
      dbStatus = 'connected';
    } catch {
      dbStatus = 'error';
    }
  }

  res.status(200).json({
    ok: true,
    service: 'blablacar-ru-api',
    version: 'v1',
    db: dbStatus,
    timestamp: new Date().toISOString(),
  });
});

router.get('/config', (_req, res) => {
  // Публичный токен Mapbox (pk.*) — хранится в переменной окружения, не в git.
  res.status(200).json({
    ok: true,
    mapbox_token: process.env.MAPBOX_PUBLIC_TOKEN ?? '',
  });
});

router.use('/auth', authRoutes);
router.use('/users', usersRoutes);
router.use('/trips', tripsRoutes);
router.use('/geo', geoRoutes);
router.use('/media', mediaRoutes);
router.use('/bookings', bookingsRoutes);
router.use('/reviews', reviewsRoutes);
router.use('/vehicles', vehiclesRouter);
router.use('/saved-routes', savedRoutesRouter);
router.use('/complaints', complaintsRouter);
router.use('/notifications', notificationsRouter);
router.use('/payment-methods', paymentMethodsRouter);
router.use('/chats', chatsRouter);

export default router;
