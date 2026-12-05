BEGIN;

CREATE TABLE IF NOT EXISTS public.tour_promotion_redemptions (
    id BIGSERIAL PRIMARY KEY,
    promotion_code TEXT NOT NULL,
    booking_reference TEXT NOT NULL UNIQUE,
    tour_type TEXT NOT NULL,

    original_price NUMERIC(10, 2) NOT NULL
        CHECK (original_price >= 0),

    discount_amount NUMERIC(10, 2) NOT NULL
        CHECK (discount_amount >= 0),

    final_price NUMERIC(10, 2) NOT NULL
        CHECK (final_price >= 0),

    redeemed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    status TEXT NOT NULL DEFAULT 'reserved'
        CHECK (status IN ('reserved', 'confirmed', 'cancelled'))
);

CREATE INDEX IF NOT EXISTS idx_tour_promotion_redemptions_code
    ON public.tour_promotion_redemptions (UPPER(promotion_code));

CREATE INDEX IF NOT EXISTS idx_tour_promotion_redemptions_status
    ON public.tour_promotion_redemptions (status);

COMMIT;