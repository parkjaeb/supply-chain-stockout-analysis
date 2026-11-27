# Supply Chain Stockout Risk Analysis

A supply chain planning portfolio project using Excel, SQLite, and Power BI to identify inventory shortages hidden by requested supplier delivery dates.

The analysis found hidden shortages for two products at the Chicago distribution center. A delivery scenario covered the projected 100-case shortage for takeout containers by moving part of a delivery earlier.

## Report preview

![Power BI report showing requested and confirmed inventory for Chicago takeout containers](screenshots/report-preview.png)

*Latest screenshot provided during the project walkthrough.*

[Download the Power BI report](powerbi/stockout-risk.pbix)

## Business problem

A planning report can show sufficient inventory when it counts an incoming order on its requested date, even though the supplier has confirmed a later date.

This project asks:

- Which product-location combinations have shortages hidden by that date difference?
- When does each hidden shortage begin, and how large does it become?
- Could moving part of a delivery earlier cover forecast demand?

The project uses fictional restaurant-packaging data inspired by a supply chain planning analyst job description. All companies, products, inventory quantities, and orders in the dataset are simulated. This is an independent learning project.

## Data

The forecast covers November 16–29, 2026, across 10 products and two distribution centers. All planning quantities are cases.

| Source | Rows | Each row represents |
|---|---:|---|
| Products | 10 | One product |
| Distribution centers | 2 | One distribution center |
| Opening inventory | 20 | One product-location balance at the start of November 16 |
| Daily forecast | 280 | One date, product, and location |
| Open purchase orders | 40 | One purchase-order line with requested and confirmed receipt dates |

Product and location identifiers connect the tables. Purchase-order receipts are grouped by product, location, and date before they are joined to the forecast, preventing multiple order lines from duplicating demand.

## Workflow

### Excel validation

I started with Chicago's takeout containers, 300 opening cases, and 100 cases of daily forecast demand. I calculated closing inventory under requested and confirmed receipt dates.

Closing inventory = previous closing inventory + receipts − forecast demand.

The 800-case delivery was requested for November 18 and confirmed for November 20. The calculation showed 700 cases remaining under the requested schedule on November 19, compared with 100 cases short under the confirmed schedule.

The included Excel file is the original learning starter. It contains the source tabs, first-day formulas, and practice cells for completing the seven-day validation.

### SQL analysis

I investigated the purchase-order lines, joined opening inventory and receipts to the daily forecast, and used window functions to calculate two inventory projections.

- CTEs organize receipts by requested and confirmed dates.
- SUM and GROUP BY combine receipts arriving on the same date.
- LEFT JOIN retains forecast days without deliveries.
- COALESCE fills missing receipt quantities with zero.
- SUM OVER calculates cumulative receipts minus forecast demand.
- PARTITION BY keeps each product-location calculation separate.

The inventory_projection view produces 280 daily records. The hidden-shortage filter keeps records where requested closing inventory is at least zero and confirmed closing inventory is negative.

### Power BI report

I exported the daily projections to CSV and used Power BI to compare the two schedules. The report contains:

- A line chart of requested and confirmed closing inventory.
- Single-select distribution center and product slicers.
- A Shortage Pin measure configured as a marker series.
- A fixed delivery-scenario explanation for Chicago's PKG-101.

The report imports a CSV snapshot. Regenerating the CSV and refreshing Power BI updates the report. The written scenario remains specific to Chicago's takeout containers when slicers change.

## Findings

| Distribution center | Product | First hidden shortage | Peak hidden shortage |
|---|---|---|---:|
| Chicago | PKG-101 — Fiber takeout containers | November 19, 2026 | 100 cases |
| Chicago | PKG-106 — Two-compartment trays | November 22, 2026 | 41 cases |

These are shortages hidden by the requested schedule. Other shortages can exist under both schedules.

For the trays, the shortage increases from 10 cases on November 22 to 41 cases on November 23. The 41-case balance includes the previous day's unmet demand. Adding these daily balances would double-count part of the shortage.

The first hidden shortage date and peak quantity can come from different dates.

## Delivery scenario

The scenario moves 100 cases of PKG-101 from the November 20 delivery to November 18. The remaining 700 cases arrive on November 20.

| Date | Current confirmed closing | Proposed closing |
|---|---:|---:|
| November 18 | 0 | 100 |
| November 19 | -100 | 0 |
| November 20 | 600 | 600 |

This covers forecast demand throughout the 14-day period and preserves Friday's closing balance. Thursday closes at zero, leaving no inventory buffer.

The simulation assumes the supplier can make the partial delivery. Feasibility and additional delivery cost require confirmation. No realized operational or cost savings are claimed.

## Repository structure

```text
supply-chain-stockout-analysis/
├── README.md
├── data/
│   ├── raw/                         Five fictional source CSVs
│   └── processed/                   Projections, exceptions, and scenario results
├── database/
│   └── stockout_risk.db             Saved SQLite database
├── excel/
│   └── inventory-validation-starter.xlsx
├── sql/
│   ├── 01_inspect_purchase_orders.sql
│   ├── 02_inventory_projection.sql
│   ├── 03_hidden_shortages.sql
│   ├── 04_delivery_scenario.sql
│   └── 05_export_projection.sql
├── powerbi/
│   └── stockout-risk.pbix
└── screenshots/
    └── report-preview.png
```

## Skills demonstrated

Excel inventory roll-forwards, SQL joins, CTEs, aggregations, window functions, data validation, Power BI slicers and line charts, root cause analysis, and delivery scenario evaluation.

