-- =============================================================================
-- Report      : On-Hand by Item, Subinventory, Locator and Lot
-- Module      : Oracle Fusion Cloud Inventory Management
-- Purpose     : Current on-hand quantity rolled up to item / subinventory /
--               locator / lot. Everyday query for stock validation and cycle
--               count prep.
-- Objects used: INV_ONHAND_QUANTITIES_DETAIL, EGP_SYSTEM_ITEMS_VL,
--               INV_ORGANIZATION_DEFINITIONS_V, INV_ITEM_LOCATIONS
-- Parameters  : :P_ORG_CODE (inventory org code, required)
--               :P_ITEM     (item number, optional - supports wildcard %)
-- Notes       : On-hand is a stack of receipt rows; sum PRIMARY_TRANSACTION_QUANTITY
--               to get the balance. Locator is outer-joined for orgs not under
--               locator control.
-- =============================================================================
SELECT iod.organization_code,
       esi.item_number,
       esi.description               AS item_description,
       ohd.subinventory_code,
       loc.segment1                  AS locator,
       ohd.lot_number,
       SUM(ohd.primary_transaction_quantity) AS onhand_qty,
       esi.primary_uom_code          AS uom
FROM   inv_onhand_quantities_detail ohd
       JOIN inv_organization_definitions_v iod
         ON iod.organization_id = ohd.organization_id
       JOIN egp_system_items_vl esi
         ON  esi.inventory_item_id = ohd.inventory_item_id
         AND esi.organization_id   = ohd.organization_id
       LEFT JOIN inv_item_locations loc
         ON loc.inventory_location_id = ohd.locator_id
WHERE  1 = 1
AND    iod.organization_code = :P_ORG_CODE
AND    (:P_ITEM IS NULL OR esi.item_number LIKE :P_ITEM)
GROUP  BY iod.organization_code,
          esi.item_number,
          esi.description,
          ohd.subinventory_code,
          loc.segment1,
          ohd.lot_number,
          esi.primary_uom_code
HAVING SUM(ohd.primary_transaction_quantity) <> 0
ORDER  BY esi.item_number,
          ohd.subinventory_code,
          loc.segment1,
          ohd.lot_number;
