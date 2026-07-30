-- =============================================================================
-- Report      : Inspection Event Summary (Manufacturing)
-- Module      : Oracle Fusion Cloud Quality Management
-- Purpose     : For manufacturing inspections, summarise inspected / accepted /
--               rejected quantities and nonconformance count per work order and
--               item. Quick view of inspection outcomes and where rejects are.
-- Objects used: QA_IP_EVENTS, WIE_WORK_ORDERS_B, EGP_SYSTEM_ITEMS_VL,
--               INV_ORGANIZATION_DEFINITIONS_V
-- Parameters  : :P_ORG_CODE   (org code, required)
--               :P_DATE_FROM  (inspection date from, required, DATE)
--               :P_DATE_TO    (inspection date to,   required, DATE)
-- Notes       : Filtered to EVENT_TYPE for manufacturing operations events, which
--               carry a WORK_ORDER_ID. Receiving / standalone events are excluded.
-- =============================================================================
SELECT iod.organization_code,
       wo.work_order_number,
       esi.item_number,
       ev.inspection_date,
       ev.qty_inspected,
       ev.qty_accepted,
       ev.qty_rejected,
       ev.non_conformance_count,
       ev.inspection_status
FROM   qa_ip_events ev
       JOIN wie_work_orders_b wo
         ON wo.work_order_id = ev.work_order_id
       JOIN inv_organization_definitions_v iod
         ON iod.organization_id = wo.organization_id
       JOIN egp_system_items_vl esi
         ON  esi.inventory_item_id = ev.inventory_item_id
         AND esi.organization_id   = wo.organization_id
WHERE  1 = 1
AND    iod.organization_code = :P_ORG_CODE
AND    ev.inspection_date >= :P_DATE_FROM
AND    ev.inspection_date <  :P_DATE_TO + 1
AND    NVL(ev.qty_rejected, 0) >= 0
ORDER  BY ev.inspection_date DESC,
          wo.work_order_number;
