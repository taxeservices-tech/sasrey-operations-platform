BEGIN;

ALTER TABLE public.custom_tour_pricing_config
  ADD COLUMN IF NOT EXISTS private_excursion_buffer_minutes INTEGER NOT NULL DEFAULT 15,
  ADD COLUMN IF NOT EXISTS private_custom_tour_buffer_minutes INTEGER NOT NULL DEFAULT 30,
  ADD COLUMN IF NOT EXISTS full_day_custom_tour_buffer_minutes INTEGER NOT NULL DEFAULT 45;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'custom_tour_pricing_private_buffer_check'
      AND conrelid = 'public.custom_tour_pricing_config'::regclass
  ) THEN
    ALTER TABLE public.custom_tour_pricing_config
      ADD CONSTRAINT custom_tour_pricing_private_buffer_check
      CHECK (private_excursion_buffer_minutes BETWEEN 0 AND 1440);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'custom_tour_pricing_half_day_buffer_check'
      AND conrelid = 'public.custom_tour_pricing_config'::regclass
  ) THEN
    ALTER TABLE public.custom_tour_pricing_config
      ADD CONSTRAINT custom_tour_pricing_half_day_buffer_check
      CHECK (private_custom_tour_buffer_minutes BETWEEN 0 AND 1440);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'custom_tour_pricing_full_day_buffer_check'
      AND conrelid = 'public.custom_tour_pricing_config'::regclass
  ) THEN
    ALTER TABLE public.custom_tour_pricing_config
      ADD CONSTRAINT custom_tour_pricing_full_day_buffer_check
      CHECK (full_day_custom_tour_buffer_minutes BETWEEN 0 AND 1440);
  END IF;
END $$;

COMMIT;
