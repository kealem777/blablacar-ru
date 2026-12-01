import { NextFunction, Request, Response } from 'express';
import { env } from '../config/env';
import { AppError } from '../utils/appError';

export function getClientIp(req: Request): string {
  const forwarded = req.headers['x-forwarded-for'];
  if (typeof forwarded === 'string' && forwarded.length > 0) {
    return forwarded.split(',')[0].trim();
  }
  return req.ip || req.socket.remoteAddress || 'unknown';
}

// Lightweight sliding-window global IP rate limiter (100 req/min per IP per TZ v1.1).
// Auth-specific limits (send-code / verify-code) are persisted in PostgreSQL `auth_attempts`
// so they work reliably across stateless Vercel Serverless instances.
const ipHits = new Map<string, number[]>();

export function globalRateLimiter(
  req: Request,
  res: Response,
  next: NextFunction
): void {
  const ip = getClientIp(req);
  const now = Date.now();
  const windowMs = 60_000;
  const maxRequests = env.globalRateLimitPerMin;

  const timestamps = (ipHits.get(ip) ?? []).filter((ts) => now - ts < windowMs);
  if (timestamps.length >= maxRequests) {
    res.setHeader('Retry-After', '60');
    return next(
      new AppError(
        429,
        'RATE_LIMIT_EXCEEDED',
        'Слишком много запросов. Повторите попытку через минуту.'
      )
    );
  }

  timestamps.push(now);
  ipHits.set(ip, timestamps);

  // Periodic cleanup to keep memory bounded in warm serverless containers
  if (ipHits.size > 2000) {
    for (const [key, list] of ipHits.entries()) {
      const fresh = list.filter((ts) => now - ts < windowMs);
      if (fresh.length === 0) ipHits.delete(key);
      else ipHits.set(key, fresh);
    }
  }

  next();
}
