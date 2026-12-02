-- Archive QA clutter trips so active feed contains only clean Russian small-town routes
UPDATE public.trips
SET status = 'cancelled'
WHERE id IN (
  'dce3c594-77d8-49a1-a6a4-d365d5a7e021',
  '2f49c0aa-329f-4e71-b6a8-d9ba93d288cc',
  'e40a7289-9273-46bd-a26a-be7e9c85fa77',
  '56db5e94-d280-4757-98a5-782c1c86fe79'
);

-- Refresh canonical Russian small-town seed trips with upcoming dates (+2, +5, +14 days)
UPDATE public.trips
SET status = 'scheduled',
    seats_available = 3,
    departure_at = NOW() + INTERVAL '2 days',
    arrival_at = NOW() + INTERVAL '2 days 1 hour 15 minutes'
WHERE id = '22222222-2222-2222-2222-222222222201';

UPDATE public.trips
SET status = 'scheduled',
    seats_available = 3,
    departure_at = NOW() + INTERVAL '5 days',
    arrival_at = NOW() + INTERVAL '5 days 1 hour 30 minutes'
WHERE id = '22222222-2222-2222-2222-222222222202';

UPDATE public.trips
SET status = 'scheduled',
    seats_available = 14,
    departure_at = NOW() + INTERVAL '14 days',
    arrival_at = NOW() + INTERVAL '14 days 3 hours'
WHERE id = '22222222-2222-2222-2222-222222222203';
