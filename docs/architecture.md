# Architecture: Путь (БЛАБЛАКАР.РУ) — актуально по ТЗ v1.1

## Монорепозиторий
- `frontend/` — Flutter app (Feature-first: `lib/core`, `lib/features/<feature>/{data,domain,presentation}`).
  - HTTP: Dio + interceptors (JWT Bearer, `X-App-Client`, refresh on 401, ошибки → `ApiException`).
  - State: Riverpod. Токены: flutter_secure_storage.
  - Config: `lib/core/config/app_config.dart` — `String.fromEnvironment('API_BASE_URL', defaultValue: 'https://blablacar-ru.vercel.app/api/v1')`, `MAPBOX_TOKEN`.
- `backend/` — Node.js Express TS, stateless, Vercel Serverless (`api/index.ts`).
  - Слои: `routes -> services -> repositories -> db/pool.ts (pg Pool, max 5)`.
  - Middleware: `auth` (JWT), `rateLimit`, `antibot` (honeypot, UA, X-App-Client, CAPTCHA hook), `error`.
  - SQL: `db/001_init_schema.sql`, `db/002_seed_data.sql`.
- БД: Supabase Postgres 17, проект `kolizyyiehiqyjgtzrcb`, eu-central-1, pooler `aws-1-eu-central-1.pooler.supabase.com:6543`.

## Таблицы
`users`, `trips`, `bookings` (partial unique `(trip_id, passenger_id)` для pending/confirmed), `reviews` (unique `(trip_id, author_id, target_user_id)`, триггер пересчёта рейтинга), `auth_attempts`. RLS включён (доступ только через backend).

## Production
- API: https://blablacar-ru.vercel.app/api/v1 (Vercel project `blablacar-ru`, root `backend`, auto-deploy из `main`).
- GitHub: https://github.com/kealem777/blablacar-ru
