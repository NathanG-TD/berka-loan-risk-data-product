-- =====================================================================
-- BerkaLoanRisk Access Layer - Consumer Views
-- Module:   Access
-- Source:   BerkaLoanRisk_Domain.Loan_Enriched
-- Conventions:
--   - REPLACE VIEW for idempotent deployment
--   - No ORDER BY (Teradata rejects in view definitions)
--   - No SCD2 surrogate keys (*_key) exposed
--   - client_birth_date never exposed - replaced by client_age_at_grant_yrs
--     and a derived banded age category client_age_band
--   - Every view carries COMMENT ON VIEW describing audience and sensitivity
-- =====================================================================

-- ---------------------------------------------------------------------
-- v_loan_analyst
-- Audience: loan_analyst_role
-- Purpose:  Loan portfolio summary - one row per loan, no PII
-- Excludes: client_id, client_birth_date, client_district_id,
--           account_district_id, client_gender, owner_disp_id,
--           owner_role_code, disposition_role_desc
-- ---------------------------------------------------------------------
REPLACE VIEW BerkaLoanRisk_Access.v_loan_analyst AS
SELECT
    lne.loan_id,
    lne.granted_date,
    lne.loan_amount,
    lne.loan_duration_months,
    lne.monthly_payment,
    lne.loan_status_code,
    lne.loan_status_desc,
    lne.is_in_default,
    lne.is_finished,
    lne.account_id,
    lne.account_open_date,
    lne.account_statement_frequency,
    lne.client_age_at_grant_yrs,
    CASE
        WHEN lne.client_age_at_grant_yrs < 25 THEN 'AGE_UNDER_25'
        WHEN lne.client_age_at_grant_yrs BETWEEN 25 AND 34 THEN 'AGE_25_34'
        WHEN lne.client_age_at_grant_yrs BETWEEN 35 AND 49 THEN 'AGE_35_49'
        WHEN lne.client_age_at_grant_yrs BETWEEN 50 AND 64 THEN 'AGE_50_64'
        WHEN lne.client_age_at_grant_yrs >= 65 THEN 'AGE_65_PLUS'
        ELSE 'AGE_UNKNOWN'
    END AS client_age_band
FROM BerkaLoanRisk_Domain.Loan_Enriched lne;

COMMENT ON VIEW BerkaLoanRisk_Access.v_loan_analyst IS
'Loan portfolio for loan analysts - 1 row per loan, no client_id, no birth date, no district. Sensitivity INTERNAL.';

-- ---------------------------------------------------------------------
-- v_risk_manager
-- Audience: risk_manager_role
-- Purpose:  Full per-loan default exposure with client demographics
-- Excludes: client_birth_date, owner_disp_id, owner_role_code,
--           disposition_role_desc, surrogate *_key columns
-- ---------------------------------------------------------------------
REPLACE VIEW BerkaLoanRisk_Access.v_risk_manager AS
SELECT
    lne.loan_id,
    lne.granted_date,
    lne.loan_amount,
    lne.loan_duration_months,
    lne.monthly_payment,
    lne.loan_status_code,
    lne.loan_status_desc,
    lne.is_in_default,
    lne.is_finished,
    lne.account_id,
    lne.account_open_date,
    lne.account_statement_frequency,
    lne.account_district_id,
    lne.client_id,
    lne.client_gender,
    lne.client_age_at_grant_yrs,
    CASE
        WHEN lne.client_age_at_grant_yrs < 25 THEN 'AGE_UNDER_25'
        WHEN lne.client_age_at_grant_yrs BETWEEN 25 AND 34 THEN 'AGE_25_34'
        WHEN lne.client_age_at_grant_yrs BETWEEN 35 AND 49 THEN 'AGE_35_49'
        WHEN lne.client_age_at_grant_yrs BETWEEN 50 AND 64 THEN 'AGE_50_64'
        WHEN lne.client_age_at_grant_yrs >= 65 THEN 'AGE_65_PLUS'
        ELSE 'AGE_UNKNOWN'
    END AS client_age_band,
    lne.client_district_id,
    CASE WHEN lne.is_in_default = 1 THEN lne.loan_amount ELSE 0 END AS principal_at_risk
FROM BerkaLoanRisk_Domain.Loan_Enriched lne;

COMMENT ON VIEW BerkaLoanRisk_Access.v_risk_manager IS
'Per-loan default exposure for risk managers - includes client demographics, age band, and principal at risk. Sensitivity CONFIDENTIAL.';

-- ---------------------------------------------------------------------
-- v_client_360
-- Audience: risk_manager_role, data_engineer_role
-- Purpose:  Client-centric aggregate - one row per OWNER client_id with
--           portfolio counts, totals, and a derived risk score.
-- Excludes: client_birth_date, loan_id (view is client-level)
-- Notes:    Coded as a GROUP BY aggregate so it remains correct if the
--           dataset later contains multiple loans per client.
-- ---------------------------------------------------------------------
REPLACE VIEW BerkaLoanRisk_Access.v_client_360 AS
SELECT
    lne.client_id,
    MAX(lne.client_gender)                       AS client_gender,
    MAX(lne.client_age_at_grant_yrs)             AS client_age_yrs,
    CASE
        WHEN MAX(lne.client_age_at_grant_yrs) < 25 THEN 'AGE_UNDER_25'
        WHEN MAX(lne.client_age_at_grant_yrs) BETWEEN 25 AND 34 THEN 'AGE_25_34'
        WHEN MAX(lne.client_age_at_grant_yrs) BETWEEN 35 AND 49 THEN 'AGE_35_49'
        WHEN MAX(lne.client_age_at_grant_yrs) BETWEEN 50 AND 64 THEN 'AGE_50_64'
        WHEN MAX(lne.client_age_at_grant_yrs) >= 65 THEN 'AGE_65_PLUS'
        ELSE 'AGE_UNKNOWN'
    END                                         AS client_age_band,
    MAX(lne.client_district_id)                  AS client_district_id,
    MAX(lne.account_id)                          AS account_id,
    MAX(lne.account_open_date)                   AS account_open_date,
    MAX(lne.account_statement_frequency)         AS account_statement_frequency,
    MAX(lne.account_district_id)                 AS account_district_id,
    COUNT(*)                                    AS loan_count,
    SUM(lne.loan_amount)                         AS total_loan_amount,
    SUM(lne.is_in_default)                       AS defaulted_loan_count,
    SUM(lne.is_finished)                         AS finished_loan_count,
    SUM(CASE WHEN lne.is_in_default = 1
             THEN lne.loan_amount ELSE 0 END)    AS total_principal_at_risk,
    CAST(SUM(lne.is_in_default) AS DECIMAL(10,4))
        / CAST(COUNT(*)         AS DECIMAL(10,4)) AS client_risk_score
FROM BerkaLoanRisk_Domain.Loan_Enriched lne
GROUP BY lne.client_id;

COMMENT ON VIEW BerkaLoanRisk_Access.v_client_360 IS
'Client-centric aggregate - one row per OWNER client with portfolio totals and a derived client_risk_score. Sensitivity CONFIDENTIAL.';

-- ---------------------------------------------------------------------
-- v_loan_flat
-- Audience: data_engineer_role
-- Purpose:  Canonical fully denormalized loan record for REST APIs and
--           ML feature pipelines. One wide row per loan.
-- Excludes: client_birth_date (raw DOB) and surrogate *_key columns.
-- ---------------------------------------------------------------------
REPLACE VIEW BerkaLoanRisk_Access.v_loan_flat AS
SELECT
    -- Loan
    lne.loan_id,
    lne.granted_date,
    lne.loan_amount,
    lne.loan_duration_months,
    lne.monthly_payment,
    lne.loan_status_code,
    lne.loan_status_desc,
    lne.is_in_default,
    lne.is_finished,
    -- Account
    lne.account_id,
    lne.account_open_date,
    lne.account_statement_frequency,
    lne.account_district_id,
    -- Disposition (OWNER role)
    lne.owner_disp_id,
    lne.owner_role_code,
    lne.disposition_role_desc,
    -- Client (no birth date - derived age only)
    lne.client_id,
    lne.client_gender,
    lne.client_district_id,
    lne.client_age_at_grant_yrs,
    CASE
        WHEN lne.client_age_at_grant_yrs < 25 THEN 'AGE_UNDER_25'
        WHEN lne.client_age_at_grant_yrs BETWEEN 25 AND 34 THEN 'AGE_25_34'
        WHEN lne.client_age_at_grant_yrs BETWEEN 35 AND 49 THEN 'AGE_35_49'
        WHEN lne.client_age_at_grant_yrs BETWEEN 50 AND 64 THEN 'AGE_50_64'
        WHEN lne.client_age_at_grant_yrs >= 65 THEN 'AGE_65_PLUS'
        ELSE 'AGE_UNKNOWN'
    END AS client_age_band,
    -- Derived account tenure at loan grant in months
    (EXTRACT(YEAR  FROM lne.granted_date) - EXTRACT(YEAR  FROM lne.account_open_date)) * 12
        + (EXTRACT(MONTH FROM lne.granted_date) - EXTRACT(MONTH FROM lne.account_open_date))
        AS account_tenure_at_grant_months
FROM BerkaLoanRisk_Domain.Loan_Enriched lne;

COMMENT ON VIEW BerkaLoanRisk_Access.v_loan_flat IS
'Canonical flat loan record - one wide row per loan suitable for REST APIs and ML feature pipelines. Sensitivity CONFIDENTIAL.';
