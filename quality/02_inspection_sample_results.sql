-- =============================================================================
-- Report      : Inspection Sample Results
-- Module      : Oracle Fusion Cloud Quality Management
-- Purpose     : Sample-level result values collected during inspection events,
--               joined back to the work order and item. Use to review the actual
--               numbers / text captured per sample when reconciling accept/reject.
-- Objects used: QA_SAMPLE_RESULTS, QA_IP_EVENTS, WIE_WORK_ORDERS_B,
--               EGP_SYSTEM_ITEMS_VL, INV_ORGANIZATION_DEFINITIONS_V
-- Parameters  : :P_ORG_CODE (org code, required)
--               :P_WORK_ORDER (work order number, optional)
-- Notes       : RESULT_VALUE_NUM holds numeric results; RESULT_VALUE_CHAR holds
--               text results; RESULT_VALUE_DATE holds date results.
-- =============================================================================
SELECT iod.organization_code,
       wo.work_order_number,
       esi.item_number,
       ev.ip_event_id,
       sr.sample_id,
       sr.result_value_num,
       sr.result_value_char,
       sr.quantity            AS sample_quantity,
       sr.uom_code,
       sr.inspection_date
FROM   qa_sample_results sr
       JOIN qa_ip_events ev
         ON ev.ip_event_id = sr.ip_event_id
       JOIN wie_work_orders_b wo
         ON wo.work_order_id = ev.work_order_id
       JOIN inv_organization_definitions_v iod
         ON iod.organization_id = wo.organization_id
       JOIN egp_system_items_vl esi
         ON  esi.inventory_item_id = ev.inventory_item_id
         AND esi.organization_id   = wo.organization_id
WHERE  1 = 1
AND    iod.organization_code = :P_ORG_CODE
AND    (:P_WORK_ORDER IS NULL OR wo.work_order_number = :P_WORK_ORDER)
ORDER  BY ev.ip_event_id,
          sr.sample_id;
