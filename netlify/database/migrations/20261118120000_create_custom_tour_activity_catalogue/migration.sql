BEGIN;

CREATE TABLE public.custom_tour_activity_categories (
    id BIGSERIAL PRIMARY KEY,
    category_name VARCHAR(120) NOT NULL UNIQUE,
    default_duration_minutes INTEGER NOT NULL
        CHECK (default_duration_minutes BETWEEN 1 AND 1440),
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_by TEXT,
    updated_by TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE public.custom_tour_activity_catalogue (
    id BIGSERIAL PRIMARY KEY,
    activity_name VARCHAR(200) NOT NULL,
    category_id BIGINT NOT NULL
        REFERENCES public.custom_tour_activity_categories(id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,
    duration_override_minutes INTEGER
        CHECK (
            duration_override_minutes IS NULL
            OR duration_override_minutes BETWEEN 1 AND 1440
        ),
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_by TEXT,
    updated_by TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE UNIQUE INDEX
    idx_custom_tour_activity_categories_name
ON public.custom_tour_activity_categories (LOWER(category_name));

CREATE UNIQUE INDEX
    idx_custom_tour_activity_catalogue_name
ON public.custom_tour_activity_catalogue (LOWER(activity_name));

CREATE INDEX
    idx_custom_tour_activity_catalogue_category
ON public.custom_tour_activity_catalogue (category_id);

INSERT INTO public.custom_tour_activity_categories (
    category_name,
    default_duration_minutes
)
SELECT seed.category_name, seed.duration_minutes
FROM (
    VALUES
        ('Viewpoint / Photo Stop', 30),
        ('Short Sightseeing / Landmark', 45),
        ('Museum / Cultural / Heritage', 90),
        ('Garden / Nature Park / Scenic Grounds', 90),
        ('Shopping', 60),
        ('Beach / Relaxation', 90),
        ('Swimming / Water Activity', 120),
        ('Waterfall / Adventure', 180),
        ('Major Guided / Extended Excursion', 240),
        ('Lunch', 90),
        ('Dinner', 90),
        ('Restroom / Refreshment Break', 15)
) AS seed(category_name, duration_minutes)
WHERE NOT EXISTS (
    SELECT 1
    FROM public.custom_tour_activity_categories existing
    WHERE LOWER(existing.category_name) = LOWER(seed.category_name)
);

INSERT INTO public.custom_tour_activity_catalogue (
    activity_name,
    category_id
)
SELECT
    'Dunn''s River Falls',
    category.id
FROM public.custom_tour_activity_categories category
WHERE category.category_name = 'Waterfall / Adventure'
AND NOT EXISTS (
    SELECT 1
    FROM public.custom_tour_activity_catalogue existing
    WHERE LOWER(existing.activity_name) = LOWER('Dunn''s River Falls')
);

COMMIT;