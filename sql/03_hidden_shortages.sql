-- Daily exceptions. Negative balances represent unmet demand carried forward.
SELECT forecast_date,
       dc_id,
       sku_id,
       requested_closing_cases,
       confirmed_closing_cases,
       -confirmed_closing_cases AS shortage_cases
FROM inventory_projection
WHERE requested_closing_cases >= 0
  AND confirmed_closing_cases < 0
ORDER BY forecast_date, shortage_cases DESC;

-- One summary row per product and distribution center.
-- The first date and peak quantity can come from different daily records.
SELECT dc_id,
       sku_id,
       MIN(forecast_date) AS first_hidden_shortage_date,
       MAX(-confirmed_closing_cases) AS peak_hidden_shortage_cases
FROM inventory_projection
WHERE requested_closing_cases >= 0
  AND confirmed_closing_cases < 0
GROUP BY dc_id, sku_id
ORDER BY first_hidden_shortage_date, dc_id, sku_id;

