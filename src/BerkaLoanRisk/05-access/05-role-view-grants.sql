-- =====================================================================
-- BerkaLoanRisk Access Layer - Role-to-View Grants
-- Module:   Access
-- Purpose:  Grant SELECT on specific Access views to specific roles.
--           No role is granted SELECT on BerkaLoanRisk_Domain directly.
-- Deploy:   Run AFTER 04-views.sql so that the view objects exist.
--
-- Role coverage:
--   loan_analyst_role  : v_loan_analyst
--   risk_manager_role  : v_risk_manager, v_client_360
--   data_engineer_role : v_loan_analyst, v_risk_manager, v_client_360, v_loan_flat
-- =====================================================================

-- loan_analyst_role
GRANT SELECT ON BerkaLoanRisk_Access.v_loan_analyst   TO loan_analyst_role;

-- risk_manager_role
GRANT SELECT ON BerkaLoanRisk_Access.v_risk_manager   TO risk_manager_role;
GRANT SELECT ON BerkaLoanRisk_Access.v_client_360     TO risk_manager_role;

-- data_engineer_role
GRANT SELECT ON BerkaLoanRisk_Access.v_loan_analyst   TO data_engineer_role;
GRANT SELECT ON BerkaLoanRisk_Access.v_risk_manager   TO data_engineer_role;
GRANT SELECT ON BerkaLoanRisk_Access.v_client_360     TO data_engineer_role;
GRANT SELECT ON BerkaLoanRisk_Access.v_loan_flat      TO data_engineer_role;
