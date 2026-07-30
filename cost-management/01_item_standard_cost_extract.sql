-- =============================================================================
-- Report      : Item Standard Cost Extract
-- Module      : Oracle Fusion Cloud Cost Management
-- Purpose     : Pull the published standard cost for each item by cost
--               organization and cost book. Handy for reviewing a cost update /
--               scenario publish and for reconciling item valuation.
-- Objects used: CST_STD_COSTS_V, EGP_SYSTEM_ITEMS_VL, CST_COST_BOOKS_VL
-- Parameters  : :P_COST_BOOK  (cost book code, optional)
--               :P_ITEM       (item number, optional - supports wildcard %)
-- Notes       : CST_STD_COSTS_V.TOTAL_COST is the fully rolled-up unit cost in
--               the cost book currency. Filter STATUS_CODE if you only want
--               published costs.
-- =============================================================================
SELECT esi.item_number,
       esi.description                AS item_description,
       cb.cost_book_code,
       scv.total_cost                 AS unit_cost,
       scv.currency_code,
       scv.uom_code,
       scv.status_code,
       scv.std_cost_source
FROM   cst_std_costs_v   scv
       JOIN egp_system_items_vl esi
         ON  esi.inventory_item_id = scv.inventory_item_id
         AND esi.organization_id   = scv.inventory_org_id
       JOIN cst_cost_books_vl cb
         ON  cb.cost_book_id = scv.cost_book_id
WHERE  1 = 1
AND    (:P_COST_BOOK IS NULL OR cb.cost_book_code = :P_COST_BOOK)
AND    (:P_ITEM      IS NULL OR esi.item_number LIKE :P_ITEM)
ORDER  BY cb.cost_book_code,
          esi.item_number;
