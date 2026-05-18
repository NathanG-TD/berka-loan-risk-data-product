-- =====================================================================
-- BerkaLoanRisk Domain Module - Views
-- Database: BerkaLoanRisk_Domain
-- =====================================================================

-- ---------------------------------------------------------------------
-- _Current views: filter to is_current = 1 AND is_deleted = 0
-- ---------------------------------------------------------------------

REPLACE VIEW BerkaLoanRisk_Domain.Loan_Current AS
SELECT
    loan_key, loan_id, account_id, granted_date, amount, duration, payments,
    status, valid_from, valid_to, load_dttm, load_source
FROM BerkaLoanRisk_Domain.Loan_H
WHERE is_current = 1 AND is_deleted = 0;

COMMENT ON VIEW BerkaLoanRisk_Domain.Loan_Current IS
'Current active loans - filters is_current = 1 AND is_deleted = 0';

REPLACE VIEW BerkaLoanRisk_Domain.Account_Current AS
SELECT
    account_key, account_id, district_id, create_date, frequency,
    valid_from, valid_to, load_dttm, load_source
FROM BerkaLoanRisk_Domain.Account_H
WHERE is_current = 1 AND is_deleted = 0;

COMMENT ON VIEW BerkaLoanRisk_Domain.Account_Current IS
'Current active accounts - filters is_current = 1 AND is_deleted = 0';

REPLACE VIEW BerkaLoanRisk_Domain.Disposition_Current AS
SELECT
    disp_key, disp_id, client_id, account_id, disp_type,
    valid_from, valid_to, load_dttm, load_source
FROM BerkaLoanRisk_Domain.Disposition_H
WHERE is_current = 1 AND is_deleted = 0;

COMMENT ON VIEW BerkaLoanRisk_Domain.Disposition_Current IS
'Current dispositions (all roles) - filters is_current = 1 AND is_deleted = 0';

REPLACE VIEW BerkaLoanRisk_Domain.Client_Current AS
SELECT
    client_key, client_id, birth_date, gender, district_id,
    valid_from, valid_to, load_dttm, load_source
FROM BerkaLoanRisk_Domain.Client_H
WHERE is_current = 1 AND is_deleted = 0;

COMMENT ON VIEW BerkaLoanRisk_Domain.Client_Current IS
'Current active clients - filters is_current = 1 AND is_deleted = 0';

-- ---------------------------------------------------------------------
-- Loan_Enriched: canonical loan-to-owning-client view
-- ---------------------------------------------------------------------

REPLACE VIEW BerkaLoanRisk_Domain.Loan_Enriched AS
SELECT
    -- Loan attributes
    lon.loan_id,
    lon.granted_date,
    lon.amount AS loan_amount,
    lon.duration AS loan_duration_months,
    lon.payments AS monthly_payment,
    lon.status AS loan_status_code,
    CASE lon.status
        WHEN 'A' THEN 'Finished - paid OK'
        WHEN 'B' THEN 'Finished - defaulted'
        WHEN 'C' THEN 'Current - no problems'
        WHEN 'D' THEN 'Current - in debt'
        ELSE 'Unknown'
    END AS loan_status_desc,
    CASE WHEN lon.status IN ('B', 'D') THEN 1 ELSE 0 END AS is_in_default,
    CASE WHEN lon.status IN ('A', 'B') THEN 1 ELSE 0 END AS is_finished,

    -- Account attributes
    acc.account_id,
    acc.create_date AS account_open_date,
    acc.frequency AS account_statement_frequency,
    acc.district_id AS account_district_id,

    -- Disposition (OWNER role only)
    dsp.disp_id AS owner_disp_id,
    dsp.disp_type AS owner_role_code,
    'OWNER' AS disposition_role_desc,

    -- Client attributes
    cli.client_id,
    cli.birth_date AS client_birth_date,
    cli.gender AS client_gender,
    cli.district_id AS client_district_id,
    EXTRACT(YEAR FROM lon.granted_date) - EXTRACT(YEAR FROM cli.birth_date) AS client_age_at_grant_yrs

FROM BerkaLoanRisk_Domain.Loan_Current lon
INNER JOIN BerkaLoanRisk_Domain.Account_Current acc
    ON acc.account_id = lon.account_id
INNER JOIN BerkaLoanRisk_Domain.Disposition_Current dsp
    ON dsp.account_id = acc.account_id
   AND dsp.disp_type = 'O'
INNER JOIN BerkaLoanRisk_Domain.Client_Current cli
    ON cli.client_id = dsp.client_id;

COMMENT ON VIEW BerkaLoanRisk_Domain.Loan_Enriched IS
'Loans joined to owning account, OWNER disposition, and owning client - includes derived loan_status_desc and is_in_default flags';
