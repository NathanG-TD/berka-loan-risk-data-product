-- BerkaLoanRisk - Create databases for all four modules
-- Phase 1: Memory and Semantic (must exist before Phase 2)
-- Phase 2: Domain and Observability

CREATE DATABASE BerkaLoanRisk_Memory
    AS PERMANENT = 50000000  -- 50 MB
    SPOOL = 50000000;

CREATE DATABASE BerkaLoanRisk_Semantic
    AS PERMANENT = 50000000
    SPOOL = 50000000;

CREATE DATABASE BerkaLoanRisk_Domain
    AS PERMANENT = 200000000  -- 200 MB (largest, holds Domain entities)
    SPOOL = 100000000;

CREATE DATABASE BerkaLoanRisk_Observability
    AS PERMANENT = 50000000
    SPOOL = 50000000;
