-- Build the two daily inventory projections from the November 16 opening snapshot.
CREATE VIEW IF NOT EXISTS inventory_projection AS
WITH requested_receipts AS (
    SELECT dc_id,
           sku_id,
           requested_receipt_date AS receipt_date,
           SUM(CAST(open_cases AS INTEGER)) AS receipt_cases
    FROM open_purchase_orders
    GROUP BY dc_id, sku_id, requested_receipt_date
),
confirmed_receipts AS (
    SELECT dc_id,
           sku_id,
           confirmed_receipt_date AS receipt_date,
           SUM(CAST(open_cases AS INTEGER)) AS receipt_cases
    FROM open_purchase_orders
    GROUP BY dc_id, sku_id, confirmed_receipt_date
)
SELECT f.forecast_date,
       f.dc_id,
       f.sku_id,
       CAST(i.opening_cases AS INTEGER) AS opening_cases,
       CAST(f.forecast_cases AS INTEGER) AS forecast_cases,
       COALESCE(r.receipt_cases, 0) AS requested_receipts,
       COALESCE(c.receipt_cases, 0) AS confirmed_receipts,
       CAST(i.opening_cases AS INTEGER)
       + SUM(
           COALESCE(r.receipt_cases, 0)
           - CAST(f.forecast_cases AS INTEGER)
       ) OVER (
           PARTITION BY f.dc_id, f.sku_id
           ORDER BY f.forecast_date
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS requested_closing_cases,
       CAST(i.opening_cases AS INTEGER)
       + SUM(
           COALESCE(c.receipt_cases, 0)
           - CAST(f.forecast_cases AS INTEGER)
       ) OVER (
           PARTITION BY f.dc_id, f.sku_id
           ORDER BY f.forecast_date
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS confirmed_closing_cases
FROM daily_forecast AS f
JOIN opening_inventory AS i
    ON f.dc_id = i.dc_id
   AND f.sku_id = i.sku_id
   AND i.snapshot_date = '2026-11-16'
LEFT JOIN requested_receipts AS r
    ON f.dc_id = r.dc_id
   AND f.sku_id = r.sku_id
   AND f.forecast_date = r.receipt_date
LEFT JOIN confirmed_receipts AS c
    ON f.dc_id = c.dc_id
   AND f.sku_id = c.sku_id
   AND f.forecast_date = c.receipt_date
ORDER BY f.dc_id, f.sku_id, f.forecast_date;
