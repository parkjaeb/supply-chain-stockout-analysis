-- Investigate the two open order lines for Chicago's takeout containers.
SELECT po_id,
       po_line,
       open_cases,
       requested_receipt_date,
       confirmed_receipt_date
FROM open_purchase_orders
WHERE dc_id = 'DC-CHI'
  AND sku_id = 'PKG-101'
ORDER BY requested_receipt_date, po_id, po_line;

