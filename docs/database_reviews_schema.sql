-- Full relational schema for user reviews (PostgreSQL / Supabase ready).
-- Even though the test build does not expose a review submission UI yet,
-- the database supports full Driver <-> Passenger review storage and aggregation.
-- When a user has 0 reviews, the view returns effective_rating = 5.0 and reviews_count = 0.

CREATE TABLE IF NOT EXISTS user_reviews (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    trip_id UUID NOT NULL,
    author_id UUID NOT NULL,
    target_user_id UUID NOT NULL,
    rating SMALLINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_user_review_per_trip UNIQUE (trip_id, author_id, target_user_id),
    CONSTRAINT chk_no_self_review CHECK (author_id <> target_user_id)
);

CREATE INDEX IF NOT EXISTS idx_user_reviews_target_user
    ON user_reviews (target_user_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_user_reviews_trip
    ON user_reviews (trip_id);

CREATE OR REPLACE VIEW user_rating_summary AS
SELECT
    target_user_id AS user_id,
    COUNT(*)::INT AS reviews_count,
    COALESCE(ROUND(AVG(rating)::NUMERIC, 1), 5.0)::DOUBLE PRECISION AS effective_rating
FROM user_reviews
GROUP BY target_user_id;
