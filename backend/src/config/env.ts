import dotenv from 'dotenv';

dotenv.config();

export const env = {
  nodeEnv: process.env.NODE_ENV ?? 'development',
  port: Number(process.env.PORT ?? 3000),
  databaseUrl: process.env.DATABASE_URL ?? '',
  jwtAccessSecret:
    process.env.JWT_ACCESS_SECRET ??
    process.env.JWT_SECRET ??
    'dev-access-secret-change-in-production',
  jwtRefreshSecret:
    process.env.JWT_REFRESH_SECRET ??
    process.env.JWT_SECRET ??
    'dev-refresh-secret-change-in-production',
  jwtAccessExpiresIn: process.env.JWT_ACCESS_EXPIRES_IN ?? '15m',
  jwtRefreshExpiresIn: process.env.JWT_REFRESH_EXPIRES_IN ?? '30d',
  enableCaptcha: (process.env.ENABLE_CAPTCHA ?? 'false').toLowerCase() === 'true',
  captchaSecretKey: process.env.CAPTCHA_SECRET_KEY ?? '',
  appClientHeader: process.env.APP_CLIENT_HEADER ?? 'blablacar-ru-mobile',
  corsOrigin: process.env.CORS_ORIGIN ?? '*',
  globalRateLimitPerMin: Number(process.env.GLOBAL_RATE_LIMIT_PER_MIN ?? 100),
} as const;
