BEGIN;

ALTER TABLE public.custom_tour_pricing_config
ADD COLUMN IF NOT EXISTS maximum_meal_duration_minutes
INTEGER NOT NULL DEFAULT 120;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint
    WHERE conname = 'custom_tour_meal_duration_limit_check'
      AND conrelid = 'public.custom_tour_pricing_config'::regclass
  ) THEN
    ALTER TABLE public.custom_tour_pricing_config
    ADD CONSTRAINT custom_tour_meal_duration_limit_check
    CHECK (
      maximum_meal_duration_minutes
      BETWEEN 1 AND 1440
    );
  END IF;
END $$;

COMMIT;
