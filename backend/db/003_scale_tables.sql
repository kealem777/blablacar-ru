-- ============================================================================
-- Migration 003: Production Scale Tables for «Путь» (Supabase PostgreSQL)
-- Covers: vehicles, saved_routes, payment_methods (tokenized), payment_transactions,
-- complaints, chat_messages, notification_preferences
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. VEHICLES (Автомобили и автобусы водителей + документы СТС)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS vehicles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    brand VARCHAR(80) NOT NULL,
    model VARCHAR(80) NOT NULL,
    vehicle_type VARCHAR(20) NOT NULL DEFAULT 'car'
        CHECK (vehicle_type IN ('car', 'bus')),
    plate_number VARCHAR(20) NOT NULL,
    seats_count INT NOT NULL CHECK (seats_count > 0 AND seats_count <= 60),
    photo_url TEXT,
    sts_document_url TEXT,
    is_verified BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_vehicles_user_id ON vehicles (user_id);

CREATE OR REPLACE TRIGGER trg_vehicles_updated_at
    BEFORE UPDATE ON vehicles
    FOR EACH ROW
    EXECUTE FUNCTION set_updated_at();

-- ----------------------------------------------------------------------------
-- 2. SAVED_ROUTES (Сохранённые маршруты пассажиров и водителей)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS saved_routes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(120) NOT NULL,
    from_settlement VARCHAR(150) NOT NULL,
    to_settlement VARCHAR(150) NOT NULL,
    from_coords JSONB,
    to_coords JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_saved_routes_user_id ON saved_routes (user_id, created_at DESC);

-- ----------------------------------------------------------------------------
-- 3. PAYMENT_METHODS (Токены карт и СБП для платёжного шлюза без хранения PAN)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS payment_methods (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    provider VARCHAR(40) NOT NULL DEFAULT 'yookassa'
        CHECK (provider IN ('yookassa', 'sbp', 'tinkoff', 'cloudpayments')),
    payment_token TEXT NOT NULL,
    method_type VARCHAR(20) NOT NULL DEFAULT 'card'
        CHECK (method_type IN ('card', 'sbp')),
    card_brand VARCHAR(20), -- Mir | Visa | MasterCard
    card_last4 CHAR(4),
    expiry_mm_yy CHAR(5),
    is_default BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_payment_methods_user_id ON payment_methods (user_id);

-- Гарантируем максимум один способ оплаты по умолчанию на пользователя
CREATE UNIQUE INDEX IF NOT EXISTS uq_payment_methods_one_default
    ON payment_methods (user_id)
    WHERE is_default = true;

-- ----------------------------------------------------------------------------
-- 4. PAYMENT_TRANSACTIONS (История оплат комиссии и возвратов)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS payment_transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    booking_id UUID NOT NULL REFERENCES bookings(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    payment_method_id UUID REFERENCES payment_methods(id) ON DELETE SET NULL,
    provider VARCHAR(40) NOT NULL DEFAULT 'yookassa',
    external_payment_id VARCHAR(120),
    amount_rub INT NOT NULL CHECK (amount_rub >= 0),
    commission_rub INT NOT NULL DEFAULT 0 CHECK (commission_rub >= 0),
    status VARCHAR(20) NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'succeeded', 'refunded', 'failed')),
    refund_reason TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_payment_tx_booking_id ON payment_transactions (booking_id);
CREATE INDEX IF NOT EXISTS idx_payment_tx_user_id ON payment_transactions (user_id, created_at DESC);

CREATE OR REPLACE TRIGGER trg_payment_transactions_updated_at
    BEFORE UPDATE ON payment_transactions
    FOR EACH ROW
    EXECUTE FUNCTION set_updated_at();

-- ----------------------------------------------------------------------------
-- 5. COMPLAINTS (Жалобы и обращения в поддержку)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS complaints (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    author_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    target_user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    trip_id UUID REFERENCES trips(id) ON DELETE SET NULL,
    category VARCHAR(80) NOT NULL,
    description TEXT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'open'
        CHECK (status IN ('open', 'in_review', 'resolved')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_complaints_author_id ON complaints (author_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_complaints_status ON complaints (status, created_at DESC);

CREATE OR REPLACE TRIGGER trg_complaints_updated_at
    BEFORE UPDATE ON complaints
    FOR EACH ROW
    EXECUTE FUNCTION set_updated_at();

-- ----------------------------------------------------------------------------
-- 6. CHAT_MESSAGES (Сообщения между водителем и пассажиром по поездке)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS chat_messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    trip_id UUID NOT NULL REFERENCES trips(id) ON DELETE CASCADE,
    sender_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    recipient_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    body TEXT NOT NULL,
    read_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_chat_messages_trip_time
    ON chat_messages (trip_id, created_at ASC);
CREATE INDEX IF NOT EXISTS idx_chat_messages_unread
    ON chat_messages (recipient_id, read_at)
    WHERE read_at IS NULL;

-- ----------------------------------------------------------------------------
-- 7. NOTIFICATION_PREFERENCES (Настройки Push и уведомлений)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS notification_preferences (
    user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    push_enabled BOOLEAN NOT NULL DEFAULT true,
    bookings_enabled BOOLEAN NOT NULL DEFAULT true,
    chat_enabled BOOLEAN NOT NULL DEFAULT true,
    payments_enabled BOOLEAN NOT NULL DEFAULT true,
    promo_enabled BOOLEAN NOT NULL DEFAULT false,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE OR REPLACE TRIGGER trg_notification_prefs_updated_at
    BEFORE UPDATE ON notification_preferences
    FOR EACH ROW
    EXECUTE FUNCTION set_updated_at();

-- Row Level Security enabled on all new tables
ALTER TABLE vehicles ENABLE ROW LEVEL SECURITY;
ALTER TABLE saved_routes ENABLE ROW LEVEL SECURITY;
ALTER TABLE payment_methods ENABLE ROW LEVEL SECURITY;
ALTER TABLE payment_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE complaints ENABLE ROW LEVEL SECURITY;
ALTER TABLE chat_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE notification_preferences ENABLE ROW LEVEL SECURITY;
