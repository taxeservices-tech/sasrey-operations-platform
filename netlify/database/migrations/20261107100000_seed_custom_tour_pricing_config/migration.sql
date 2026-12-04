INSERT INTO custom_tour_pricing_config (
  version,
  usd_exchange_rate,
  fuel_price_jmd_per_litre,
  fuel_efficiency_km_per_litre,
  vehicle_allowance_usd_per_km,
  driver_day_rate_jmd,
  driver_day_hours,
  target_gross_margin,
  minimum_gross_margin,
  private_excursion_minimum_usd,
  private_custom_tour_minimum_usd,
  full_day_custom_tour_minimum_usd,
  private_excursion_hours,
  private_custom_tour_hours,
  full_day_custom_tour_hours,
  is_active
)
SELECT
  1,
  159.66,
  258.62,
  11.5,
  0.20,
  12000,
  10,
  0.40,
  0.35,
  175,
  225,
  300,
  5,
  8,
  10,
  TRUE
WHERE NOT EXISTS (
  SELECT 1
  FROM custom_tour_pricing_config
  WHERE version = 1
);
