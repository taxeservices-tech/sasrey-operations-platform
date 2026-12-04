BEGIN;

ALTER TABLE public.tour_promotion_redemptions
    ADD COLUMN reservation_expires_at TIMESTAMPTZ;

UPDATE public.tour_promotion_redemptions
SET reservation_expires_at = redeemed_at + INTERVAL '30 minutes'
WHERE status = 'reserved';

ALTER TABLE public.tour_promotion_redemptions
    ALTER COLUMN reservation_expires_at
    SET DEFAULT (NOW() + INTERVAL '30 minutes');

ALTER TABLE public.tour_promotion_redemptions
    ADD CONSTRAINT tour_promotion_redemptions_reservation_expiry_check
    CHECK (
        status <> 'reserved'
        OR reservation_expires_at IS NOT NULL
    );

CREATE INDEX idx_tour_promotion_redemptions_active_expiry
    ON public.tour_promotion_redemptions (reservation_expires_at)
    WHERE status = 'reserved';

COMMIT;
