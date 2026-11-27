-- Move 100 cases from the November 20 receipt to November 18.
-- Total receipts are unchanged. The remaining 700 cases arrive November 20.
-- The 100-case benefit applies only before the original delivery date.
SELECT forecast_date,
       confirmed_closing_cases AS current_closing_cases,
       CASE
           WHEN forecast_date >= '2026-11-18'
            AND forecast_date < '2026-11-20'
           THEN confirmed_closing_cases + 100
           ELSE confirmed_closing_cases
       END AS proposed_closing_cases
FROM inventory_projection
WHERE dc_id = 'DC-CHI'
  AND sku_id = 'PKG-101'
ORDER BY forecast_date;

