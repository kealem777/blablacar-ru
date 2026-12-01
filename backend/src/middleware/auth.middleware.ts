import { NextFunction, Request, Response } from 'express';
import { verifyAccessToken } from '../utils/jwt';
import { AppError } from '../utils/appError';
import { query } from '../db/pool';

export interface AuthenticatedRequest extends Request {
  user?: {
    id: string;
    phone: string;
    role: string;
    status: string;
  };
}

export async function requireAuth(
  req: AuthenticatedRequest,
  _res: Response,
  next: NextFunction
): Promise<void> {
  try {
    const authHeader = req.headers.authorization;
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      throw new AppError(401, 'UNAUTHORIZED', 'Требуется авторизация (Bearer JWT)');
    }

    const token = authHeader.slice(7).trim();
    const payload = verifyAccessToken(token);

    const { rows } = await query<{
      id: string;
      phone: string;
      role: string;
      status: string;
    }>('SELECT id, phone, role, status FROM users WHERE id = $1 LIMIT 1', [
      payload.sub,
    ]);

    const user = rows[0];
    if (!user) {
      throw new AppError(401, 'USER_NOT_FOUND', 'Пользователь не найден');
    }

    if (user.status === 'blocked') {
      throw new AppError(
        403,
        'ACCOUNT_BLOCKED',
        'Ваш аккаунт заблокирован. Обратитесь в поддержку.'
      );
    }

    req.user = user;
    next();
  } catch (err) {
    next(err);
  }
}
