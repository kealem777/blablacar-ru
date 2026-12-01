# Путь (БЛАБЛАКАР.РУ) — поездки между сёлами и райцентрами

MVP мобильного приложения для пригородных и междугородних поездок между малыми населёнными пунктами РФ.
Две роли: **Пассажир** (поиск, бронирование, оплата) и **Водитель** (публикация рейсов, подтверждение/отклонение заявок).

| Часть | Технологии | Где работает |
|---|---|---|
| `frontend/` | Flutter (Null Safety), Dio, Riverpod, Mapbox | Android APK |
| `backend/` | Node.js + Express + TypeScript, stateless REST API `/api/v1` | Vercel Serverless |
| БД | PostgreSQL (Supabase, Transaction Pooler :6543, eu-central-1) | Supabase |

**Живой сервер:** https://blablacar-ru.vercel.app/api/v1/health

## Тестовые заглушки
- SMS-код всегда **`111111`** (реальные SMS не отправляются).
- Оплата: `POST /api/v1/bookings/:id/pay` мгновенно переводит бронь в `paid`.
- Пользователь без отзывов отображается как **«5 звезд, нет отзывов»**.

## Структура
```
backend/
  api/index.ts           # точка входа Vercel
  src/routes             # HTTP-слой (/api/v1/...)
  src/services           # бизнес-логика
  src/repositories       # SQL (параметризованные запросы)
  src/middleware         # JWT, rate limit, антибот, ошибки
  db/001_init_schema.sql # миграция БД
  db/002_seed_data.sql   # демо-данные (2 водителя, 3 рейса)
frontend/
  lib/core               # конфиг, API-клиент, модели, тема
  lib/features/*         # auth, trips, orders, profile, chat ...
docs/                    # архитектура, прогресс, заметки
```

## Запуск backend локально
```bash
cd backend
cp .env.example .env      # заполнить DATABASE_URL (Transaction pooler, порт 6543) и JWT-секреты
npm install
npm run dev               # http://localhost:3000/api/v1/health
```

## База данных (Supabase)
1. Создать проект Supabase (регион `eu-central-1`).
2. В SQL Editor выполнить `backend/db/001_init_schema.sql`, затем `backend/db/002_seed_data.sql`.
3. Строку подключения взять в **Connect → Transaction pooler** (порт `6543`).

## Деплой backend на Vercel
- Root Directory: `backend`
- Environment Variables: `DATABASE_URL`, `JWT_ACCESS_SECRET`, `JWT_REFRESH_SECRET`, `ENABLE_CAPTCHA=false` (см. `backend/.env.example`).

## Запуск frontend
Адрес API и токен Mapbox уже заданы по умолчанию — достаточно:
```bash
cd frontend
flutter pub get
flutter run                       # или: flutter build apk --release
```
Переопределить при необходимости:
```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1 --dart-define=MAPBOX_TOKEN=pk...
```

## Основные эндпоинты API v1
| Метод | Путь | Описание |
|---|---|---|
| GET | `/health` | статус сервера и БД |
| POST | `/auth/send-code` | запрос кода (rate limit, honeypot, CAPTCHA-хук) |
| POST | `/auth/verify-code` | код `111111` → Access + Refresh JWT |
| POST | `/auth/refresh` | обновление токенов |
| GET/PATCH | `/users/me` | свой профиль, смена роли |
| GET | `/users`, `/users/:id` | библиотека пользователей, публичная карточка |
| PATCH | `/users/:id/status` | блокировка / разблокировка |
| GET/POST | `/trips`, `/trips/:id` | поиск и создание рейсов |
| GET/POST | `/bookings` | мои брони / создать бронь |
| POST | `/bookings/:id/pay` | оплата в один клик |
| POST | `/bookings/:id/confirm`, `/reject`, `/cancel` | решение водителя / отмена |
| POST | `/reviews`, GET `/reviews/user/:userId` | отзывы |

## Безопасность
Секреты только в `.env` / Vercel Environment Variables (в git не попадают). Защита: rate limiting (IP и телефон),
блокировка перебора кода (5 попыток / 15 мин → 429), honeypot, проверка `User-Agent` / `X-App-Client`,
Helmet, CORS, валидация DTO, лимит активных неоплаченных броней.
