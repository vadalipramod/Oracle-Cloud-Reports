-- =============================================================================
-- Report      : Material Transaction History
-- Module      : Oracle Fusion Cloud Inventory Management
-- Purpose     : Material transactions for an item/org over a date range with the
--               transaction type name. Useful for tracing stock movements and
--               troubleshooting balance differences.
-- Objects used: INV_MATERIAL_TXNS, INV_TRANSACTION_TYPES_VL,
--               EGP_SYSTEM_ITEMS_VL, INV_ORGANIZATION_DEFINITIONS_V
-- Parameters  : :P_ORG_CODE  (inventory org code, required)
--               :P_ITEM      (item number, optional - supports wildcard %)
--               :P_DATE_FROM (transaction date from, required, DATE)
--               :P_DATE_TO   (transaction date to,   required, DATE)
-- =============================================================================
SELECT iod.organization_code,
       esi.item_number,
       mt.transaction_date,
       tt.transaction_type_name,
       mt.subinventory_code,
       mt.transaction_quantity,
       mt.primary_quantity,
       mt.transaction_id
FROM   inv_material_txns mt
       JOIN inv_organization_definitions_v iod
         ON iod.organization_id = mt.organization_id
       JOIN egp_system_items_vl esi
         ON  esi.inventory_item_id = mt.inventory_item_id
         AND esi.organization_id   = mt.organization_id
       JOIN inv_transaction_types_vl tt
         ON tt.transaction_type_id = mt.transaction_type_id
WHERE  1 = 1
AND    iod.organization_code = :P_ORG_CODE
AND    (:P_ITEM IS NULL OR esi.item_number LIKE :P_ITEM)
AND    mt.transaction_date >= :P_DATE_FROM
AND    mt.transaction_date <  :P_DATE_TO + 1
ORDER  BY mt.transaction_date DESC,
          mt.transaction_id DESC;
