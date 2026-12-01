import jwt, { SignOptions } from 'jsonwebtoken';
import { env } from '../config/env';
import { AppError } from './appError';

export interface AuthTokenPayload {
  sub: string;
  phone: string;
  role: string;
  type: 'access' | 'refresh';
}

export function signTokenPair(user: {
  id: string;
  phone: string;
  role: string;
}): { accessToken: string; refreshToken: string } {
  const accessToken = jwt.sign(
    { sub: user.id, phone: user.phone, role: user.role, type: 'access' },
    env.jwtAccessSecret,
    { expiresIn: env.jwtAccessExpiresIn as SignOptions['expiresIn'] }
  );

  const refreshToken = jwt.sign(
    { sub: user.id, phone: user.phone, role: user.role, type: 'refresh' },
    env.jwtRefreshSecret,
    { expiresIn: env.jwtRefreshExpiresIn as SignOptions['expiresIn'] }
  );

  return { accessToken, refreshToken };
}

export function verifyAccessToken(token: string): AuthTokenPayload {
  try {
    const decoded = jwt.verify(token, env.jwtAccessSecret) as AuthTokenPayload;
    if (decoded.type !== 'access' || !decoded.sub) {
      throw new AppError(401, 'INVALID_TOKEN', 'Invalid access token');
    }
    return decoded;
  } catch (err) {
    if (err instanceof AppError) throw err;
    throw new AppError(401, 'INVALID_TOKEN', 'Access token is invalid or expired');
  }
}

export function verifyRefreshToken(token: string): AuthTokenPayload {
  try {
    const decoded = jwt.verify(token, env.jwtRefreshSecret) as AuthTokenPayload;
    if (decoded.type !== 'refresh' || !decoded.sub) {
      throw new AppError(401, 'INVALID_TOKEN', 'Invalid refresh token');
    }
    return decoded;
  } catch (err) {
    if (err instanceof AppError) throw err;
    throw new AppError(
      401,
      'INVALID_TOKEN',
      'Refresh token is invalid or expired'
    );
  }
}
