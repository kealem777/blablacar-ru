-- 007_media_files_and_vehicle_color.sql
-- Хранение загружаемых фото (аватар, фото ТС, СТС) в PostgreSQL + цвет авто + город пользователя

CREATE TABLE IF NOT EXISTS public.media_files (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  kind varchar(30) NOT NULL CHECK (kind IN ('avatar', 'vehicle_photo', 'sts_document')),
  mime_type varchar(64) NOT NULL,
  data_bytes bytea NOT NULL,
  size_bytes integer NOT NULL CHECK (size_bytes > 0 AND size_bytes <= 5242880),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_media_files_user_id ON public.media_files(user_id);
ALTER TABLE public.media_files ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.vehicles
  ADD COLUMN IF NOT EXISTS color varchar(50);

CREATE INDEX IF NOT EXISTS idx_vehicles_user_id ON public.vehicles(user_id);

ALTER TABLE public.users
  ADD COLUMN IF NOT EXISTS city varchar(120);

UPDATE public.vehicles SET photo_url = NULL WHERE photo_url LIKE 'local://%';
UPDATE public.vehicles SET sts_document_url = NULL WHERE sts_document_url LIKE 'local://%';
