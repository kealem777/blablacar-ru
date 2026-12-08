ALTER TABLE public.trips
  ADD COLUMN IF NOT EXISTS from_place_id TEXT,
  ADD COLUMN IF NOT EXISTS to_place_id TEXT,
  ADD COLUMN IF NOT EXISTS stops_geo JSONB NOT NULL DEFAULT '[]'::jsonb,
  ADD COLUMN IF NOT EXISTS segment_prices JSONB NOT NULL DEFAULT '{}'::jsonb,
  ADD COLUMN IF NOT EXISTS vehicle_id UUID REFERENCES public.vehicles(id) ON DELETE SET NULL;

CREATE INDEX IF NOT EXISTS idx_trips_from_place_id ON public.trips (from_place_id);
CREATE INDEX IF NOT EXISTS idx_trips_to_place_id ON public.trips (to_place_id);

-- Backfill place_ids and refresh future dates (+3, +7, +14 days) for the 3 canonical Russian seed trips
UPDATE public.trips
SET status = 'scheduled',
    seats_available = 3,
    from_place_id = COALESCE(from_place_id, 'seed:zarechnoe_voronezh'),
    to_place_id = COALESCE(to_place_id, 'seed:pavlovsk_voronezh'),
    departure_at = NOW() + INTERVAL '3 days',
    arrival_at = NOW() + INTERVAL '3 days 1 hour 15 minutes'
WHERE id = '22222222-2222-2222-2222-222222222201';

UPDATE public.trips
SET status = 'scheduled',
    seats_available = 3,
    from_place_id = COALESCE(from_place_id, 'seed:berezovka_voronezh'),
    to_place_id = COALESCE(to_place_id, 'seed:rossosh_voronezh'),
    departure_at = NOW() + INTERVAL '7 days',
    arrival_at = NOW() + INTERVAL '7 days 1 hour 30 minutes'
WHERE id = '22222222-2222-2222-2222-222222222202';

UPDATE public.trips
SET status = 'scheduled',
    seats_available = 14,
    from_place_id = COALESCE(from_place_id, 'seed:verhniy_mamon_voronezh'),
    to_place_id = COALESCE(to_place_id, 'seed:voronezh_bus_station'),
    departure_at = NOW() + INTERVAL '14 days',
    arrival_at = NOW() + INTERVAL '14 days 3 hours'
WHERE id = '22222222-2222-2222-2222-222222222203';

-- Archive any leftover QA trips created during earlier reviews
UPDATE public.trips
SET status = 'cancelled'
WHERE id NOT IN (
  '22222222-2222-2222-2222-222222222201',
  '22222222-2222-2222-2222-222222222202',
  '22222222-2222-2222-2222-222222222203'
)
AND status IN ('scheduled', 'in_progress');
