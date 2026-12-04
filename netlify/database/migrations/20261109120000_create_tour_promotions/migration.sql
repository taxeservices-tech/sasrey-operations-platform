BEGIN;

CREATE TABLE IF NOT EXISTS public.tour_promotions (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    code TEXT NOT NULL,
    description TEXT NOT NULL,

    discount_type TEXT NOT NULL,
    discount_value NUMERIC(10,2) NOT NULL,
    maximum_discount NUMERIC(10,2),
    minimum_booking_amount NUMERIC(10,2) NOT NULL DEFAULT 0,

    applicable_tour_types TEXT[] NOT NULL,

    starts_at TIMESTAMPTZ NOT NULL,
    ends_at TIMESTAMPTZ NOT NULL,

    usage_limit INTEGER,

    active BOOLEAN NOT NULL DEFAULT FALSE,
    approved BOOLEAN NOT NULL DEFAULT FALSE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_by TEXT,

    CONSTRAINT tour_promotions_code_not_blank
        CHECK (BTRIM(code) <> ''),

    CONSTRAINT tour_promotions_description_not_blank
        CHECK (BTRIM(description) <> ''),

    CONSTRAINT tour_promotions_discount_type_check
        CHECK (discount_type IN ('percentage', 'fixed')),

    CONSTRAINT tour_promotions_discount_value_check
        CHECK (
            (discount_type = 'percentage' AND discount_value BETWEEN 1 AND 30)
            OR
            (discount_type = 'fixed' AND discount_value > 0)
        ),

    CONSTRAINT tour_promotions_maximum_discount_check
        CHECK (maximum_discount IS NULL OR maximum_discount > 0),

    CONSTRAINT tour_promotions_minimum_booking_check
        CHECK (minimum_booking_amount >= 0),

    CONSTRAINT tour_promotions_applicable_types_check
        CHECK (
            CARDINALITY(applicable_tour_types) > 0
            AND applicable_tour_types <@ ARRAY[
                'Private Excursion',
                'Private Custom Tour',
                'Full-Day Private Custom Tour'
            ]::TEXT[]
        ),

    CONSTRAINT tour_promotions_date_range_check
        CHECK (ends_at > starts_at),

    CONSTRAINT tour_promotions_usage_limit_check
        CHECK (usage_limit IS NULL OR usage_limit > 0)
);

CREATE UNIQUE INDEX IF NOT EXISTS
    tour_promotions_code_normalized_unique
ON public.tour_promotions (LOWER(BTRIM(code)));

CREATE INDEX IF NOT EXISTS
    tour_promotions_active_dates_idx
ON public.tour_promotions (active, approved, starts_at, ends_at);

COMMIT;
