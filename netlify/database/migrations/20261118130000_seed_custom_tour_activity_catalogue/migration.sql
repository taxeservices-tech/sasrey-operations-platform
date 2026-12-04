BEGIN;

INSERT INTO public.custom_tour_activity_catalogue (
    activity_name,
    category_id,
    duration_override_minutes
)
SELECT
    seed.activity_name,
    category.id,
    seed.duration_override_minutes
FROM (
    VALUES
        ('Coffee Farm Visit', 'Garden / Nature Park / Scenic Grounds', NULL::INTEGER),
        ('Rum Distillery Tour', 'Museum / Cultural / Heritage', NULL::INTEGER),
        ('Local Craft Market Visit', 'Shopping', NULL::INTEGER),
        ('Local Fishing Village Visit', 'Short Sightseeing / Landmark', NULL::INTEGER),
        ('Jamaican Cultural Village Visit', 'Museum / Cultural / Heritage', NULL::INTEGER),
        ('Local Food Tasting Experience', 'Lunch', NULL::INTEGER),
        ('Scenic Countryside Drive & Photo Stops', 'Viewpoint / Photo Stop', NULL::INTEGER),
        ('Botanical Garden Visit', 'Garden / Nature Park / Scenic Grounds', NULL::INTEGER),
        ('River Rafting Experience', 'Swimming / Water Activity', NULL::INTEGER),
        ('Bamboo Rafting Experience', 'Swimming / Water Activity', NULL::INTEGER),
        ('Horseback Riding Experience', 'Major Guided / Extended Excursion', 120),
        ('ATV Adventure', 'Major Guided / Extended Excursion', 120),
        ('Zipline Adventure', 'Major Guided / Extended Excursion', 120),
        ('River Tubing Experience', 'Swimming / Water Activity', NULL::INTEGER),
        ('Beach Club Visit', 'Beach / Relaxation', NULL::INTEGER),
        ('Local Shopping & Souvenir Stop', 'Shopping', NULL::INTEGER),
        ('Historical Town Walking Tour', 'Museum / Cultural / Heritage', NULL::INTEGER),
        ('Water Sports Experience', 'Swimming / Water Activity', NULL::INTEGER),
        ('Nature Trail / Hiking Experience', 'Garden / Nature Park / Scenic Grounds', NULL::INTEGER),
        ('Local Restaurant Stop', 'Lunch', NULL::INTEGER)
) AS seed(activity_name, category_name, duration_override_minutes)
JOIN public.custom_tour_activity_categories category
    ON LOWER(category.category_name) = LOWER(seed.category_name)
WHERE NOT EXISTS (
    SELECT 1
    FROM public.custom_tour_activity_catalogue existing
    WHERE LOWER(existing.activity_name) = LOWER(seed.activity_name)
);

COMMIT;