# Путь (БЛАБЛАКАР.РУ) — поездки между сёлами и райцентрами

Мобильное и веб-приложение для пригородных и междугородних поездок между малыми населёнными пунктами РФ.
Две роли: **Пассажир** (поиск поездок и маршруток, бронирование мест и посылок, доп. услуги, 1-клик оплата) и **Водитель** (публикация рейсов, автопарк, подтверждение/отклонение заявок, управление приёмом пассажиров).

---

## Быстрый старт для проверяющего

1. **Живой продакшн-сервер уже работает (доступен вне РФ):**
   - Web PWA + REST API: https://blablacar-ru.vercel.app
   - Healthcheck: https://blablacar-ru.vercel.app/api/v1/health
   - База данных: PostgreSQL на Supabase (`eu-central-1`, Франкфурт, 12 таблиц с RLS).
2. **Запуск из исходников без дополнительной настройки:**
   - В `frontend/lib/core/config/app_config.dart` уже прописан продакшн-API `https://blablacar-ru.vercel.app/api/v1`, а токен Mapbox подтягивается автоматически с `/api/v1/config` при старте.
   - Достаточно выполнить:
     ```bash
     cd frontend
     flutter pub get
     flutter run
     ```
   - Никакие `.env` и `--dart-define` для запуска `flutter run` и APK не требуются.
3. **Ключевые условия тестового задания:**
   - **SMS-код для входа** для любого номера телефона: **`111111`** (сервис СМС не подключался).
   - **Оплата в 1 клик**: нажатие «Оплатить» (`POST /api/v1/bookings/:id/pay`) сразу переводит бронь в статус **«Оплачено»**.
   - **Рейтинг и отзывы**: если у пользователя нет отзывов, везде отображается **«5 звезд, нет отзывов»**; при этом в БД реализована полноценная таблица `reviews`, триггер пересчёта и эндпоинты `/api/v1/reviews`.

---

| Часть | Технологии | Где работает |
|---|---|---|
| `frontend/` | Flutter (Null Safety), Dio, Riverpod, flutter_map + Mapbox, шрифт Gilroy | Android APK + Web PWA |
| `backend/` | Node.js + Express + TypeScript, stateless REST API `/api/v1` | Vercel Serverless |
| БД | PostgreSQL (Supabase, Transaction Pooler :6543, `eu-central-1`) | Supabase |

## Структура
```
backend/
  api/index.ts                       # точка входа Vercel
  public/                            # собранный Flutter Web PWA
  src/routes                         # HTTP-слой (/api/v1/...)
  src/services                       # бизнес-логика
  src/repositories                   # SQL (параметризованные запросы)
  src/middleware                     # JWT, rate limit, антибот, ошибки
  db/001_init_schema.sql             # базовая схема БД (users, trips, bookings, reviews)
  db/002_seed_data.sql               # стартовые водители и российские рейсы
  db/003_scale_tables.sql            # таблицы vehicles, saved_routes, complaints, chats, notifications, payment_methods
  db/004_restore_seed_characters.sql # эталонные персонажи макета
  db/005_release_seed_refresh.sql    # актуальные российские рейсы для проверки
  db/006_geo_places_and_segments.sql # координаты/place_id, сегменты маршрута и привязка авто
frontend/
  lib/core                           # конфиг, API-клиент, модели, тема (Gilroy), медиа
  lib/features/*                     # auth, trips, orders, profile, chat, onboarding
  assets/fonts & assets/images       # шрифт Gilroy, реальные фото авто и багажников
docs/                                # архитектура, прогресс, заметки
```

## Запуск backend локально (опционально)
```bash
cd backend
cp .env.example .env      # заполнить DATABASE_URL (Transaction pooler, порт 6543) и JWT-секреты
npm install
npm run dev               # http://localhost:3000/api/v1/health
```

## База данных (Supabase)
1. Создать проект Supabase (регион `eu-central-1`).
2. Последовательно выполнить миграции в SQL Editor:
   - `backend/db/001_init_schema.sql`
   - `backend/db/002_seed_data.sql`
   - `backend/db/003_scale_tables.sql`
   - `backend/db/004_restore_seed_characters.sql`
   - `backend/db/005_release_seed_refresh.sql`
   - `backend/db/006_geo_places_and_segments.sql`
3. Строку подключения взять в **Connect → Transaction pooler** (порт `6543`).

## Деплой на Vercel
- Root Directory: `backend`
- Environment Variables: `DATABASE_URL`, `JWT_ACCESS_SECRET`, `JWT_REFRESH_SECRET`, `MAPBOX_PUBLIC_TOKEN`, `ENABLE_CAPTCHA=false` (см. `backend/.env.example`).

## Переопределение API при локальном тестировании frontend
```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1 --dart-define=MAPBOX_TOKEN=pk...
```

## Основные эндпоинты API v1
| Метод | Путь | Описание |
|---|---|---|
| GET | `/health` | статус сервера и БД |
| GET | `/config` | публичная конфигурация (Mapbox token) |
| GET | `/geo/suggest`, `/geo/reverse` | подсказки адресов и обратный геокодер (Mapbox + OSM) |
| POST | `/auth/send-code` | запрос кода (rate limit, honeypot, CAPTCHA-хук) |
| POST | `/auth/verify-code` | код `111111` → Access + Refresh JWT |
| POST | `/auth/refresh` | обновление токенов |
| GET/PATCH | `/users/me` | свой профиль, смена роли |
| GET | `/users`, `/users/:id` | библиотека пользователей, публичная карточка |
| PATCH | `/users/:id/status` | блокировка / разблокировка |
| GET/POST/PATCH | `/trips`, `/trips/:id`, `/trips/:id/cancel` | поиск, создание и управление рейсами |
| GET/POST | `/bookings` | мои брони / создать бронь |
| POST | `/bookings/:id/pay` | оплата в один клик |
| POST | `/bookings/:id/confirm`, `/reject`, `/cancel` | решение водителя / отмена |
| POST/GET | `/reviews`, `/reviews/user/:userId` | отзывы |
| GET/POST/DELETE | `/vehicles`, `/saved-routes`, `/complaints`, `/notifications`, `/payment-methods`, `/chats` | расширенный профиль |

## Безопасность
Секреты хранятся только в `.env` / Vercel Environment Variables (в git не попадают). Защита: rate limiting (IP и телефон), блокировка перебора кода (5 попыток / 15 мин → 429), honeypot, проверка `User-Agent` / `X-App-Client`, Helmet, CORS, валидация DTO, лимит активных неоплаченных броней.
