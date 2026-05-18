-- =====================================================================
-- BerkaLoanRisk Access Layer - Database
-- Module:    Access (Phase 4 - post-v1 extension)
-- Database:  BerkaLoanRisk_Access
-- Purpose:   Single governed read surface for analysts, risk managers,
--            data engineers, REST APIs, and ML pipelines.
-- Audience:  Consumer-facing - all reads come through this database;
--            no role gets SELECT on BerkaLoanRisk_Domain directly.
-- Deploy:    Run before any other 05-access SQL.
-- =====================================================================

CREATE DATABASE BerkaLoanRisk_Access
    AS PERMANENT = 50000000   -- 50 MB
    SPOOL       = 50000000;
