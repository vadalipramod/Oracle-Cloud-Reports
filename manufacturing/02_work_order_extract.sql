-- =============================================================================
-- Report      : Work Order Header Extract
-- Module      : Oracle Fusion Cloud Manufacturing
-- Purpose     : Work order list with item, status, planned/actual dates and
--               quantities. Base extract for schedule reviews and progress
--               tracking.
-- Objects used: WIE_WORK_ORDERS_B, WIE_WO_STATUSES_VL, EGP_SYSTEM_ITEMS_VL,
--               INV_ORGANIZATION_DEFINITIONS_V
-- Parameters  : :P_ORG_CODE   (manufacturing plant org code, required)
--               :P_STATUS     (work order system status code, optional
--                              e.g. ORA_RELEASED, ORA_ON_HOLD, ORA_COMPLETED)
-- =============================================================================
SELECT iod.organization_code,
       wo.work_order_number,
       esi.item_number,
       esi.description               AS item_description,
       wo.work_order_type,
       wo.work_order_sub_type,
       st.wo_status_name,
       wo.planned_start_quantity,
       wo.completed_quantity,
       wo.planned_start_date,
       wo.planned_completion_date,
       wo.actual_start_date,
       wo.actual_completion_date
FROM   wie_work_orders_b wo
       JOIN inv_organization_definitions_v iod
         ON iod.organization_id = wo.organization_id
       JOIN egp_system_items_vl esi
         ON  esi.inventory_item_id = wo.inventory_item_id
         AND esi.organization_id   = wo.organization_id
       JOIN wie_wo_statuses_vl st
         ON st.wo_status_id = wo.work_order_status_id
WHERE  1 = 1
AND    iod.organization_code = :P_ORG_CODE
AND    (:P_STATUS IS NULL OR st.wo_system_status_code = :P_STATUS)
ORDER  BY wo.planned_start_date,
          wo.work_order_number;
