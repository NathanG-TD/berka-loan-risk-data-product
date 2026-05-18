-- =====================================================================
-- BerkaLoanRisk Domain Module - Initial Data Load from Berka_Staging
-- Database: BerkaLoanRisk_Domain
--
-- Loads source data into the four temporal entity tables. All loaded
-- rows are marked is_current = 1, is_deleted = 0, valid_from = today,
-- valid_to = 9999-12-31.
-- =====================================================================

-- Loan_H: 682 loans
INSERT INTO BerkaLoanRisk_Domain.Loan_H
(loan_id, account_id, granted_date, amount, duration, payments, status,
 valid_from, valid_to, is_current, is_deleted)
SELECT
    loan_id, account_id, granted_date, amount, duration, payments, status,
    CURRENT_DATE, DATE '9999-12-31', 1, 0
FROM Berka_Staging.fin_loan;

-- Account_H: 4500 accounts
INSERT INTO BerkaLoanRisk_Domain.Account_H
(account_id, district_id, create_date, frequency,
 valid_from, valid_to, is_current, is_deleted)
SELECT
    account_id, district_id, create_date, frequency,
    CURRENT_DATE, DATE '9999-12-31', 1, 0
FROM Berka_Staging.fin_account;

-- Disposition_H: 5369 dispositions (OWNER + DISPONENT, all roles loaded)
INSERT INTO BerkaLoanRisk_Domain.Disposition_H
(disp_id, client_id, account_id, disp_type,
 valid_from, valid_to, is_current, is_deleted)
SELECT
    disp_id, client_id, account_id, disp_type,
    CURRENT_DATE, DATE '9999-12-31', 1, 0
FROM Berka_Staging.fin_disp;

-- Client_H: 5369 clients
INSERT INTO BerkaLoanRisk_Domain.Client_H
(client_id, birth_date, gender, district_id,
 valid_from, valid_to, is_current, is_deleted)
SELECT
    client_id, birth_date, gender, district_id,
    CURRENT_DATE, DATE '9999-12-31', 1, 0
FROM Berka_Staging.fin_client;

-- Collect statistics on loaded tables for query optimisation
COLLECT STATISTICS COLUMN (loan_id) ON BerkaLoanRisk_Domain.Loan_H;
COLLECT STATISTICS COLUMN (account_id) ON BerkaLoanRisk_Domain.Loan_H;
COLLECT STATISTICS COLUMN (status) ON BerkaLoanRisk_Domain.Loan_H;
COLLECT STATISTICS COLUMN (is_current) ON BerkaLoanRisk_Domain.Loan_H;

COLLECT STATISTICS COLUMN (account_id) ON BerkaLoanRisk_Domain.Account_H;
COLLECT STATISTICS COLUMN (is_current) ON BerkaLoanRisk_Domain.Account_H;

COLLECT STATISTICS COLUMN (disp_id) ON BerkaLoanRisk_Domain.Disposition_H;
COLLECT STATISTICS COLUMN (account_id) ON BerkaLoanRisk_Domain.Disposition_H;
COLLECT STATISTICS COLUMN (client_id) ON BerkaLoanRisk_Domain.Disposition_H;
COLLECT STATISTICS COLUMN (disp_type) ON BerkaLoanRisk_Domain.Disposition_H;

COLLECT STATISTICS COLUMN (client_id) ON BerkaLoanRisk_Domain.Client_H;
COLLECT STATISTICS COLUMN (is_current) ON BerkaLoanRisk_Domain.Client_H;
