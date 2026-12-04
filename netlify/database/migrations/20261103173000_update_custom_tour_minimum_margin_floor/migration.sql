BEGIN;

ALTER TABLE custom_tour_pricing_config
DROP CONSTRAINT IF EXISTS custom_tour_pricing_config_minimum_gross_margin_check;

ALTER TABLE custom_tour_pricing_config
ADD CONSTRAINT custom_tour_pricing_config_minimum_gross_margin_check
CHECK (minimum_gross_margin >= 0.35 AND minimum_gross_margin < 1);

COMMIT;
