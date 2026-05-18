-- =====================================================================
-- BerkaLoanRisk Domain Module - Secondary Indexes
-- Database: BerkaLoanRisk_Domain
-- Teradata syntax: CREATE INDEX (col_list) ON db.table;
-- =====================================================================

-- Loan_H: most queries filter on is_current first, then loan_id
CREATE INDEX (is_current, is_deleted) ON BerkaLoanRisk_Domain.Loan_H;
CREATE INDEX (status, is_current) ON BerkaLoanRisk_Domain.Loan_H;

-- Account_H: filter on is_current is common
CREATE INDEX (is_current, is_deleted) ON BerkaLoanRisk_Domain.Account_H;

-- Disposition_H: filter by OWNER role frequently in Loan_Enriched
CREATE INDEX (disp_type, is_current) ON BerkaLoanRisk_Domain.Disposition_H;
CREATE INDEX (client_id) ON BerkaLoanRisk_Domain.Disposition_H;

-- Client_H: lookups by client_id (PI already on this) + filter on is_current
CREATE INDEX (is_current, is_deleted) ON BerkaLoanRisk_Domain.Client_H;
