-- ============================================================================
-- Migration 002: Seed Data for БЛАБЛАКАР.РУ / «Путь»
-- 2 test drivers, 1 test passenger, 3 active suburban/intercity trips
-- Idempotent: safe to re-run
-- ============================================================================

-- 1. Тестовые пользователи (водители и пассажир)
INSERT INTO users (id, phone, full_name, role, status, car_model, car_plate, car_color, rating_avg, reviews_count)
VALUES
    (
        '11111111-1111-1111-1111-111111111101',
        '+79991112233',
        'Виктор Орлов',
        'driver',
        'active',
        'Toyota Camry',
        '7777 AA-7',
        'Белый',
        5.0,
        0
    ),
    (
        '11111111-1111-1111-1111-111111111102',
        '+79994445566',
        'Алексей Морозов',
        'driver',
        'active',
        'Lada Largus',
        'А123ВС-77',
        'Серебристый',
        5.0,
        0
    ),
    (
        '11111111-1111-1111-1111-111111111103',
        '+79991234567',
        'Анастасия Смирнова',
        'both',
        'active',
        NULL,
        NULL,
        NULL,
        5.0,
        0
    )
ON CONFLICT (phone) DO NOTHING;

-- 2. Актуальные тестовые рейсы между малыми населёнными пунктами
INSERT INTO trips (
    id,
    driver_id,
    vehicle_type,
    from_settlement,
    to_settlement,
    intermediate_stops,
    from_coords,
    to_coords,
    departure_at,
    arrival_at,
    price_rub,
    boarding_min_price_rub,
    seats_total,
    seats_available,
    allows_luggage,
    allows_pets,
    has_child_seat,
    allows_parcel,
    parcel_sizes,
    booking_mode,
    status
)
VALUES
    (
        '22222222-2222-2222-2222-222222222201',
        '11111111-1111-1111-1111-111111111101',
        'car',
        'с. Заречное',
        'г. Павловск (Райцентр)',
        '["д. Луговая", "п. Сосновый"]'::jsonb,
        '{"lat": 50.4572, "lng": 40.1105}'::jsonb,
        '{"lat": 50.4581, "lng": 40.1158}'::jsonb,
        now() + interval '1 day' + interval '2 hours',
        now() + interval '1 day' + interval '3 hours 15 minutes',
        350,
        150,
        3,
        3,
        true,
        true,
        true,
        true,
        '["S", "M"]'::jsonb,
        'standard',
        'scheduled'
    ),
    (
        '22222222-2222-2222-2222-222222222202',
        '11111111-1111-1111-1111-111111111102',
        'car',
        'п. Берёзовка',
        'г. Россошь',
        '["с. Подгорное"]'::jsonb,
        '{"lat": 50.1975, "lng": 39.5663}'::jsonb,
        '{"lat": 50.2001, "lng": 39.5892}'::jsonb,
        now() + interval '1 day' + interval '5 hours',
        now() + interval '1 day' + interval '6 hours 30 minutes',
        450,
        150,
        4,
        3,
        true,
        false,
        true,
        true,
        '["S", "M", "L"]'::jsonb,
        'instant',
        'scheduled'
    ),
    (
        '22222222-2222-2222-2222-222222222203',
        '11111111-1111-1111-1111-111111111101',
        'bus',
        'с. Верхний Мамон',
        'г. Воронеж (Автовокзал)',
        '["г. Павловск", "г. Бобров"]'::jsonb,
        '{"lat": 50.1636, "lng": 40.4097}'::jsonb,
        '{"lat": 51.6608, "lng": 39.2003}'::jsonb,
        now() + interval '2 days' + interval '1 hour',
        now() + interval '2 days' + interval '4 hours',
        900,
        250,
        24,
        14,
        true,
        true,
        false,
        true,
        '["S", "M"]'::jsonb,
        'standard',
        'scheduled'
    )
ON CONFLICT (id) DO NOTHING;
