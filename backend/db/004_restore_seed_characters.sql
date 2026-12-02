-- ============================================================================
-- Migration 004: Restore canonical TZ/Figma characters & fix trip casing/times
-- ============================================================================

-- Restore Anastasia Smirnova (+79991234567) with Toyota Camry
UPDATE users
SET full_name = 'Анастасия Смирнова',
    role      = 'both',
    car_model = 'Toyota Camry',
    car_plate = 'А 123 ВС 77',
    car_color = 'Белый'
WHERE id = '11111111-1111-1111-1111-111111111103';

-- Ensure Viktor Orlov (+79991112233)
UPDATE users
SET full_name = 'Виктор Орлов',
    car_model = 'Toyota Camry',
    car_plate = '7777 AA-7',
    car_color = 'Белый'
WHERE id = '11111111-1111-1111-1111-111111111101';

-- Ensure Alexey Morozov (+79994445566)
UPDATE users
SET full_name = 'Алексей Морозов',
    car_model = 'Lada Largus',
    car_plate = 'A123BC-77',
    car_color = 'Серебристый'
WHERE id = '11111111-1111-1111-1111-111111111102';

-- Capitalize city casing and fix missing/same arrival_at timestamps on trips
UPDATE trips
SET from_settlement = 'Саратов'
WHERE id = 'e40a7289-9273-46bd-a26a-be7e9c85fa77';

UPDATE trips
SET arrival_at = departure_at + interval '3 hours'
WHERE arrival_at IS NULL OR arrival_at <= departure_at;
