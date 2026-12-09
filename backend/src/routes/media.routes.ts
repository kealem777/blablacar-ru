import { Router } from 'express';
import { z } from 'zod';
import { query } from '../db/pool';
import { AuthenticatedRequest, requireAuth } from '../middleware/auth.middleware';
import { AppError } from '../utils/appError';

const router = Router();

const uploadSchema = z.object({
  kind: z.enum(['avatar', 'vehicle_photo', 'sts_document']),
  mime_type: z
    .enum(['image/jpeg', 'image/png', 'image/webp'])
    .default('image/jpeg'),
  data_base64: z.string().min(20, 'Пустой файл изображения'),
});

const idParamSchema = z.object({
  id: z.string().uuid('Некорректный идентификатор файла'),
});

router.post('/upload', requireAuth, async (req: AuthenticatedRequest, res, next) => {
  try {
    const parsed = uploadSchema.safeParse(req.body);
    if (!parsed.success) {
      throw new AppError(
        400,
        'VALIDATION_ERROR',
        parsed.error.issues[0]?.message ?? 'Некорректные данные изображения',
        parsed.error.issues
      );
    }

    const { kind, mime_type, data_base64 } = parsed.data;
    const cleanB64 = data_base64
      .replace(/^data:image\/[a-zA-Z0-9+.-]+;base64,/, '')
      .replace(/\s+/g, '');

    if (!/^[A-Za-z0-9+/=]+$/.test(cleanB64)) {
      throw new AppError(400, 'INVALID_IMAGE', 'Некорректный формат base64 изображения');
    }

    const buffer = Buffer.from(cleanB64, 'base64');
    if (buffer.length === 0) {
      throw new AppError(400, 'INVALID_IMAGE', 'Пустой файл изображения');
    }
    if (buffer.length > 4 * 1024 * 1024) {
      throw new AppError(
        400,
        'FILE_TOO_LARGE',
        'Размер изображения не должен превышать 4 МБ'
      );
    }

    const { rows } = await query<{
      id: string;
      kind: string;
      mime_type: string;
      size_bytes: number;
      created_at: string;
    }>(
      `INSERT INTO media_files (user_id, kind, mime_type, data_bytes, size_bytes)
       VALUES ($1, $2, $3, $4, $5)
       RETURNING id, kind, mime_type, size_bytes, created_at`,
      [req.user!.id, kind, mime_type, buffer, buffer.length]
    );

    const row = rows[0];
    res.status(201).json({
      ok: true,
      data: {
        id: row.id,
        url: `/api/v1/media/${row.id}`,
        mime_type: row.mime_type,
        size_bytes: row.size_bytes,
      },
    });
  } catch (err) {
    next(err);
  }
});

router.get('/:id', async (req, res, next) => {
  try {
    const parsed = idParamSchema.safeParse(req.params);
    if (!parsed.success) {
      throw new AppError(400, 'INVALID_MEDIA_ID', 'Некорректный идентификатор файла');
    }

    const { rows } = await query<{ mime_type: string; data_bytes: Buffer }>(
      `SELECT mime_type, data_bytes
       FROM media_files
       WHERE id = $1
       LIMIT 1`,
      [parsed.data.id]
    );

    const file = rows[0];
    if (!file) {
      res.status(404).json({
        ok: false,
        error: { code: 'MEDIA_NOT_FOUND', message: 'Файл не найден' },
      });
      return;
    }

    res.setHeader('Content-Type', file.mime_type);
    res.setHeader('Cache-Control', 'public, max-age=31536000, immutable');
    res.setHeader('Cross-Origin-Resource-Policy', 'cross-origin');
    res.status(200).send(file.data_bytes);
  } catch (err) {
    next(err);
  }
});

export default router;
