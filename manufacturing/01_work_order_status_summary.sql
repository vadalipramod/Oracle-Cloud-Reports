-- =============================================================================
-- Report      : Work Order Status Summary
-- Module      : Oracle Fusion Cloud Manufacturing
-- Purpose     : Count of work orders by organization, work order type and
--               status. Quick shop-floor health check / backlog view.
-- Objects used: WIE_WORK_ORDERS_B, WIE_WO_STATUSES_VL,
--               INV_ORGANIZATION_DEFINITIONS_V, FND_LOOKUPS (via view)
-- Parameters  : :P_ORG_CODE (manufacturing plant org code, required)
-- Notes       : WO_SYSTEM_STATUS_CODE gives the underlying seeded status even
--               when customers define their own status labels.
-- =============================================================================
SELECT iod.organization_code,
       wo.work_order_type,
       st.wo_status_name,
       st.wo_system_status_code,
       COUNT(*) AS work_order_count
FROM   wie_work_orders_b wo
       JOIN inv_organization_definitions_v iod
         ON iod.organization_id = wo.organization_id
       JOIN wie_wo_statuses_vl st
         ON st.wo_status_id = wo.work_order_status_id
WHERE  1 = 1
AND    iod.organization_code = :P_ORG_CODE
GROUP  BY iod.organization_code,
          wo.work_order_type,
          st.wo_status_name,
          st.wo_system_status_code
ORDER  BY wo.work_order_type,
          st.wo_status_name;
