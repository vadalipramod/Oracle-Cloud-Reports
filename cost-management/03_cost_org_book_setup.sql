-- =============================================================================
-- Report      : Cost Organization / Cost Book Setup
-- Module      : Oracle Fusion Cloud Cost Management
-- Purpose     : List each cost organization to cost book association with its
--               ledger, calendar and currency. Good for a quick setup review
--               or handover documentation of the costing configuration.
-- Objects used: CST_COST_ORG_BOOKS, CST_COST_BOOKS_VL, GL_LEDGERS,
--               HR_ORGANIZATION_UNITS_F_TL
-- Parameters  : none
-- Notes       : LEDGER_ID can be null for a "ledger-less" cost org/book that is
--               used only for costing simulations - that is why GL_LEDGERS is an
--               outer join.
-- =============================================================================
SELECT org.name                    AS cost_organization,
       cb.cost_book_code,
       led.name                     AS ledger,
       cob.calendar_id,
       cob.first_ledger_period_name AS first_open_period
FROM   cst_cost_org_books cob
       JOIN cst_cost_books_vl cb
         ON cb.cost_book_id = cob.cost_book_id
       JOIN hr_organization_units_f_tl org
         ON  org.organization_id = cob.cost_org_id
         AND org.language        = USERENV('LANG')
         AND TRUNC(SYSDATE) BETWEEN org.effective_start_date AND org.effective_end_date
       LEFT JOIN gl_ledgers led
         ON led.ledger_id = cob.ledger_id
ORDER  BY org.name,
          cb.cost_book_code;
