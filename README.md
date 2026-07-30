# Oracle Cloud Reports

A small, practical library of **BI Publisher / OTBI SQL queries** for Oracle Fusion Cloud SCM.
I put these together from hands-on work across Cost Management, Inventory, Manufacturing, and
Quality. They're the queries I keep reaching for when I need to validate setup or pull data
quickly for reconciliation and reporting.

Everything here is **query/metadata only** — there is no customer or company data in this repo.
The sample values in the WHERE clauses are placeholders (bind parameters). Point them at your own
environment before running.

## Reports

**Cost Management**
- `01_item_standard_cost_extract.sql` — Published standard cost by item / cost org / cost book
- `02_standard_cost_element_breakdown.sql` — This-level vs lower-level cost element breakdown
- `03_cost_org_book_setup.sql` — Cost organization to cost book / ledger / calendar mapping

**Inventory**
- `01_onhand_by_item_subinventory.sql` — On-hand quantity by item, subinventory, locator, lot
- `02_lot_expiry_aging.sql` — Lot expiry / shelf-life aging buckets
- `03_material_transactions.sql` — Material transaction history with transaction type

**Manufacturing**
- `01_work_order_status_summary.sql` — Work order counts by status / type / organization
- `02_work_order_extract.sql` — Work order header extract with dates and status
- `03_work_definition_extract.sql` — Work definitions with status and work method

**Quality**
- `01_inspection_event_summary.sql` — Inspected / accepted / rejected by item and work order
- `02_inspection_sample_results.sql` — Sample-level inspection result values

## How to use these

**In BI Publisher (recommended):**
1. Go to *Reports and Analytics > Shared Folders > Custom* and create a new **Data Model**.
2. Add a **SQL Query** data set, set the type to **Standard SQL**, and paste a query.
3. Create the **parameters** referenced by the query (the `:P_...` binds) as list-of-values or text.
4. Save the data model, then build a layout (or use the auto-generated one) and run.

**In OTBI / Analyses:** the table and view names used here are the physical Fusion objects, so
these are meant for BI Publisher data models. For OTBI analyses, use the equivalent subject areas
(for example *Costing - Item Cost Real Time*, *Inventory - Inventory Balances Real Time*,
*Manufacturing - Work Order Performance Real Time*).

## Compatibility

Written against Oracle Fusion Cloud SCM (tested on 25x/26x data models). Fusion adds columns and
views between releases, so if a column isn't present in your pod, check the object in the
[Oracle SCM Tables and Views reference](https://docs.oracle.com/en/cloud/saas/supply-chain-and-manufacturing/26b/oedsc/index.html)
and adjust. Each file lists the objects it uses at the top.

## A note on security

These queries return whatever your BI Publisher / data-access security lets you see. Keep the
repo free of extracted data, screenshots with real identifiers, and connection details. Mask
anything before sharing outputs publicly.

## License

MIT — see [LICENSE](LICENSE).

## Author

Pramod Vadali — Oracle Fusion SCM (Cost Management, Manufacturing, Inventory, Quality).
