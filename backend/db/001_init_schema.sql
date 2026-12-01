-- ============================================================================
-- Migration 001: Initial Schema for БЛАБЛАКАР.РУ / «Путь» (Supabase PostgreSQL)
-- Spec v1.1: users, trips, bookings, reviews (+ auto-recalc trigger), auth_attempts
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- ----------------------------------------------------------------------------
-- 1. USERS (Библиотека / реестр пользователей)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    phone VARCHAR(20) UNIQUE NOT NULL,
    full_name VARCHAR(120),
    avatar_url TEXT,
    role VARCHAR(20) NOT NULL DEFAULT 'passenger'
        CHECK (role IN ('passenger', 'driver', 'both')),
    status VARCHAR(20) NOT NULL DEFAULT 'active'
        CHECK (status IN ('active', 'blocked', 'pending_verification')),
    car_model VARCHAR(100),
    car_plate VARCHAR(20),
    car_color VARCHAR(40),
    rating_avg NUMERIC(2,1) NOT NULL DEFAULT 5.0 CHECK (rating_avg BETWEEN 1.0 AND 5.0),
    reviews_count INT NOT NULL DEFAULT 0 CHECK (reviews_count >= 0),
    cancellations_30d INT NOT NULL DEFAULT 0 CHECK (cancellations_30d >= 0),
    blocked_until TIMESTAMPTZ,
    last_active_at TIMESTAMPTZ DEFAULT now(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_users_phone ON users (phone);
CREATE INDEX IF NOT EXISTS idx_users_role_status ON users (role, status);
CREATE INDEX IF NOT EXISTS idx_users_full_name ON users (full_name);

-- Auto-update updated_at on users
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = public
AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER trg_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW
    EXECUTE FUNCTION set_updated_at();

-- ----------------------------------------------------------------------------
-- 2. TRIPS (Рейсы водителей: авто и автобусы)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS trips (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    driver_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    vehicle_type VARCHAR(20) NOT NULL DEFAULT 'car'
        CHECK (vehicle_type IN ('car', 'bus')),
    from_settlement VARCHAR(150) NOT NULL,
    to_settlement VARCHAR(150) NOT NULL,
    intermediate_stops JSONB NOT NULL DEFAULT '[]'::jsonb,
    from_coords JSONB, -- {"lat": 55.75, "lng": 37.61}
    to_coords JSONB,   -- {"lat": 55.90, "lng": 37.80}
    departure_at TIMESTAMPTZ NOT NULL,
    arrival_at TIMESTAMPTZ,
    price_rub INT NOT NULL CHECK (price_rub >= 0),
    boarding_min_price_rub INT DEFAULT 0 CHECK (boarding_min_price_rub >= 0),
    seats_total INT NOT NULL CHECK (seats_total > 0),
    seats_available INT NOT NULL CHECK (seats_available >= 0 AND seats_available <= seats_total),
    allows_luggage BOOLEAN NOT NULL DEFAULT false,
    allows_pets BOOLEAN NOT NULL DEFAULT false,
    has_child_seat BOOLEAN NOT NULL DEFAULT false,
    allows_parcel BOOLEAN NOT NULL DEFAULT false,
    parcel_sizes JSONB NOT NULL DEFAULT '[]'::jsonb, -- ["S", "M", "L"]
    booking_mode VARCHAR(20) NOT NULL DEFAULT 'standard'
        CHECK (booking_mode IN ('standard', 'instant')),
    status VARCHAR(20) NOT NULL DEFAULT 'scheduled'
        CHECK (status IN ('scheduled', 'in_progress', 'completed', 'cancelled')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_trips_driver_id ON trips (driver_id);
CREATE INDEX IF NOT EXISTS idx_trips_route_departure
    ON trips (from_settlement, to_settlement, departure_at);
CREATE INDEX IF NOT EXISTS idx_trips_departure_status
    ON trips (departure_at, status);

-- ----------------------------------------------------------------------------
-- 3. BOOKINGS (Бронирования мест и посылок)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bookings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    trip_id UUID NOT NULL REFERENCES trips(id) ON DELETE CASCADE,
    passenger_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    seats_count INT NOT NULL DEFAULT 1 CHECK (seats_count > 0),
    is_parcel_only BOOLEAN NOT NULL DEFAULT false,
    parcel_size VARCHAR(5) CHECK (parcel_size IS NULL OR parcel_size IN ('S', 'M', 'L')),
    comment TEXT,
    status VARCHAR(20) NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'confirmed', 'rejected', 'cancelled')),
    payment_status VARCHAR(20) NOT NULL DEFAULT 'unpaid'
        CHECK (payment_status IN ('unpaid', 'paid', 'refunded')),
    paid_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_bookings_trip_id ON bookings (trip_id);
CREATE INDEX IF NOT EXISTS idx_bookings_passenger_id ON bookings (passenger_id);
CREATE INDEX IF NOT EXISTS idx_bookings_passenger_unpaid
    ON bookings (passenger_id, status, payment_status);

-- Защита от спам-дублей: один пассажир не может иметь две активные брони на один рейс
CREATE UNIQUE INDEX IF NOT EXISTS uq_bookings_active_per_trip
    ON bookings (trip_id, passenger_id)
    WHERE status IN ('pending', 'confirmed');

-- ----------------------------------------------------------------------------
-- 4. REVIEWS (Полноценная система отзывов + автопересчёт рейтинга)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS reviews (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    trip_id UUID NOT NULL REFERENCES trips(id) ON DELETE CASCADE,
    author_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    target_user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    rating SMALLINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT uq_review_per_trip_pair UNIQUE (trip_id, author_id, target_user_id),
    CONSTRAINT chk_review_no_self CHECK (author_id <> target_user_id)
);

CREATE INDEX IF NOT EXISTS idx_reviews_target_user ON reviews (target_user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_reviews_trip_id ON reviews (trip_id);

-- Автоматический пересчёт rating_avg и reviews_count в таблице users
-- Если отзывов 0 -> rating_avg = 5.0, reviews_count = 0 ("5 звезд, нет отзывов")
CREATE OR REPLACE FUNCTION recalc_user_rating()
RETURNS TRIGGER AS $$
DECLARE
    v_target UUID;
BEGIN
    v_target := COALESCE(NEW.target_user_id, OLD.target_user_id);

    UPDATE users u
    SET
        reviews_count = COALESCE(stats.cnt, 0),
        rating_avg = COALESCE(stats.avg_rating, 5.0),
        updated_at = now()
    FROM (
        SELECT
            COUNT(*)::INT AS cnt,
            ROUND(AVG(rating)::NUMERIC, 1) AS avg_rating
        FROM reviews
        WHERE target_user_id = v_target
    ) stats
    WHERE u.id = v_target;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_reviews_recalc_rating ON reviews;
CREATE TRIGGER trg_reviews_recalc_rating
    AFTER INSERT OR UPDATE OR DELETE ON reviews
    FOR EACH ROW
    EXECUTE FUNCTION recalc_user_rating();

-- ----------------------------------------------------------------------------
-- 5. AUTH_ATTEMPTS (Лог попыток входа для антиспама и rate-limit)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS auth_attempts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    phone VARCHAR(20),
    ip_address VARCHAR(45),
    attempt_type VARCHAR(20) NOT NULL CHECK (attempt_type IN ('send_code', 'verify_code')),
    success BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_auth_attempts_ip_type_time
    ON auth_attempts (ip_address, attempt_type, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_auth_attempts_phone_type_time
    ON auth_attempts (phone, attempt_type, created_at DESC);

-- Enable Row Level Security on all exposed public tables
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE trips ENABLE ROW LEVEL SECURITY;
ALTER TABLE bookings ENABLE ROW LEVEL SECURITY;
ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE auth_attempts ENABLE ROW LEVEL SECURITY;
