BEGIN;

ALTER TABLE public.tour_promotion_redemptions
    ADD COLUMN IF NOT EXISTS promotion_id BIGINT;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.table_constraints
        WHERE constraint_schema = 'public'
          AND table_name = 'tour_promotion_redemptions'
          AND constraint_name = 'tour_promotion_redemptions_promotion_id_fkey'
    ) THEN
        ALTER TABLE public.tour_promotion_redemptions
            ADD CONSTRAINT tour_promotion_redemptions_promotion_id_fkey
            FOREIGN KEY (promotion_id)
            REFERENCES public.tour_promotions(id)
            ON DELETE RESTRICT;
    END IF;
END;
$$;

CREATE INDEX IF NOT EXISTS
    idx_tour_promotion_redemptions_promotion_id
ON public.tour_promotion_redemptions (promotion_id);

COMMIT;
