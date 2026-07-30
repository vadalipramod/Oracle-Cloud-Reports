-- =============================================================================
-- Report      : Standard Cost Element Breakdown
-- Module      : Oracle Fusion Cloud Cost Management
-- Purpose     : Break a standard cost into its cost elements, split by
--               This Level vs Lower Level. Useful to explain how a rolled-up
--               cost was built (material, resource, overhead, etc.).
-- Objects used: CST_STD_COSTS, CST_STD_COST_DETAILS, CST_COST_ELEMENTS_VL,
--               EGP_SYSTEM_ITEMS_VL, CST_COST_BOOKS_VL
-- Parameters  : :P_ITEM       (item number, required - supports wildcard %)
--               :P_COST_BOOK  (cost book code, optional)
-- Notes       : UNIT_COST on the detail is in base (cost book) currency;
--               ENTERED_UNIT_COST is in the entered currency.
-- =============================================================================
SELECT esi.item_number,
       cb.cost_book_code,
       ce.cost_element_name,
       sd.cost_level_code,                    -- THIS_LEVEL / LOWER_LEVEL
       sd.entered_unit_cost,
       sd.entered_currency_code,
       sd.unit_cost                           AS base_unit_cost
FROM   cst_std_costs           sc
       JOIN cst_std_cost_details sd
         ON sd.std_cost_id = sc.std_cost_id
       JOIN cst_cost_elements_vl ce
         ON ce.cost_element_id = sd.cost_element_id
       JOIN egp_system_items_vl esi
         ON  esi.inventory_item_id = sc.inventory_item_id
         AND esi.organization_id   = sc.inventory_org_id
       JOIN cst_cost_books_vl cb
         ON cb.cost_book_id = sc.cost_book_id
WHERE  1 = 1
AND    esi.item_number LIKE :P_ITEM
AND    (:P_COST_BOOK IS NULL OR cb.cost_book_code = :P_COST_BOOK)
AND    sc.cost_type = 'STANDARD'
ORDER  BY esi.item_number,
          cb.cost_book_code,
          sd.cost_level_code,
          ce.cost_element_name;
