-- =====================================================================
-- BerkaLoanRisk Access Layer - Cross-database GRANTs
-- Module:   Access
-- Purpose:  Allow BerkaLoanRisk_Access to read upstream Domain entities.
--           WITH GRANT OPTION is required because the Access database
--           re-grants SELECT on its views to consumer roles in
--           05-role-view-grants.sql.
-- Deploy:   Run AFTER 01-database.sql and BEFORE 04-views.sql so that
--           views can reference BerkaLoanRisk_Domain objects.
-- =====================================================================

GRANT SELECT ON BerkaLoanRisk_Domain   TO BerkaLoanRisk_Access WITH GRANT OPTION;

GRANT SELECT ON BerkaLoanRisk_Semantic TO BerkaLoanRisk_Access WITH GRANT OPTION;
