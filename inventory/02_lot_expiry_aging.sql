-- =============================================================================
-- Report      : Lot Expiry / Shelf-Life Aging
-- Module      : Oracle Fusion Cloud Inventory Management
-- Purpose     : Show lots with their expiration date and days-to-expiry bucket,
--               with the on-hand quantity still in stock. Useful for FEFO
--               planning and flagging soon-to-expire stock.
-- Objects used: INV_LOT_NUMBERS, INV_ONHAND_QUANTITIES_DETAIL,
--               EGP_SYSTEM_ITEMS_VL, INV_ORGANIZATION_DEFINITIONS_V
-- Parameters  : :P_ORG_CODE     (inventory org code, required)
--               :P_DAYS_AHEAD   (only show lots expiring within N days, optional)
-- Notes       : Only lots with a positive on-hand balance are returned.
-- =============================================================================
SELECT iod.organization_code,
       esi.item_number,
       ln.lot_number,
       ln.origination_date,
       ln.expiration_date,
       TRUNC(ln.expiration_date) - TRUNC(SYSDATE) AS days_to_expiry,
       CASE
         WHEN ln.expiration_date IS NULL                              THEN 'No Expiry'
         WHEN TRUNC(ln.expiration_date) <  TRUNC(SYSDATE)             THEN 'Expired'
         WHEN TRUNC(ln.expiration_date) <= TRUNC(SYSDATE) + 30        THEN '0-30 days'
         WHEN TRUNC(ln.expiration_date) <= TRUNC(SYSDATE) + 60        THEN '31-60 days'
         WHEN TRUNC(ln.expiration_date) <= TRUNC(SYSDATE) + 90        THEN '61-90 days'
         ELSE '90+ days'
       END                                        AS expiry_bucket,
       SUM(ohd.primary_transaction_quantity)      AS onhand_qty
FROM   inv_lot_numbers ln
       JOIN inv_organization_definitions_v iod
         ON iod.organization_id = ln.organization_id
       JOIN egp_system_items_vl esi
         ON  esi.inventory_item_id = ln.inventory_item_id
         AND esi.organization_id   = ln.organization_id
       JOIN inv_onhand_quantities_detail ohd
         ON  ohd.organization_id   = ln.organization_id
         AND ohd.inventory_item_id = ln.inventory_item_id
         AND ohd.lot_number        = ln.lot_number
WHERE  1 = 1
AND    iod.organization_code = :P_ORG_CODE
AND    ( :P_DAYS_AHEAD IS NULL
         OR ln.expiration_date <= TRUNC(SYSDATE) + :P_DAYS_AHEAD )
GROUP  BY iod.organization_code,
          esi.item_number,
          ln.lot_number,
          ln.origination_date,
          ln.expiration_date
HAVING SUM(ohd.primary_transaction_quantity) > 0
ORDER  BY ln.expiration_date NULLS LAST,
          esi.item_number;
