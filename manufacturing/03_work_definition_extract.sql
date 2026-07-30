-- =============================================================================
-- Report      : Work Definition Extract
-- Module      : Oracle Fusion Cloud Manufacturing
-- Purpose     : List work definitions by item with their status, work method
--               and code. Useful to audit which items have an active production
--               process defined before releasing work orders.
-- Objects used: WIS_WORK_DEFINITIONS_V, EGP_SYSTEM_ITEMS_VL,
--               INV_ORGANIZATION_DEFINITIONS_V
-- Parameters  : :P_ORG_CODE (manufacturing plant org code, required)
--               :P_ITEM     (item number, optional - supports wildcard %)
-- Notes       : STATUS_CODE uses lookup ORA_WIS_WD_STATUS (e.g. active values).
--               A work order requires an active work definition for the item.
-- =============================================================================
SELECT iod.organization_code,
       esi.item_number,
       esi.description            AS item_description,
       wd.work_definition_code,
       wd.work_def_name,
       wd.status_code,
       wd.work_method_name,
       wd.production_priority,
       wd.costing_priority
FROM   wis_work_definitions_v wd
       JOIN inv_organization_definitions_v iod
         ON iod.organization_id = wd.organization_id
       JOIN egp_system_items_vl esi
         ON  esi.inventory_item_id = wd.inventory_item_id
         AND esi.organization_id   = wd.organization_id
WHERE  1 = 1
AND    iod.organization_code = :P_ORG_CODE
AND    (:P_ITEM IS NULL OR esi.item_number LIKE :P_ITEM)
ORDER  BY esi.item_number,
          wd.work_definition_code;
