-- =====================================================================
-- BerkaLoanRisk Access Layer - Roles
-- Module:   Access
-- Purpose:  Three baseline roles for the v1 audience.
--           Users are NOT created here - assigning users to roles is an
--           operational task documented in
--           workspace/docs/BerkaLoanRisk/access-layer.md.
-- Pattern:  Each role is granted SELECT on a tightly-scoped set of views
--           in 05-role-view-grants.sql. No role is granted SELECT on
--           BerkaLoanRisk_Domain.
-- =====================================================================

CREATE ROLE loan_analyst_role;

CREATE ROLE risk_manager_role;

CREATE ROLE data_engineer_role;
