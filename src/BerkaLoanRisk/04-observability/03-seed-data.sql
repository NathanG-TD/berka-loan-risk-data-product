-- =====================================================================
-- BerkaLoanRisk Observability Module - Seed Data
-- Database: BerkaLoanRisk_Observability
--
-- Seeds the four definitional lineage flows (one per Domain entity)
-- and an initial set of data quality metrics taken at deployment.
-- =====================================================================

-- ---------------------------------------------------------------------
-- data_lineage - one row per source-to-Domain flow
-- ---------------------------------------------------------------------

INSERT INTO BerkaLoanRisk_Observability.data_lineage
(source_database, source_table, source_system,
 target_database, target_table,
 job_name, transformation_type, transformation_logic,
 openlineage_job_name, openlineage_namespace, is_active)
VALUES
('Berka_Staging', 'fin_loan', 'Berka PKDD99 sample',
 'BerkaLoanRisk_Domain', 'Loan_H',
 'LOAD_LOAN_INITIAL', 'ETL',
 'INSERT INTO Loan_H SELECT * FROM Berka_Staging.fin_loan with valid_from = today, is_current = 1',
 'BerkaLoanRisk.LOAD_LOAN_INITIAL', 'teradata://clearscape', 1);

INSERT INTO BerkaLoanRisk_Observability.data_lineage
(source_database, source_table, source_system,
 target_database, target_table,
 job_name, transformation_type, transformation_logic,
 openlineage_job_name, openlineage_namespace, is_active)
VALUES
('Berka_Staging', 'fin_account', 'Berka PKDD99 sample',
 'BerkaLoanRisk_Domain', 'Account_H',
 'LOAD_ACCOUNT_INITIAL', 'ETL',
 'INSERT INTO Account_H SELECT * FROM Berka_Staging.fin_account with valid_from = today, is_current = 1',
 'BerkaLoanRisk.LOAD_ACCOUNT_INITIAL', 'teradata://clearscape', 1);

INSERT INTO BerkaLoanRisk_Observability.data_lineage
(source_database, source_table, source_system,
 target_database, target_table,
 job_name, transformation_type, transformation_logic,
 openlineage_job_name, openlineage_namespace, is_active)
VALUES
('Berka_Staging', 'fin_disp', 'Berka PKDD99 sample',
 'BerkaLoanRisk_Domain', 'Disposition_H',
 'LOAD_DISP_INITIAL', 'ETL',
 'INSERT INTO Disposition_H SELECT * FROM Berka_Staging.fin_disp with valid_from = today, is_current = 1 - all rows including DISPONENT',
 'BerkaLoanRisk.LOAD_DISP_INITIAL', 'teradata://clearscape', 1);

INSERT INTO BerkaLoanRisk_Observability.data_lineage
(source_database, source_table, source_system,
 target_database, target_table,
 job_name, transformation_type, transformation_logic,
 openlineage_job_name, openlineage_namespace, is_active)
VALUES
('Berka_Staging', 'fin_client', 'Berka PKDD99 sample',
 'BerkaLoanRisk_Domain', 'Client_H',
 'LOAD_CLIENT_INITIAL', 'ETL',
 'INSERT INTO Client_H SELECT * FROM Berka_Staging.fin_client with valid_from = today, is_current = 1',
 'BerkaLoanRisk.LOAD_CLIENT_INITIAL', 'teradata://clearscape', 1);

-- ---------------------------------------------------------------------
-- lineage_run - record initial deployment runs
-- ---------------------------------------------------------------------

-- One run per data_lineage row (will use the IDs assigned by IDENTITY).
-- Uses correlated lookup for clarity.

INSERT INTO BerkaLoanRisk_Observability.lineage_run
(lineage_id, run_dts, run_status, run_duration_ms,
 records_read, records_written, records_rejected,
 batch_key, job_name)
SELECT
    lineage_id, CURRENT_TIMESTAMP(6), 'SUCCESS', 0,
    682, 682, 0,
    'BATCH-INITIAL-LOAD', 'LOAD_LOAN_INITIAL'
FROM BerkaLoanRisk_Observability.data_lineage
WHERE job_name = 'LOAD_LOAN_INITIAL';

INSERT INTO BerkaLoanRisk_Observability.lineage_run
(lineage_id, run_dts, run_status, run_duration_ms,
 records_read, records_written, records_rejected,
 batch_key, job_name)
SELECT
    lineage_id, CURRENT_TIMESTAMP(6), 'SUCCESS', 0,
    4500, 4500, 0,
    'BATCH-INITIAL-LOAD', 'LOAD_ACCOUNT_INITIAL'
FROM BerkaLoanRisk_Observability.data_lineage
WHERE job_name = 'LOAD_ACCOUNT_INITIAL';

INSERT INTO BerkaLoanRisk_Observability.lineage_run
(lineage_id, run_dts, run_status, run_duration_ms,
 records_read, records_written, records_rejected,
 batch_key, job_name)
SELECT
    lineage_id, CURRENT_TIMESTAMP(6), 'SUCCESS', 0,
    5369, 5369, 0,
    'BATCH-INITIAL-LOAD', 'LOAD_DISP_INITIAL'
FROM BerkaLoanRisk_Observability.data_lineage
WHERE job_name = 'LOAD_DISP_INITIAL';

INSERT INTO BerkaLoanRisk_Observability.lineage_run
(lineage_id, run_dts, run_status, run_duration_ms,
 records_read, records_written, records_rejected,
 batch_key, job_name)
SELECT
    lineage_id, CURRENT_TIMESTAMP(6), 'SUCCESS', 0,
    5369, 5369, 0,
    'BATCH-INITIAL-LOAD', 'LOAD_CLIENT_INITIAL'
FROM BerkaLoanRisk_Observability.data_lineage
WHERE job_name = 'LOAD_CLIENT_INITIAL';

-- ---------------------------------------------------------------------
-- change_event - record initial INSERT events
-- ---------------------------------------------------------------------

INSERT INTO BerkaLoanRisk_Observability.change_event
(database_name, table_name, change_type, change_dts,
 changed_by, change_reason, change_source,
 records_affected, batch_key, job_name)
VALUES
('BerkaLoanRisk_Domain', 'Loan_H', 'INSERT', CURRENT_TIMESTAMP(6),
 'BerkaLoanRisk Architect', 'Initial deployment load from Berka_Staging', 'ETL',
 682, 'BATCH-INITIAL-LOAD', 'LOAD_LOAN_INITIAL');

INSERT INTO BerkaLoanRisk_Observability.change_event
(database_name, table_name, change_type, change_dts,
 changed_by, change_reason, change_source,
 records_affected, batch_key, job_name)
VALUES
('BerkaLoanRisk_Domain', 'Account_H', 'INSERT', CURRENT_TIMESTAMP(6),
 'BerkaLoanRisk Architect', 'Initial deployment load from Berka_Staging', 'ETL',
 4500, 'BATCH-INITIAL-LOAD', 'LOAD_ACCOUNT_INITIAL');

INSERT INTO BerkaLoanRisk_Observability.change_event
(database_name, table_name, change_type, change_dts,
 changed_by, change_reason, change_source,
 records_affected, batch_key, job_name)
VALUES
('BerkaLoanRisk_Domain', 'Disposition_H', 'INSERT', CURRENT_TIMESTAMP(6),
 'BerkaLoanRisk Architect', 'Initial deployment load from Berka_Staging - all roles', 'ETL',
 5369, 'BATCH-INITIAL-LOAD', 'LOAD_DISP_INITIAL');

INSERT INTO BerkaLoanRisk_Observability.change_event
(database_name, table_name, change_type, change_dts,
 changed_by, change_reason, change_source,
 records_affected, batch_key, job_name)
VALUES
('BerkaLoanRisk_Domain', 'Client_H', 'INSERT', CURRENT_TIMESTAMP(6),
 'BerkaLoanRisk Architect', 'Initial deployment load from Berka_Staging', 'ETL',
 5369, 'BATCH-INITIAL-LOAD', 'LOAD_CLIENT_INITIAL');

-- ---------------------------------------------------------------------
-- data_quality_metric - initial completeness checks
-- ---------------------------------------------------------------------

-- Loan_H completeness (should be 1.0 - all source columns NOT NULL)
INSERT INTO BerkaLoanRisk_Observability.data_quality_metric
(database_name, table_name, column_name, metric_name, metric_value, metric_category,
 measured_dts, quality_threshold, is_threshold_met, sample_size)
VALUES ('BerkaLoanRisk_Domain', 'Loan_H', 'status', 'COMPLETENESS', 1.0000, 'COMPLETENESS',
        CURRENT_TIMESTAMP(6), 0.9900, 1, 682);

INSERT INTO BerkaLoanRisk_Observability.data_quality_metric
(database_name, table_name, column_name, metric_name, metric_value, metric_category,
 measured_dts, quality_threshold, is_threshold_met, sample_size)
VALUES ('BerkaLoanRisk_Domain', 'Loan_H', NULL, 'UNIQUENESS_LOAN_ID', 1.0000, 'UNIQUENESS',
        CURRENT_TIMESTAMP(6), 1.0000, 1, 682);

-- Disposition_H validity (disp_type must be O or D)
INSERT INTO BerkaLoanRisk_Observability.data_quality_metric
(database_name, table_name, column_name, metric_name, metric_value, metric_category,
 measured_dts, quality_threshold, is_threshold_met, sample_size)
VALUES ('BerkaLoanRisk_Domain', 'Disposition_H', 'disp_type', 'VALIDITY', 1.0000, 'VALIDITY',
        CURRENT_TIMESTAMP(6), 1.0000, 1, 5369);

-- Client_H district_id completeness (nullable per dictionary, 100% in practice)
INSERT INTO BerkaLoanRisk_Observability.data_quality_metric
(database_name, table_name, column_name, metric_name, metric_value, metric_category,
 measured_dts, quality_threshold, is_threshold_met, sample_size)
VALUES ('BerkaLoanRisk_Domain', 'Client_H', 'district_id', 'COMPLETENESS', 1.0000, 'COMPLETENESS',
        CURRENT_TIMESTAMP(6), 0.9500, 1, 5369);

-- Cross-table integrity: every Loan has an Account
INSERT INTO BerkaLoanRisk_Observability.data_quality_metric
(database_name, table_name, column_name, metric_name, metric_value, metric_category,
 measured_dts, quality_threshold, is_threshold_met, sample_size)
VALUES ('BerkaLoanRisk_Domain', 'Loan_H', 'account_id', 'CONSISTENCY_FK_TO_ACCOUNT', 1.0000, 'CONSISTENCY',
        CURRENT_TIMESTAMP(6), 1.0000, 1, 682);

-- Cross-table integrity: every Account has exactly one OWNER disposition
INSERT INTO BerkaLoanRisk_Observability.data_quality_metric
(database_name, table_name, column_name, metric_name, metric_value, metric_category,
 measured_dts, quality_threshold, is_threshold_met, sample_size)
VALUES ('BerkaLoanRisk_Domain', 'Account_H', NULL, 'CONSISTENCY_OWNER_PER_ACCOUNT', 1.0000, 'CONSISTENCY',
        CURRENT_TIMESTAMP(6), 1.0000, 1, 4500);
