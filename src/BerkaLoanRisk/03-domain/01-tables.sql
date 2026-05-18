-- =====================================================================
-- BerkaLoanRisk Domain Module - Table DDL
-- Database: BerkaLoanRisk_Domain
-- Standard: Domain Module Design Standard v2.4
-- Temporal pattern: Type 2 SCD (valid_from/valid_to/is_current/is_deleted)
-- =====================================================================

-- ---------------------------------------------------------------------
-- Loan_H (BIAN Consumer Loan)
-- ---------------------------------------------------------------------
CREATE TABLE BerkaLoanRisk_Domain.Loan_H (
    loan_key BIGINT GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1) NOT NULL,
    loan_id INTEGER NOT NULL,
    account_id INTEGER NOT NULL,
    granted_date DATE NOT NULL,
    amount DECIMAL(18,2) NOT NULL,
    duration SMALLINT NOT NULL,
    payments DECIMAL(18,2) NOT NULL,
    status CHAR(1) NOT NULL,
    valid_from DATE NOT NULL,
    valid_to DATE NOT NULL DEFAULT DATE '9999-12-31',
    is_current BYTEINT NOT NULL DEFAULT 1,
    is_deleted BYTEINT NOT NULL DEFAULT 0,
    load_dttm TIMESTAMP(6) WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    load_source VARCHAR(50) NOT NULL DEFAULT 'Berka_Staging.fin_loan'
)
PRIMARY INDEX (loan_id);

COMMENT ON TABLE BerkaLoanRisk_Domain.Loan_H IS
'Consumer loan history table - all versions of every loan with Type 2 SCD tracking. BIAN service domain - Consumer Loan.';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Loan_H.loan_key IS 'Surrogate SCD2 key for this version';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Loan_H.loan_id IS 'Natural loan identifier from Berka_Staging.fin_loan';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Loan_H.account_id IS 'FK to Account_H natural key - account that holds this loan';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Loan_H.granted_date IS 'Date the loan was granted';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Loan_H.amount IS 'Loan principal amount';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Loan_H.duration IS 'Loan term in months (12-60)';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Loan_H.payments IS 'Monthly payment amount';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Loan_H.status IS 'Raw loan status code A=finished OK B=finished defaulted C=current OK D=current at risk';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Loan_H.valid_from IS 'SCD2 validity start date';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Loan_H.valid_to IS 'SCD2 validity end date - 9999-12-31 for current';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Loan_H.is_current IS '1 = current version, 0 = historical';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Loan_H.is_deleted IS '1 = soft-deleted, 0 = active';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Loan_H.load_dttm IS 'Timestamp this row was loaded';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Loan_H.load_source IS 'Source system identifier - Berka_Staging.fin_loan';

-- ---------------------------------------------------------------------
-- Account_H (BIAN Current Account)
-- ---------------------------------------------------------------------
CREATE TABLE BerkaLoanRisk_Domain.Account_H (
    account_key BIGINT GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1) NOT NULL,
    account_id INTEGER NOT NULL,
    district_id BYTEINT NOT NULL,
    create_date DATE NOT NULL,
    frequency CHAR(1) NOT NULL,
    valid_from DATE NOT NULL,
    valid_to DATE NOT NULL DEFAULT DATE '9999-12-31',
    is_current BYTEINT NOT NULL DEFAULT 1,
    is_deleted BYTEINT NOT NULL DEFAULT 0,
    load_dttm TIMESTAMP(6) WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    load_source VARCHAR(50) NOT NULL DEFAULT 'Berka_Staging.fin_account'
)
PRIMARY INDEX (account_id);

COMMENT ON TABLE BerkaLoanRisk_Domain.Account_H IS
'Account history table - demand account, BIAN service domain Current Account. Type 2 SCD.';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Account_H.account_key IS 'Surrogate SCD2 key for this version';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Account_H.account_id IS 'Natural account identifier from Berka_Staging.fin_account';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Account_H.district_id IS 'Geographic district identifier - reference table out of scope in v1';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Account_H.create_date IS 'Account opening date';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Account_H.frequency IS 'Statement issuance frequency - M=monthly W=weekly T=after transaction';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Account_H.valid_from IS 'SCD2 validity start date';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Account_H.valid_to IS 'SCD2 validity end date - 9999-12-31 for current';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Account_H.is_current IS '1 = current version, 0 = historical';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Account_H.is_deleted IS '1 = soft-deleted, 0 = active';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Account_H.load_dttm IS 'Timestamp this row was loaded';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Account_H.load_source IS 'Source system identifier';

-- ---------------------------------------------------------------------
-- Disposition_H (BIAN Party Authorisation)
-- ---------------------------------------------------------------------
CREATE TABLE BerkaLoanRisk_Domain.Disposition_H (
    disp_key BIGINT GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1) NOT NULL,
    disp_id INTEGER NOT NULL,
    client_id INTEGER NOT NULL,
    account_id INTEGER NOT NULL,
    disp_type CHAR(1) NOT NULL,
    valid_from DATE NOT NULL,
    valid_to DATE NOT NULL DEFAULT DATE '9999-12-31',
    is_current BYTEINT NOT NULL DEFAULT 1,
    is_deleted BYTEINT NOT NULL DEFAULT 0,
    load_dttm TIMESTAMP(6) WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    load_source VARCHAR(50) NOT NULL DEFAULT 'Berka_Staging.fin_disp'
)
PRIMARY INDEX (account_id);

COMMENT ON TABLE BerkaLoanRisk_Domain.Disposition_H IS
'Disposition history - links a client to an account in a role (OWNER or DISPONENT). BIAN Party Authorisation. Loads ALL rows; OWNER-only filter applies in Loan_Enriched.';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Disposition_H.disp_key IS 'Surrogate SCD2 key for this version';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Disposition_H.disp_id IS 'Natural disposition identifier from Berka_Staging.fin_disp';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Disposition_H.client_id IS 'FK to Client_H.client_id';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Disposition_H.account_id IS 'FK to Account_H.account_id';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Disposition_H.disp_type IS 'Authorisation role O=OWNER D=DISPONENT';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Disposition_H.valid_from IS 'SCD2 validity start date';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Disposition_H.valid_to IS 'SCD2 validity end date';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Disposition_H.is_current IS '1 = current version, 0 = historical';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Disposition_H.is_deleted IS '1 = soft-deleted, 0 = active';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Disposition_H.load_dttm IS 'Timestamp this row was loaded';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Disposition_H.load_source IS 'Source system identifier';

-- ---------------------------------------------------------------------
-- Client_H (BIAN Customer Reference Data Management)
-- ---------------------------------------------------------------------
CREATE TABLE BerkaLoanRisk_Domain.Client_H (
    client_key BIGINT GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1) NOT NULL,
    client_id INTEGER NOT NULL,
    birth_date DATE NOT NULL,
    gender CHAR(1) NOT NULL,
    district_id BYTEINT,
    valid_from DATE NOT NULL,
    valid_to DATE NOT NULL DEFAULT DATE '9999-12-31',
    is_current BYTEINT NOT NULL DEFAULT 1,
    is_deleted BYTEINT NOT NULL DEFAULT 0,
    load_dttm TIMESTAMP(6) WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    load_source VARCHAR(50) NOT NULL DEFAULT 'Berka_Staging.fin_client'
)
PRIMARY INDEX (client_id);

COMMENT ON TABLE BerkaLoanRisk_Domain.Client_H IS
'Client master history - identity and demographics. BIAN Customer Reference Data Management. Type 2 SCD.';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Client_H.client_key IS 'Surrogate SCD2 key for this version';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Client_H.client_id IS 'Natural client identifier from Berka_Staging.fin_client';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Client_H.birth_date IS 'Client date of birth - PII';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Client_H.gender IS 'Client gender F or M';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Client_H.district_id IS 'Client home district - reference table out of scope in v1';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Client_H.valid_from IS 'SCD2 validity start date';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Client_H.valid_to IS 'SCD2 validity end date';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Client_H.is_current IS '1 = current version, 0 = historical';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Client_H.is_deleted IS '1 = soft-deleted, 0 = active';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Client_H.load_dttm IS 'Timestamp this row was loaded';
COMMENT ON COLUMN BerkaLoanRisk_Domain.Client_H.load_source IS 'Source system identifier';
