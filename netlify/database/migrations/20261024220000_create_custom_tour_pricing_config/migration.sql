CREATE TABLE IF NOT EXISTS custom_tour_pricing_config (
  id BIGSERIAL PRIMARY KEY,
  version INTEGER NOT NULL UNIQUE CHECK (version > 0),
  usd_exchange_rate NUMERIC(12, 4) NOT NULL CHECK (usd_exchange_rate > 0),
  fuel_price_jmd_per_litre NUMERIC(12, 4) NOT NULL CHECK (fuel_price_jmd_per_litre > 0),
  fuel_efficiency_km_per_litre NUMERIC(12, 4) NOT NULL CHECK (fuel_efficiency_km_per_litre > 0),
  vehicle_allowance_usd_per_km NUMERIC(12, 4) NOT NULL CHECK (vehicle_allowance_usd_per_km >= 0),
  driver_day_rate_jmd NUMERIC(12, 2) NOT NULL CHECK (driver_day_rate_jmd >= 0),
  driver_day_hours NUMERIC(8, 2) NOT NULL CHECK (driver_day_hours > 0),
  target_gross_margin NUMERIC(5, 4) NOT NULL CHECK (target_gross_margin >= 0 AND target_gross_margin < 1),
  minimum_gross_margin NUMERIC(5, 4) NOT NULL CHECK (minimum_gross_margin >= 0.4 AND minimum_gross_margin < 1),
  private_excursion_minimum_usd NUMERIC(10, 2) NOT NULL CHECK (private_excursion_minimum_usd >= 175),
  private_custom_tour_minimum_usd NUMERIC(10, 2) NOT NULL CHECK (private_custom_tour_minimum_usd >= 225),
  full_day_custom_tour_minimum_usd NUMERIC(10, 2) NOT NULL CHECK (full_day_custom_tour_minimum_usd >= 300),
  private_excursion_hours NUMERIC(5, 2) NOT NULL CHECK (private_excursion_hours > 0),
  private_custom_tour_hours NUMERIC(5, 2) NOT NULL CHECK (private_custom_tour_hours > 0),
  full_day_custom_tour_hours NUMERIC(5, 2) NOT NULL CHECK (full_day_custom_tour_hours > 0),
  is_active BOOLEAN NOT NULL DEFAULT FALSE,
  changed_by_user_id TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (target_gross_margin >= minimum_gross_margin)
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_custom_tour_pricing_config_one_active
ON custom_tour_pricing_config (is_active)
WHERE is_active = TRUE;


