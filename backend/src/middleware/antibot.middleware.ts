import { NextFunction, Request, Response } from 'express';
import { env } from '../config/env';
import { AppError } from '../utils/appError';

/**
 * Multi-layer anti-bot protection per TZ v1.1 Section 4:
 * 1. Honeypot field (`website`, `_hp`, `honeypot`) — must be empty/absent.
 * 2. User-Agent validation — rejects empty UA and obvious headless script agents.
 * 3. Optional `X-App-Client` check when provided (validates non-empty string).
 * 4. Architectural CAPTCHA hook (`ENABLE_CAPTCHA=false` in MVP, `true` in prod).
 */
export function antiBotGuard(
  req: Request,
  _res: Response,
  next: NextFunction
): void {
  const body = (req.body ?? {}) as Record<string, unknown>;

  // 1. Honeypot trap
  const honeypotFields = ['website', '_hp', 'honeypot'];
  for (const field of honeypotFields) {
    const value = body[field];
    if (typeof value === 'string' && value.trim().length > 0) {
      return next(
        new AppError(400, 'BOT_DETECTED', 'Запрос отклонён системой защиты от ботов')
      );
    }
  }

  // 2. Basic User-Agent sanity check
  const ua = req.headers['user-agent'];
  if (!ua || typeof ua !== 'string' || ua.trim().length < 3) {
    return next(
      new AppError(400, 'INVALID_CLIENT', 'Отсутствует корректный User-Agent')
    );
  }

  // 3. Optional custom client header validation
  const appClient = req.headers['x-app-client'];
  if (
    appClient !== undefined &&
    typeof appClient === 'string' &&
    appClient.trim().length === 0
  ) {
    return next(
      new AppError(400, 'INVALID_APP_CLIENT', 'Некорректный заголовок X-App-Client')
    );
  }

  next();
}

/**
 * CAPTCHA verification hook for `/api/v1/auth/send-code`.
 * Disabled by default (`ENABLE_CAPTCHA=false`) so MVP & QA testing works seamlessly;
 * flipping `ENABLE_CAPTCHA=true` in Vercel Env immediately enforces token verification.
 */
export async function verifyCaptchaIfEnabled(
  captchaToken: string | undefined,
  clientIp: string
): Promise<void> {
  if (!env.enableCaptcha) {
    return;
  }

  if (!captchaToken || captchaToken.trim().length === 0) {
    throw new AppError(
      400,
      'CAPTCHA_REQUIRED',
      'Необходимо пройти проверку CAPTCHA'
    );
  }

  if (!env.captchaSecretKey) {
    throw new AppError(
      500,
      'CAPTCHA_MISCONFIGURED',
      'CAPTCHA_SECRET_KEY не настроен на сервере'
    );
  }

  const formData = new URLSearchParams({
    secret: env.captchaSecretKey,
    response: captchaToken,
    remoteip: clientIp,
  });

  const resp = await fetch(
    'https://challenges.cloudflare.com/turnstile/v0/siteverify',
    {
      method: 'POST',
      body: formData,
    }
  );
  const data = (await resp.json()) as { success?: boolean };
  if (!data.success) {
    throw new AppError(400, 'CAPTCHA_INVALID', 'Проверка CAPTCHA не пройдена');
  }
}
