# Project Progress: БЛАБЛАКАР.РУ

## Checklist & Milestones

- [x] Check environment (Flutter 3.50.1, Dart 3.14, Android SDK, Java JDK 17, Node.js v24.20).
- [x] Create project structure on Drive `D:\Projects\БЛАБЛАКАР.РУ`.
- [x] Initialize documentation (`docs/architecture.md`, `docs/progress.md`, `docs/notes.md`).
- [x] Setup `.gitignore` and security rules.
- [x] Initialize Git repository locally and link with GitHub remote: https://github.com/kealem777/blablacar-ru.
- [x] Propose and finalize Backend + Database stack (Supabase PostgreSQL `eu-central-1` + Node.js Express TypeScript on Vercel Serverless).
- [x] Create Backend / Database migrations & seed data (`backend/db/001_init_schema.sql`, `002_seed_data.sql` deployed to Supabase `kolizyyiehiqyjgtzrcb` with RLS + triggers).
- [x] Implement stateless REST API v1 (`backend/src/*`, `backend/api/index.ts`, `vercel.json`): Auth `111111` + JWT, Users Registry + «5 звезд, нет отзывов», Trips search/create, Transactional Bookings + 1-click Pay, Reviews, Rate Limiting & Anti-Bot (honeypot, User-Agent, CAPTCHA hook).
- [ ] Create Flutter mobile application project with modular architecture.
- [x] Implement UI/UX screens according to specs:
  - [x] Onboarding (all 4 Figma screens: Welcome `Онбординг 1`, Map Pin `Онбординг 2`, Car Register `Онбординг 3`, Role Selection `Онбординг 4` — Driver/Passenger)
  - [x] City Selection (`Выбор города` — экраны 1, 2 и 3 по Figma: активный поиск с зеленой рамкой #1EB74D, очистка ввода, карточка результатов с бейджами букв, кнопка «Моего города нет в списке» с модальным добавлением, кнопка «Продолжить»)
  - [x] Auth & Profile setup (ввод телефона +7, SMS-код `111111` по ТЗ с быстрым заполнением, имя, фото профиля, выбор пола, дата рождения, отношение к курению)
  - [x] Home & Catalog UI (`HomeScreen` с вкладками «Поездки», «Мои поездки», «Чаты», «Профиль» с бейджем «5 звезд, нет отзывов»)
  - [x] Driver trip creation (Водитель. Создание поездки на легковом авто):
    - [x] Шаг 1 из 6: Выбор типа ТС (Автомобиль vs Автобус) — `driver_create_trip_step1_screen.dart` (`заказ 1.png`)
    - [x] Шаг 2 из 6: Маршрут, дата, время выезда/прибытия, пассажиры — `driver_create_trip_step2_screen.dart` (`заказ 2.png` - `заказ 8.png`, 8 экранов, bottom sheets даты и времени)
    - [x] Шаг 3 из 6: Стоимость — `driver_create_trip_step3_screen.dart` (режимы с монетизацией `1200+50=1250` / `1000+100=1100` и без монетизации «Стоимость поездки: 1200 ₽», расчет промежуточных остановок, фокус клавиатуры)
    - [x] Шаг 4 из 6: Автомобиль — `driver_create_trip_step4_screen.dart` (Empty state «Нет добавленных авто», список верифицированных авто Toyota Camry с галочкой СТС, радио-выбор с Alerts-Green 12%)
    - [x] Шаг 5 из 6: Дополнительные услуги — `driver_create_trip_step5_screen.dart` (Детское кресло +150₽, Багаж +150₽, Животные +150₽ с тумблерами 39×24, Посылка `до 350₽ >` с точным BottomSheet по Figma: карточки Маленькая (+150₽), Средняя (+250₽), Большая (+350₽), кастомный чекбокс 18×18 #1EB74D, тумблер «Без проезда пассажира», кнопки «Отмена» и «Добавить»)
    - [x] Шаг 6 из 6: Тип бронирования и публикация — `driver_create_trip_step6_screen.dart` (Стандартное vs Быстрое, вызов BottomSheet «Опубликовать поездку?», модальный диалог «Достигнут лимит на сегодня» с иллюстрацией часов 24ч, прогресс-барами Туда 1/1, Обратно 1/1 и кнопками «Сохранить как шаблон» и «Отмена»)
    - [x] Экран успеха публикации рейса — `driver_trip_published_screen.dart`:
      - Состояние 1 (рейс в одну сторону): карточка лимитов Туда 1/1 (зеленый), Обратно 0/1 (серый), кнопки «Добавить обратный маршрут» и «Смотреть мои заказы»
      - Состояние 2 (оба рейса опубликованы / лимит исчерпан): карточка лимитов с двумя колонками — «Сегодня 2 / 2» (100% зеленая шкала), «На неделе 3 / 10» (30% зеленая шкала), и единственная кнопка «Мои заказы» (зеленая #1EB74D, 15px w600) в точности по Figma `Заказ опубликован - обе поездки.png`
  - [x] Поток «Изменение заказа» (Редактирование поездки):
    - [x] Шаг 2 из 4: `driver_edit_trip_step2_screen.dart` (макеты `Изменение заказа - Шаг 2 из 4.png` и `Изменение заказа - 2 точки.png`):
      - Редактирование точек маршрута: динамическая поддержка как 3 точек с промежуточной остановкой, так и 2 точек (только выезд и назначение) с пунктирной линией между ними
      - Кнопка «+ Добавить остановку» с модальным диалогом ввода адреса
      - Интерактивные шторки для даты и времени выезда/прибытия
      - Управление количеством пассажирских мест (счетчик с черными круглыми кнопками «–» и «+» внутри рамки)
      - Кнопка «Изменить стоимость» (рамка #1EB74D, 13px w600) -> переход на `DriverEditTripPriceScreen`
      - Нижние кнопки: «Сохранить» (зеленая рамка #1EB74D, сохранение в драфт и возврат на «Мои заказы» с тостом «Изменения сохранены») и «Далее» (зеленая #1EB74D)
    - [x] Экран «Изменение стоимости» — `driver_edit_trip_price_screen.dart` (макет `Изменение стоимости.png`):
      - Шапка с круглой кнопкой «Назад» и заголовком «Изменение стоимости»
      - Карточка «Между остановками» / «Весь маршрут» с числовыми полями ввода стоимости (₽)
      - Карточка «Стоимость посадки» с полем ввода «Цена» (₽)
      - Кнопка «Далее» для сохранения новых цен в драфт и возврата на редактирование
    - [x] Экран «Мои заказы» — `driver_my_orders_screen.dart` (макет `Мои заказы.png`):
      - Переключатель вкладок «Активные» / «Завершенные»
      - Карточки заказов (бронирование места с тегами «1 место», «С животными», «Дет. кресло»; бронирование посылки «Посылка S» и «Найден водитель»; завершённый заказ)
      - Плавающий зелёный тост-баннер «Изменения сохранены» (#1EB74D с кнопкой закрытия)
      - Нижняя панель навигации («Поездки», «Мои заказы», центральная зелёная кнопка `+`, «Чаты», «Профиль») и интеграция с `HomeScreen` и `DriverTripPublishedScreen`
    - [x] Экран «Обратное направление» — `driver_return_trip_screen.dart` (экраны Figma `Обратное направление.png`):
      - Карточки монетизации («Общая стоимость 1200 ₽», «Комиссия 50 ₽», «Вы получите 1150 ₽»)
      - Блок «Маршрут» с реверсом точек, кастомной пунктирной линией, черным квадратом выезда, черным кругом промежуточной остановки, полым квадратом прибытия и кнопками очистки `×`
      - Блок «Дата и время выезда» (интерактивные BottomSheet-пикеры календаря и колеса времени)
      - Блок «Примерное время прибытия» (интерактивный BottomSheet-пикер времени)
      - Кнопка «Опубликовать поездку» с динамической сменой состояния (неактивная серая рамка #E4E5E6 -> активная зеленая #1EB74D с белым текстом)
      - Полная интеграция с публикацией: переход на `DriverTripPublishedScreen` с заполненным лимитом Туда (1/1) и Обратно (1/1), диалог лимита при повторной попытке
  - [x] **Водитель. Мои поездки** (19 экранов/диалогов/тостов):
    - [x] `driver_trip_details_screen.dart` — детали поездки (без пассажиров, с пассажирами, завершена), редактирование мест с защитой от уменьшения ниже занятых
    - [x] `driver_passenger_profile_screen.dart` — профиль пассажира (до принятия, после принятия, до оплаты)
    - [x] `driver_booking_request_screen.dart` + `driver_new_response_dialog.dart` — отклики, подтверждение/отклонение, уведомления «Пришёл отклик» и «Пассажир оплатил»
  - [x] **Водитель. Мои автомобили и Профиль**:
    - [x] `driver_profile_screen.dart`, `driver_vehicles_screen.dart`, `driver_vehicle_details_screen.dart`, `driver_add_vehicle_screen.dart` (добавление ТС + СТС камера)
  - [x] **Пассажир. Поиск поездки на легковом авто и автобусе** (Spec 3):
    - [x] `passenger_trips_screen.dart` — список/пусто, ранжирование по рейтингу и расстоянию, подсветка дубликатов «Идёт регистрация пассажиров», фильтры, запрос геолокации
    - [x] `passenger_trip_details_screen.dart` — детали поездки (есть/нет мест, цены между остановками, доп. услуги с ценами, разбивка комиссии и посылки)
    - [x] `passenger_address_picker_sheet.dart`, `passenger_book_seat_sheet.dart`, `passenger_send_parcel_sheet.dart` (выбор размера посылки S/M/L с векторной иллюстрацией багажника)
    - [x] `passenger_driver_accepted_dialog.dart` (принял/отклонил/отмена с счётчиком и возвратом на карту/предупреждение о бане), `passenger_booking_success_screen.dart` («Место забронировано» и «Бронь отменена»), `passenger_account_blocked_screen.dart`
  - [x] **Пассажир. Мои заказы** (Spec 6):
    - [x] `passenger_my_orders_screen.dart` — фильтры «Все / Созданные / Активные / Завершенные», карточки авто и посылок, переход в детали брони
  - [x] **Профиль и переключение ролей** (Spec 10):
    - [x] `passenger_profile_screen.dart`, `profile_role_selection_screen.dart` («Выберите роль»), `profile_personal_data_screen.dart` («Личные данные»), диалог «Выйти из аккаунта?»
    - [x] Полная связка режимов Водитель ↔ Пассажир в `home_screen.dart` с 5-слотовой панелью навигации
  - [x] **Чаты**:
    - [x] `chats_list_screen.dart` и `chat_conversation_screen.dart` в едином дизайн-стиле приложения (доступны только для незавершённых поездок по ТЗ)
  - [x] **Системные экраны**:
    - [x] `system_screens.dart` — Загрузка, Нет интернет-соединения, Не удалось выполнить действие, Ваш аккаунт заблокирован
  - [x] **Система отзывов и рейтинга**:
    - [x] `review_model.dart` + SQL-схема `docs/database_reviews_schema.sql` для полноценной БД; правило отображения «5 звёзд, нет отзывов» при отсутствии отзывов
  - [ ] Admin panel (staff, route publish/unpublish, suggestions)
  - [x] Static analysis (`flutter analyze lib` — 0 issues).
- [x] Release APK build (`flutter build apk --release` -> `release/app-release.apk`).
- [x] Clean source archive (`release/blablacar_ru_source.zip`) with `frontend/`, `backend/`, `README.md`, `docs/`.

## 2026-12-01 — Шаг 3 завершён
- [x] Backend задеплоен: https://blablacar-ru.vercel.app/api/v1 (health: db connected)
- [x] DATABASE_URL = Supabase Transaction pooler aws-1-eu-central-1.pooler.supabase.com:6543 (значение только в Vercel)
- [x] Проверено вживую: /health, /trips, /auth/send-code, /auth/verify-code (111111), /users/me, /bookings, /bookings/:id/pay

## 2026-12-01 — Шаг 4 и сдача проекта завершены
- [x] `mobile_app/` переименован в `frontend/`, добавлен корневой `README.md` (по ТЗ v1.1)
- [x] Подключены Dio (JWT + refresh + `X-App-Client`), Riverpod, `flutter_secure_storage`, `flutter_map` + Mapbox Directions & Tiles (публичный токен в `AppConfig`)
- [x] Подключены авторизация (`111111`), профиль, поиск рейсов, бронирование, 1-click оплата, создание рейсов водителем, подтверждение/отклонение заявок
- [x] `flutter analyze lib` — 0 issues
- [x] Собран `release/app-release.apk` (55.18 МБ) и чистый архив исходников `release/blablacar_ru_source.zip` (2.04 МБ)


## 2026-12-01 — v1.0.1 (Фото из Figma, камера/СТС, экраны профиля, Web PWA)
- [x] Добавлены аутентичные фото из `design figma` (`avatar_anastasia.png`, `avatar_viktor.png`, `avatar_alexey.png`, `vehicle_camry.png`) и виджеты `AppUserAvatar` / `AppVehiclePhoto` + `PublicUserProfileScreen`
- [x] Подключена реальная камера и галерея (`image_picker`) для добавления авто, документа СТС и аватара профиля
- [x] Реализованы все 7 разделов профиля (`profile_sub_screens.dart`: Сохранённые маршруты, История заказов, Жалобы, Уведомления, Способ оплаты, Частые вопросы, О приложении + Соглашение)
- [x] Собран Flutter Web PWA (`backend/public/`) с русским `manifest.json`, PWA-иконками и настройкой Vercel rewrites (`/api/(.*)`)

## 2026-12-01 — v1.0.2 (Условия использования, создание профиля, добавление ТС, отмена поездки)
- [x] Подключён экран «Условия использования» (`TermsOfUseScreen`) на экране входа, регистрации телефона, приветствия и в «О приложении»
- [x] Реализован обязательный переход на «Создайте свой профиль» (`ProfileSetupScreen`) при первой регистрации Водителя/Пассажира + кнопка «Создать профиль» в гостевом профиле
- [x] Исправлена кнопка «Добавить» в `DriverAddVehicleScreen` (выбор по умолчанию «Легковой», поддержка ручного ввода марки/модели, подсветка незаполненных полей, синхронизация с профилем)
- [x] Реализована реальная отмена поездки водителем (`PATCH /api/v1/trips/:id/cancel`) и вкладка «Отмененные» с красным выделением в «Мои заказы»

## 2026-12-01 — v1.0.3 (Автобус с фото, возврат при отмене, Условия с «Далее», геолокация)
- [x] Добавлено реальное фото автобуса из Figma (`vehicle_bus_solaris.png`) в `AppVehiclePhoto`, каталог автобусов, детали поездки и «Мои заказы» пассажира
- [x] Отмена бронирования пассажиром теперь всегда показывает расчёт возврата на карту и ведёт на экран «Бронь отменена» с суммой возврата
- [x] Первый вход после выбора города открывает «Условия использования» с кнопкой «Далее»; экран «Создайте свой профиль» отображает и Имя, и подтверждённый Телефон
- [x] Подключена реальная геолокация (`geolocator`) для Android/iOS/Web: запрос доступа на экране «Поездки», иконка геолокации в шапке и «Моё местоположение» при выборе адреса

## 2026-12-01 — v1.0.4 (Иконки и TabBar из Figma, очистка ProfileSetup, миграция 003 для масштабирования)
- [x] Отрисованы векторные иконки по Figma (`figma_icons.dart`) и пересобран `AppBottomTabBar` с выступающей центральной зелёной кнопкой `+`
- [x] Обновлены все иконки пунктов «Мой профиль» (пассажир и водитель) в круглых плашках `#F3F3F3` (48×48)
- [x] На экране «Создайте свой профиль» оставлены только аватар, «Имя» и «Далее» (номер телефона привязан из шага СМС автоматически)
- [x] Подготовлена миграция `backend/db/003_scale_tables.sql` (таблицы `vehicles`, `saved_routes`, `payment_methods`, `payment_transactions`, `complaints`, `chat_messages`, `notification_preferences` с RLS и индексами)

## 2026-12-01 — v1.0.5 (Финальная полировка UI по макету)
- [x] С первого зелёного экрана (`WelcomeScreen`) убраны ссылки «Перейти к каталогу без регистрации» и «Условия использования»
- [x] Из списков в «Мой профиль» (пассажир и водитель) удалён пункт «О приложении»
- [x] Перерисована иконка «Чаты» (`Messages / Dialog 2`) в точном соответствии со скриншотом Figma 400%

## 2026-12-02 — v1.0.6 (Supabase 003 миграция + API и экраны профиля/ТС)
- [x] Применена миграция `backend/db/003_scale_tables.sql` в живую Supabase (`kolizyyiehiqyjgtzrcb`, 12 таблиц с RLS)
- [x] Созданы REST API маршруты `backend/src/routes/profile_extras.routes.ts` (`/vehicles`, `/saved-routes`, `/complaints`, `/notifications`, `/payment-methods`, `/chats`)
- [x] Подключены экраны Flutter (`SavedRoutesScreen`, `ComplaintsScreen`, `NotificationsSettingsScreen`, `PaymentMethodsScreen`, `DriverVehiclesScreen`) через `ProfileExtrasRepository` (без передачи полного PAN карты)

## 2026-12-02 — v1.0.7 (Дизайн Figma, шрифт Gilroy, фото авто, доп. услуги при брони и фикс багов)
- [x] Восстановлены и защищены от перезаписи канонические персонажи ТЗ в Supabase (`004_restore_seed_characters.sql` + `users.service.ts`: Анастасия Смирнова, Виктор Орлов, Алексей Морозов, Саратов)
- [x] Встроен кириллический геометрический шрифт `Gilroy` (400/500/600/700) в `pubspec.yaml` и `AppTheme.lightTheme`
- [x] Исправлены фото `Lada Largus` (`car_largus_green.png`), `Solaris StarLiner` (`vehicle_bus_solaris.png`), мужские/женские аватары в `app_media.dart` и живые данные в `DriverTripDetailsScreen` / `PublicUserProfileScreen`
- [x] Реализована полноценная шторка «Бронирование места» с доступными доп. услугами (`+150 ₽`), исправленным серым OFF-тумблером и живым расчётом `Итого`
- [x] Исправлены вкладка «Поездки» в режиме водителя, отступы на экране «Условия использования» и в профилях, контраст белых кнопок, опечатка в выборе роли и переход существующих пользователей мимо пустого профиля

## 2026-12-02 — v1.0.8 (Белый Ларгус, фото багажника, «О приложении» и меню рейса водителя)
- [x] Заменено фото `Lada Largus` на белый Ларгус (`car_largus_white.png`)
- [x] В доп. услугах посылки (`DriverCreateTripStep5Screen` и `PassengerSendParcelSheet`) векторные иконки багажника заменены на вырезанные из макета Figma фото (`parcel_trunk_s/m/l.png`)
- [x] Возвращён пункт «О приложении» в профиль пассажира (`PassengerProfileScreen`)
- [x] В «Мои заказы» водителя оставлены 2 вкладки («Активные» и «Завершенные», отменённые перенесены в «Завершенные»)
- [x] В меню `...` поездки водителя «Передать пассажиров» доступно всегда с подтверждением, а «Завершить приём пассажиров» работает как активный переключатель («Возобновить приём пассажиров»)

## 2026-12-02 — v1.0.9 (Финальный пакет к сдаче)
- [x] Очищена живая БД Supabase от тестовых рейсов и обновлены будущие даты российских маршрутов (`backend/db/005_release_seed_refresh.sql`)
- [x] Вычищены fallback-строки `4.5` на `5 звезд, нет отзывов`, расширен Dart SDK constraint до `>=3.8.0 <4.0.0`, обновлён `README.md` («Быстрый старт для проверяющего»)
- [x] Пересобраны актуальные Web PWA (`backend/public/`), универсальный `app-release.apk`, split APKs и стерильный архив `blablacar_ru_source.zip` (без `local.properties`, `build/`, `node_modules/`, `.env`)
- [x] Подготовлена отдельная папка для загрузки на Google Диск: `release/google_drive_upload/` (`app-release.apk` + `blablacar_ru_source.zip`)
