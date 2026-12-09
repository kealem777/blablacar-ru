import { randomUUID } from 'crypto';
import { Request, Response, NextFunction, Router } from 'express';
import { z } from 'zod';
import { query, withTransaction } from '../db/pool';
import { antiBotGuard } from '../middleware/antibot.middleware';
import { AuthenticatedRequest, requireAuth } from '../middleware/auth.middleware';
import { AppError } from '../utils/appError';
import { sanitizeText } from '../utils/sanitize';

const uuidParamSchema = z.object({
  id: z.string().uuid('Некорректный идентификатор'),
});

const tripIdParamSchema = z.object({
  tripId: z.string().uuid('Некорректный идентификатор поездки'),
});

function parseBody<T>(schema: z.ZodType<T>, req: Request): T {
  const parsed = schema.safeParse(req.body);
  if (!parsed.success) {
    throw new AppError(
      400,
      'VALIDATION_ERROR',
      parsed.error.issues[0]?.message ?? 'Некорректные данные запроса',
      parsed.error.issues
    );
  }
  return parsed.data;
}

function parseUuidParam(req: Request): string {
  const parsed = uuidParamSchema.safeParse(req.params);
  if (!parsed.success) {
    throw new AppError(400, 'VALIDATION_ERROR', parsed.error.issues[0]?.message ?? 'Некорректный ID');
  }
  return parsed.data.id;
}

function parseTripIdParam(req: Request): string {
  const parsed = tripIdParamSchema.safeParse(req.params);
  if (!parsed.success) {
    throw new AppError(400, 'VALIDATION_ERROR', parsed.error.issues[0]?.message ?? 'Некорректный ID поездки');
  }
  return parsed.data.tripId;
}

// ============================================================================
// 1. VEHICLES (/api/v1/vehicles)
// ============================================================================
const VALID_MEDIA_URL_RE = /^(\/api\/v1\/media\/[0-9a-f-]+|https?:\/\/.+)$/i;

function normalizeMediaUrl(raw?: string | null): string | null {
  if (!raw) return null;
  const trimmed = raw.trim();
  if (!trimmed || trimmed.startsWith('local://') || !VALID_MEDIA_URL_RE.test(trimmed)) {
    return null;
  }
  return sanitizeText(trimmed, 2048);
}

async function syncUserPrimaryVehicle(userId: string): Promise<void> {
  const { rows } = await query<{
    brand: string;
    model: string;
    plate_number: string;
    color: string | null;
  }>(
    `SELECT brand, model, plate_number, color
     FROM vehicles
     WHERE user_id = $1
     ORDER BY created_at DESC
     LIMIT 1`,
    [userId]
  );

  const latest = rows[0];
  if (latest) {
    const fullModel = `${latest.brand} ${latest.model}`.trim();
    await query(
      `UPDATE users
       SET car_model = $1, car_plate = $2, car_color = $3
       WHERE id = $4`,
      [fullModel, latest.plate_number, latest.color ?? null, userId]
    );
  } else {
    await query(
      `UPDATE users
       SET car_model = NULL, car_plate = NULL, car_color = NULL
       WHERE id = $1`,
      [userId]
    );
  }
}

const createVehicleSchema = z.object({
  brand: z.string().trim().min(1, 'Укажите марку ТС').max(80),
  model: z.string().trim().min(1, 'Укажите модель ТС').max(80),
  vehicle_type: z.enum(['car', 'bus']).default('car'),
  plate_number: z.string().trim().min(2, 'Укажите госномер ТС').max(20),
  color: z.string().trim().max(50).optional().nullable(),
  seats_count: z.coerce.number().int().min(1).max(60).default(4),
  photo_url: z.string().trim().max(2048).optional().nullable(),
  sts_document_url: z.string().trim().max(2048).optional().nullable(),
});

const updateVehicleSchema = z.object({
  brand: z.string().trim().min(1, 'Укажите марку ТС').max(80).optional(),
  model: z.string().trim().min(1, 'Укажите модель ТС').max(80).optional(),
  vehicle_type: z.enum(['car', 'bus']).optional(),
  plate_number: z.string().trim().min(2, 'Укажите госномер ТС').max(20).optional(),
  color: z.string().trim().max(50).optional().nullable(),
  seats_count: z.coerce.number().int().min(1).max(60).optional(),
  photo_url: z.string().trim().max(2048).optional().nullable(),
  sts_document_url: z.string().trim().max(2048).optional().nullable(),
});

export const vehiclesRouter = Router();

vehiclesRouter.get('/', requireAuth, async (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
  try {
    const { rows } = await query(
      `SELECT id, user_id, brand, model, vehicle_type, plate_number, color, seats_count,
              photo_url, sts_document_url, is_verified, created_at, updated_at
       FROM vehicles
       WHERE user_id = $1
       ORDER BY created_at DESC`,
      [req.user!.id]
    );
    res.json({ ok: true, data: { vehicles: rows } });
  } catch (err) {
    next(err);
  }
});

vehiclesRouter.post('/', requireAuth, antiBotGuard, async (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
  try {
    const data = parseBody(createVehicleSchema, req);
    const { rows } = await query(
      `INSERT INTO vehicles (user_id, brand, model, vehicle_type, plate_number, color, seats_count, photo_url, sts_document_url)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
       RETURNING id, user_id, brand, model, vehicle_type, plate_number, color, seats_count,
                 photo_url, sts_document_url, is_verified, created_at, updated_at`,
      [
        req.user!.id,
        sanitizeText(data.brand, 80) ?? data.brand,
        sanitizeText(data.model, 80) ?? data.model,
        data.vehicle_type,
        (sanitizeText(data.plate_number, 20) ?? data.plate_number).toUpperCase(),
        data.color ? sanitizeText(data.color, 50) : null,
        data.seats_count,
        normalizeMediaUrl(data.photo_url),
        normalizeMediaUrl(data.sts_document_url),
      ]
    );
    await syncUserPrimaryVehicle(req.user!.id);
    res.status(201).json({ ok: true, data: { vehicle: rows[0] } });
  } catch (err) {
    next(err);
  }
});

vehiclesRouter.patch('/:id', requireAuth, antiBotGuard, async (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
  try {
    const id = parseUuidParam(req);
    const data = parseBody(updateVehicleSchema, req);

    const sets: string[] = [];
    const values: unknown[] = [];
    let idx = 1;

    if (data.brand !== undefined) {
      sets.push(`brand = $${idx++}`);
      values.push(sanitizeText(data.brand, 80) ?? data.brand);
    }
    if (data.model !== undefined) {
      sets.push(`model = $${idx++}`);
      values.push(sanitizeText(data.model, 80) ?? data.model);
    }
    if (data.vehicle_type !== undefined) {
      sets.push(`vehicle_type = $${idx++}`);
      values.push(data.vehicle_type);
    }
    if (data.plate_number !== undefined) {
      sets.push(`plate_number = $${idx++}`);
      values.push((sanitizeText(data.plate_number, 20) ?? data.plate_number).toUpperCase());
    }
    if (data.color !== undefined) {
      sets.push(`color = $${idx++}`);
      values.push(data.color ? sanitizeText(data.color, 50) : null);
    }
    if (data.seats_count !== undefined) {
      sets.push(`seats_count = $${idx++}`);
      values.push(data.seats_count);
    }
    if (data.photo_url !== undefined) {
      sets.push(`photo_url = $${idx++}`);
      values.push(normalizeMediaUrl(data.photo_url));
    }
    if (data.sts_document_url !== undefined) {
      sets.push(`sts_document_url = $${idx++}`);
      values.push(normalizeMediaUrl(data.sts_document_url));
    }

    if (sets.length === 0) {
      throw new AppError(400, 'VALIDATION_ERROR', 'Нет полей для обновления');
    }

    sets.push('updated_at = now()');
    values.push(id, req.user!.id);

    const { rows } = await query(
      `UPDATE vehicles
       SET ${sets.join(', ')}
       WHERE id = $${idx++} AND user_id = $${idx}
       RETURNING id, user_id, brand, model, vehicle_type, plate_number, color, seats_count,
                 photo_url, sts_document_url, is_verified, created_at, updated_at`,
      values
    );

    if (!rows[0]) {
      throw new AppError(404, 'VEHICLE_NOT_FOUND', 'Транспортное средство не найдено');
    }

    await syncUserPrimaryVehicle(req.user!.id);
    res.json({ ok: true, data: { vehicle: rows[0] } });
  } catch (err) {
    next(err);
  }
});

vehiclesRouter.delete('/:id', requireAuth, antiBotGuard, async (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
  try {
    const id = parseUuidParam(req);
    const { rows } = await query(
      'DELETE FROM vehicles WHERE id = $1 AND user_id = $2 RETURNING id',
      [id, req.user!.id]
    );
    if (!rows[0]) {
      throw new AppError(404, 'VEHICLE_NOT_FOUND', 'Транспортное средство не найдено');
    }
    await syncUserPrimaryVehicle(req.user!.id);
    res.json({ ok: true, data: { deleted_id: rows[0].id } });
  } catch (err) {
    next(err);
  }
});

// ============================================================================
// 2. SAVED ROUTES (/api/v1/saved-routes)
// ============================================================================
const coordsSchema = z
  .object({
    lat: z.number().min(-90).max(90),
    lng: z.number().min(-180).max(180),
  })
  .optional()
  .nullable();

const createSavedRouteSchema = z.object({
  title: z.string().trim().min(1, 'Укажите название маршрута').max(120),
  from_settlement: z.string().trim().min(1, 'Укажите город отправления').max(150),
  to_settlement: z.string().trim().min(1, 'Укажите город назначения').max(150),
  from_coords: coordsSchema,
  to_coords: coordsSchema,
});

export const savedRoutesRouter = Router();

savedRoutesRouter.get('/', requireAuth, async (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
  try {
    const { rows } = await query(
      `SELECT id, user_id, title, from_settlement, to_settlement, from_coords, to_coords, created_at
       FROM saved_routes
       WHERE user_id = $1
       ORDER BY created_at DESC`,
      [req.user!.id]
    );
    res.json({ ok: true, data: { routes: rows } });
  } catch (err) {
    next(err);
  }
});

savedRoutesRouter.post('/', requireAuth, antiBotGuard, async (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
  try {
    const data = parseBody(createSavedRouteSchema, req);
    const { rows } = await query(
      `INSERT INTO saved_routes (user_id, title, from_settlement, to_settlement, from_coords, to_coords)
       VALUES ($1, $2, $3, $4, $5, $6)
       RETURNING id, user_id, title, from_settlement, to_settlement, from_coords, to_coords, created_at`,
      [
        req.user!.id,
        sanitizeText(data.title, 120) ?? data.title,
        sanitizeText(data.from_settlement, 150) ?? data.from_settlement,
        sanitizeText(data.to_settlement, 150) ?? data.to_settlement,
        data.from_coords ? JSON.stringify(data.from_coords) : null,
        data.to_coords ? JSON.stringify(data.to_coords) : null,
      ]
    );
    res.status(201).json({ ok: true, data: { route: rows[0] } });
  } catch (err) {
    next(err);
  }
});

savedRoutesRouter.delete('/:id', requireAuth, antiBotGuard, async (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
  try {
    const id = parseUuidParam(req);
    const { rows } = await query(
      'DELETE FROM saved_routes WHERE id = $1 AND user_id = $2 RETURNING id',
      [id, req.user!.id]
    );
    if (!rows[0]) {
      throw new AppError(404, 'ROUTE_NOT_FOUND', 'Сохранённый маршрут не найден');
    }
    res.json({ ok: true, data: { deleted_id: rows[0].id } });
  } catch (err) {
    next(err);
  }
});

// ============================================================================
// 3. COMPLAINTS (/api/v1/complaints)
// ============================================================================
const createComplaintSchema = z.object({
  category: z.string().trim().min(2, 'Выберите категорию обращения').max(80),
  description: z.string().trim().min(5, 'Опишите проблему подробнее (минимум 5 символов)').max(2000),
  target_user_id: z.string().uuid().optional().nullable(),
  trip_id: z.string().uuid().optional().nullable(),
});

export const complaintsRouter = Router();

complaintsRouter.get('/', requireAuth, async (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
  try {
    const { rows } = await query(
      `SELECT id, author_id, target_user_id, trip_id, category, description, status, created_at, updated_at
       FROM complaints
       WHERE author_id = $1
       ORDER BY created_at DESC`,
      [req.user!.id]
    );
    res.json({ ok: true, data: { complaints: rows } });
  } catch (err) {
    next(err);
  }
});

complaintsRouter.post('/', requireAuth, antiBotGuard, async (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
  try {
    const data = parseBody(createComplaintSchema, req);
    const { rows } = await query(
      `INSERT INTO complaints (author_id, target_user_id, trip_id, category, description)
       VALUES ($1, $2, $3, $4, $5)
       RETURNING id, author_id, target_user_id, trip_id, category, description, status, created_at, updated_at`,
      [
        req.user!.id,
        data.target_user_id ?? null,
        data.trip_id ?? null,
        sanitizeText(data.category, 80) ?? data.category,
        sanitizeText(data.description, 2000) ?? data.description,
      ]
    );
    res.status(201).json({ ok: true, data: { complaint: rows[0] } });
  } catch (err) {
    next(err);
  }
});

// ============================================================================
// 4. NOTIFICATION PREFERENCES (/api/v1/notifications)
// ============================================================================
const updateNotificationPrefsSchema = z.object({
  push_enabled: z.boolean().optional(),
  bookings_enabled: z.boolean().optional(),
  chat_enabled: z.boolean().optional(),
  payments_enabled: z.boolean().optional(),
  promo_enabled: z.boolean().optional(),
});

export const notificationsRouter = Router();

notificationsRouter.get('/preferences', requireAuth, async (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
  try {
    const { rows } = await query(
      `SELECT user_id, push_enabled, bookings_enabled, chat_enabled, payments_enabled, promo_enabled, updated_at
       FROM notification_preferences
       WHERE user_id = $1
       LIMIT 1`,
      [req.user!.id]
    );

    const preferences = rows[0] ?? {
      user_id: req.user!.id,
      push_enabled: true,
      bookings_enabled: true,
      chat_enabled: true,
      payments_enabled: true,
      promo_enabled: false,
      updated_at: null,
    };

    res.json({ ok: true, data: { preferences } });
  } catch (err) {
    next(err);
  }
});

notificationsRouter.put('/preferences', requireAuth, antiBotGuard, async (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
  try {
    const data = parseBody(updateNotificationPrefsSchema, req);
    const { rows } = await query(
      `INSERT INTO notification_preferences (
         user_id, push_enabled, bookings_enabled, chat_enabled, payments_enabled, promo_enabled
       )
       VALUES (
         $1,
         COALESCE($2, true),
         COALESCE($3, true),
         COALESCE($4, true),
         COALESCE($5, true),
         COALESCE($6, false)
       )
       ON CONFLICT (user_id) DO UPDATE SET
         push_enabled = COALESCE($2, notification_preferences.push_enabled),
         bookings_enabled = COALESCE($3, notification_preferences.bookings_enabled),
         chat_enabled = COALESCE($4, notification_preferences.chat_enabled),
         payments_enabled = COALESCE($5, notification_preferences.payments_enabled),
         promo_enabled = COALESCE($6, notification_preferences.promo_enabled)
       RETURNING user_id, push_enabled, bookings_enabled, chat_enabled, payments_enabled, promo_enabled, updated_at`,
      [
        req.user!.id,
        data.push_enabled ?? null,
        data.bookings_enabled ?? null,
        data.chat_enabled ?? null,
        data.payments_enabled ?? null,
        data.promo_enabled ?? null,
      ]
    );
    res.json({ ok: true, data: { preferences: rows[0] } });
  } catch (err) {
    next(err);
  }
});

// ============================================================================
// 5. PAYMENT METHODS (/api/v1/payment-methods) - Tokenized only, zero PAN
// ============================================================================
const createPaymentMethodSchema = z.object({
  provider: z.enum(['yookassa', 'sbp', 'tinkoff', 'cloudpayments']).default('yookassa'),
  method_type: z.enum(['card', 'sbp']).default('card'),
  card_brand: z.string().trim().max(20).optional().nullable(),
  card_last4: z.string().trim().regex(/^\d{4}$/, 'Укажите последние 4 цифры карты').optional().nullable(),
  expiry_mm_yy: z.string().trim().regex(/^\d{2}\/\d{2}$/, 'Формат срока: ММ/ГГ').optional().nullable(),
  is_default: z.boolean().optional(),
});

const safePaymentMethodColumns =
  'id, user_id, provider, method_type, card_brand, card_last4, expiry_mm_yy, is_default, created_at';

export const paymentMethodsRouter = Router();

paymentMethodsRouter.get('/', requireAuth, async (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
  try {
    const { rows } = await query(
      `SELECT ${safePaymentMethodColumns}
       FROM payment_methods
       WHERE user_id = $1
       ORDER BY is_default DESC, created_at DESC`,
      [req.user!.id]
    );
    res.json({ ok: true, data: { payment_methods: rows } });
  } catch (err) {
    next(err);
  }
});

paymentMethodsRouter.post('/', requireAuth, antiBotGuard, async (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
  try {
    const data = parseBody(createPaymentMethodSchema, req);
    if (data.method_type === 'card' && (!data.card_last4 || !data.expiry_mm_yy)) {
      throw new AppError(400, 'VALIDATION_ERROR', 'Для банковской карты укажите последние 4 цифры и срок действия');
    }

    const paymentMethod = await withTransaction(async (client) => {
      const existingRes = await client.query<{ cnt: string }>(
        'SELECT COUNT(*)::text AS cnt FROM payment_methods WHERE user_id = $1',
        [req.user!.id]
      );
      const isFirst = Number(existingRes.rows[0]?.cnt ?? '0') === 0;
      const shouldBeDefault = data.is_default === true || isFirst;

      if (shouldBeDefault) {
        await client.query(
          'UPDATE payment_methods SET is_default = false WHERE user_id = $1 AND is_default = true',
          [req.user!.id]
        );
      }

      const token = `tok_${randomUUID().replace(/-/g, '')}`;
      const inserted = await client.query(
        `INSERT INTO payment_methods (
           user_id, provider, payment_token, method_type, card_brand, card_last4, expiry_mm_yy, is_default
         )
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
         RETURNING ${safePaymentMethodColumns}`,
        [
          req.user!.id,
          data.provider,
          token,
          data.method_type,
          data.card_brand ? sanitizeText(data.card_brand, 20) : (data.method_type === 'sbp' ? 'СБП' : 'МИР'),
          data.card_last4 ?? null,
          data.expiry_mm_yy ?? null,
          shouldBeDefault,
        ]
      );
      return inserted.rows[0];
    });

    res.status(201).json({ ok: true, data: { payment_method: paymentMethod } });
  } catch (err) {
    next(err);
  }
});

paymentMethodsRouter.patch('/:id/default', requireAuth, antiBotGuard, async (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
  try {
    const id = parseUuidParam(req);
    const updated = await withTransaction(async (client) => {
      const ownerRes = await client.query(
        'SELECT id FROM payment_methods WHERE id = $1 AND user_id = $2',
        [id, req.user!.id]
      );
      if (!ownerRes.rows[0]) {
        throw new AppError(404, 'PAYMENT_METHOD_NOT_FOUND', 'Способ оплаты не найден');
      }

      await client.query(
        'UPDATE payment_methods SET is_default = false WHERE user_id = $1 AND is_default = true',
        [req.user!.id]
      );
      const resRow = await client.query(
        `UPDATE payment_methods SET is_default = true WHERE id = $1 AND user_id = $2
         RETURNING ${safePaymentMethodColumns}`,
        [id, req.user!.id]
      );
      return resRow.rows[0];
    });

    res.json({ ok: true, data: { payment_method: updated } });
  } catch (err) {
    next(err);
  }
});

paymentMethodsRouter.delete('/:id', requireAuth, antiBotGuard, async (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
  try {
    const id = parseUuidParam(req);
    await withTransaction(async (client) => {
      const deleted = await client.query<{ id: string; is_default: boolean }>(
        'DELETE FROM payment_methods WHERE id = $1 AND user_id = $2 RETURNING id, is_default',
        [id, req.user!.id]
      );
      if (!deleted.rows[0]) {
        throw new AppError(404, 'PAYMENT_METHOD_NOT_FOUND', 'Способ оплаты не найден');
      }

      if (deleted.rows[0].is_default) {
        await client.query(
          `UPDATE payment_methods
           SET is_default = true
           WHERE id = (
             SELECT id FROM payment_methods
             WHERE user_id = $1
             ORDER BY created_at DESC
             LIMIT 1
           )`,
          [req.user!.id]
        );
      }
    });

    res.json({ ok: true, data: { deleted_id: id } });
  } catch (err) {
    next(err);
  }
});

// ============================================================================
// 6. CHATS (/api/v1/chats)
// ============================================================================
const createChatMessageSchema = z.object({
  recipient_id: z.string().uuid('Укажите корректного получателя'),
  body: z.string().trim().min(1, 'Введите текст сообщения').max(1500),
});

export const chatsRouter = Router();

chatsRouter.get('/threads', requireAuth, async (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
  try {
    const userId = req.user!.id;
    const { rows } = await query(
      `SELECT DISTINCT ON (cm.trip_id)
         cm.trip_id,
         cm.body AS last_message,
         cm.created_at AS last_message_at,
         t.from_settlement,
         t.to_settlement,
         t.departure_at,
         CASE WHEN cm.sender_id = $1 THEN cm.recipient_id ELSE cm.sender_id END AS peer_id,
         (
           SELECT COUNT(*)::int
           FROM chat_messages u
           WHERE u.trip_id = cm.trip_id AND u.recipient_id = $1 AND u.read_at IS NULL
         ) AS unread_count
       FROM chat_messages cm
       JOIN trips t ON t.id = cm.trip_id
       WHERE cm.sender_id = $1 OR cm.recipient_id = $1
       ORDER BY cm.trip_id, cm.created_at DESC`,
      [userId]
    );
    res.json({ ok: true, data: { threads: rows } });
  } catch (err) {
    next(err);
  }
});

chatsRouter.get('/:tripId/messages', requireAuth, async (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
  try {
    const tripId = parseTripIdParam(req);
    const userId = req.user!.id;

    const { rows } = await query(
      `SELECT id, trip_id, sender_id, recipient_id, body, read_at, created_at
       FROM chat_messages
       WHERE trip_id = $1 AND (sender_id = $2 OR recipient_id = $2)
       ORDER BY created_at ASC`,
      [tripId, userId]
    );

    await query(
      `UPDATE chat_messages
       SET read_at = now()
       WHERE trip_id = $1 AND recipient_id = $2 AND read_at IS NULL`,
      [tripId, userId]
    );

    res.json({ ok: true, data: { messages: rows } });
  } catch (err) {
    next(err);
  }
});

chatsRouter.post('/:tripId/messages', requireAuth, antiBotGuard, async (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
  try {
    const tripId = parseTripIdParam(req);
    const userId = req.user!.id;
    const data = parseBody(createChatMessageSchema, req);

    if (data.recipient_id === userId) {
      throw new AppError(400, 'VALIDATION_ERROR', 'Нельзя отправить сообщение самому себе');
    }

    const tripCheck = await query('SELECT id FROM trips WHERE id = $1 LIMIT 1', [tripId]);
    if (!tripCheck.rows[0]) {
      throw new AppError(404, 'TRIP_NOT_FOUND', 'Поездка не найдена');
    }

    const { rows } = await query(
      `INSERT INTO chat_messages (trip_id, sender_id, recipient_id, body)
       VALUES ($1, $2, $3, $4)
       RETURNING id, trip_id, sender_id, recipient_id, body, read_at, created_at`,
      [tripId, userId, data.recipient_id, sanitizeText(data.body, 1500) ?? data.body]
    );
    res.status(201).json({ ok: true, data: { message: rows[0] } });
  } catch (err) {
    next(err);
  }
});
