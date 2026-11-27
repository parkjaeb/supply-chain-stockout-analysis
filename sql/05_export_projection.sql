-- Export this result as inventory_projection.csv for Power BI.
SELECT *
FROM inventory_projection
ORDER BY dc_id, sku_id, forecast_date;

